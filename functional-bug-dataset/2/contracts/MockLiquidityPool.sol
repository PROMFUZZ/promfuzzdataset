// SPDX-License-Identifier: MIT
pragma solidity 0.8.9;

import "./MockAddressProvider.sol";

interface IERC20 {
    function totalSupply() external view returns (uint256);
    function balanceOf(address account) external view returns (uint256);
    function transfer(address to, uint256 amount) external returns (bool);
    function allowance(address owner, address spender) external view returns (uint256);
    function approve(address spender, uint256 amount) external returns (bool);
    function transferFrom(address from, address to, uint256 amount) external returns (bool);
}
contract MockLiquidityPool is ILiquidityPool {
    uint256 internal constant ONE = 1e18;
    uint256 internal constant MAX_WITHDRAWAL_FEE = 0.03e18;
    uint256 internal constant FEE_DECREASE_PERIOD = 1 weeks;

    address internal constant DEFAULT_TOKEN = 0x55d398326f99059fF775485246999027B3197955;
    address internal constant DEFAULT_STAKER = 0x8EF508Aca04B32Ff3ba5003177cb18BfA6Cd79dd;
    address internal constant ADDRESS_PROVIDER = 0x68Dd4F5AC792eAaa5e36f4f4e0474E0625dc9024;

    struct FeeMeta {
        uint64 timeToWait;
        uint64 feeRatio;
        uint64 lastActionTimestamp;
    }

    address public constant override staker = DEFAULT_STAKER;
    mapping(address => FeeMeta) public withdrawalFeeMetas;

    event HandledLpTokenTransfer(address indexed from, address indexed to, uint256 amount);

    function handleLpTokenTransfer(address from, address to, uint256 amount) external override {
        require(
            msg.sender == DEFAULT_TOKEN || msg.sender == DEFAULT_STAKER,
            Error.UNAUTHORIZED_ACCESS
        );

        IAddressProvider provider = IAddressProvider(ADDRESS_PROVIDER);
        if (
            provider.isStakerVault(to, DEFAULT_TOKEN) ||
            provider.isStakerVault(from, DEFAULT_TOKEN) ||
            provider.isAction(to) ||
            provider.isAction(from)
        ) {
            emit HandledLpTokenTransfer(from, to, amount);
            return;
        }

        if (to != address(0) && amount != 0) {
            _updateUserFeesOnDeposit(to, from, amount);
        }
        emit HandledLpTokenTransfer(from, to, amount);
    }

    function getLpToken() external pure override returns (address) {
        return DEFAULT_TOKEN;
    }

    function getVault() external pure override returns (IVault) {
        return IVault(address(0));
    }

    function getWithdrawalFeeMeta(address account)
        external
        view
        override
        returns (
            uint64 timeToWait,
            uint64 feeRatio,
            uint64 lastActionTimestamp
        )
    {
        FeeMeta memory meta = withdrawalFeeMetas[account];
        return (meta.timeToWait, meta.feeRatio, meta.lastActionTimestamp);
    }

    function currentFeeRatio(address account) public view returns (uint256) {
        FeeMeta memory meta = withdrawalFeeMetas[account];
        if (meta.timeToWait == 0 || block.timestamp >= meta.lastActionTimestamp + meta.timeToWait) {
            return 0;
        }
        uint256 remaining = meta.lastActionTimestamp + meta.timeToWait - block.timestamp;
        return (uint256(meta.feeRatio) * remaining) / meta.timeToWait;
    }

    function _updateUserFeesOnDeposit(address account, address from, uint256 amount) internal {
        uint256 walletBalance = IERC20(DEFAULT_TOKEN).balanceOf(account);
        uint256 stakedBalance = IStakerVault(DEFAULT_STAKER).stakedAndActionLockedBalanceOf(account);
        uint256 existingBalance;
        unchecked {
            existingBalance = walletBalance + stakedBalance;
        }
        if (existingBalance < walletBalance) {
            existingBalance = type(uint256).max;
        }

        uint256 existingFee = currentFeeRatio(account);
        uint256 incomingFee = from == address(0) ? MAX_WITHDRAWAL_FEE : currentFeeRatio(from);
        uint256 denominator;
        unchecked {
            denominator = existingBalance + amount;
        }

        uint256 newFee;
        if (denominator < existingBalance || denominator == 0) {
            newFee = incomingFee;
        } else {
            uint256 existingWeight = _scaledRatio(existingBalance, denominator);
            uint256 incomingWeight = ONE - existingWeight;
            newFee =
                (existingFee * existingWeight) /
                ONE +
                (incomingFee * incomingWeight) /
                ONE;
        }

        withdrawalFeeMetas[account] = FeeMeta({
            timeToWait: uint64(FEE_DECREASE_PERIOD),
            feeRatio: uint64(newFee),
            lastActionTimestamp: uint64(block.timestamp)
        });
    }

    function _scaledRatio(uint256 numerator, uint256 denominator)
        internal
        pure
        returns (uint256)
    {
        if (numerator == 0) return 0;
        if (numerator <= type(uint256).max / ONE) {
            return (numerator * ONE) / denominator;
        }

        uint256 scaledNumerator = numerator / ONE;
        uint256 scaledDenominator = denominator / ONE;
        return (scaledNumerator * ONE) / scaledDenominator;
    }
}
