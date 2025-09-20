# WeightedChoice

WeightedChoice is a stake-based voting system for cryptocurrency community decisions built on the Stacks blockchain. The contract implements a weighted voting mechanism where voting power is proportional to the amount of tokens staked by participants.

## Features

- **Stake-Based Voting**: Voting power is directly proportional to staked STX tokens
- **Proposal Creation**: Community members with sufficient stake can create proposals
- **Time-Limited Voting**: Proposals have a defined voting period (approximately 10 days)
- **Transparent Results**: All votes and results are recorded on-chain
- **Multiple Proposal Types**: Support for different types of governance proposals
- **Execution Framework**: Built-in mechanism for proposal execution after approval
- **Stake Management**: Users can stake and unstake tokens to participate in governance

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity
- **Clarity Version**: 2
- **Epoch**: 2.5
- **Contract Name**: WeightedChoice
- **Minimum Stake to Propose**: 1,000,000 microSTX (1 STX)
- **Voting Period**: 1,440 blocks (approximately 10 days)

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) for local development and testing
- Node.js and npm (for project dependencies)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd WeightedChoice
```

2. Navigate to the contract directory:
```bash
cd WeightedChoice_contract
```

3. Install dependencies:
```bash
npm install
```

4. Check contract syntax:
```bash
clarinet check
```

5. Run tests (if available):
```bash
clarinet test
```

## Usage Examples

### Staking Tokens

Before participating in governance, users must stake STX tokens:

```clarity
;; Stake 5 STX tokens (5,000,000 microSTX)
(contract-call? .WeightedChoice stake-tokens u5000000)
```

### Creating a Proposal

Users with at least 1 STX staked can create proposals:

```clarity
;; Create a new governance proposal
(contract-call? .WeightedChoice create-proposal
  "Increase block rewards"
  "Proposal to increase mining rewards by 10% to incentivize more participation"
  "economic")
```

### Voting on Proposals

Stake holders can vote on active proposals:

```clarity
;; Vote YES on proposal ID 1
(contract-call? .WeightedChoice vote-on-proposal u1 true)

;; Vote NO on proposal ID 1
(contract-call? .WeightedChoice vote-on-proposal u1 false)
```

### Checking Results

View proposal results and status:

```clarity
;; Get proposal details
(contract-call? .WeightedChoice get-proposal u1)

;; Get proposal voting results
(contract-call? .WeightedChoice get-proposal-result u1)
```

## Contract Functions

### Public Functions

#### `stake-tokens (amount uint)`
Stakes STX tokens to gain voting power.
- **Parameters**: `amount` - Amount of microSTX to stake
- **Returns**: `(response uint uint)` - Staked amount on success

#### `unstake-tokens (amount uint)`
Unstakes previously staked STX tokens.
- **Parameters**: `amount` - Amount of microSTX to unstake
- **Returns**: `(response uint uint)` - Unstaked amount on success

#### `create-proposal (title description proposal-type)`
Creates a new governance proposal.
- **Parameters**:
  - `title` - Proposal title (max 200 characters)
  - `description` - Proposal description (max 1000 characters)
  - `proposal-type` - Type of proposal (max 50 characters)
- **Returns**: `(response uint uint)` - Proposal ID on success

#### `vote-on-proposal (proposal-id vote)`
Casts a vote on an active proposal.
- **Parameters**:
  - `proposal-id` - ID of the proposal to vote on
  - `vote` - Boolean vote (true for YES, false for NO)
- **Returns**: `(response bool uint)` - Success status

#### `execute-proposal (proposal-id)`
Executes a passed proposal (placeholder for future implementation).
- **Parameters**: `proposal-id` - ID of the proposal to execute
- **Returns**: `(response bool uint)` - Execution status

### Read-Only Functions

#### `get-user-stake (user)`
Returns the current stake amount for a user.

#### `get-proposal (proposal-id)`
Returns detailed information about a specific proposal.

#### `get-vote (proposal-id voter)`
Returns vote details for a specific voter and proposal.

#### `has-voted (proposal-id voter)`
Checks if a user has already voted on a proposal.

#### `get-proposal-result (proposal-id)`
Returns comprehensive voting results for a proposal.

#### `get-total-staked ()`
Returns the total amount of STX currently staked in the contract.

#### `get-proposal-counter ()`
Returns the current proposal counter (total proposals created).

#### `is-proposal-active (proposal-id)`
Checks if a proposal is currently in its voting period.

## Deployment Guide

### Local Development

1. Start Clarinet console:
```bash
clarinet console
```

2. Deploy contract locally:
```clarity
::deploy_contract WeightedChoice
```

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`
2. Deploy to testnet:
```bash
clarinet deployments generate --testnet
clarinet deployments apply --testnet
```

### Mainnet Deployment

1. Configure your mainnet settings in `settings/Mainnet.toml`
2. Deploy to mainnet:
```bash
clarinet deployments generate --mainnet
clarinet deployments apply --mainnet
```

## Security Notes

### Current Implementation

- **Simple Unstaking**: Current implementation allows immediate unstaking. Production versions should consider time locks to prevent vote manipulation.
- **Proposal Execution**: The execution mechanism is a placeholder and needs specific implementation based on proposal types.
- **Access Control**: Only staked users can vote, and minimum stake requirements prevent spam proposals.

### Security Considerations

- **Vote Buying**: The current system doesn't prevent vote buying or delegation attacks.
- **Whale Voting**: Large stakeholders have proportionally large voting power.
- **Timing Attacks**: Users should be aware that voting happens within specific block windows.
- **Smart Contract Risk**: As with all smart contracts, there are inherent risks of bugs or vulnerabilities.

### Best Practices

- Always verify proposal details before voting
- Maintain reasonable stake amounts relative to your risk tolerance
- Monitor proposal execution to ensure proper implementation
- Participate actively in governance discussions before voting

## Error Codes

- `u100`: Unauthorized operation
- `u101`: Proposal not found
- `u102`: Proposal voting period has expired
- `u103`: Proposal is not yet active
- `u104`: User has already voted on this proposal
- `u105`: Insufficient stake to perform operation
- `u106`: Invalid proposal (empty title or description)
- `u107`: Proposal has already been executed

## Contributing

This project welcomes contributions. Please ensure all code follows Clarity best practices and includes appropriate tests.

## License

[License information to be added]

## Support

For questions and support, please open an issue in the project repository.