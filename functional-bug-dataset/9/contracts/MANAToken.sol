pragma solidity ^0.4.25;

import "./BasicToken.sol";
import "./BurnableToken.sol";
import "./ERC20.sol";
import "./ERC20Basic.sol";
import "./MintableToken.sol";
import "./Ownable.sol";
import "./Pausable.sol";
import "./PausableToken.sol";
import "./SafeMath.sol";
import "./StandardToken.sol";

contract MANAToken is BurnableToken, PausableToken, MintableToken {

    string public constant symbol = "MANA";

    string public constant name = "Decentraland MANA";

    uint8 public constant decimals = 18;

    function burn(uint256 _value) whenNotPaused public {
        super.burn(_value);
    }
}
