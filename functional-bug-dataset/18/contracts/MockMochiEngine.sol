// SPDX-License-Identifier: AGPL-3.0
pragma solidity ^0.8.0;

import "./MockCurveVotingEscrow.sol";

// Simplified deployment-safe version of the original MochiEngine.
contract MockMochiEngine is IMochiEngine {
    address internal constant DEFAULT_USDM = 0x55d398326f99059fF775485246999027B3197955;
    address internal constant DEFAULT_GOVERNANCE = 0x35c9dfd76bf02107ff4f7128Bd69716612d31dDb;
    address internal constant DEFAULT_TREASURY = 0xa51c1FC2F0D1a1b8494Ed1FE312D7C3C2a1f5e0d;

    IMochi public override mochi;
    IVMochi public override vMochi;
    address public override governance;
    address public override treasury;
    address public override operationWallet;
    IUSDM public override usdm;
    IMinter public override minter;
    ICSSRRouter public override cssr;
    IMochiProfile public override mochiProfile;
    IDiscountProfile public override discountProfile;
    ILiquidator public override liquidator;
    IFeePool public override feePool;
    IReferralFeePool public override referralFeePool;
    IMochiNFT public override nft;
    IMochiVaultFactory public override vaultFactory;

    constructor() {
        governance = DEFAULT_GOVERNANCE;
        treasury = DEFAULT_TREASURY;
        operationWallet = DEFAULT_GOVERNANCE;
        usdm = IUSDM(DEFAULT_USDM);
    }

    modifier onlyGov() {
        require(msg.sender == governance, "!gov");
        _;
    }

    function changeMochi(address value) external onlyGov {
        mochi = IMochi(value);
    }

    function changeVMochi(address value) external onlyGov {
        vMochi = IVMochi(value);
    }

    function changeUSDM(address value) external onlyGov {
        usdm = IUSDM(value);
    }

    function changeMinter(address value) external onlyGov {
        minter = IMinter(value);
    }

    function changeGovernance(address value) external onlyGov {
        governance = value;
    }

    function changeTreasury(address value) external onlyGov {
        treasury = value;
    }

    function changeOperationWallet(address value) external onlyGov {
        operationWallet = value;
    }
}
