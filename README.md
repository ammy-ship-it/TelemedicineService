# Telemedicine Service Provider Registry

Smart contract for managing telehealth provider verification, session scheduling, ratings, and billing on the blockchain.

## Features

- **Provider Verification Pipeline** - Pending → Verified → Suspended states
- **Specialty Support** - General Medicine, Cardiology, Psychiatry, Dermatology
- **Session Management** - Schedule, active, completed, cancelled, no-show tracking
- **Patient Rating System** - 5-star provider ratings with average calculation
- **Performance Metrics** - Session completion rates, cancellations, no-shows, satisfaction scores
- **Billing Integration** - Transaction recording with payment status tracking
- **Response Time Tracking** - Monitor provider availability and responsiveness

## Smart Contract

**Network:** Stacks Testnet/Mainnet
**Language:** Clarity 2.1
**File:** `contracts/provider-registry.clar`

## Setup Instructions

1. Deploy contract to Stacks network
2. Initialize telemedicine platform
3. Providers submit profile information
4. Platform administrators verify credentials
5. Schedule telehealth sessions
6. Complete sessions and record ratings
7. Record billing transactions

## Key Functions

- `initialize-telemedicine-platform()` - Initialize platform (owner only)
- `submit-provider-profile(name, license, specialty, certified, response-time)` - Register provider
- `verify-provider-credentials(provider-id, license, background, hash)` - Verify provider
- `schedule-telehealth-session(patient, provider-id, timestamp)` - Schedule session
- `update-session-status(session-id, status, notes)` - Manage session lifecycle
- `rate-provider-session(session-id, rating, provider-id)` - Rate provider
- `record-session-billing(session-id, provider-id, amount, tx-hash)` - Record billing
- `suspend-provider(provider-id, reason)` - Suspend provider access

## Security Features

- Multi-level provider verification
- Session state machine enforcement
- Credential hash verification
- Performance tracking and ratings
- Billing transaction integrity
- Session participant validation
- Platform administrative controls
