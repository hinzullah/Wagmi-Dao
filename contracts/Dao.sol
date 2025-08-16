// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.28;

contract Dao {
    struct Admin {
        address admin;
        bool canVote;
        string proposal;
    }

    struct Proposal {
        string description;
        Status status;
        uint256 voteCount;
    }

    enum Status {
        PENDING,
        APPROVED
    }

    address public onlyOwner;
    Proposal[] public proposals;
    mapping(address => Admin) public admins;

    modifier onlyAdmin() {
        require(msg.sender == onlyOwner, "Only owner can perform this action");
        _;
    }

    constructor() {
        onlyOwner = msg.sender;
    }

    function addAdmin(address _admin, bool _canVote) external onlyAdmin {
        require(admins[msg.sender].admin == address(0), "Admin already exists");
        admins[_admin] = Admin({
            admin: _admin,
            canVote: _canVote,
            proposal: ""
        });
    }

    function createProposal(string memory _description) external onlyAdmin {
        proposals.push(Proposal({
            description: _description,
            status: Status.PENDING,
            voteCount: 0
        }));
    }

    function voteProposal(uint256 _proposalId) external onlyAdmin {
        require(_proposalId < proposals.length, "Invalid proposal ID");
        proposals[_proposalId].voteCount++;
        checkProposalStatus(_proposalId);
    }

    function checkProposalStatus(uint256 _proposalId) internal {
        if (proposals[_proposalId].voteCount >= 2) {
            proposals[_proposalId].status = Status.APPROVED;
        } else {
            proposals[_proposalId].status = Status.PENDING;
        }
    }
}