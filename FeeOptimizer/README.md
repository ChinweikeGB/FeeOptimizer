# FeeOptimizer ⚡

**Smart Transaction Fee Optimization for Stacks**

FeeOptimizer is a decentralized fee oracle and optimization platform that helps Stacks users and developers reduce transaction costs while ensuring reliable execution. Through real-time network monitoring and intelligent fee recommendations, FeeOptimizer makes blockchain interactions more affordable and predictable.

## 🌟 Features

- **Real-Time Fee Oracle**: Access current transaction fees across three speed tiers (economy, standard, priority)
- **Network Load Tracking**: Monitor blockchain congestion to time transactions optimally
- **Personalized Settings**: Configure fee limits and speed preferences for your account
- **Transaction Queue**: Add transactions to queue with automatic fee recommendations
- **Decentralized Reporter Network**: Multiple independent reporters ensure accurate fee data
- **Cost Calculator**: Estimate transaction costs before submission

## 🏗️ Architecture

FeeOptimizer is built as a Clarity smart contract on Stacks with these core components:

### Key Components

1. **Fee Oracle**: Stores and retrieves transaction fees at different speed levels
2. **Reporter Network**: Decentralized network of fee data reporters
3. **Account Settings**: User-specific configurations for fee optimization
4. **Transaction Queue**: Manages pending transactions with optimal fee suggestions

### Speed Tiers

- **Economy**: Best for non-time-sensitive transactions (~1x base fee)
- **Standard**: Balanced speed and cost (~2x base fee)
- **Priority**: Fastest execution for urgent transactions (~3x base fee)

## 🚀 Getting Started

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) for contract development
- Stacks wallet for testnet/mainnet deployment
- Understanding of Clarity smart contracts

### Installation

```bash
# Clone the repository
git clone https://github.com/ChinweikeGB/feeoptimizer.git
cd feeoptimizer

# Run contract checks
clarinet check

# Execute tests
clarinet test

# Deploy to testnet
clarinet deploy --testnet
```

## 📖 Usage Guide

### For End Users

#### Check Current Fees

```clarity
(contract-call? .feeoptimizer get-latest-fees)
```

#### Get Fee Recommendation

```clarity
(contract-call? .feeoptimizer get-recommended-fee "standard")
```

#### Configure Account Settings

```clarity
(contract-call? .feeoptimizer configure-account 
  u5000000  ;; maximum fee willing to pay
  true      ;; enable auto-optimization
  "standard" ;; preferred speed tier
)
```

#### Add Transaction to Queue

```clarity
(contract-call? .feeoptimizer add-to-queue 
  0xabcd1234...  ;; transaction identifier
  "economy"      ;; desired speed
)
```

### For Fee Reporters

#### Register as Reporter

```clarity
(contract-call? .feeoptimizer join-as-reporter)
```

#### Submit Fee Report

```clarity
(contract-call? .feeoptimizer report-fees
  u1000   ;; economy tier fee
  u2000   ;; standard tier fee
  u3000   ;; priority tier fee
  u70     ;; network load percentage (0-100)
)
```

### For Contract Administrator

#### Update Minimum Fee

```clarity
(contract-call? .feeoptimizer set-minimum-fee u1200)
```

#### Disable Reporter

```clarity
(contract-call? .feeoptimizer disable-reporter 'SP1234...)
```

## 🔧 API Documentation

### Read-Only Functions

| Function | Parameters | Returns | Description |
|----------|------------|---------|-------------|
| `get-latest-fees` | None | Fee structure | Current fees for all speed tiers |
| `get-recommended-fee` | speed: string | uint | Recommended fee for specified tier |
| `get-account-settings` | account: principal | Settings object | Account configuration |
| `calculate-cost` | speed: string, units: uint | uint | Total estimated cost |
| `get-network-load` | None | uint | Current network congestion (0-100) |
| `check-reporter` | address: principal | bool | Verify if address is active reporter |

### Public Functions

| Function | Parameters | Access | Description |
|----------|------------|--------|-------------|
| `join-as-reporter` | None | Anyone | Register as fee reporter |
| `report-fees` | economy, standard, priority, load | Reporters | Submit fee data |
| `configure-account` | limit, auto, speed | Users | Set account preferences |
| `add-to-queue` | transaction-id, speed | Users | Queue transaction with fee |
| `complete-transaction` | transaction-id | Users | Mark transaction as complete |
| `set-minimum-fee` | new-minimum | Admin | Update base fee |
| `disable-reporter` | reporter | Admin | Deactivate reporter |

## 🧪 Testing

Run the complete test suite:

```bash
clarinet test
```

Run integration tests:

```bash
clarinet integrate
```

Check code coverage:

```bash
clarinet test --coverage
```