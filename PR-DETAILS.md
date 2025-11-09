# Workout Equipment Accountability Tracker

## Overview

This PR introduces two smart contracts for tracking home workout equipment usage and the gap between fitness motivation and actual execution.

## Contracts Added

### 1. yoga-mat-unrolling-frequency.clar (248 lines)

A comprehensive tracking system for yoga mat usage patterns that distinguishes between actual workout sessions and phone browsing sessions.

**Core Features:**
- Session tracking with unique IDs and timestamps
- Binary outcome classification (workout vs browsing)
- User-specific statistics and global metrics
- Success rate calculations (expressed in basis points)
- Workout streak tracking with 144-block tolerance (~1 day)
- Session duration logging

**Data Structures:**
- `unroll-sessions`: Maps session IDs to complete session data
- `user-statistics`: Aggregates per-user metrics
- `session-index`: Enables efficient session lookup by user
- `user-session-count`: Maintains session counts for indexing

**Key Functions:**
- `record-unroll`: Initiates a new mat unrolling session
- `record-session-outcome`: Records whether session ended in workout or browsing
- `get-user-success-rate`: Calculates individual accountability metrics
- `get-global-success-rate`: Provides community-wide statistics
- `get-user-streak`: Tracks consecutive successful workout days

### 2. motivational-video-to-rep-ratio.clar (318 lines)

A sophisticated system for correlating motivational content consumption with actual workout execution, exposing the inspiration-to-action gap.

**Core Features:**
- Video watch event logging with categorization
- Workout rep tracking linked to specific videos
- Category-based effectiveness analysis (cardio, strength, yoga, HIIT, general)
- Procrastination scoring through unwatched videos
- Intensity tracking (1-10 scale)
- Hype-to-action ratio calculations

**Data Structures:**
- `video-logs`: Stores motivational video consumption data
- `workout-logs`: Records actual workout performance
- `user-video-stats`: Aggregates per-user video/workout metrics
- `category-effectiveness`: Tracks which video types drive action
- `video-to-workout`: Links videos to subsequent workouts

**Key Functions:**
- `watch-motivational-video`: Logs inspiration consumption
- `record-workout-reps`: Records actual exercise with intensity
- `get-user-ratio`: Calculates videos-per-rep ratio
- `get-category-conversion-rate`: Identifies most effective content types
- `get-procrastination-score`: Quantifies motivation without action

## Technical Implementation

**Standards Compliance:**
- Pure Clarity smart contracts with no external dependencies
- No cross-contract calls or trait implementations
- Comprehensive error handling with descriptive error codes
- Immutable audit trails for all user actions

**Data Privacy:**
- User-keyed data maps for individual control
- Optional public statistics sharing
- No sensitive personal information stored on-chain

**Security Features:**
- Authorization checks on all state-modifying operations
- Input validation for all parameters
- Prevention of duplicate workout logging for same video
- Bounds checking on category and intensity values

## Use Cases

1. **Personal Accountability**: Immutable workout tracking
2. **Behavioral Research**: Study motivation-to-action conversion
3. **Fitness Challenges**: Verifiable competition metrics
4. **Equipment ROI**: Calculate actual usage value
5. **Content Effectiveness**: Identify which videos drive results

## Testing

Both contracts pass `clarinet check` with only benign warnings about unchecked input (expected for user-provided strings). All syntax is valid and type-safe.

## Future Enhancements

- Integration with fitness wearables
- NFT achievement badges for milestones
- Community challenges with prize pools
- Advanced analytics dashboard
- Social comparison features (opt-in)

## Code Quality

- Clean, readable Clarity syntax
- Comprehensive inline documentation
- Consistent naming conventions
- Logical function organization
- Efficient data structure usage

---

*Built on Stacks blockchain for trustless fitness accountability.*
