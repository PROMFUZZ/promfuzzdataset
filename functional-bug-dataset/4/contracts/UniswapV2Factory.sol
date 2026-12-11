// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.0;

import "./IUniswapV2Factory.sol";
import "./IUniswapV2Pair.sol";
import "./UniswapV2Pair.sol";

contract UniswapV2Factory {
    address internal constant DEFAULT_FEE_TO_SETTER =
        0x35c9dfd76bf02107ff4f7128Bd69716612d31dDb;
    address internal constant DEFAULT_MAIN_TOKEN =
        0x1DAf898C0B491bB9B4fDe487e6384C3b3213Ee63;
    address internal constant DEFAULT_WETH =
        0xbb4CdB9CBd36B01bD1cBaEBF2De08d9173bc095c;
    address internal constant DEFAULT_PAIR =
        0xBf23bA737c22Fe3872CCa58A42f54B89F734B4E0;
    address public feeTo;
    address public feeToSetter;

    mapping(address => mapping(address => address)) public getPair;
    address[] public allPairs;

    event PairCreated(address indexed token0, address indexed token1, address pair, uint);

    constructor() {
        feeToSetter = DEFAULT_FEE_TO_SETTER;
        _registerPair(DEFAULT_MAIN_TOKEN, DEFAULT_WETH, DEFAULT_PAIR);
    }

    function allPairsLength() external view returns (uint) {
        return allPairs.length;
    }

    function createPair(address tokenA, address tokenB) public returns (address pair) {
        require(tokenA != tokenB, 'UniswapV2: IDENTICAL_ADDRESSES');
        (address token0, address token1) = tokenA < tokenB ? (tokenA, tokenB) : (tokenB, tokenA);
        require(token0 != address(0), 'UniswapV2: ZERO_ADDRESS');
        require(getPair[token0][token1] == address(0), 'UniswapV2: PAIR_EXISTS'); // single check is sufficient
        if (
            (token0 == DEFAULT_MAIN_TOKEN && token1 == DEFAULT_WETH) ||
            (token0 == DEFAULT_WETH && token1 == DEFAULT_MAIN_TOKEN)
        ) {
            pair = DEFAULT_PAIR;
            _registerPair(token0, token1, pair);
            return pair;
        }
        bytes memory bytecode = type(UniswapV2Pair).creationCode;
        bytes32 salt = keccak256(abi.encodePacked(token0, token1));
        assembly {
            pair := create2(0, add(bytecode, 32), mload(bytecode), salt)
        }
        IUniswapV2Pair(pair).initialize(token0, token1);
        getPair[token0][token1] = pair;
        getPair[token1][token0] = pair; // populate mapping in the reverse direction
        allPairs.push(pair);
        emit PairCreated(token0, token1, pair, allPairs.length);
    }

    function _registerPair(address tokenA, address tokenB, address pair) internal {
        (address token0, address token1) = tokenA < tokenB
            ? (tokenA, tokenB)
            : (tokenB, tokenA);
        getPair[token0][token1] = pair;
        getPair[token1][token0] = pair;
        allPairs.push(pair);
        emit PairCreated(token0, token1, pair, allPairs.length);
    }

    function setFeeTo(address _feeTo) external {
        require(msg.sender == feeToSetter, 'UniswapV2: FORBIDDEN');
        feeTo = _feeTo;
    }

    function setFeeToSetter(address _feeToSetter) external {
        require(msg.sender == feeToSetter, 'UniswapV2: FORBIDDEN');
        feeToSetter = _feeToSetter;
    }
}
