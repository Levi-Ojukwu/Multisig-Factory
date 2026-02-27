// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract MultiSig {

    error NOT_OWNER();
    error INVALID_OWNERS();
    error INVALID_REQUIRED_CONFIRMATION();
    error DUPLICATE_OWNER();
    error INVALID_OWNER_ADDRESS();
    error TRANSACTION_ALREADY_EXECUTED();
    error ALREADY_CONFIRMED();
    error NOT_ENOUGH_CONFIRMATIONS();
    error ZERO_ADDRESS_DETECTED();
    error NO_ZERO_AMOUNT();

    address[] public owners;
    uint public required;

    struct Transaction {
        address to;
        uint amount;
        bool executed;
        uint confirmations;
    }

    Transaction[] public transactions;

    mapping(address => bool) public isOwner;
    mapping(uint => mapping(address => bool)) public confirmed;

    event TransactionSubmitted(uint indexed txId, address indexed to, uint amount);
    event TransactionConfirmed(uint indexed txId, address indexed owner);
    event TransactionExecuted(uint indexed txId);
    event TransactionExecutionFailed(uint indexed txId, string reason);


    constructor(address[] memory _owners, uint _required) {

        if (_owners.length == 0) revert INVALID_OWNERS();
        if (_required == 0 || _required > _owners.length)
            revert INVALID_REQUIRED_CONFIRMATION();

        for (uint i = 0; i < _owners.length; i++) {
            address owner = _owners[i];

            if (owner == address(0)) revert INVALID_OWNER_ADDRESS();
            if (isOwner[owner]) revert DUPLICATE_OWNER();

            isOwner[owner] = true;
            owners.push(owner);
        }

        required = _required;
    }

    function submitTransaction(address _to, uint _amount) public {

        if (_to == address(0)) revert ZERO_ADDRESS_DETECTED();

        if (_amount == 0) revert NO_ZERO_AMOUNT();

        if (!isOwner[msg.sender]) revert NOT_OWNER();

        transactions.push(
            Transaction({
                to: _to,
                amount: _amount,
                executed: false,
                confirmations: 0
            })
        );
    }

    function confirmTransaction(uint _txId) public {

        if (!isOwner[msg.sender]) revert NOT_OWNER();

        Transaction storage txn = transactions[_txId];

        if (txn.executed) revert TRANSACTION_ALREADY_EXECUTED();
        if (confirmed[_txId][msg.sender]) revert ALREADY_CONFIRMED();

        txn.confirmations += 1;
        confirmed[_txId][msg.sender] = true;
    }

    function executeTransaction(uint _txId) public {

        if (!isOwner[msg.sender]) revert NOT_OWNER();

        Transaction storage txn = transactions[_txId];

        if (txn.executed) revert TRANSACTION_ALREADY_EXECUTED();
        if (txn.confirmations < required)
            revert NOT_ENOUGH_CONFIRMATIONS();

        txn.executed = true;

        payable(txn.to).transfer(txn.amount);
    }

    function getTransactionCount() public view returns (uint) {
        return transactions.length;
    }

    receive() external payable {}
    fallback() external payable {}
}