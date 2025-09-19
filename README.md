# MemoryStorage

MemoryStorage is a synthetic assets smart contract providing next-generation data storage and memory technology exposure on the Stacks blockchain. The contract enables users to mint, trade, and manage synthetic assets representing exposure to data storage and memory technologies through a comprehensive token-based ecosystem.

## Features

- **Fungible Token System**: Native MST (MemoryStorage Token) with 8 decimal precision and 10M initial supply
- **Storage Asset Management**: Create and manage tokenized storage assets with customizable capacity and pricing
- **Storage Allocation**: Allocate storage capacity from available assets with real-time tracking
- **Synthetic Positions**: Create long/short positions on memory and storage assets with automated PnL calculation
- **Storage Provider Network**: Register and manage storage providers with reputation scoring
- **Real-time Analytics**: Comprehensive contract statistics and user balance tracking
- **Oracle Integration**: Built-in price oracle for synthetic asset valuation

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity 2.5
- **Token Standard**: SIP-010 Fungible Token
- **Token Symbol**: MST
- **Token Decimals**: 8
- **Initial Supply**: 10,000,000 MST (1,000,000,000,000,000 base units)

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Stacks smart contract development tool
- [Node.js](https://nodejs.org/) v16 or higher
- [Stacks CLI](https://docs.stacks.co/docs/cli) for deployment

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd MemoryStorage
```

2. Navigate to the contract directory:
```bash
cd MemoryStorage_contract
```

3. Install dependencies:
```bash
npm install
```

4. Run tests:
```bash
clarinet test
```

5. Check contract syntax:
```bash
clarinet check
```

## Usage Examples

### Initialize Contract

```clarity
;; Initialize the contract with initial token supply (owner only)
(contract-call? .MemoryStorage initialize)
```

### Create Storage Asset

```clarity
;; Create a new storage asset with 1000GB capacity at 10 MST per GB
(contract-call? .MemoryStorage create-storage-asset "SSD" u1000 u10)
```

### Allocate Storage

```clarity
;; Allocate 100GB from storage asset ID 1
(contract-call? .MemoryStorage allocate-storage u1 u100)
```

### Create Synthetic Position

```clarity
;; Create a long position on MEMORY with 1000 MST exposure
(contract-call? .MemoryStorage create-synthetic-position "MEMORY" u1000 true)
```

### Register as Storage Provider

```clarity
;; Register as a storage provider with 5000GB capacity
(contract-call? .MemoryStorage register-storage-provider u5000)
```

### Transfer Tokens

```clarity
;; Transfer 100 MST tokens
(contract-call? .MemoryStorage transfer u100 tx-sender 'SP1234... none)
```

## Contract Functions Documentation

### Public Functions

#### Administrative Functions

- **`initialize()`**: Initialize contract with initial token supply (owner only)
- **`mint-tokens(recipient, amount)`**: Mint new MST tokens (owner only)

#### Storage Asset Management

- **`create-storage-asset(storage-type, capacity, price-per-gb)`**: Create a new storage asset
- **`allocate-storage(asset-id, amount)`**: Allocate storage from an existing asset

#### Synthetic Trading

- **`create-synthetic-position(underlying-asset, exposure-amount, is-long)`**: Create synthetic exposure position
- **`close-synthetic-position(position-id)`**: Close synthetic position and realize PnL

#### Provider Network

- **`register-storage-provider(total-capacity)`**: Register as a storage provider

#### Token Operations

- **`transfer(amount, sender, recipient, memo)`**: Transfer MST tokens between addresses

### Read-Only Functions

#### Token Information

- **`get-name()`**: Returns token name ("MemoryStorage Token")
- **`get-symbol()`**: Returns token symbol ("MST")
- **`get-decimals()`**: Returns token decimals (8)
- **`get-balance(user)`**: Get MST balance for a user
- **`get-total-supply()`**: Get total MST supply

#### Data Retrieval

- **`get-storage-asset(asset-id)`**: Get storage asset details
- **`get-user-balance(user)`**: Get user's storage/memory allocation details
- **`get-storage-provider(provider)`**: Get storage provider information
- **`get-synthetic-position(position-id)`**: Get synthetic position details
- **`get-contract-stats()`**: Get comprehensive contract statistics
- **`get-current-price(asset)`**: Get current price for synthetic assets

### Data Structures

#### Storage Assets
```clarity
{
  owner: principal,
  storage-type: (string-ascii 32),
  capacity: uint,
  allocated: uint,
  created-at: uint,
  price-per-gb: uint
}
```

#### Synthetic Positions
```clarity
{
  owner: principal,
  underlying-asset: (string-ascii 32),
  exposure-amount: uint,
  entry-price: uint,
  created-at: uint,
  is-long: bool
}
```

#### Storage Providers
```clarity
{
  verified: bool,
  total-capacity: uint,
  available-capacity: uint,
  reputation-score: uint
}
```

## Deployment Guide

### Devnet Deployment

1. Start local devnet:
```bash
clarinet integrate
```

2. Deploy contract:
```bash
clarinet deploy --devnet
```

### Testnet Deployment

1. Configure testnet settings in `settings/Testnet.toml`

2. Deploy to testnet:
```bash
clarinet deploy --testnet
```

### Mainnet Deployment

1. Configure mainnet settings in `settings/Mainnet.toml`

2. Deploy to mainnet:
```bash
clarinet deploy --mainnet
```

## Security Notes

### Access Controls

- **Owner-only functions**: `initialize()` and `mint-tokens()` are restricted to the contract owner
- **Position ownership**: Only position owners can close their synthetic positions
- **Transfer authorization**: Token transfers require sender authorization

### Error Handling

The contract implements comprehensive error handling with specific error codes:

- **ERR-OWNER-ONLY (100)**: Unauthorized access to owner-only functions
- **ERR-INSUFFICIENT-BALANCE (101)**: Insufficient token or storage balance
- **ERR-INVALID-AMOUNT (102)**: Invalid amount specified (zero or negative)
- **ERR-STORAGE-NOT-FOUND (103)**: Referenced storage asset does not exist
- **ERR-ALREADY-EXISTS (104)**: Attempting to create duplicate entries
- **ERR-UNAUTHORIZED (105)**: Unauthorized access to protected functions

### Best Practices

1. **Always check return values**: All public functions return Result types
2. **Validate inputs**: The contract validates all user inputs for safety
3. **Monitor gas costs**: Complex operations may require higher gas limits
4. **Test thoroughly**: Use Clarinet testing framework before deployment
5. **Audit considerations**: Consider professional audit for mainnet deployment

### Known Limitations

- **Oracle dependency**: Price oracle is simplified and may need external data feeds for production
- **Reputation system**: Storage provider reputation scoring requires additional governance mechanisms
- **Liquidity management**: Synthetic positions may require liquidity management for large positions

## Contributing

This contract is part of a research and development project. For production use, additional testing, auditing, and governance mechanisms should be implemented.

## License

See project license file for details.