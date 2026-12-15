
 // SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";
import {VotingSystem} from "../contracts/Votingsystem.sol";

contract VotingSystemTest is Test {
    VotingSystem voting;

    address admin = address(this);
    address alice = address(0x1);
    address bob = address(0x2);
    address charlie = address(0x3);

    function setUp() public {
        voting = new VotingSystem();

        voting.registerCandidate("Alice");
        voting.registerCandidate("Bob");
    }

    function testAdministratorIsCorrect() public view {
        assertEq(voting.administrator(), admin);
    }

    function testRegisterCandidate() public view {
        assertEq(voting.candidateCount(), 2);

        VotingSystem.Candidate memory candidate =
            voting.getCandidate(1);

        assertEq(candidate.name, "Alice");
        assertEq(candidate.voteCount, 0);
        assertTrue(candidate.exists);
    }

    function testOnlyAdministratorCanRegisterCandidate() public {
        vm.prank(alice);
        vm.expectRevert(VotingSystem.NotAdministrator.selector);
        voting.registerCandidate("Charlie");
    }

    function testCannotRegisterEmptyCandidateName() public {
        vm.expectRevert(VotingSystem.EmptyCandidateName.selector);
        voting.registerCandidate("");
    }

    function testCannotRegisterCandidateAfterElectionStarts() public {
        voting.startElection();

        vm.expectRevert(VotingSystem.ElectionAlreadyStarted.selector);
        voting.registerCandidate("Charlie");
    }

    function testStartElection() public {
        voting.startElection();
        assertTrue(voting.electionStarted());
    }

    function testCannotStartElectionTwice() public {
        voting.startElection();

        vm.expectRevert(VotingSystem.ElectionAlreadyStarted.selector);
        voting.startElection();
    }

    function testCannotVoteBeforeElectionStarts() public {
        vm.prank(alice);
        vm.expectRevert(VotingSystem.ElectionNotStarted.selector);
        voting.vote(1);
    }

    function testSuccessfulVote() public {
        voting.startElection();

        vm.prank(alice);
        voting.vote(1);

        VotingSystem.Candidate memory candidate =
            voting.getCandidate(1);

        assertEq(candidate.voteCount, 1);
    }

    function testCannotVoteTwice() public {
        voting.startElection();

        vm.prank(alice);
        voting.vote(1);

        vm.prank(alice);
        vm.expectRevert(VotingSystem.AlreadyVoted.selector);
        voting.vote(2);
    }

    function testCannotVoteForInvalidCandidate() public {
        voting.startElection();

        vm.prank(alice);
        vm.expectRevert(VotingSystem.CandidateNotFound.selector);
        voting.vote(99);
    }

    function testEndElection() public {
        voting.startElection();
        voting.endElection();

        assertTrue(voting.electionEnded());
    }

    function testCannotEndElectionBeforeStarting() public {
        vm.expectRevert(VotingSystem.ElectionNotStarted.selector);
        voting.endElection();
    }

    function testCannotVoteAfterElectionEnds() public {
        voting.startElection();
        voting.endElection();

        vm.prank(alice);
        vm.expectRevert(VotingSystem.ElectionAlreadyEnded.selector);
        voting.vote(1);
    }

    function testWinnerCalculation() public {
        voting.startElection();

        vm.prank(alice);
        voting.vote(1);

        vm.prank(bob);
        voting.vote(2);

        vm.prank(charlie);
        voting.vote(2);

        voting.endElection();

        (uint256 winnerId, string memory winnerName, uint256 votes) =
            voting.getWinner();

        assertEq(winnerId, 2);
        assertEq(winnerName, "Bob");
        assertEq(votes, 2);
    }

    function testCannotGetWinnerBeforeElectionEnds() public {
        voting.startElection();

        vm.expectRevert(VotingSystem.ElectionNotEnded.selector);
        voting.getWinner();
    }

    // Test 17: No votes cast
    function testGetWinnerRevertsWhenNoVotes() public {
        voting.startElection();
        voting.endElection();

        vm.expectRevert(VotingSystem.NoVotesCast.selector);
        voting.getWinner();
    }

    // Test 18: Election tie
    function testGetWinnerRevertsWhenThereIsTie() public {
        voting.startElection();

        vm.prank(alice);
        voting.vote(1);

        vm.prank(bob);
        voting.vote(2);

        voting.endElection();

        vm.expectRevert(VotingSystem.ElectionTie.selector);
        voting.getWinner();
    }

    // Test 19: Non-administrator cannot start election
    function testOnlyAdministratorCanStartElection() public {
        vm.prank(alice);

        vm.expectRevert(VotingSystem.NotAdministrator.selector);
        voting.startElection();
    }

    // Test 20: Non-administrator cannot end election
    function testOnlyAdministratorCanEndElection() public {
        voting.startElection();

        vm.prank(alice);

        vm.expectRevert(VotingSystem.NotAdministrator.selector);
        voting.endElection();
    }

    // Test 21: Cannot start election without candidates
    function testCannotStartElectionWithoutCandidates() public {
        VotingSystem emptyVoting = new VotingSystem();

        vm.expectRevert(VotingSystem.NoCandidateRegistered.selector);
        emptyVoting.startElection();
    }

    // Test 22: Cannot end election twice
    function testCannotEndElectionTwice() public {
        voting.startElection();
        voting.endElection();

        vm.expectRevert(VotingSystem.ElectionAlreadyEnded.selector);
        voting.endElection();
    }
}
