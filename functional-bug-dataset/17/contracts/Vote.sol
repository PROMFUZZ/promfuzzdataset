// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;


interface IERC20 {

    event Transfer(address indexed from, address indexed to, uint256 value);

    event Approval(address indexed owner, address indexed spender, uint256 value);

    function totalSupply() external view returns (uint256);

    function balanceOf(address account) external view returns (uint256);

    function transfer(address to, uint256 amount) external returns (bool);

    function allowance(address owner, address spender) external view returns (uint256);

    function approve(address spender, uint256 amount) external returns (bool);

    function transferFrom(address from, address to, uint256 amount) external returns (bool);
}
contract Vote {
    struct Proposal {
        uint256 sTime;
        address newOwner;
        uint256 bidAmount;
    }

    address owner;
    IERC20 votingToken;
    uint256 lockedFunds;
    Proposal proposal;
    Proposal[] _allProposals;

    constructor() {
        owner = address(0x35c9dfd76bf02107ff4f7128Bd69716612d31dDb);
        votingToken = IERC20(address(0x202b233735bF743FA31abb8f71e641970161bF98));
    }


    function startVote() external {
        require(msg.sender == owner, "permission denied");
        require(proposal.sTime == 0, "on-going proposal");

        proposal = Proposal(block.timestamp, msg.sender, 0);
    }

    function vote(uint256 amount) external {
        require(proposal.sTime != 0, "no proposal");
        require(proposal.sTime + 24 hours > block.timestamp, "execution has ended");
        require(amount > proposal.bidAmount, "low bid");


        votingToken.transferFrom(msg.sender, address(this), amount);
        lockedFunds += amount;
        proposal.newOwner = msg.sender;
        proposal.bidAmount = amount;
    }

    function endVote() external{
        require(msg.sender == owner, "permission denied");
        require(proposal.sTime != 0, "no proposal");
        require(proposal.sTime + 24 hours < block.timestamp, "execution has not ended");
        require(votingToken.balanceOf(address(this)) * 2 > votingToken.totalSupply(), "execution failed");

        _allProposals.push(proposal);
        owner = findHighest(_allProposals);
        delete proposal;
    }

    function findHighest(Proposal[] memory proposals) public pure returns (address) {
        uint256 highestAmount = 0;
        address highestOwner = address(0);

        for (uint256 i = 0; i < proposals.length; i++) {
            if (proposals[i].bidAmount >= highestAmount) {
                highestAmount = proposals[i].bidAmount;
                highestOwner = proposals[i].newOwner;
            }
        }

        return highestOwner;
    }

    function getFunds() external returns (uint256) {
        require(msg.sender == owner, "permission denied");
        uint256 amount = lockedFunds;
        lockedFunds = 0;
        votingToken.transfer(owner, amount);
        return amount;
    }

    function rewardFunds() public view returns (uint256) {
        return lockedFunds;
    }
}
