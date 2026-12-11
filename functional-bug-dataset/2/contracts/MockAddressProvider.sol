// SPDX-License-Identifier: GPL-3.0-or-later
pragma solidity 0.8.9;


library Error {
    string internal constant ADDRESS_WHITELISTED = "address already whitelisted";
    string internal constant ADMIN_ALREADY_SET = "admin has already been set once";
    string internal constant ADDRESS_NOT_WHITELISTED = "address not whitelisted";
    string internal constant ADDRESS_NOT_FOUND = "address not found";
    string internal constant CONTRACT_INITIALIZED = "contract can only be initialized once";
    string internal constant CONTRACT_PAUSED = "contract is paused";
    string internal constant UNAUTHORIZED_PAUSE = "not authorized to pause";
    string internal constant INVALID_AMOUNT = "invalid amount";
    string internal constant INVALID_INDEX = "invalid index";
    string internal constant INVALID_VALUE = "invalid msg.value";
    string internal constant INVALID_SENDER = "invalid msg.sender";
    string internal constant INVALID_TOKEN = "token address does not match pool's LP token address";
    string internal constant INVALID_DECIMALS = "incorrect number of decimals";
    string internal constant INVALID_ARGUMENT = "invalid argument";
    string internal constant INVALID_PARAMETER_VALUE = "invalid parameter value attempted";
    string internal constant INVALID_IMPLEMENTATION = "invalid pool implementation for given coin";
    string internal constant INVALID_POOL_IMPLEMENTATION =
        "invalid pool implementation for given coin";
    string internal constant INVALID_LP_TOKEN_IMPLEMENTATION =
        "invalid LP Token implementation for given coin";
    string internal constant INVALID_VAULT_IMPLEMENTATION =
        "invalid vault implementation for given coin";
    string internal constant INVALID_STAKER_VAULT_IMPLEMENTATION =
        "invalid stakerVault implementation for given coin";
    string internal constant INSUFFICIENT_BALANCE = "insufficient balance";
    string internal constant ADDRESS_ALREADY_SET = "Address is already set";
    string internal constant INSUFFICIENT_STRATEGY_BALANCE = "insufficient strategy balance";
    string internal constant INSUFFICIENT_FUNDS_RECEIVED = "insufficient funds received";
    string internal constant ADDRESS_DOES_NOT_EXIST = "address does not exist";
    string internal constant ADDRESS_FROZEN = "address is frozen";
    string internal constant ROLE_EXISTS = "role already exists";
    string internal constant CANNOT_REVOKE_ROLE = "cannot revoke role";
    string internal constant UNAUTHORIZED_ACCESS = "unauthorized access";
    string internal constant SAME_ADDRESS_NOT_ALLOWED = "same address not allowed";
    string internal constant SELF_TRANSFER_NOT_ALLOWED = "self-transfer not allowed";
    string internal constant ZERO_ADDRESS_NOT_ALLOWED = "zero address not allowed";
    string internal constant ZERO_TRANSFER_NOT_ALLOWED = "zero transfer not allowed";
    string internal constant THRESHOLD_TOO_HIGH = "threshold is too high, must be under 10";
    string internal constant INSUFFICIENT_THRESHOLD = "insufficient threshold";
    string internal constant NO_POSITION_EXISTS = "no position exists";
    string internal constant POSITION_ALREADY_EXISTS = "position already exists";
    string internal constant PROTOCOL_NOT_FOUND = "protocol not found";
    string internal constant TOP_UP_FAILED = "top up failed";
    string internal constant SWAP_PATH_NOT_FOUND = "swap path not found";
    string internal constant UNDERLYING_NOT_SUPPORTED = "underlying token not supported";
    string internal constant NOT_ENOUGH_FUNDS_WITHDRAWN =
        "not enough funds were withdrawn from the pool";
    string internal constant FAILED_TRANSFER = "transfer failed";
    string internal constant FAILED_MINT = "mint failed";
    string internal constant FAILED_REPAY_BORROW = "repay borrow failed";
    string internal constant FAILED_METHOD_CALL = "method call failed";
    string internal constant NOTHING_TO_CLAIM = "there is no claimable balance";
    string internal constant ERC20_BALANCE_EXCEEDED = "ERC20: transfer amount exceeds balance";
    string internal constant INVALID_MINTER =
        "the minter address of the LP token and the pool address do not match";
    string internal constant STAKER_VAULT_EXISTS = "a staker vault already exists for the token";
    string internal constant DEADLINE_NOT_ZERO = "deadline must be 0";
    string internal constant DEADLINE_NOT_SET = "deadline is 0";
    string internal constant DEADLINE_NOT_REACHED = "deadline has not been reached yet";
    string internal constant DELAY_TOO_SHORT = "delay be at least 3 days";
    string internal constant INSUFFICIENT_UPDATE_BALANCE =
        "insufficient funds for updating the position";
    string internal constant SAME_AS_CURRENT = "value must be different to existing value";
    string internal constant NOT_CAPPED = "the pool is not currently capped";
    string internal constant ALREADY_CAPPED = "the pool is already capped";
    string internal constant EXCEEDS_DEPOSIT_CAP = "deposit exceeds deposit cap";
    string internal constant VALUE_TOO_LOW_FOR_GAS = "value too low to cover gas";
    string internal constant NOT_ENOUGH_FUNDS = "not enough funds to withdraw";
    string internal constant ESTIMATED_GAS_TOO_HIGH = "too much ETH will be used for gas";
    string internal constant DEPOSIT_FAILED = "deposit failed";
    string internal constant GAS_TOO_HIGH = "too much ETH used for gas";
    string internal constant GAS_BANK_BALANCE_TOO_LOW = "not enough ETH in gas bank to cover gas";
    string internal constant INVALID_TOKEN_TO_ADD = "Invalid token to add";
    string internal constant INVALID_TOKEN_TO_REMOVE = "token can not be removed";
    string internal constant TIME_DELAY_NOT_EXPIRED = "time delay not expired yet";
    string internal constant UNDERLYING_NOT_WITHDRAWABLE =
        "pool does not support additional underlying coins to be withdrawn";
    string internal constant STRATEGY_SHUT_DOWN = "Strategy is shut down";
    string internal constant STRATEGY_DOES_NOT_EXIST = "Strategy does not exist";
    string internal constant UNSUPPORTED_UNDERLYING = "Underlying not supported";
    string internal constant NO_DEX_SET = "no dex has been set for token";
    string internal constant INVALID_TOKEN_PAIR = "invalid token pair";
    string internal constant TOKEN_NOT_USABLE = "token not usable for the specific action";
    string internal constant ADDRESS_NOT_ACTION = "address is not registered action";
    string internal constant INVALID_SLIPPAGE_TOLERANCE = "Invalid slippage tolerance";
    string internal constant POOL_NOT_PAUSED = "Pool must be paused to withdraw from reserve";
    string internal constant INTERACTION_LIMIT = "Max of one deposit and withdraw per block";
    string internal constant GAUGE_EXISTS = "Gauge already exists";
    string internal constant GAUGE_DOES_NOT_EXIST = "Gauge does not exist";
    string internal constant EXCEEDS_MAX_BOOST = "Not allowed to exceed maximum boost on Convex";
    string internal constant PREPARED_WITHDRAWAL =
        "Cannot relock funds when withdrawal is being prepared";
    string internal constant ASSET_NOT_SUPPORTED = "Asset not supported";
    string internal constant STALE_PRICE = "Price is stale";
    string internal constant NEGATIVE_PRICE = "Price is negative";
    string internal constant NOT_ENOUGH_BKD_STAKED = "Not enough BKD tokens staked";
    string internal constant RESERVE_ACCESS_EXCEEDED = "Reserve access exceeded";
}
interface IPreparable {
    event ConfigPreparedAddress(bytes32 indexed key, address value, uint256 delay);
    event ConfigPreparedNumber(bytes32 indexed key, uint256 value, uint256 delay);
    event ConfigReset(bytes32 indexed key);
    event ConfigUpdatedAddress(bytes32 indexed key, address oldValue, address newValue);
    event ConfigUpdatedNumber(bytes32 indexed key, uint256 oldValue, uint256 newValue);
}
interface IVault {
    function getStrategy() external view returns (address);
}
interface ILiquidityPool is IPreparable {
    function handleLpTokenTransfer(address from, address to, uint256 amount) external;
    function getLpToken() external view returns (address);
    function getVault() external view returns (IVault);
    function staker() external view returns (address);
    function getWithdrawalFeeMeta(address account)
        external
        view
        returns (
            uint64 timeToWait,
            uint64 feeRatio,
            uint64 lastActionTimestamp
        );
}
interface IAddressProvider is IPreparable {
    event StakerVaultListed(address indexed stakerVault);
    event StakerVaultDelisted(address indexed stakerVault);
    event ActionListed(address indexed action);
    event PoolListed(address indexed pool);
    event PoolDelisted(address indexed pool);

    function allPools() external view returns (address[] memory);
    function allActions() external view returns (address[] memory);
    function allStakerVaults() external view returns (address[] memory);
    function addPool(address pool) external returns (bool);
    function removePool(address pool) external returns (bool);
    function getPoolForToken(address token) external view returns (ILiquidityPool);
    function safeGetPoolForToken(address token) external view returns (address);
    function tryGetStakerVault(address token) external view returns (bool, address);
    function getStakerVault(address token) external view returns (address);
    function addStakerVault(address stakerVault) external returns (bool);
    function removeStakerVault(address stakerVault) external returns (bool);
    function isStakerVault(address stakerVault, address token) external view returns (bool);
    function isStakerVaultRegistered(address stakerVault) external view returns (bool);
    function addAction(address action) external returns (bool);
    function isAction(address action) external view returns (bool);
}
interface IRoleManager {
    event RoleGranted(bytes32 indexed role, address indexed account, address indexed sender);
    event RoleRevoked(bytes32 indexed role, address indexed account, address indexed sender);

    function hasRole(bytes32 role, address account) external view returns (bool);
    function hasAnyRole(bytes32 role1, bytes32 role2, address account) external view returns (bool);
    function hasAnyRole(bytes32 role1, bytes32 role2, bytes32 role3, address account) external view returns (bool);
    function grantRole(bytes32 role, address account) external;
    function revokeRole(bytes32 role, address account) external;
}
interface IStakerVault {
    event Staked(address indexed account, uint256 amount);
    event Unstaked(address indexed account, uint256 amount);
    event Transfer(address indexed from, address indexed to, uint256 value);
    event Approval(address indexed owner, address indexed spender, uint256 value);

    function initialize(address token) external;
    function initializeLpGauge(address lpGauge) external returns (bool);
    function stake(uint256 amount) external returns (bool);
    function stakeFor(address account, uint256 amount) external returns (bool);
    function unstake(uint256 amount) external returns (bool);
    function unstakeFor(address src, address dst, uint256 amount) external returns (bool);
    function approve(address spender, uint256 amount) external returns (bool);
    function transfer(address account, uint256 amount) external returns (bool);
    function transferFrom(address src, address dst, uint256 amount) external returns (bool);
    function allowance(address owner, address spender) external view returns (uint256);
    function getToken() external view returns (address);
    function balanceOf(address account) external view returns (uint256);
    function stakedAndActionLockedBalanceOf(address account) external view returns (uint256);
    function actionLockedBalanceOf(address account) external view returns (uint256);
    function increaseActionLockedBalance(address account, uint256 amount) external returns (bool);
    function decreaseActionLockedBalance(address account, uint256 amount) external returns (bool);
    function getStakedByActions() external view returns (uint256);
    function addStrategy(address strategy) external returns (bool);
    function getPoolTotalStaked() external view returns (uint256);
    function prepareLpGauge(address lpGauge) external returns (bool);
    function executeLpGauge() external returns (bool);
    function getLpGauge() external view returns (address);
    function poolCheckpoint() external returns (bool);
    function isStrategy(address user) external view returns (bool);
}
library Roles {
    bytes32 internal constant GOVERNANCE = "governance";
    bytes32 internal constant ADDRESS_PROVIDER = "address_provider";
    bytes32 internal constant POOL_FACTORY = "pool_factory";
    bytes32 internal constant CONTROLLER = "controller";
    bytes32 internal constant MAINTENANCE = "maintenance";
    bytes32 internal constant INFLATION_MANAGER = "inflation_manager";
    bytes32 internal constant POOL = "pool";
    bytes32 internal constant VAULT = "vault";
}
contract MockAddressProvider is IAddressProvider {
    address internal constant DEFAULT_TOKEN = 0x55d398326f99059fF775485246999027B3197955;
    address internal constant DEFAULT_POOL = 0x9A676e781A523b5d0C0e43731313A708CB607508;
    address internal constant DEFAULT_STAKER = 0x8EF508Aca04B32Ff3ba5003177cb18BfA6Cd79dd;
    address internal constant ROLE_MANAGER = 0x959922bE3CAee4b8Cd9a407cc3ac1C251C2007B1;

    mapping(address => address) private _tokenToPool;
    mapping(address => address) private _tokenToStaker;
    mapping(address => address) private _stakerToToken;
    mapping(address => bool) private _actions;
    address[] private _pools;
    address[] private _stakerVaults;
    address[] private _actionList;

    constructor() {
        _tokenToPool[DEFAULT_TOKEN] = DEFAULT_POOL;
        _pools.push(DEFAULT_POOL);
        _tokenToStaker[DEFAULT_TOKEN] = DEFAULT_STAKER;
        _stakerToToken[DEFAULT_STAKER] = DEFAULT_TOKEN;
        _stakerVaults.push(DEFAULT_STAKER);
    }

    modifier onlyController() {
        require(
            IRoleManager(ROLE_MANAGER).hasRole(Roles.CONTROLLER, msg.sender),
            Error.UNAUTHORIZED_ACCESS
        );
        _;
    }

    modifier onlyGovernance() {
        require(
            IRoleManager(ROLE_MANAGER).hasRole(Roles.GOVERNANCE, msg.sender),
            Error.UNAUTHORIZED_ACCESS
        );
        _;
    }

    function addPool(address pool) external override onlyGovernance returns (bool) {
        require(pool != address(0), Error.ZERO_ADDRESS_NOT_ALLOWED);
        address token = ILiquidityPool(pool).getLpToken();
        require(token != address(0), Error.ZERO_ADDRESS_NOT_ALLOWED);
        require(_tokenToPool[token] == address(0), Error.ADDRESS_ALREADY_SET);
        _tokenToPool[token] = pool;
        _pools.push(pool);
        emit PoolListed(pool);
        return true;
    }

    function removePool(address pool) external override onlyController returns (bool) {
        address token = ILiquidityPool(pool).getLpToken();
        if (_tokenToPool[token] != pool) return false;
        delete _tokenToPool[token];
        _removeAddress(_pools, pool);
        emit PoolDelisted(pool);
        return true;
    }

    function getPoolForToken(address token) external view override returns (ILiquidityPool) {
        address pool = _tokenToPool[token];
        require(pool != address(0), Error.ADDRESS_NOT_FOUND);
        return ILiquidityPool(pool);
    }

    function safeGetPoolForToken(address token) external view override returns (address) {
        return _tokenToPool[token];
    }

    function allPools() external view override returns (address[] memory) {
        return _pools;
    }

    function addStakerVault(address stakerVault)
        external
        override
        onlyController
        returns (bool)
    {
        require(stakerVault != address(0), Error.ZERO_ADDRESS_NOT_ALLOWED);
        address token = IStakerVault(stakerVault).getToken();
        require(token != address(0), Error.ZERO_ADDRESS_NOT_ALLOWED);
        require(_tokenToStaker[token] == address(0), Error.STAKER_VAULT_EXISTS);
        _tokenToStaker[token] = stakerVault;
        _stakerToToken[stakerVault] = token;
        _stakerVaults.push(stakerVault);
        emit StakerVaultListed(stakerVault);
        return true;
    }

    function removeStakerVault(address stakerVault)
        external
        override
        onlyController
        returns (bool)
    {
        address token = _stakerToToken[stakerVault];
        if (token == address(0)) return false;
        delete _tokenToStaker[token];
        delete _stakerToToken[stakerVault];
        _removeAddress(_stakerVaults, stakerVault);
        emit StakerVaultDelisted(stakerVault);
        return true;
    }

    function tryGetStakerVault(address token) external view override returns (bool, address) {
        address stakerVault = _tokenToStaker[token];
        return (stakerVault != address(0), stakerVault);
    }

    function getStakerVault(address token) external view override returns (address) {
        address stakerVault = _tokenToStaker[token];
        require(stakerVault != address(0), Error.ADDRESS_NOT_FOUND);
        return stakerVault;
    }

    function isStakerVault(address stakerVault, address token)
        public
        view
        override
        returns (bool)
    {
        return _tokenToStaker[token] == stakerVault;
    }

    function isStakerVaultRegistered(address stakerVault)
        external
        view
        override
        returns (bool)
    {
        return _stakerToToken[stakerVault] != address(0);
    }

    function allStakerVaults() external view override returns (address[] memory) {
        return _stakerVaults;
    }

    function addAction(address action) external override onlyGovernance returns (bool) {
        require(action != address(0), Error.ZERO_ADDRESS_NOT_ALLOWED);
        if (_actions[action]) return false;
        _actions[action] = true;
        _actionList.push(action);
        emit ActionListed(action);
        return true;
    }

    function isAction(address action) external view override returns (bool) {
        return _actions[action];
    }

    function allActions() external view override returns (address[] memory) {
        return _actionList;
    }

    function _removeAddress(address[] storage values, address value) internal {
        for (uint256 i = 0; i < values.length; i++) {
            if (values[i] == value) {
                values[i] = values[values.length - 1];
                values.pop();
                return;
            }
        }
    }
}
