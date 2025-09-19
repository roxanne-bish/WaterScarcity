# WaterScarcity

A synthetic assets smart contract providing exposure to water rights and desalination technology investments on the Stacks blockchain. This contract allows users to mint, trade, and redeem tokenized assets representing water scarcity markets through STX-backed synthetic tokens.

## 🌊 Overview

WaterScarcity enables investors to gain exposure to water scarcity markets through two synthetic asset types:

- **Water Rights Token (WATER)**: Represents exposure to water rights investments
- **Desalination Technology Token (DESAL)**: Represents exposure to desalination technology investments

Both tokens are backed by STX reserves held in the contract, providing a secure and transparent mechanism for synthetic asset exposure.

## ✨ Features

- **Dual Asset System**: Two distinct synthetic assets (Water Rights and Desalination Tech)
- **STX-Backed Collateral**: All tokens are backed by STX reserves in the contract
- **Dynamic Pricing**: Configurable token prices (currently 1.0 STX for WATER, 2.0 STX for DESAL)
- **Mint & Redeem**: Users can mint tokens with STX and redeem tokens for STX
- **Token Transfers**: Standard transfer functionality for both token types
- **Position Tracking**: Detailed user position tracking with block-height timestamps
- **Admin Controls**: Owner-only functions for price management and emergency operations
- **Contract Toggle**: Admin can enable/disable contract operations
- **Comprehensive Queries**: Rich read-only functions for data retrieval

## 🔧 Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity v2
- **Epoch**: 2.5
- **Token Standard**: Fungible tokens (non-SIP-010 compliant)
- **Scaling Factor**: 1,000,000 (6 decimal places for price calculations)
- **Initial Prices**:
  - Water Rights: 1.0 STX per token
  - Desalination Tech: 2.0 STX per token

### Contract Architecture

```
WaterScarcity Contract
├── Fungible Tokens
│   ├── water-rights
│   └── desalination-tech
├── Data Storage
│   ├── asset-metadata (token info)
│   ├── user-positions (tracking)
│   └── contract variables (prices, reserves)
└── Functions
    ├── Public (mint, redeem, transfer)
    ├── Admin (pricing, emergency)
    └── Read-only (queries, calculations)
```

## 🚀 Installation

### Prerequisites

- [Clarinet](https://docs.hiro.so/clarinet) v1.5.0+
- [Node.js](https://nodejs.org/) v18+
- [Stacks CLI](https://docs.stacks.co/stacks-cli)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd WaterScarcity
```

2. Navigate to the contract directory:
```bash
cd WaterScarcity_contract
```

3. Install dependencies:
```bash
npm install
```

4. Run tests:
```bash
npm test
```

## 📖 Usage Examples

### Minting Water Rights Tokens

```clarity
;; Mint 10 WATER tokens (costs 10 STX)
(contract-call? .WaterScarcity mint-water-rights u10)
```

### Minting Desalination Technology Tokens

```clarity
;; Mint 5 DESAL tokens (costs 10 STX at 2.0 STX per token)
(contract-call? .WaterScarcity mint-desalination-tech u5)
```

### Redeeming Tokens for STX

```clarity
;; Redeem 5 WATER tokens for 5 STX
(contract-call? .WaterScarcity redeem-water-rights u5)

;; Redeem 2 DESAL tokens for 4 STX
(contract-call? .WaterScarcity redeem-desalination-tech u2)
```

### Transferring Tokens

```clarity
;; Transfer 3 WATER tokens to another user
(contract-call? .WaterScarcity transfer-water-rights
  u3
  tx-sender
  'SP1HTBVD3JG9C05J7HBJTHGR0GGW7KXW28M5JS8QE
  none)
```

### Querying Contract State

```clarity
;; Get token balances
(contract-call? .WaterScarcity get-water-rights-balance tx-sender)
(contract-call? .WaterScarcity get-desalination-tech-balance tx-sender)

;; Get current prices
(contract-call? .WaterScarcity get-water-rights-price)
(contract-call? .WaterScarcity get-desalination-tech-price)

;; Calculate costs before minting
(contract-call? .WaterScarcity calculate-mint-cost "water-rights" u10)
(contract-call? .WaterScarcity calculate-redeem-value "desalination-tech" u5)
```

## 📋 Contract Functions

### Public Functions

#### Minting Functions
- `mint-water-rights(amount)` - Mint WATER tokens by depositing STX
- `mint-desalination-tech(amount)` - Mint DESAL tokens by depositing STX

#### Redemption Functions
- `redeem-water-rights(amount)` - Burn WATER tokens and receive STX
- `redeem-desalination-tech(amount)` - Burn DESAL tokens and receive STX

#### Transfer Functions
- `transfer-water-rights(amount, sender, recipient, memo)` - Transfer WATER tokens
- `transfer-desalination-tech(amount, sender, recipient, memo)` - Transfer DESAL tokens

#### Admin Functions (Owner Only)
- `set-water-rights-price(new-price)` - Update WATER token price
- `set-desalination-tech-price(new-price)` - Update DESAL token price
- `toggle-contract(enabled)` - Enable/disable contract operations
- `emergency-withdraw(amount)` - Emergency STX withdrawal

### Read-Only Functions

#### Price Queries
- `get-water-rights-price()` - Current WATER token price
- `get-desalination-tech-price()` - Current DESAL token price

#### Balance Queries
- `get-water-rights-balance(user)` - User's WATER token balance
- `get-desalination-tech-balance(user)` - User's DESAL token balance
- `get-water-rights-total-supply()` - Total WATER tokens in circulation
- `get-desalination-tech-total-supply()` - Total DESAL tokens in circulation

#### Contract State
- `get-total-reserves()` - Total STX reserves in contract
- `get-contract-enabled()` - Whether contract is operational
- `get-asset-metadata(asset-type)` - Asset metadata (name, symbol, description)
- `get-user-position(user, asset-type)` - User position details

#### Calculation Helpers
- `calculate-mint-cost(asset-type, amount)` - Calculate STX cost for minting
- `calculate-redeem-value(asset-type, amount)` - Calculate STX value for redemption

## 🚀 Deployment Guide

### Local Development (Clarinet)

1. Start a local Clarinet console:
```bash
clarinet console
```

2. Deploy the contract:
```clarity
::deploy_contracts
```

3. Interact with the contract:
```clarity
(contract-call? .WaterScarcity mint-water-rights u10)
```

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`
2. Deploy using Clarinet:
```bash
clarinet deployments apply --devnet
```

### Mainnet Deployment

1. Update `settings/Mainnet.toml` with production parameters
2. Deploy to mainnet:
```bash
clarinet deployments apply --mainnet
```

## 🔒 Security Notes

### Access Control
- **Owner Functions**: Critical functions (pricing, emergency withdrawal) are restricted to contract owner
- **User Validation**: All user operations validate ownership and sufficient balances
- **Transfer Restrictions**: Only token holders can initiate transfers

### Safety Mechanisms
- **Reserve Backing**: All tokens are fully backed by STX reserves
- **Contract Toggle**: Admin can disable contract operations in emergencies
- **Amount Validation**: All functions validate positive amounts and sufficient balances
- **Emergency Withdrawal**: Owner can withdraw reserves in extreme circumstances

### Known Considerations
- **Price Oracle**: Current implementation uses fixed prices set by admin
- **Non-SIP-010**: Tokens don't implement SIP-010 standard (by design)
- **Scaling Factor**: 6-decimal scaling used for price calculations
- **Owner Trust**: Contract owner has significant control over pricing and operations

### Error Codes
- `u100`: Owner-only operation attempted by non-owner
- `u101`: Token transfer attempted by non-owner
- `u102`: Insufficient balance for operation
- `u103`: Insufficient reserves in contract
- `u104`: Invalid amount (zero or negative)
- `u105`: Asset type not found
- `u106`: Transfer failed
- `u107`: Contract disabled

## 🧪 Testing

Run the test suite:

```bash
# Run all tests
npm test

# Run tests with coverage
npm run test:report

# Watch mode for development
npm run test:watch
```

The contract includes comprehensive unit tests covering:
- Token minting and redemption
- Transfer operations
- Admin functions
- Edge cases and error conditions
- Price calculations
- Reserve management

## 📄 License

This project is licensed under the ISC License.

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## 📞 Support

For questions, issues, or contributions, please:
- Open an issue on GitHub
- Review the Clarity documentation
- Check Stacks blockchain resources

---

**Disclaimer**: This smart contract is provided as-is. Users should conduct their own security audits and due diligence before using in production environments. Water market exposure through synthetic assets carries inherent risks.