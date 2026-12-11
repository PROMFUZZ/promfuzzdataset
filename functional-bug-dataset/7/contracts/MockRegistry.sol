// SPDX-License-Identifier: GPL-3.0
pragma solidity 0.8.7;


interface IRegistry {
    function isListed(address _market) external view returns (bool);

    function getCDS(address _address) external view returns (address);

    function confirmExistence(address _template, address _target)
        external
        view
        returns (bool);

    //onlyOwner
    function setFactory(address _factory) external;

    function supportMarket(address _market) external;

    function setExistence(address _template, address _target) external;

    function setCDS(address _address, address _cds) external;
}
contract MockRegistry is IRegistry {
    address public constant DEFAULT_OWNER = 0x8EF508Aca04B32Ff3ba5003177cb18BfA6Cd79dd;

    address public factory;

    mapping(address => bool) private markets;
    mapping(address => mapping(address => bool)) private existence;
    mapping(address => address) private cds;
    address[] private allMarkets;

    modifier onlyOwner() {
        require(msg.sender == DEFAULT_OWNER, "ERROR_NOT_OWNER");
        _;
    }

    modifier onlyRegistrar() {
        require(
            msg.sender == DEFAULT_OWNER || msg.sender == factory,
            "ERROR_UNAUTHORIZED_CALLER"
        );
        _;
    }

    constructor() {
    }

    function isListed(address _market)
        external
        view
        override
        returns (bool)
    {
        return markets[_market];
    }

    function getCDS(address _target)
        external
        view
        override
        returns (address)
    {
        address configured = cds[_target];
        return configured == address(0) ? cds[address(0)] : configured;
    }

    function confirmExistence(address _template, address _target)
        external
        view
        override
        returns (bool)
    {
        return existence[_template][_target];
    }

    function setFactory(address _factory)
        external
        override
        onlyOwner
    {
        require(_factory != address(0), "ERROR_ZERO_ADDRESS");
        factory = _factory;
    }

    function supportMarket(address _market)
        external
        override
        onlyRegistrar
    {
        require(_market != address(0), "ERROR_ZERO_ADDRESS");
        require(!markets[_market], "ERROR_ALREADY_REGISTERED");
        markets[_market] = true;
        allMarkets.push(_market);
    }

    function setExistence(address _template, address _target)
        external
        override
        onlyRegistrar
    {
        existence[_template][_target] = true;
    }

    function setCDS(address _target, address _cds)
        external
        override
        onlyOwner
    {
        require(_cds != address(0), "ERROR_ZERO_ADDRESS");
        cds[_target] = _cds;
    }

    function getAllMarkets() external view returns (address[] memory) {
        return allMarkets;
    }
}
