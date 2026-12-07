// SPDX-License-Identifier: SEE LICENSE IN LICENSE
pragma solidity ^0.8.24;

contract MyToken {
    string public name = "My Token";
    string public symbol = "MTK";

    // token state
    uint256 private _totalSupply;

    mapping(address => uint256) private _balances;

    error InvalidAddress();
    error InsufficientBalance();

    // Event
    event Transfer(address indexed from, address indexed to, uint256 value);

    constructor(uint256 initialSupply) {
        _mint(msg.sender, initialSupply);
    }

    function totalSupply() external view returns (uint256) {
        return _totalSupply;
    }

    /**
     * @dev mengembalikan jumlah token yang dimiliki
     */
    function balanceOf(address account) external view returns (uint256) {
        return _balances[account];
    }

    /**
     * @dev memindahkan 'value/amount' dari caller ke penerima
     */
    function transfer(address to, uint256 value) external returns (bool) {
        _transfer(msg.sender, to, value);

        return true;
    }

    /**
     * @param from adress yang mengirimkan value
     * @param to  address yang menerima value
     * @param value token
     *
     * @dev mengurangi dan menambahkan value di masing2 address
     */
    function _transfer(address from, address to, uint256 value) internal {
        if (from == address(0) || to == address(0)) {
            revert InvalidAddress();
        }

        if (_balances[from] < value) {
            revert InsufficientBalance();
        }

        _balances[from] -= value;
        _balances[to] += value;

        emit Transfer(from, to, value);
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
