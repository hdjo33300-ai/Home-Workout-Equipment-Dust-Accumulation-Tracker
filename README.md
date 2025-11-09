# Home Workout Equipment Dust Accumulation Tracker

A decentralized system for monitoring the patina of neglect forming on home workout equipment, built on the Stacks blockchain using Clarity smart contracts.

## Overview

This project provides a transparent and immutable way to track the reality gap between fitness intentions and actual workout execution. By quantifying yoga mat unrolling frequencies and correlating motivational video consumption with actual rep performance, users can gain honest insights into their home workout patterns.

## Purpose

Home workout equipment has a notorious tendency to accumulate dust while motivational content gets consumed endlessly. This system creates an on-chain record of:

- **Equipment Usage Patterns**: How often workout gear actually gets used vs. sitting idle
- **Motivation vs. Action Gap**: The delta between inspiration consumed and effort expended
- **Accountability Metrics**: Immutable records that can't be rationalized away

## Smart Contracts

### 1. Yoga Mat Unrolling Frequency (`yoga-mat-unrolling-frequency.clar`)

Tracks yoga mat unrolling events and records whether each session ended in actual exercise or just phone browsing.

**Key Features:**
- Record mat unrolling events with timestamps
- Track session outcomes (workout completed vs. phone browsing)
- Calculate success rates per user
- Query historical unrolling patterns
- Generate accountability statistics

### 2. Motivational Video to Rep Ratio (`motivational-video-to-rep-ratio.clar`)

Correlates the consumption of fitness motivation content with actual reps performed, exposing the harsh truth about inspiration-to-action conversion rates.

**Key Features:**
- Log motivational video watch events
- Record actual workout reps performed
- Calculate hype-to-action ratios
- Track video categories and their effectiveness
- Identify inspiration bottlenecks

## Architecture

Both contracts operate independently without cross-contract calls, ensuring simplicity and gas efficiency. Each contract maintains its own state and provides a complete API for its domain.

**Design Principles:**
- No external dependencies or trait implementations
- Simple, readable Clarity code
- Comprehensive error handling
- User-owned data with privacy considerations
- Immutable audit trails

## Use Cases

1. **Personal Accountability**: Track your own workout patterns with cryptographic certainty
2. **Fitness Challenges**: Create verifiable workout competitions with friends
3. **Behavioral Analysis**: Study the gap between fitness motivation and execution
4. **Equipment ROI**: Calculate the actual usage value of home workout investments
5. **Habit Formation**: Use on-chain data to identify and break procrastination patterns

## Getting Started

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Basic understanding of Clarity smart contracts
- Stacks wallet for contract deployment

### Installation

```bash
git clone <repository-url>
cd Home-Workout-Equipment-Dust-Accumulation-Tracker
clarinet check
```

### Testing

Run the contract checks:
```bash
clarinet check
```

Run tests:
```bash
npm test
```

## Contract Functions

### Yoga Mat Unrolling Frequency

- `record-unroll`: Log a mat unrolling event
- `record-session-outcome`: Mark session as workout or browsing
- `get-user-stats`: Retrieve user's unrolling statistics
- `get-success-rate`: Calculate workout completion percentage

### Motivational Video to Rep Ratio

- `watch-motivational-video`: Log video consumption
- `record-workout-reps`: Log actual reps performed
- `calculate-ratio`: Get hype-to-action conversion rate
- `get-video-effectiveness`: Analyze which videos lead to actual work

## Data Privacy

All user data is stored on-chain with the user's principal as the key. Users maintain full control over their data and can choose whether to share statistics publicly.

## Future Enhancements

- Integration with fitness tracking devices
- Social comparison features (opt-in)
- NFT rewards for consistency milestones
- Analytics dashboard for pattern recognition
- Community challenges with smart contract escrow

## Contributing

Contributions welcome! Please feel free to submit pull requests or open issues for bugs and feature requests.

## License

MIT License - Feel free to use this for your own fitness accountability journey.

## Acknowledgments

Built with Clarity on Stacks, because sometimes you need blockchain-level immutability to face the truth about your workout habits.

---

*Remember: The blockchain never forgets your skipped leg days.*
