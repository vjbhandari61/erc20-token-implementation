// SPDX-License-Identifier: UNLICENSED
pragma solidity 0.8.28;

/** @title ERC20 token contract standard
    @author vjbhandari61
    @notice Most protocols make use of Openzeppelin Smart Contract standards.
*/
contract ERC20 {
    // type declarations
    /// @dev `using math for uint256`

    // state variables
    string private _name;
    string private _symbol;
    uint256 private _totalSupply;

    mapping(address => uint256) private _balances;
    mapping(address => mapping(address => uint256)) private _allowances;

    // events
    event TokenCreated(string name, string symbol);
    event Transfer(address from, address to, uint256 amount);
    event Approve(address owner, address spender, uint256 amount); 

    // errors
    error InvalidAddress(address);
    error UnauthorizedAction();
    error AmountExceedsBalance(address, uint256, uint256);
    error InsufficientAllowance(address, uint256, uint256);

    // modifier 
    /// @notice nothing here for this contract's implementation 

    /**
    * @dev Sets the values for _name and _symbol.
    *
    * Both values are immutable: they can only be set once during construction.
    */
    constructor(
        string memory name_,
        string memory symbol_
    ) {
        _name = name_;
        _symbol = symbol_;

        emit TokenCreated(_name, _symbol);
    }

    /**
    * @dev Mint the specified number of tokens for the _to address
    * @param to The tokens will be minted on this address
    * @param amount The amount of tokens to be minted.
    */
    function mint(address to, uint256 amount) external {
        _mint(to, amount);
    }

    /**
    * @dev Burn the specified number of tokens from the from address.
    * @param from The tokens will be burned from this address
    * @param amount The amount of tokens to be burnt.
    */
    function burn(address from, uint256 amount) external {
        
        _burn(from, amount);

    }

    /**
    * @dev Gets the name of the ERC20 token.
    */
    function name() public view returns (string memory) {
        return _name;
    }

    /**
    * @dev Gets the symbol of the ERC20 token.
    */
    function symbol() public view returns (string memory) {
        return _symbol;
    }

    /**
    * @dev Gets the decimals of the ERC20 token.
    */
    function decimals() public pure virtual returns (uint256) {
        return 18;
    }

    /**
    * @dev Gets the totalSupply of the ERC20 token.
    * @notice This is the maximum number of an individual ERC20 Token that can be issued in the blockchain.
    */
    function totalSupply() public view returns (uint256) {
        return _totalSupply;
    }

    /**
    * @dev Gets the balance of _account for this ERC20 token.
    */
    function balanceOf(address account) public view returns (uint256) {
        return _balances[account];
    }

    /**
    * @dev Gets the number of tokens allowed for spending by the _owner to the _spender.
    */
    function allowance(address _owner, address _spender) public view returns (uint256) {
        return _allowances[_owner][_spender];
    }

    /**
    * @dev Transfer the specified amount of tokens from owner's account to the _to account.
    * @param to The address to transfer tokens to.
    * @param amount The amount of tokens to be transferred
    */
    function transfer(address to, uint256 amount) public returns (bool) {
        address owner = msg.sender;
        _transfer(owner, to, amount);
        return true;
    }

    /**
    * @dev Another implementation of transfer, manages transfers from specific account to another.
    * @param from The address to transfer tokens from.
    * @param to The address to transfer tokens to.
    * @param amount The amount of tokens to be transferred.
    */
    function transferFrom(address from, address to, uint256 amount) public returns (bool) {
        address spender = msg.sender;
        _spendAllowance(from, spender, amount);
        _transfer(from, to, amount);
        return true;
    }

    /**
    * @dev Approval Function to approve the spending of tokens by the owner to spender for said amount of tokens.
    * @param spender The address that will be allowed to spend the given amount of tokens
    * @param amount The amount of tokens to be allowed for spending by the spender
    */
    function approve(address spender, uint256 amount) public returns (bool) {
        address owner = msg.sender;
        _approve(owner, spender, amount);
        return true;
    } 

    /**
    * @dev Update the token balances of the user and the totalSupply.
    */
    function _update(address _from, address _to, uint256 amt) internal {
        if(_from == address(0)) {
            _totalSupply += amt;
        } else {
            uint256 fromBalance = _balances[_from];
            if( fromBalance < amt ) {
                revert AmountExceedsBalance(_from, fromBalance, amt);
            }
            unchecked {
                _balances[_from] = fromBalance - amt;
            }
        }

        if(_to == address(0)) {
            unchecked {
                _totalSupply -= amt;
            }
        } else {
            unchecked {
                _balances[_to] += amt;
            }
        }

        emit Transfer(_from, _to, amt);
    }

    /**
    * @dev Mint the specified number of tokens for the _to address
    * @param _to The tokens will be minted on this address
    * @param _amt The amount of tokens to be minted.
    */
    function _mint(address _to, uint256 _amt) internal {
        if (_to == address(0)) {
            revert InvalidAddress(_to);
        }
        _update(address(0), _to, _amt);
    }

    /**
    * @dev Burn the specified number of tokens from the _from address
    * @param _from The tokens will be burned from this address
    * @param _amt The amount of tokens to be burnt.
    */
    function _burn(address _from, uint256 _amt) internal {
        if (_from == address(0)) {
            revert InvalidAddress(_from);
        }
        if(_from != msg.sender) {
            revert UnauthorizedAction();
        }
        _update(_from, address(0), _amt);
    }

    /**
    * @dev Transfer the specified number of tokens from the _from address to _to address.
    * @param _from The tokens will be transferred from this address.
    * @param _to The tokens will be transferred to this address
    * @param _amt The amount of tokens to be transferred.
    */
    function _transfer(address _from, address _to, uint256 _amt) internal {
        if(_from == address(0)) {
            revert InvalidAddress(_from);
        }
        if (_to == address(0)) {
            revert InvalidAddress(_to);
        }
        _update(_from, _to, _amt);
    }

    /**
    * @dev Approve the spending of specified number of tokens by the _owner to the _spender.
    * @param _owner The holder of the tokens
    * @param _spender The account that will be allowed to spend the tokens
    * @param _amt The amount of tokens to be burnt.
    */
    function _approve(address _owner, address _spender, uint256 _amt) internal {
        _approve(_owner, _spender, _amt, true);
    }


    /**
    * @dev Approve the specified number of tokens to the spender
    * @param _owner The holder of the tokens
    * @param _spender The tokens will be spent by this address
    * @param _amt The amount of tokens to be burnt.
    * @param emitEvent Flag to check if Approve event should be emitted or not.
    */
    function _approve(address _owner, address _spender, uint256 _amt, bool emitEvent) internal {
        if(_owner == address(0)) {
            revert InvalidAddress(_owner);
        } 
        if(_spender == address(0)) {
            revert InvalidAddress(_spender);
        }
        _allowances[_owner][_spender] = _amt;
        if(emitEvent) {
            emit Approve(_owner, _spender, _amt);
        }
    }

    function _spendAllowance(address _owner, address _spender, uint256 _amt) internal {
        uint256 currentAllowance = allowance(_owner, _spender);
        if (currentAllowance < type(uint256).max) {
            if(currentAllowance < _amt) {
                revert InsufficientAllowance(_spender, currentAllowance, _amt);
            }
            unchecked {
                _approve(_owner, _spender, currentAllowance - _amt, false);
            }
        }
    }

}
