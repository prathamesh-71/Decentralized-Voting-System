
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract VotingSystem {

    // Structs
    struct Candidate {
        string name;
        uint256 voteCount;
        bool exists;
    }

    // State Variables
    address public administrator;
    uint256 public candidateCount;
    bool public electionStarted;
    bool public electionEnded;

    mapping(uint256 => Candidate) private candidates;
    mapping(address => bool) private hasVoted;

    // Events
    event CandidateRegistered(string _name, uint256 indexed _id);
    event VoteCast(address indexed _voter, uint256 indexed _id);
    event ElectionStarted();
    event ElectionEnded();

    // Errors
    error NotAdministrator();
    error ElectionAlreadyStarted();
    error ElectionNotStarted();
    error ElectionAlreadyEnded();
    error ElectionNotEnded();
    error AlreadyVoted();
    error CandidateNotFound();
    error NoCandidateRegistered();
    error EmptyCandidateName();
    error NoVotesCast();
    error ElectionTie();

    // Constructor
    constructor() {
        administrator = msg.sender;
    }

    // Modifier
    modifier onlyAdministrator() {
        if (msg.sender != administrator) {
            revert NotAdministrator();
        }
        _;
    }

    // Register Candidate
    function registerCandidate(string calldata _name)
        external
        onlyAdministrator
    {
        if (bytes(_name).length == 0) {
            revert EmptyCandidateName();
        }

        if (electionStarted) {
            revert ElectionAlreadyStarted();
        }

        candidateCount++;

        candidates[candidateCount] = Candidate({
            name: _name,
            voteCount: 0,
            exists: true
        });

        emit CandidateRegistered(_name, candidateCount);
    }

    // Start Election
    function startElection() external onlyAdministrator {
        if (candidateCount == 0) {
            revert NoCandidateRegistered();
        }

        if (electionStarted) {
            revert ElectionAlreadyStarted();
        }

        electionStarted = true;

        emit ElectionStarted();
    }

    // Cast Vote
    function vote(uint256 candidateId) external {
        if (!electionStarted) {
            revert ElectionNotStarted();
        }

        if (electionEnded) {
            revert ElectionAlreadyEnded();
        }

        if (!candidates[candidateId].exists) {
            revert CandidateNotFound();
        }

        if (hasVoted[msg.sender]) {
            revert AlreadyVoted();
        }

        hasVoted[msg.sender] = true;
        candidates[candidateId].voteCount++;

        emit VoteCast(msg.sender, candidateId);
    }

    // End Election
    function endElection() external onlyAdministrator {
        if (!electionStarted) {
            revert ElectionNotStarted();
        }

        if (electionEnded) {
            revert ElectionAlreadyEnded();
        }

        electionEnded = true;

        emit ElectionEnded();
    }

    // Get Candidate Info
    function getCandidate(uint256 candidateId)
        external
        view
        returns (Candidate memory)
    {
        if (!candidates[candidateId].exists) {
            revert CandidateNotFound();
        }

        return candidates[candidateId];
    }

    // Get Winner
    function getWinner()
        external
        view
        returns (uint256, string memory, uint256)
    {
        if (!electionEnded) {
            revert ElectionNotEnded();
        }

        uint256 highestVotes = 0;
        uint256 winnerId = 0;
        bool isTie = false;

        for (uint256 i = 1; i <= candidateCount; i++) {
            uint256 votes = candidates[i].voteCount;

            if (votes > highestVotes) {
                highestVotes = votes;
                winnerId = i;
                isTie = false;
            } else if (votes == highestVotes && votes > 0) {
                isTie = true;
            }
        }

        if (highestVotes == 0) {
            revert NoVotesCast();
        }

        if (isTie) {
            revert ElectionTie();
        }

        Candidate memory winner = candidates[winnerId];

        return (
            winnerId,
            winner.name,
            winner.voteCount
        );
    }
}
