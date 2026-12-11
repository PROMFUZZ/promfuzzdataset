// SPDX-License-Identifier: UNLICENSED
pragma solidity =0.8.7;

import "./Collateral.sol";

contract MockController is IStrategyController {
    using SafeERC20Upgradeable for IERC20Upgradeable;

    IERC20Upgradeable private constant BASE_TOKEN = IERC20Upgradeable(0x55d398326f99059fF775485246999027B3197955);
    address public constant OWNER = 0x8EF508Aca04B32Ff3ba5003177cb18BfA6Cd79dd;
    address private constant DEFAULT_STRATEGY = 0x959922bE3CAee4b8Cd9a407cc3ac1C251C2007B1;

    address private _vault;

    modifier onlyOwner() {
        require(msg.sender == OWNER, "Ownable: caller is not the owner");
        _;
    }

    function _strategy() internal pure returns (IStrategy) {
        return IStrategy(DEFAULT_STRATEGY);
    }

    function deposit(uint256 amount) external override {
        if (_vault == address(0)) {
            _vault = msg.sender;
            emit VaultChanged(msg.sender);
        }
        BASE_TOKEN.safeTransferFrom(msg.sender, address(this), amount);
    }

    function withdraw(address recipient, uint256 amount)
        external
        override
    {
        uint256 available = BASE_TOKEN.balanceOf(address(this));
        BASE_TOKEN.safeTransfer(
            recipient,
            amount > available ? available : amount
        );
    }

    function migrate(IStrategy newStrategy) external override onlyOwner {
        require(
            address(newStrategy) == DEFAULT_STRATEGY,
            "Mock strategy is fixed"
        );
        emit StrategyMigrated(
            DEFAULT_STRATEGY,
            DEFAULT_STRATEGY,
            BASE_TOKEN.balanceOf(address(this))
        );
    }

    function setVault(address newVault) external override onlyOwner {
        _vault = newVault;
        emit VaultChanged(newVault);
    }

    function totalValue() external view override returns (uint256) {
        return BASE_TOKEN.balanceOf(address(this)) + _strategy().totalValue();
    }

    function getVault() external view override returns (address) {
        return _vault;
    }

    function getBaseToken()
        external
        pure
        override
        returns (IERC20Upgradeable)
    {
        return BASE_TOKEN;
    }

    function getStrategy() external pure override returns (IStrategy) {
        return _strategy();
    }
}
