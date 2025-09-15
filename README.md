# ☀️ Community Solar Revenue-Share Contracts

A Clarity smart contract that democratizes renewable energy investment by allowing households to buy shares in solar projects and receive automated revenue distributions on the Stacks blockchain.

## 🌟 Features

- 💰 **Buy & Sell Shares**: Purchase solar project shares with STX tokens
- 📊 **Automated Revenue Distribution**: Transparent, proportional revenue sharing
- 🔍 **On-Chain Transparency**: All transactions and revenue splits are publicly verifiable
- ⚡ **Real-Time Claims**: Shareholders can claim their revenue anytime
- 👑 **Owner Controls**: Project management and revenue injection capabilities

## 🚀 Quick Start

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Stacks wallet with STX tokens

### Installation

1. Clone the repository:
```bash
git clone https://github.com/habilaruda/Community-Solar-Revenue-Share-Contracts.git
cd Community-Solar-Revenue-Share-Contracts
```

2. Run Clarinet console:
```bash
clarinet console
```

## 📖 Usage Guide

### For Shareholders 👥

#### Buy Shares
```clarity
(contract-call? .Community-Solar-Revenue-Share-Contracts buy-shares u10)
```
*Purchases 10 shares at current share price*

#### Check Your Balance
```clarity
(contract-call? .Community-Solar-Revenue-Share-Contracts get-shareholder-balance 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

#### View Claimable Revenue
```clarity
(contract-call? .Community-Solar-Revenue-Share-Contracts get-claimable-amount 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

#### Claim Your Revenue 💸
```clarity
(contract-call? .Community-Solar-Revenue-Share-Contracts claim-revenue)
```

#### Sell Shares
```clarity
(contract-call? .Community-Solar-Revenue-Share-Contracts sell-shares u5)
```
*Sells 5 shares back to the contract*

### For Project Owners 🏢

#### Add Solar Revenue
```clarity
(contract-call? .Community-Solar-Revenue-Share-Contracts add-revenue u50000000)
```
*Adds 50 STX worth of solar energy revenue*

#### Batch Distribute Revenue
```clarity
(contract-call? .Community-Solar-Revenue-Share-Contracts distribute-revenue-batch 
  (list 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM 'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG))
```

#### Adjust Share Price
```clarity
(contract-call? .Community-Solar-Revenue-Share-Contracts set-share-price u1200000)
```
*Sets new share price to 1.2 STX*

## 📊 Contract Information

### Read-Only Functions

| Function | Description |
|----------|-------------|
| `get-share-price` | Current price per share in microSTX |
| `get-total-shares` | Total shares issued |
| `get-shareholder-balance` | Shares owned by address |
| `get-project-status` | Whether project is active |
| `get-claimable-amount` | Unclaimed revenue for address |
| `get-project-stats` | Complete project overview |

### Public Functions

| Function | Description | Access |
|----------|-------------|--------|
| `buy-shares` | Purchase project shares | Anyone |
| `sell-shares` | Sell shares back | Shareholders |
| `claim-revenue` | Claim earned revenue | Shareholders |
| `add-revenue` | Inject solar revenue | Owner only |
| `distribute-revenue-batch` | Mass distribution | Owner only |
| `set-share-price` | Update share price | Owner only |

## 💡 How It Works

1. **🏗️ Project Setup**: Owner deploys contract and sets initial share price
2. **💰 Investment**: Households buy shares using STX tokens  
3. **⚡ Revenue Generation**: Solar panels generate energy revenue
4. **💸 Distribution**: Owner adds revenue to contract, automatically calculated per shareholder
5. **🎯 Claims**: Shareholders claim their proportional revenue anytime

## 🔒 Security Features

- Owner-only functions for critical operations
- Proper access controls and validation
- Emergency withdrawal capabilities
- Zero-amount protection
- Insufficient balance checks

## 📈 Example Scenario

```
Initial Setup:
- Share price: 1 STX (1,000,000 microSTX)
- Alice buys 100 shares (100 STX)
- Bob buys 200 shares (200 STX) 
- Total: 300 shares

Revenue Addition:
- Solar project generates 30 STX revenue
- Alice's share: (100/300) × 30 = 10 STX
- Bob's share: (200/300) × 30 = 20 STX

Claims:
- Alice claims her 10 STX
- Bob claims his 20 STX
```

## 🧪 Testing

Run the test suite:
```bash
clarinet test
```

## 🤝 Contributing

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add some amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🌱 Impact

This contract democratizes renewable energy investment by:
- 🌍 Making solar projects accessible to small investors
- 📊 Providing transparent, automated revenue sharing
- ⚡ Enabling fractional ownership of clean energy assets
- 💚 Supporting the transition to renewable energy

---

*Built with ❤️ on Stacks blockchain*
