// SPDX-License-Identifier: Unlicensed
pragma solidity ^0.8.0;


interface IBurnToken {
    function zongziToholder(address to, uint256 amount, uint256 balance)
        external
        payable;

    function launch() external view returns (bool);
}
