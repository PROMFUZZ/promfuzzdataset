// SPDX-License-Identifier: GPL-3.0-or-later
pragma solidity 0.8.9;

import "./MockAddressProvider.sol";

contract MockRoleManager is IRoleManager {
    address internal constant GOVERNANCE = 0x8EF508Aca04B32Ff3ba5003177cb18BfA6Cd79dd;
    address internal constant SENDER = 0x35c9dfd76bf02107ff4f7128Bd69716612d31dDb;
    address internal constant CONTROLLER = 0x202b233735bF743FA31abb8f71e641970161bF98;
    address internal constant ADDRESS_PROVIDER = 0x68Dd4F5AC792eAaa5e36f4f4e0474E0625dc9024;

    mapping(bytes32 => mapping(address => bool)) private _roles;

    constructor() {
        _grantRole(Roles.GOVERNANCE, GOVERNANCE);
        _grantRole(Roles.GOVERNANCE, SENDER);
        _grantRole(Roles.CONTROLLER, CONTROLLER);
        _grantRole(Roles.ADDRESS_PROVIDER, ADDRESS_PROVIDER);
    }

    modifier onlyGovernance() {
        require(hasRole(Roles.GOVERNANCE, msg.sender), Error.UNAUTHORIZED_ACCESS);
        _;
    }

    function hasRole(bytes32 role, address account) public view override returns (bool) {
        if (role == Roles.MAINTENANCE) {
            return _roles[role][account] || _roles[Roles.GOVERNANCE][account];
        }
        return _roles[role][account];
    }

    function hasAnyRole(bytes32 role1, bytes32 role2, address account)
        external
        view
        override
        returns (bool)
    {
        return hasRole(role1, account) || hasRole(role2, account);
    }

    function hasAnyRole(
        bytes32 role1,
        bytes32 role2,
        bytes32 role3,
        address account
    ) external view override returns (bool) {
        return hasRole(role1, account) || hasRole(role2, account) || hasRole(role3, account);
    }

    function grantRole(bytes32 role, address account) external override onlyGovernance {
        require(account != address(0), Error.ZERO_ADDRESS_NOT_ALLOWED);
        _grantRole(role, account);
    }

    function revokeRole(bytes32 role, address account) external override onlyGovernance {
        require(role != Roles.GOVERNANCE, Error.CANNOT_REVOKE_ROLE);
        require(_roles[role][account], Error.INVALID_ARGUMENT);
        _roles[role][account] = false;
        emit RoleRevoked(role, account, msg.sender);
    }

    function _grantRole(bytes32 role, address account) internal {
        if (_roles[role][account]) return;
        _roles[role][account] = true;
        emit RoleGranted(role, account, msg.sender);
    }
}
