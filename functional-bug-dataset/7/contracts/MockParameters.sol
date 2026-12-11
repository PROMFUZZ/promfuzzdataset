// SPDX-License-Identifier: GPL-3.0
pragma solidity 0.8.7;


abstract contract IParameters {
    function setVault(address _token, address _vault) external virtual;

    function setLockup(address _address, uint256 _target) external virtual;

    function setGrace(address _address, uint256 _target) external virtual;

    function setMinDate(address _address, uint256 _target) external virtual;

    function setUpperSlack(address _address, uint256 _target) external virtual;

    function setLowerSlack(address _address, uint256 _target) external virtual;

    function setWithdrawable(address _address, uint256 _target)
        external
        virtual;

    function setPremiumModel(address _address, address _target)
        external
        virtual;

    function setFeeRate(address _address, uint256 _target) external virtual;

    function setMaxList(address _address, uint256 _target) external virtual;

    function setCondition(bytes32 _reference, bytes32 _target) external virtual;

    function getOwner() external view virtual returns (address);

    function getVault(address _token) external view virtual returns (address);

    function getPremium(
        uint256 _amount,
        uint256 _term,
        uint256 _totalLiquidity,
        uint256 _lockedAmount,
        address _target
    ) external view virtual returns (uint256);

    function getFeeRate(address _target) external view virtual returns (uint256);

    function getUpperSlack(address _target)
        external
        view
        virtual
        returns (uint256);

    function getLowerSlack(address _target)
        external
        view
        virtual
        returns (uint256);

    function getLockup(address _target) external view virtual returns (uint256);

    function getWithdrawable(address _target)
        external
        view
        virtual
        returns (uint256);

    function getGrace(address _target) external view virtual returns (uint256);

    function getMinDate(address _target) external view virtual returns (uint256);

    function getMaxList(address _target)
        external
        view
        virtual
        returns (uint256);

    function getCondition(bytes32 _reference)
        external
        view
        virtual
        returns (bytes32);
}
contract MockParameters is IParameters {
    uint256 public constant MAGIC_SCALE_1E6 = 1e6;
    uint256 public constant YEAR = 365 days;

    address public constant DEFAULT_OWNER = 0x8EF508Aca04B32Ff3ba5003177cb18BfA6Cd79dd;

    mapping(address => address) private vaults;
    mapping(address => address) private premiumModels;
    mapping(address => uint256) private premiumRates;
    mapping(address => uint256) private feeRates;
    mapping(address => uint256) private upperSlacks;
    mapping(address => uint256) private lowerSlacks;
    mapping(address => uint256) private lockups;
    mapping(address => uint256) private withdrawables;
    mapping(address => uint256) private graces;
    mapping(address => uint256) private minDates;
    mapping(address => uint256) private maxLists;
    mapping(bytes32 => bytes32) private conditions;

    modifier onlyOwner() {
        require(msg.sender == DEFAULT_OWNER, "ERROR_NOT_OWNER");
        _;
    }

    function setVault(address _token, address _vault)
        external
        override
        onlyOwner
    {
        require(_token != address(0), "ERROR_ZERO_TOKEN");
        require(_vault != address(0), "ERROR_ZERO_VAULT");
        vaults[_token] = _vault;
    }

    function setLockup(address _target, uint256 _value)
        external
        override
        onlyOwner
    {
        lockups[_target] = _value;
    }

    function setGrace(address _target, uint256 _value)
        external
        override
        onlyOwner
    {
        graces[_target] = _value;
    }

    function setMinDate(address _target, uint256 _value)
        external
        override
        onlyOwner
    {
        minDates[_target] = _value;
    }

    function setUpperSlack(address _target, uint256 _value)
        external
        override
        onlyOwner
    {
        upperSlacks[_target] = _value;
    }

    function setLowerSlack(address _target, uint256 _value)
        external
        override
        onlyOwner
    {
        lowerSlacks[_target] = _value;
    }

    function setWithdrawable(address _target, uint256 _value)
        external
        override
        onlyOwner
    {
        withdrawables[_target] = _value;
    }

    function setPremiumModel(address _target, address _model)
        external
        override
        onlyOwner
    {
        require(_model != address(0), "ERROR_ZERO_MODEL");
        premiumModels[_target] = _model;
    }

    function setPremiumRate(address _target, uint256 _rate)
        external
        onlyOwner
    {
        require(_rate <= MAGIC_SCALE_1E6, "ERROR_RATE_TOO_HIGH");
        premiumRates[_target] = _rate;
    }

    function setFeeRate(address _target, uint256 _rate)
        external
        override
        onlyOwner
    {
        require(_rate <= MAGIC_SCALE_1E6, "ERROR_RATE_TOO_HIGH");
        feeRates[_target] = _rate;
    }

    function setMaxList(address _target, uint256 _value)
        external
        override
        onlyOwner
    {
        maxLists[_target] = _value;
    }

    function setCondition(bytes32 _reference, bytes32 _value)
        external
        override
        onlyOwner
    {
        conditions[_reference] = _value;
    }

    function getOwner() external pure override returns (address) {
        return DEFAULT_OWNER;
    }

    function getVault(address _token) external view override returns (address) {
        return vaults[_token];
    }

    function getPremium(
        uint256 _amount,
        uint256 _term,
        uint256 _totalLiquidity,
        uint256 _lockedAmount,
        address _target
    ) external view override returns (uint256) {
        uint256 rate = _fallback(premiumRates, _target);
        uint256 premium = ((_amount * rate) / MAGIC_SCALE_1E6) * _term / YEAR;

        if (_totalLiquidity > 0 && _lockedAmount > 0) {
            uint256 utilization =
                (_lockedAmount * MAGIC_SCALE_1E6) / _totalLiquidity;
            premium += (premium * utilization) / MAGIC_SCALE_1E6;
        }
        return premium;
    }

    function getFeeRate(address _target)
        external
        view
        override
        returns (uint256)
    {
        return _fallback(feeRates, _target);
    }

    function getUpperSlack(address _target)
        external
        view
        override
        returns (uint256)
    {
        return _fallback(upperSlacks, _target);
    }

    function getLowerSlack(address _target)
        external
        view
        override
        returns (uint256)
    {
        return _fallback(lowerSlacks, _target);
    }

    function getLockup(address _target)
        external
        view
        override
        returns (uint256)
    {
        return _fallback(lockups, _target);
    }

    function getWithdrawable(address _target)
        external
        view
        override
        returns (uint256)
    {
        return _fallback(withdrawables, _target);
    }

    function getGrace(address _target)
        external
        view
        override
        returns (uint256)
    {
        return _fallback(graces, _target);
    }

    function getMinDate(address _target)
        external
        view
        override
        returns (uint256)
    {
        return _fallback(minDates, _target);
    }

    function getMaxList(address _target)
        external
        view
        override
        returns (uint256)
    {
        return _fallback(maxLists, _target);
    }

    function getCondition(bytes32 _reference)
        external
        view
        override
        returns (bytes32)
    {
        return conditions[_reference];
    }

    function getPremiumModel(address _target) external view returns (address) {
        address configured = premiumModels[_target];
        return configured == address(0)
            ? premiumModels[address(0)]
            : configured;
    }

    function _fallback(
        mapping(address => uint256) storage values,
        address target
    ) internal view returns (uint256) {
        uint256 configured = values[target];
        return configured == 0 ? values[address(0)] : configured;
    }
}
