// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.0;

import "./USDTFeed.sol";

contract ETHFeed is IAggregator{

    function latestAnswer() external view override returns (int256 answer){

        return 1*10**11;
    }

}
