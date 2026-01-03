//SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;
import {Test, console} from "forge-std/Test.sol";
import {FundMe} from "../../src/FundMe.sol";
import {DeployFundMe} from "../../script/DeployFundMe.s.sol";

contract FundMeTest is Test {
    FundMe fundMe; //fundMe variable of type FundMe
    address USER = makeAddr("user"); //creating a dummy(FAKE) address named user to be used in testing testFundUpdatesFundedDataStructure
    uint256 constant SEND_VALUE = 0.1 ether;
    uint256 constant STARTING_BALANCE = 10 ether;
    uint256 constant GAS_PRICE = 1; //1 gwei

    //Deploy FundMe contract inside test folder
    function setUp() external {
        // fundMe = new FundMe(0x694AA1769357215DE4FAC081bf1f309aDC325306); //fundMe variable of type FundMe is newly created contract FundMe
        DeployFundMe deployFundMe = new DeployFundMe();
        fundMe = deployFundMe.run();
        vm.deal(USER, STARTING_BALANCE); //giving 10 ether to the dummy(FAKE) address named user
    }

    function testMinimumDollarIsFive() public {
        assertEq(fundMe.MINIMUM_USD(), 5e18);
    }

    function testOwnerIsMsgSender() public {
        // console.log(msg.sender);
        // console.log(address(this));
        // console.log(fundMe.i_owner());
        assertEq(fundMe.getOwner(), msg.sender);
    }

    function testPriceFeedVersionIsAccurate() public {
        uint256 version = fundMe.getVersion();
        assertEq(version, 4);
    }

    function testFundFailsWithoutEnoughETH() public {
        vm.expectRevert(); //expecting revert
        fundMe.fund(); //calling fund function without sending any ETH
    }

    function testFundUpdatesFundedDataStructure() public {
        vm.prank(USER); //pretending that the next tx will be sent by address(USER) (FAKE ADDRESS CREATED ABOVE)
        fundMe.fund{value: SEND_VALUE}(); //funding with 1 ETH
        uint256 amountFunded = fundMe.getAddressTomAmountFunded(USER); //getting the amount funded by address(USER)
        assertEq(amountFunded, SEND_VALUE); //checking if the amount funded is equal to 1 ETH
    }

    function testAddsFunderToArrayOfFunders() public {
        vm.startPrank(USER);
        fundMe.fund{value: SEND_VALUE}();
        vm.stopPrank();
        address funder = fundMe.getFunder(0);
        assertEq(funder, USER);
    }

    modifier funded() {
        vm.prank(USER);
        fundMe.fund{value: SEND_VALUE}();
        _;
    }

    //To test non-owner can not withdraw
    function testOnlyOwnerCanWithdraw() public funded {
        vm.prank(USER);
        vm.expectRevert(); // we expect a revert here since USER is not the owner
        fundMe.withdraw();
    }

    // to test withdraw with actual owner
    function testWithDrawWithASingleFunder() public funded {
        //arrange
        uint256 startingOwnerBalance = fundMe.getOwner().balance;
        uint256 startingFundMeBalance = address(fundMe).balance;
        //act
        uint256 gasStart = gasleft(); // 1000
        vm.txGasPrice(GAS_PRICE);
        vm.prank(fundMe.getOwner()); // cost 200 gas
        fundMe.withdraw(); // should cost gas
        uint256 gasEnd = gasleft(); // 800
        uint256 gasUsed = (gasStart - gasEnd) * tx.gasprice; // (1000 - 800) * 1 gwei = 200 gwei
        console.log("Gas used for withdraw with single funder:", gasUsed);

        //assert
        uint256 endingOwnerBalance = fundMe.getOwner().balance;
        uint256 endingFundMeBalance = address(fundMe).balance;
        assertEq(endingFundMeBalance, 0);
        assertEq(
            startingOwnerBalance + startingFundMeBalance,
            endingOwnerBalance
        );
    }

    // to test withdraw with multiple funders
    function testWithDrawFromMultipleFunders() public {
        //arrange
        uint160 numberOfFunders = 10;
        uint160 startingFunderIndex = 1; // to start from address 1 to address 10

        for (uint160 i = startingFunderIndex; i < numberOfFunders; i++) {
            //vm.prank changes the msg.sender to the address passed in it
            hoax(address(i), SEND_VALUE); //hoax is combination of vm.prank + vm.deal
            fundMe.fund{value: SEND_VALUE}();
        }
        //act
        uint256 startingOwnerBalance = fundMe.getOwner().balance;
        uint256 startingFundMeBalance = address(fundMe).balance;
        vm.startPrank(fundMe.getOwner());
        fundMe.withdraw();
        vm.stopPrank();

        //assert
        uint256 endingOwnerBalance = fundMe.getOwner().balance;
        uint256 endingFundMeBalance = address(fundMe).balance;
        assertEq(endingFundMeBalance, 0);
        assertEq(
            startingOwnerBalance + startingFundMeBalance,
            endingOwnerBalance
        );
    }

    function testWithDrawFromMultipleFundersCheaper() public {
        //arrange
        uint160 numberOfFunders = 10;
        uint160 startingFunderIndex = 1; // to start from address 1 to address 10

        for (uint160 i = startingFunderIndex; i < numberOfFunders; i++) {
            //vm.prank changes the msg.sender to the address passed in it
            hoax(address(i), SEND_VALUE); //hoax is combination of vm.prank + vm.deal
            fundMe.fund{value: SEND_VALUE}();
        }
        //act
        uint256 startingOwnerBalance = fundMe.getOwner().balance;
        uint256 startingFundMeBalance = address(fundMe).balance;
        vm.startPrank(fundMe.getOwner());
        fundMe.cheaperWithdraw();
        vm.stopPrank();

        //assert
        uint256 endingOwnerBalance = fundMe.getOwner().balance;
        uint256 endingFundMeBalance = address(fundMe).balance;
        assertEq(endingFundMeBalance, 0);
        assertEq(
            startingOwnerBalance + startingFundMeBalance,
            endingOwnerBalance
        );
    }
}
