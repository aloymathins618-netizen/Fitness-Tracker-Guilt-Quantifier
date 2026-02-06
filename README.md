# Fitness Tracker Guilt Quantifier

A blockchain-based smart contract system that quantifies the psychological and behavioral patterns of fitness tracker users on the Stacks blockchain.

## Overview

The Fitness Tracker Guilt Quantifier is a decentralized application that tracks and analyzes the relationship between fitness tracking behavior and actual physical activity. This system calculates various metrics that expose the often humorous disconnect between our intentions to monitor health and our actual exercise habits.

## System Architecture

This project consists of two interconnected smart contracts built with Clarity:

### 1. Notification-Induced Anxiety Score Contract
Measures and tracks the psychological impact of fitness tracker notifications on users. This contract:
- Records notification events and user responses
- Calculates anxiety scores based on sitting time alerts
- Maintains historical anxiety data for trend analysis
- Provides metrics on notification effectiveness vs. psychological burden

### 2. Wrist-Raise False Positive Detector Contract
Tracks and analyzes false positive step counts that occur from non-exercise activities. This contract:
- Monitors wrist movements and correlates them with actual steps
- Identifies sedentary activities that generate step counts (eating, gesturing, etc.)
- Calculates the ratio of legitimate exercise to accidental step credits
- Provides accuracy metrics for fitness tracking devices

## Key Features

- **Decentralized Data Storage**: All fitness and behavioral data stored immutably on the Stacks blockchain
- **Privacy-Focused**: Users maintain control over their data through principal-based access
- **Transparent Metrics**: Open algorithms for calculating guilt ratios and anxiety scores
- **Tamper-Proof Records**: Historical data cannot be altered or deleted
- **User-Centric Design**: Each user's data is isolated and privately accessible

## Use Cases

1. **Personal Health Insights**: Understand your real exercise patterns vs. tracking behavior
2. **Device Accuracy Analysis**: Measure the accuracy of fitness tracking hardware
3. **Behavioral Research**: Aggregate anonymous data for studying fitness tracking psychology
4. **Gamification**: Compete with friends on who has the most honest fitness data

## Smart Contract Functions

### Core Operations
- Register new users and devices
- Record fitness events (steps, notifications, activities)
- Calculate guilt and anxiety metrics
- Query historical data and trends
- Update user profiles and preferences

### Data Privacy
- Principal-based authentication ensures only data owners can modify records
- Read-only functions for viewing personal statistics
- No cross-contract calls to maintain security boundaries

## Technology Stack

- **Blockchain**: Stacks (Bitcoin Layer 2)
- **Smart Contract Language**: Clarity
- **Development Framework**: Clarinet
- **Testing**: Vitest with Clarinet SDK

## Getting Started

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Node.js and npm
- Basic understanding of Clarity smart contracts

### Installation

```bash
# Clone the repository
git clone https://github.com/aloymathins618-netizen/Fitness-Tracker-Guilt-Quantifier.git

# Navigate to project directory
cd Fitness-Tracker-Guilt-Quantifier

# Install dependencies
npm install

# Check contract syntax
clarinet check

# Run tests
npm test
```

### Development

```bash
# Open Clarinet console for interactive testing
clarinet console

# Run contract checks during development
clarinet check

# Deploy to testnet
clarinet deploy --testnet
```

## Contract Specifications

### Data Types
- User profiles with activity metrics
- Notification events with timestamps
- Step count records with context
- Anxiety scores and guilt ratios

### Security Features
- Input validation on all public functions
- Principal verification for data modifications
- Integer overflow protection
- Safe arithmetic operations

## Testing

The project includes comprehensive test suites for both contracts:

```bash
# Run all tests
npm test

# Run specific contract tests
npm test notification-induced-anxiety-score
npm test wrist-raise-false-positive-detector
```

## Deployment

### Testnet Deployment
```bash
clarinet deploy --testnet
```

### Mainnet Deployment
```bash
clarinet deploy --mainnet
```

## Contributing

Contributions are welcome! Please follow these guidelines:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes with clear messages
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## Project Structure

```
Fitness-Tracker-Guilt-Quantifier/
├── contracts/
│   ├── notification-induced-anxiety-score.clar
│   └── wrist-raise-false-positive-detector.clar
├── tests/
│   ├── notification-induced-anxiety-score.test.ts
│   └── wrist-raise-false-positive-detector.test.ts
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml
├── package.json
└── README.md
```

## License

MIT License - feel free to use this project for learning and development.

## Roadmap

- [x] Core contract development
- [x] Basic testing suite
- [ ] Web3 frontend interface
- [ ] Mobile app integration
- [ ] Analytics dashboard
- [ ] Community features and leaderboards

## Support

For questions, issues, or suggestions:
- Open an issue on GitHub
- Contact: 239549467+aloymathins618-netizen@users.noreply.github.com

## Acknowledgments

Built with Clarity and Clarinet by the Stacks ecosystem.

---

**Disclaimer**: This project is for educational and entertainment purposes. Always consult healthcare professionals for actual fitness advice.
