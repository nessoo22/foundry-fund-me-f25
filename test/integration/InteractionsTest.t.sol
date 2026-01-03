//SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;
import {Test, console} from "forge-std/Test.sol";
import {FundMe} from "../../src/FundMe.sol";
import {DeployFundMe} from "../../script/DeployFundMe.s.sol";
import {FundFundMe, WithdrawFundMe} from "../../src/Interactions.s.sol";

contract InteractionsTest is Test {
    FundMe fundMe; //fundMe variable of type FundMe
    address USER = makeAddr("user"); //creating a dummy(FAKE) address named user to be used in testing testFundUpdatesFundedDataStructure
    uint256 constant SEND_VALUE = 0.1 ether;
    uint256 constant STARTING_BALANCE = 10 ether;
    uint256 constant GAS_PRICE = 1; //1 gwei

    function setUp() external {
        DeployFundMe deploy = new DeployFundMe();
        fundMe = deploy.run();
        vm.deal(USER, STARTING_BALANCE); //giving 10 ether to the dummy(FAKE) address named user
    }

    function testUserCanFundInteractions() public {
        FundFundMe fundFundme = new FundFundMe();
        fundFundme.fundFundMe(address(fundMe));

        WithdrawFundMe withdrawFundme = new WithdrawFundMe();
        withdrawFundme.withdrawFundMe(address(fundMe));

        assert(address(fundMe).balance == 0);
    }
}
