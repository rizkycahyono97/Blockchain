// SPDX-License-Identifier: SEE LICENSE IN LICENSE
pragma solidity ^0.8.24;

contract MyToken {
    string public name = "My Token";
    string public symbol = "MTK";

    // token state
    uint256 private _totalSupply;

    mapping(address => uint256) private _balances;

    error InvalidAddress();

    // Event
    event Transfer(address indexed from, address indexed to, uint256 value);

    constructor(uint256 initialSupply) {
        _mint(msg.sender, initialSupply);
    }

    function balanceOf(address account) public view returns (uint256) {
        return _balances[account];
    }

    /**
     * @param account address user
     * @param value  jumlah token
     */
    function _mint(address account, uint256 value) internal {
        if (account == address(0)) {
            revert InvalidAddress();
        }

        _totalSupply += value;
        _balances[account] += value;

        emit Transfer(address(0), account, value);
    }
}
