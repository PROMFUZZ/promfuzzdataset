// SPDX-License-Identifier: GPL-3.0
pragma solidity 0.8.7;

import "./MockRegistry.sol";

interface IVault {
    function addValueBatch(
        uint256 _amount,
        address _from,
        address[2] memory _beneficiaries,
        uint256[2] memory _shares
    ) external returns (uint256[2] memory _allocations);

    function addValue(
        uint256 _amount,
        address _from,
        address _attribution
    ) external returns (uint256 _attributions);

    function withdrawValue(uint256 _amount, address _to)
        external
        returns (uint256 _attributions);

    function transferValue(uint256 _amount, address _destination)
        external
        returns (uint256 _attributions);

    function withdrawAttribution(uint256 _attribution, address _to)
        external
        returns (uint256 _retVal);

    function withdrawAllAttribution(address _to)
        external
        returns (uint256 _retVal);

    function transferAttribution(uint256 _amount, address _destination)
        external;

    function attributionOf(address _target) external view returns (uint256);

    function underlyingValue(address _target) external view returns (uint256);

    function attributionValue(uint256 _attribution)
        external
        view
        returns (uint256);

    function utilize() external returns (uint256 _amount);

    function token() external returns (address);

    function borrowValue(uint256 _amount, address _to) external;

    /*
    function borrowAndTransfer(uint256 _amount, address _to)
        external
        returns (uint256 _attributions);
    */

    function offsetDebt(uint256 _amount, address _target)
        external
        returns (uint256 _attributions);

    function repayDebt(uint256 _amount, address _target) external;

    function debts(address _debtor) external view returns (uint256);

    function transferDebt(uint256 _amount) external;

    //onlyOwner
    function withdrawRedundant(address _token, address _to) external;

    function setController(address _controller) external;

    function setKeeper(address _keeper) external;
}
contract MockVault is IVault {
    uint256 public constant MAGIC_SCALE_1E6 = 1e6;

    address public constant DEFAULT_TOKEN = 0x55d398326f99059fF775485246999027B3197955;
    address public constant DEFAULT_REGISTRY = 0x959922bE3CAee4b8Cd9a407cc3ac1C251C2007B1;
    address public constant DEFAULT_OWNER = 0x8EF508Aca04B32Ff3ba5003177cb18BfA6Cd79dd;

    mapping(address => uint256) public override debts;
    mapping(address => uint256) public attributions;

    uint256 public balance;
    uint256 public utilizedBalance;
    uint256 public totalAttributions;
    uint256 public totalDebt;

    address public controller;
    address public keeper;

    modifier onlyOwner() {
        require(msg.sender == DEFAULT_OWNER, "ERROR_NOT_OWNER");
        _;
    }

    modifier onlyMarket() {
        require(
            IRegistry(DEFAULT_REGISTRY).isListed(msg.sender),
            "ERROR_ONLY_MARKET"
        );
        _;
    }

    function addValueBatch(
        uint256 _amount,
        address,
        address[2] memory _beneficiaries,
        uint256[2] memory _shares
    ) external override onlyMarket returns (uint256[2] memory _allocations) {
        require(
            _shares[0] + _shares[1] == MAGIC_SCALE_1E6,
            "ERROR_INCORRECT_SHARE"
        );

        uint256 minted = _mintedAttribution(_amount);
        balance += _amount;
        totalAttributions += minted;

        _allocations[0] = (minted * _shares[0]) / MAGIC_SCALE_1E6;
        _allocations[1] = minted - _allocations[0];
        attributions[_beneficiaries[0]] += _allocations[0];
        attributions[_beneficiaries[1]] += _allocations[1];
    }

    function addValue(
        uint256 _amount,
        address,
        address _beneficiary
    ) external override onlyMarket returns (uint256 minted) {
        require(_beneficiary != address(0), "ERROR_ZERO_ADDRESS");

        minted = _mintedAttribution(_amount);
        balance += _amount;
        totalAttributions += minted;
        attributions[_beneficiary] += minted;
    }

    function withdrawValue(uint256 _amount, address)
        external
        override
        returns (uint256 burned)
    {
        require(_amount > 0, "ERROR_ZERO_AMOUNT");
        require(
            underlyingValue(msg.sender) >= _amount,
            "ERROR_INSUFFICIENT_VALUE"
        );
        require(available() >= _amount, "ERROR_INSUFFICIENT_LIQUIDITY");

        burned = (_amount * totalAttributions) / valueAll();
        require(burned > 0, "ERROR_ZERO_ATTRIBUTION");

        attributions[msg.sender] -= burned;
        totalAttributions -= burned;
        balance -= _amount;
    }

    function transferValue(uint256 _amount, address _destination)
        external
        override
        returns (uint256 moved)
    {
        require(_destination != address(0), "ERROR_ZERO_ADDRESS");
        require(
            underlyingValue(msg.sender) >= _amount,
            "ERROR_INSUFFICIENT_VALUE"
        );

        moved = (_amount * totalAttributions) / valueAll();
        require(moved > 0, "ERROR_ZERO_ATTRIBUTION");
        attributions[msg.sender] -= moved;
        attributions[_destination] += moved;
    }

    function withdrawAttribution(uint256 _attribution, address)
        external
        override
        returns (uint256 withdrawn)
    {
        return _withdrawAttribution(msg.sender, _attribution);
    }

    function withdrawAllAttribution(address)
        external
        override
        returns (uint256 withdrawn)
    {
        return _withdrawAttribution(msg.sender, attributions[msg.sender]);
    }

    function transferAttribution(uint256 _amount, address _destination)
        external
        override
    {
        require(_destination != address(0), "ERROR_ZERO_ADDRESS");
        require(_amount > 0, "ERROR_ZERO_AMOUNT");
        require(
            attributions[msg.sender] >= _amount,
            "ERROR_INSUFFICIENT_ATTRIBUTION"
        );

        attributions[msg.sender] -= _amount;
        attributions[_destination] += _amount;
    }

    function attributionOf(address _target)
        external
        view
        override
        returns (uint256)
    {
        return attributions[_target];
    }

    function underlyingValue(address _target)
        public
        view
        override
        returns (uint256)
    {
        if (totalAttributions == 0 || attributions[_target] == 0) {
            return 0;
        }
        return (valueAll() * attributions[_target]) / totalAttributions;
    }

    function attributionValue(uint256 _attribution)
        external
        view
        override
        returns (uint256)
    {
        if (totalAttributions == 0 || _attribution == 0) {
            return 0;
        }
        return (_attribution * valueAll()) / totalAttributions;
    }

    function utilize() external override returns (uint256 amount) {
        if (keeper != address(0)) {
            require(msg.sender == keeper, "ERROR_NOT_KEEPER");
        }
        amount = available();
        balance -= amount;
        utilizedBalance += amount;
    }

    function token() external pure override returns (address) {
        return DEFAULT_TOKEN;
    }

    function borrowValue(uint256 _amount, address)
        external
        override
        onlyMarket
    {
        require(_amount <= available(), "ERROR_INSUFFICIENT_LIQUIDITY");
        debts[msg.sender] += _amount;
        totalDebt += _amount;
    }

    function offsetDebt(uint256 _amount, address _target)
        external
        override
        returns (uint256 burned)
    {
        require(_amount <= debts[_target], "ERROR_EXCEEDS_DEBT");
        require(
            underlyingValue(msg.sender) >= _amount,
            "ERROR_INSUFFICIENT_VALUE"
        );

        burned = (_amount * totalAttributions) / valueAll();
        attributions[msg.sender] -= burned;
        totalAttributions -= burned;
        balance -= _amount;
        debts[_target] -= _amount;
        totalDebt -= _amount;
    }

    function repayDebt(uint256 _amount, address _target) external override {
        uint256 repaid = _amount > debts[_target] ? debts[_target] : _amount;
        debts[_target] -= repaid;
        totalDebt -= repaid;
    }

    function transferDebt(uint256 _amount) external override onlyMarket {
        require(_amount <= debts[msg.sender], "ERROR_EXCEEDS_DEBT");
        debts[msg.sender] -= _amount;
        debts[address(0)] += _amount;
    }

    function withdrawRedundant(address, address) external override onlyOwner {}

    function setController(address _controller) external override onlyOwner {
        controller = _controller;
    }

    function setKeeper(address _keeper) external override onlyOwner {
        keeper = _keeper;
    }

    function valueAll() public view returns (uint256) {
        return balance + utilizedBalance;
    }

    function available() public view returns (uint256) {
        if (balance <= totalDebt) {
            return 0;
        }
        return balance - totalDebt;
    }

    function _mintedAttribution(uint256 _amount)
        internal
        view
        returns (uint256)
    {
        if (totalAttributions == 0) {
            return _amount;
        }
        uint256 poolValue = valueAll();
        require(poolValue > 0, "ERROR_ZERO_POOL_VALUE");
        return (_amount * totalAttributions) / poolValue;
    }

    function _withdrawAttribution(address _account, uint256 _attribution)
        internal
        returns (uint256 withdrawn)
    {
        require(_attribution > 0, "ERROR_ZERO_ATTRIBUTION");
        require(
            attributions[_account] >= _attribution,
            "ERROR_INSUFFICIENT_ATTRIBUTION"
        );

        withdrawn = (_attribution * valueAll()) / totalAttributions;
        require(withdrawn <= available(), "ERROR_INSUFFICIENT_LIQUIDITY");

        attributions[_account] -= _attribution;
        totalAttributions -= _attribution;
        balance -= withdrawn;
    }
}
