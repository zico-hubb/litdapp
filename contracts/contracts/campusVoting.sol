// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

contract CampusVoting {

    address public admin;

    struct Candidate {
        string name;
        uint votes;
    }

    struct Position {
        string title;
        Candidate[] candidates;
    }

    struct Election {
        string name;
        bool isActive;
        mapping(string => Position) positions; // positionTitle => Position
        string[] positionTitles;
        mapping(address => mapping(string => bool)) hasVoted; // voter => position => voted
    }

    struct Voter {
        string regNo;
        uint electionsParticipated;
        bool isEligible;
    }

    uint public maxElectionsPerStudent = 4;

    mapping(uint => Election) public elections; // electionId => Election
    uint public electionCount;

    mapping(address => Voter) public voters;

    // ---------------- Events ---------------- //
    event AdminSet(address indexed admin);

    modifier onlyAdmin() {
        require(msg.sender == admin, "Only admin");
        _;
    }

    modifier onlyEligible() {
        require(voters[msg.sender].isEligible, "Not eligible");
        require(voters[msg.sender].electionsParticipated < maxElectionsPerStudent, "Max elections reached");
        _;
    }

    constructor() {
        admin = msg.sender;
        emit AdminSet(admin); // emit event for deployer
    }

    // ---------------- Admin Functions ---------------- //

    function registerVoter(address _voterAddress, string memory _regNo) external onlyAdmin {
        Voter storage v = voters[_voterAddress];
        v.regNo = _regNo;
        v.electionsParticipated = 0;
        v.isEligible = true;
    }

    function deactivateVoter(address _voterAddress) external onlyAdmin {
        voters[_voterAddress].isEligible = false;
    }

    function createElection(string memory _name) external onlyAdmin {
        electionCount++;
        Election storage e = elections[electionCount];
        e.name = _name;
        e.isActive = true;
    }

    function deactivateElection(uint _electionId) external onlyAdmin {
        require(_electionId <= electionCount, "Invalid election");
        elections[_electionId].isActive = false;
    }

    function addPosition(uint _electionId, string memory _title) external onlyAdmin {
        require(_electionId <= electionCount, "Invalid election");
        Election storage e = elections[_electionId];
        e.positionTitles.push(_title);
    }

    function addCandidate(uint _electionId, string memory _positionTitle, string memory _candidateName) external onlyAdmin {
        require(_electionId <= electionCount, "Invalid election");
        Election storage e = elections[_electionId];
        Position storage p = e.positions[_positionTitle];
        p.title = _positionTitle;
        p.candidates.push(Candidate({name: _candidateName, votes: 0}));
    }

    // ---------------- Voter Functions ---------------- //

    function vote(uint _electionId, string memory _positionTitle, uint _candidateIndex) external onlyEligible {
        require(_electionId <= electionCount, "Invalid election");
        Election storage e = elections[_electionId];
        require(e.isActive, "Election inactive");
        require(!e.hasVoted[msg.sender][_positionTitle], "Already voted for this position");

        Position storage p = e.positions[_positionTitle];
        require(_candidateIndex < p.candidates.length, "Invalid candidate index");

        p.candidates[_candidateIndex].votes++;
        e.hasVoted[msg.sender][_positionTitle] = true;

        bool firstVoteInElection = true;
        for (uint i = 0; i < e.positionTitles.length; i++) {
            if (i == 0) continue; 
            if (e.hasVoted[msg.sender][e.positionTitles[i]]) {
                firstVoteInElection = false;
                break;
            }
        }
        if (firstVoteInElection) {
            voters[msg.sender].electionsParticipated++;
        }
    }

    // ---------------- View Functions ---------------- //

    function getPositions(uint _electionId) external view returns (string[] memory) {
        return elections[_electionId].positionTitles;
    }

    function getCandidates(uint _electionId, string memory _positionTitle) external view returns (Candidate[] memory) {
        Election storage e = elections[_electionId];
        Position storage p = e.positions[_positionTitle];
        return p.candidates;
    }

    function getElection(uint _electionId) external view returns (string memory name, bool isActive) {
        Election storage e = elections[_electionId];
        return (e.name, e.isActive);
    }

    function hasVoted(uint _electionId, string memory _positionTitle, address _voter) external view returns (bool) {
        return elections[_electionId].hasVoted[_voter][_positionTitle];
    }
}
