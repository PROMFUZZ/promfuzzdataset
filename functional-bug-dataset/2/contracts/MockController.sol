// SPDX-License-Identifier: GPL-3.0-or-later
pragma solidity 0.8.9;

import "./MockAddressProvider.sol";

interface IInflationManager {
    function addGaugeForVault(address lpToken) external returns (bool);
    function whitelistGauge(address gauge) external;
    function removeStakerVaultFromInflation(address stakerVault, address lpToken) external;
}
interface IController is IPreparable {
    function addressProvider() external view returns (IAddressProvider);
    function inflationManager() external view returns (IInflationManager);
    function addStakerVault(address stakerVault) external returns (bool);
    function removePool(address pool) external returns (bool);
    function prepareKeeperRequiredStakedBKD(uint256 amount) external;
    function executeKeeperRequiredStakedBKD() external;
    function getKeeperRequiredStakedBKD() external view returns (uint256);
    function canKeeperExecuteAction(address keeper) external view returns (bool);
    function getTotalEthRequiredForGas(address payer) external view returns (uint256);
}
contract MockController is IController {
    uint256 internal constant CONFIG_DELAY = 3 days;
    address internal constant ADDRESS_PROVIDER = 0x68Dd4F5AC792eAaa5e36f4f4e0474E0625dc9024;
    address internal constant INFLATION_MANAGER = 0xAb8483F64d9C6d1EcF9b849Ae677dD3315835cb2;
    address internal constant ROLE_MANAGER = 0x959922bE3CAee4b8Cd9a407cc3ac1C251C2007B1;

    uint256 private _keeperRequiredStakedBKD;
    uint256 private _pendingKeeperRequiredStakedBKD;
    uint256 private _keeperRequirementDeadline;

    modifier onlyGovernance() {
        require(
            IRoleManager(ROLE_MANAGER).hasRole(Roles.GOVERNANCE, msg.sender),
            Error.UNAUTHORIZED_ACCESS
        );
        _;
    }

    function addressProvider() public pure override returns (IAddressProvider) {
        return IAddressProvider(ADDRESS_PROVIDER);
    }

    function inflationManager() public pure override returns (IInflationManager) {
        return IInflationManager(INFLATION_MANAGER);
    }

    function addStakerVault(address stakerVault)
        external
        override
        onlyGovernance
        returns (bool)
    {
        bool added = addressProvider().addStakerVault(stakerVault);
        if (added) {
            address lpGauge = IStakerVault(stakerVault).getLpGauge();
            if (lpGauge != address(0)) {
                inflationManager().whitelistGauge(lpGauge);
            }
        }
        return added;
    }

    function removePool(address pool) external override onlyGovernance returns (bool) {
        address lpToken = ILiquidityPool(pool).getLpToken();
        (bool exists, address stakerVault) = addressProvider().tryGetStakerVault(lpToken);
        bool removed = addressProvider().removePool(pool);
        if (removed && exists) {
            inflationManager().removeStakerVaultFromInflation(stakerVault, lpToken);
        }
        return removed;
    }

    function prepareKeeperRequiredStakedBKD(uint256 amount)
        external
        override
        onlyGovernance
    {
        _pendingKeeperRequiredStakedBKD = amount;
        _keeperRequirementDeadline = block.timestamp + CONFIG_DELAY;
        emit ConfigPreparedNumber("KEEPER_REQUIRED_STAKED_BKD", amount, CONFIG_DELAY);
    }

    function executeKeeperRequiredStakedBKD() external override {
        require(
            _keeperRequirementDeadline != 0 &&
                block.timestamp >= _keeperRequirementDeadline,
            Error.DEADLINE_NOT_REACHED
        );
        uint256 oldValue = _keeperRequiredStakedBKD;
        _keeperRequiredStakedBKD = _pendingKeeperRequiredStakedBKD;
        _pendingKeeperRequiredStakedBKD = 0;
        _keeperRequirementDeadline = 0;
        emit ConfigUpdatedNumber(
            "KEEPER_REQUIRED_STAKED_BKD",
            oldValue,
            _keeperRequiredStakedBKD
        );
    }

    function getKeeperRequiredStakedBKD() external view override returns (uint256) {
        return _keeperRequiredStakedBKD;
    }

    function canKeeperExecuteAction(address) external view override returns (bool) {
        return _keeperRequiredStakedBKD == 0;
    }

    function getTotalEthRequiredForGas(address) external pure override returns (uint256) {
        return 0;
    }
}
