// SPDX-License-Identifier: UNLICENSED
pragma solidity =0.8.7;

import "./Collateral.sol";

contract MockStrategy is IStrategy {
    using SafeERC20Upgradeable for IERC20Upgradeable;

    IERC20Upgradeable private constant BASE_TOKEN =
        IERC20Upgradeable(0x55d398326f99059fF775485246999027B3197955);
    address private constant CONTROLLER =
        0x202b233735bF743FA31abb8f71e641970161bF98;

    modifier onlyController() {
        require(msg.sender == CONTROLLER, "Caller is not the controller");
        _;
    }

    function deposit(uint256 amount) external override onlyController {
        BASE_TOKEN.safeTransferFrom(CONTROLLER, address(this), amount);
    }

    function withdraw(address recipient, uint256 amount)
        external
        override
        onlyController
    {
        uint256 available = BASE_TOKEN.balanceOf(address(this));
        BASE_TOKEN.safeTransfer(
            recipient,
            amount > available ? available : amount
        );
    }

    function totalValue() external view override returns (uint256) {
        return BASE_TOKEN.balanceOf(address(this));
    }

    function getController()
        external
        pure
        override
        returns (IStrategyController)
    {
        return IStrategyController(CONTROLLER);
    }

    function getBaseToken()
        external
        pure
        override
        returns (IERC20Upgradeable)
    {
        return BASE_TOKEN;
    }
}
