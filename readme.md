# Decentralized Voting System

A decentralized voting system built with Solidity and Foundry. It enables transparent, tamper-resistant election management through an Ethereum smart contract.

The administrator can register candidates, start and end an election, while each wallet address can cast only one vote. After the election ends, the contract can calculate the winner and handle ties and elections with no votes.

This project demonstrates Solidity development, smart contract testing, access control, and blockchain application design.

## Features

- Register candidates before the election starts.
- Administrator-controlled election lifecycle.
- One vote per wallet address.
- Automatic winner calculation.
- Tie detection.
- No-votes detection.
- Event logging for important activities.
- Custom errors for efficient error handling.
- Prevent voting before an election starts.
- Prevent voting after an election ends.
- Prevent duplicate voting.
- Prevent candidate registration after the election starts.

## Technologies Used

- Solidity ^0.8.0
- Foundry
- Forge Standard Library (forge-std)
- Ethereum Virtual Machine (EVM)
- Remix IDE
- Git and GitHub

## Solidity Concepts Demonstrated

- Smart contracts
- Structs and mappings
- Constructors and modifiers
- Events and custom errors
- Access control
- State variables
- Function visibility
- `msg.sender` and `calldata`
- Business logic and state management

## Project Structure

```text
Decentralized-Voting-System/
├── contracts/
│   └── Votingsystem.sol
├── test/
│   └── VotingSystem.t.sol
├── lib/
│   └── forge-std/
├── foundry.toml
├── .gitignore
├── License
├── readme.md
└── remix.config.json
```

## Election Workflow

```text
Register Candidates
        |
        v
Start Election
        |
        v
Cast Votes
        |
        v
End Election
        |
        v
Calculate Winner
```

Each deployed contract manages one election. Deploy a new contract for another election.

## Smart Contract Functions

### registerCandidate(string _name)

Registers a candidate before the election starts.

**Access:** Administrator only.

### startElection()

Starts the election.

**Access:** Administrator only. At least one candidate must be registered.

### vote(uint256 candidateId)

Allows a voter to vote for a registered candidate.

**Rules:**
- Election must have started.
- Election must not have ended.
- Candidate must exist.
- The wallet address must not have voted already.

### endElection()

Ends the election and prevents additional votes.

**Access:** Administrator only.

### getCandidate(uint256 candidateId)

Returns the information of a registered candidate, including the candidate's name and vote count.

### getWinner()

Returns:
- Winner ID
- Winner name
- Total votes received

**Conditions:**
- Election must have ended.
- Reverts with `NoVotesCast` if no votes were received.
- Reverts with `ElectionTie` if multiple candidates share the highest vote count.

## Events

- `CandidateRegistered`
- `VoteCast`
- `ElectionStarted`
- `ElectionEnded`

These events provide an on-chain record of important election activities.

## Testing

This project uses Foundry for automated smart contract testing.

Run the test suite:

```bash
forge test -vv
```

**Current test coverage:** 22 tests passed, 0 failed.

Build the project:

```bash
forge build
```

## Deployment

### Using Foundry

1. Install Foundry.
2. Open the project directory.
3. Build the contract using `forge build`.
4. Deploy the contract using a configured Ethereum network or local Anvil network.

### Using Remix IDE

1. Open Remix IDE.
2. Import `contracts/Votingsystem.sol`.
3. Compile using Solidity 0.8.24 or a compatible compiler.
4. Deploy using the Remix VM or another supported environment.
5. The deploying account becomes the administrator.

## Security Considerations and Limitations

The contract includes:
- Administrator-only candidate registration and election control.
- One vote per wallet address.
- Candidate existence validation.
- Election state validation.
- Custom errors and event logging.

**Important limitation:** One vote per wallet does not mean one vote per person. A person can create multiple wallet addresses. The current contract does not implement identity verification or voter eligibility checks.

This project is an educational prototype and is not suitable for real-world elections without additional eligibility controls, security review, and independent auditing.

## Future Improvements

- Voter registration and eligibility verification.
- Election metadata such as title and description.
- Multiple election support.
- Frontend integration using Ethers.js.
- NatSpec documentation.
- Privacy-preserving voting mechanisms.

## Author

**Prathamesh Chandrabhan Munde**

Aspiring Blockchain Developer interested in Solidity, Ethereum, and decentralized application development.

## License

This project is licensed under the MIT License. See the `License` file for details.
