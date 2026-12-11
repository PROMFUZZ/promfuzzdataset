// SPDX-License-Identifier: GPL-3.0-or-later
pragma solidity 0.8.9;

import "./MockAddressProvider.sol";
import "./MockController.sol";

contract MockInflationManager is IInflationManager {
    address internal constant ADDRESS_PROVIDER = 0x68Dd4F5AC792eAaa5e36f4f4e0474E0625dc9024;
    address internal constant ROLE_MANAGER = 0x959922bE3CAee4b8Cd9a407cc3ac1C251C2007B1;

    mapping(address => bool) public gauges;
    mapping(address => bool) public stakerVaultsInInflation;

    event GaugeWhitelisted(address indexed gauge);
    event StakerVaultRemoved(address indexed stakerVault, address indexed lpToken);

    function addGaugeForVault(address lpToken) external override returns (bool) {
        IAddressProvider provider = IAddressProvider(ADDRESS_PROVIDER);
        require(provider.isStakerVault(msg.sender, lpToken), Error.UNAUTHORIZED_ACCESS);
        address gauge = IStakerVault(msg.sender).getLpGauge();
        require(gauge != address(0), Error.ADDRESS_NOT_FOUND);
        gauges[gauge] = true;
        stakerVaultsInInflation[msg.sender] = true;
        emit GaugeWhitelisted(gauge);
        return true;
    }

    function whitelistGauge(address gauge) external override {
        require(
            IRoleManager(ROLE_MANAGER).hasRole(Roles.CONTROLLER, msg.sender),
            Error.UNAUTHORIZED_ACCESS
        );
        require(gauge != address(0), Error.ZERO_ADDRESS_NOT_ALLOWED);
        gauges[gauge] = true;
        emit GaugeWhitelisted(gauge);
    }

    function removeStakerVaultFromInflation(address stakerVault, address lpToken)
        external
        override
    {
        require(
            IRoleManager(ROLE_MANAGER).hasRole(Roles.CONTROLLER, msg.sender),
            Error.UNAUTHORIZED_ACCESS
        );
        stakerVaultsInInflation[stakerVault] = false;
        emit StakerVaultRemoved(stakerVault, lpToken);
    }
}
