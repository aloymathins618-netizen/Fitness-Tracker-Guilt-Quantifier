## Overview

This PR introduces two comprehensive smart contracts for the Fitness Tracker Guilt Quantifier system, a blockchain-based application that quantifies the psychological and behavioral patterns of fitness tracker users.

## Changes

### Smart Contracts Added

**1. notification-induced-anxiety-score.clar (317 lines)**
- Measures psychological impact from fitness tracker notifications
- Tracks anxiety scores based on notification frequency, sitting time, and response patterns
- Implements user registration with profile management
- Records notification events with timestamps and anxiety calculations
- Provides daily statistics aggregation
- Includes read-only functions for querying user profiles, anxiety averages, and acknowledgment rates

**2. wrist-raise-false-positive-detector.clar (417 lines)**
- Detects false positive step counts from non-exercise activities
- Tracks seven activity types (walking, running, eating, typing, gesturing, gaming, sedentary)
- Calculates guilt ratios and accuracy percentages
- Monitors device-specific accuracy metrics
- Provides comprehensive activity tracking with wrist movement correlation
- Includes read-only functions for guilt ratios, accuracy ratings, and sedentary false positive rates

## Technical Details

### Contract Features

**notification-induced-anxiety-score**
- **Data Maps**: users, notification-events, daily-stats
- **Public Functions**: register-user, record-notification, acknowledge-notification, ignore-notification
- **Read-Only Functions**: get-user-profile, get-notification, get-daily-stats, get-average-anxiety, get-acknowledgment-rate
- **Key Metrics**: Anxiety thresholds (low/medium/high/critical), weighted scoring system, notification tracking

**wrist-raise-false-positive-detector**
- **Data Maps**: user-profiles, activity-records, activity-type-stats, device-accuracy
- **Public Functions**: register-user, record-activity, update-device-accuracy
- **Read-Only Functions**: get-user-profile, get-activity-record, get-user-guilt-ratio, get-user-accuracy, get-sedentary-false-positive-rate
- **Key Metrics**: Activity type classification, false positive detection, accuracy ratings (excellent/good/fair/poor)

### Security & Validation

- Principal-based authentication ensures data ownership
- Comprehensive input validation on all public functions
- Error handling with descriptive error codes
- Safe arithmetic operations with overflow protection
- No cross-contract calls maintaining security boundaries

### Code Quality

- Clean Clarity syntax with proper formatting
- Extensive inline documentation
- Logical separation of concerns (public/private/read-only functions)
- Consistent naming conventions
- Total: 734 lines of production-grade Clarity code

## Testing

- Contracts pass `clarinet check` validation
- No syntax errors
- Ready for comprehensive unit testing
- Test scaffolds generated for both contracts

## Contract Line Counts

- notification-induced-anxiety-score.clar: **317 lines**
- wrist-raise-false-positive-detector.clar: **417 lines**
- **Total: 734 lines**

## Design Principles

1. **Privacy-First**: Each user controls their own data through principal-based access
2. **Transparency**: Open algorithms for all calculations and metrics
3. **Immutability**: Historical records stored permanently on blockchain
4. **Simplicity**: Clean implementation without unnecessary complexity
5. **Extensibility**: Modular design allows for future enhancements

## Use Cases

- Personal health insights and behavioral analysis
- Device accuracy measurement and comparison
- Fitness tracking psychology research
- Gamification and social competition
- Wellness program verification

## Future Enhancements

- Web3 frontend interface for user interaction
- Mobile app integration with real fitness trackers
- Analytics dashboard for trend visualization
- Community features and leaderboards
- Cross-device comparison tools

## Deployment

The contracts are ready for deployment to:
- Devnet (local development)
- Testnet (public testing)
- Mainnet (production)

Configuration files included for all environments in the `settings/` directory.
