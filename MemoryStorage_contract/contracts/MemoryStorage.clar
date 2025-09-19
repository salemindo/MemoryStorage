
;; title: MemoryStorage
;; version: 1.0.0
;; summary: A synthetic assets smart contract providing next-generation data storage and memory technology exposure
;; description: MemoryStorage enables users to mint, trade, and manage synthetic assets representing exposure to data storage and memory technologies

;; traits
;; (SIP-010 trait implementation is built-in for fungible tokens)

;; token definitions
(define-fungible-token memory-token)

;; constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-OWNER-ONLY (err u100))
(define-constant ERR-INSUFFICIENT-BALANCE (err u101))
(define-constant ERR-INVALID-AMOUNT (err u102))
(define-constant ERR-STORAGE-NOT-FOUND (err u103))
(define-constant ERR-ALREADY-EXISTS (err u104))
(define-constant ERR-UNAUTHORIZED (err u105))

;; Token constants
(define-constant TOKEN-NAME "MemoryStorage Token")
(define-constant TOKEN-SYMBOL "MST")
(define-constant TOKEN-DECIMALS u8)
(define-constant INITIAL-SUPPLY u1000000000000000) ;; 10M tokens with 8 decimals

;; data vars
(define-data-var total-storage-capacity uint u0)
(define-data-var total-memory-allocated uint u0)
(define-data-var storage-rate uint u100) ;; Base rate for storage pricing
(define-data-var contract-enabled bool true)

;; data maps
(define-map storage-assets
  { asset-id: uint }
  {
    owner: principal,
    storage-type: (string-ascii 32),
    capacity: uint,
    allocated: uint,
    created-at: uint,
    price-per-gb: uint
  }
)

(define-map user-balances
  { user: principal }
  {
    total-storage: uint,
    total-memory: uint,
    last-activity: uint
  }
)

(define-map storage-providers
  { provider: principal }
  {
    verified: bool,
    total-capacity: uint,
    available-capacity: uint,
    reputation-score: uint
  }
)

(define-map synthetic-positions
  { position-id: uint }
  {
    owner: principal,
    underlying-asset: (string-ascii 32),
    exposure-amount: uint,
    entry-price: uint,
    created-at: uint,
    is-long: bool
  }
)

(define-data-var next-asset-id uint u1)
(define-data-var next-position-id uint u1)

;; public functions

;; Initialize contract with initial token supply
(define-public (initialize)
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-OWNER-ONLY)
    (try! (ft-mint? memory-token INITIAL-SUPPLY CONTRACT-OWNER))
    (ok true)
  )
)

;; Mint new memory tokens (only owner)
(define-public (mint-tokens (recipient principal) (amount uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-OWNER-ONLY)
    (asserts! (> amount u0) ERR-INVALID-AMOUNT)
    (ft-mint? memory-token amount recipient)
  )
)

;; Create a new storage asset
(define-public (create-storage-asset (storage-type (string-ascii 32)) (capacity uint) (price-per-gb uint))
  (let
    (
      (asset-id (var-get next-asset-id))
    )
    (asserts! (> capacity u0) ERR-INVALID-AMOUNT)
    (asserts! (> price-per-gb u0) ERR-INVALID-AMOUNT)

    (map-set storage-assets
      { asset-id: asset-id }
      {
        owner: tx-sender,
        storage-type: storage-type,
        capacity: capacity,
        allocated: u0,
        created-at: block-height,
        price-per-gb: price-per-gb
      }
    )

    (var-set next-asset-id (+ asset-id u1))
    (var-set total-storage-capacity (+ (var-get total-storage-capacity) capacity))

    (ok asset-id)
  )
)

;; Allocate storage from an asset
(define-public (allocate-storage (asset-id uint) (amount uint))
  (let
    (
      (asset (unwrap! (map-get? storage-assets { asset-id: asset-id }) ERR-STORAGE-NOT-FOUND))
      (current-allocated (get allocated asset))
      (capacity (get capacity asset))
      (new-allocated (+ current-allocated amount))
    )
    (asserts! (> amount u0) ERR-INVALID-AMOUNT)
    (asserts! (<= new-allocated capacity) ERR-INSUFFICIENT-BALANCE)

    ;; Update storage asset
    (map-set storage-assets
      { asset-id: asset-id }
      (merge asset { allocated: new-allocated })
    )

    ;; Update user balance
    (update-user-balance tx-sender amount u0)

    ;; Update total allocated
    (var-set total-memory-allocated (+ (var-get total-memory-allocated) amount))

    (ok true)
  )
)

;; Create synthetic position for memory/storage exposure
(define-public (create-synthetic-position (underlying-asset (string-ascii 32)) (exposure-amount uint) (is-long bool))
  (let
    (
      (position-id (var-get next-position-id))
      (current-price (get-current-price underlying-asset))
    )
    (asserts! (> exposure-amount u0) ERR-INVALID-AMOUNT)

    ;; Check user has enough tokens for collateral
    (asserts! (>= (ft-get-balance memory-token tx-sender) exposure-amount) ERR-INSUFFICIENT-BALANCE)

    ;; Transfer collateral tokens to contract
    (try! (ft-transfer? memory-token exposure-amount tx-sender (as-contract tx-sender)))

    (map-set synthetic-positions
      { position-id: position-id }
      {
        owner: tx-sender,
        underlying-asset: underlying-asset,
        exposure-amount: exposure-amount,
        entry-price: current-price,
        created-at: block-height,
        is-long: is-long
      }
    )

    (var-set next-position-id (+ position-id u1))
    (ok position-id)
  )
)

;; Close synthetic position
(define-public (close-synthetic-position (position-id uint))
  (let
    (
      (position (unwrap! (map-get? synthetic-positions { position-id: position-id }) ERR-STORAGE-NOT-FOUND))
      (owner (get owner position))
      (exposure-amount (get exposure-amount position))
      (entry-price (get entry-price position))
      (current-price (get-current-price (get underlying-asset position)))
      (is-long (get is-long position))
    )
    (asserts! (is-eq tx-sender owner) ERR-UNAUTHORIZED)

    ;; Calculate PnL and return tokens accordingly
    (let
      (
        (pnl (calculate-pnl entry-price current-price exposure-amount is-long))
        (return-amount (+ exposure-amount pnl))
      )
      ;; Return collateral plus/minus PnL
      (try! (as-contract (ft-transfer? memory-token return-amount tx-sender owner)))

      ;; Remove position
      (map-delete synthetic-positions { position-id: position-id })
      (ok return-amount)
    )
  )
)

;; Register as storage provider
(define-public (register-storage-provider (total-capacity uint))
  (begin
    (asserts! (> total-capacity u0) ERR-INVALID-AMOUNT)
    (asserts! (is-none (map-get? storage-providers { provider: tx-sender })) ERR-ALREADY-EXISTS)

    (map-set storage-providers
      { provider: tx-sender }
      {
        verified: false,
        total-capacity: total-capacity,
        available-capacity: total-capacity,
        reputation-score: u50 ;; Starting reputation
      }
    )
    (ok true)
  )
)

;; Transfer tokens
(define-public (transfer (amount uint) (sender principal) (recipient principal) (memo (optional (buff 34))))
  (begin
    (asserts! (or (is-eq tx-sender sender) (is-eq contract-caller sender)) ERR-UNAUTHORIZED)
    (ft-transfer? memory-token amount sender recipient)
  )
)

;; read only functions

;; Get token info
(define-read-only (get-name)
  (ok TOKEN-NAME)
)

(define-read-only (get-symbol)
  (ok TOKEN-SYMBOL)
)

(define-read-only (get-decimals)
  (ok TOKEN-DECIMALS)
)

(define-read-only (get-balance (user principal))
  (ok (ft-get-balance memory-token user))
)

(define-read-only (get-total-supply)
  (ok (ft-get-supply memory-token))
)

;; Get storage asset details
(define-read-only (get-storage-asset (asset-id uint))
  (map-get? storage-assets { asset-id: asset-id })
)

;; Get user balance details
(define-read-only (get-user-balance (user principal))
  (map-get? user-balances { user: user })
)

;; Get storage provider details
(define-read-only (get-storage-provider (provider principal))
  (map-get? storage-providers { provider: provider })
)

;; Get synthetic position
(define-read-only (get-synthetic-position (position-id uint))
  (map-get? synthetic-positions { position-id: position-id })
)

;; Get contract stats
(define-read-only (get-contract-stats)
  {
    total-storage-capacity: (var-get total-storage-capacity),
    total-memory-allocated: (var-get total-memory-allocated),
    storage-rate: (var-get storage-rate),
    next-asset-id: (var-get next-asset-id),
    next-position-id: (var-get next-position-id)
  }
)

;; Get current price for synthetic assets (simplified oracle)
(define-read-only (get-current-price (asset (string-ascii 32)))
  (if (is-eq asset "MEMORY")
    (* (var-get storage-rate) u150) ;; Memory is typically 1.5x storage rate
    (var-get storage-rate)
  )
)

;; private functions

;; Update user balance tracking
(define-private (update-user-balance (user principal) (storage-amount uint) (memory-amount uint))
  (let
    (
      (current-balance (default-to
        { total-storage: u0, total-memory: u0, last-activity: u0 }
        (map-get? user-balances { user: user })
      ))
    )
    (map-set user-balances
      { user: user }
      {
        total-storage: (+ (get total-storage current-balance) storage-amount),
        total-memory: (+ (get total-memory current-balance) memory-amount),
        last-activity: block-height
      }
    )
  )
)

;; Calculate PnL for synthetic positions
(define-private (calculate-pnl (entry-price uint) (current-price uint) (exposure uint) (is-long bool))
  (let
    (
      (price-diff (if (> current-price entry-price)
                    (- current-price entry-price)
                    (- entry-price current-price)))
      (pnl-magnitude (/ (* price-diff exposure) entry-price))
    )
    (if is-long
      (if (> current-price entry-price) pnl-magnitude (- u0 pnl-magnitude))
      (if (< current-price entry-price) pnl-magnitude (- u0 pnl-magnitude))
    )
  )
)
