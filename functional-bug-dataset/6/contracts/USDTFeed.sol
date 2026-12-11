// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.0;


interface IAggregator {
    function latestAnswer() external view returns (int256 answer);
}
contract USDTFeed is IAggregator{

    function latestAnswer() external view override returns (int256 answer){

        return 1*10**8;
    }

}
