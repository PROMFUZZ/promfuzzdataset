// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.0;

import "./MockController.sol";

contract TkA is IERC20 {
  string public name;
  string public symbol;
  uint public decimals;

  mapping(address => uint) private balances;
  mapping(address => mapping(address => uint)) private allowances;
  uint private _totalSupply;

  constructor() {
    name = "TokenA";
    symbol = "TKA";
    decimals = 18;
  }

  function totalSupply() external view override returns (uint) {
    return _totalSupply;
  }

  function balanceOf(address account) external view override returns (uint) {
    return balances[account];
  }

  function transfer(address recipient, uint amount) external override returns (bool) {
    require(balances[msg.sender] >= amount, "TokenA: insufficient balance");
    balances[msg.sender] -= amount;
    balances[recipient] += amount;
    emit Transfer(msg.sender, recipient, amount);
    return true;
  }

  function allowance(address owner, address spender) external view override returns (uint) {
    return allowances[owner][spender];
  }

  function approve(address spender, uint amount) external override returns (bool) {
    allowances[msg.sender][spender] = amount;
    emit Approval(msg.sender, spender, amount);
    return true;
  }

  function mint(address account, uint amount) external override {
    balances[account] += amount;
    _totalSupply += amount;
    emit Transfer(address(0), account, amount);
  }

  function burn(address account, uint amount) external override {
    require(balances[account] >= amount, "TokenA: insufficient balance");
    balances[account] -= amount;
    _totalSupply -= amount;
    emit Transfer(account, address(0), amount);
  }

  function transferFrom(address sender, address recipient, uint amount) external override returns (bool) {
    require(balances[sender] >= amount, "TokenA: insufficient balance");
    require(allowances[sender][msg.sender] >= amount, "TokenA: insufficient allowance");
    balances[sender] -= amount;
    balances[recipient] += amount;
    allowances[sender][msg.sender] -= amount;
    emit Transfer(sender, recipient, amount);
    return true;
  }
}
