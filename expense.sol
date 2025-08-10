//SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

contract tracker {
    address public owner;
    uint public totalReceive;
    uint public totalSpent;

    event EtherAdded(address indexed from, uint amount);
    event ExpenseAdded(uint id, address recipient, uint amount);

    constructor() {
        owner = msg.sender;
    }

    struct Expense {
         uint id;
         address payable recipient;
         uint amount;
         string description;
         uint timeStamp;
         string hashBill;
    }

    Expense[] public expenses;
    uint public expenseCount;

    modifier onlyOwner() {
        require(msg.sender == owner, "You are not admin");
        _;
    }

    // receiving money
    function addEther() public payable {
        totalReceive += msg.value;
        emit EtherAdded(msg.sender, msg.value);
    }

    // expense
    function addExpense(
        address payable _to,
        uint _amount,
        string memory _info,
        uint _time,
        string memory _bill
    ) public onlyOwner {
           require(address(this).balance >= _amount, "Not enough Funds");
           _to.transfer(_amount);

           //record expense
           expenses.push(Expense({
              id: expenseCount,
              recipient: _to,
              amount: _amount,
              description: _info,
              timeStamp: _time,
              hashBill: _bill
           }));

           totalSpent += _amount;
           expenseCount++;
           emit ExpenseAdded(expenses.length - 1, _to, _amount);
    }

    // checking total balance
    function totalBalance() public view returns(uint) {
           return address(this).balance;
    }

    // View individual expense by index
    function getExpense(uint _id) public view returns (
        address recipient,
        uint amount,
        string memory description,
        uint timestamp,
        string memory billHash
    ) {
        Expense memory e = expenses[_id];
        return (
            e.recipient,
            e.amount,
            e.description,
            e.timeStamp,
            e.hashBill
        );
    }

    //Total number of expense
    function getTotalExpenses() public view returns(uint) {
           return expenses.length;
    }
}