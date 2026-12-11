pragma solidity 0.8.0;

import "./AccessControl.sol";
import "./Context.sol";
import "./ERC165.sol";
import "./ERC20.sol";
import "./ERC20Burnable.sol";
import "./IAccessControl.sol";
import "./IERC165.sol";
import "./IERC20.sol";
import "./IERC20Metadata.sol";
import "./Strings.sol";

// Sources flattened with hardhat v2.6.1 https://hardhat.org

// File @openzeppelin/contracts/token/ERC20/IERC20.sol@v4.2.0

/**
 * @dev Interface of the ERC20 standard as defined in the EIP.
 */

contract IbcToken is ERC20Burnable, AccessControl {
    bytes32 public constant MINTER_ROLE = keccak256("MINTER_ROLE");

    /**
     * @dev Number of decimals this token uses
     */
    uint8 private _decimals;

    /**
     * @dev The Cosmos denom of this token
     */
    string public cosmosDenom;

    constructor(
        string memory _name,
        string memory _symbol,
        uint8 _tokenDecimals,
        string memory _cosmosDenom
    ) ERC20(_name, _symbol) {
        _decimals = _tokenDecimals;
        cosmosDenom = _cosmosDenom;
        _setupRole(DEFAULT_ADMIN_ROLE, msg.sender);
    }

    /**
     * @notice If sender is a Minter, mints `amount` to `user`
     * @param user Address of the recipient
     * @param amount How much should be minted
     * @return true if the operation succeeds
     */
    function mint(address user, uint256 amount)
        external
        onlyRole(MINTER_ROLE)
        returns (bool)
    {
        _mint(user, amount);
        return true;
    }

    /**
     * @notice Number of decimals this token has
     */
    function decimals() public view override returns (uint8) {
        return _decimals;
    }

    /**
     * @notice Sets the cosmosDenom
     * @param denom The new cosmos denom
     * @return true if the operation succeeds
     */
    function setDenom(string calldata denom)
        external
        onlyRole(DEFAULT_ADMIN_ROLE)
        returns (bool)
    {
        cosmosDenom = denom;
        return true;
    }
}
