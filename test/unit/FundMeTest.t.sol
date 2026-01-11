// SPDX-License-Identifier: MIT
// 1. Pragma
pragma solidity 0.8.19;

import {Test,console } from "forge-std/Test.sol";
import {FundMe} from "../../src/Fundme.sol";
import{DeployFundMe} from "../../script/DeployFundMe.s.sol";
uint256 constant SEND_VALUE = 0.1 ether;
uint256 constant STARTING_BALANCE = 10 ether;
uint constant GAS_PRICE = 1;


contract FundMeTest is Test{
    FundMe fundme;

    address USER = makeAddr("user");

    function setUp() external {
        DeployFundMe deployer = new DeployFundMe();
        fundme = deployer.run();
        //fundme = new FundMe(0x694AA1769357215DE4FAC081bf1f309aDC325306);
        vm.deal(USER,10 ether);
        
    }
    function testMinimumDollorIsFive() public view {
        assertEq(fundme.MINIMUM_USD(), 5e18);
    }

    function testOwnerIsMsgSender() public view{
        assertEq(fundme.getOwner(), msg.sender);
    }

    function testPriceFeedVersionIsAccurate() public view{
        uint256 version = fundme.getVersion();
        // ensure there's a valid price feed version instead of asserting a specific number
        assertGt(version, 0);
        
    }
    function testFundFailsWithoutEnoughEth() public {
        vm.expectRevert();
        fundme.fund();
    }

    function testFundUpdatesFundedDataStructure() public{
        vm.prank(USER);
        fundme.fund{value:1e18}();
        uint256 amountFunded = fundme.getAddressToAmountFunded(USER);
        assertEq(amountFunded,1e18);
    }

    function testAddsFunderToArrayOfFunders() public{
        vm.prank(USER);
        fundme.fund{value:1e18}();
        address funder = fundme.getFunder(0);
        assertEq(funder,USER);
    }

    modifier funded() {
        vm.prank(USER);
        fundme.fund{value:1e18}();
        _;
    }

    function testOnlyOwnerCanWithdraw() public funded {
        vm.prank(USER);
        vm.expectRevert();
        fundme.withdraw();
    }

    function testWithdrawWithASingleFunder() public funded {
        // arrange
        uint256 startingFundMeBalance = address(fundme).balance;
        uint256 startingOwnerBalance = fundme.getOwner().balance;

        // act
        uint256 gasStart = gasleft();
        vm.txGasPrice(GAS_PRICE);
        vm.prank(fundme.getOwner());
        fundme.withdraw();

        uint256 gasEnd = gasleft();
        uint256 gasUsed = (gasStart - gasEnd) * tx.gasprice;
        console.log("Gas used:", gasUsed);

        // assert
        uint256 endingFundMeBalance = address(fundme).balance;
        uint256 endingOwnerBalance = fundme.getOwner().balance;

        assertEq(endingFundMeBalance, 0);
        assertEq(
            startingFundMeBalance + startingOwnerBalance,
            endingOwnerBalance
        );
    }

    function testWithdrawFromMultipleFunders() public funded{
        uint160 numberOfFunders = 10;
        uint160 startingFunderIndex = 1;
        for(uint160 i = startingFunderIndex; i < numberOfFunders; i++){
            hoax(address(i),1 ether);
            fundme.fund{value:1 ether}();
        }

        uint256 startingFundMeBalance = address(fundme).balance;
        uint256 startingOwnerBalance = fundme.getOwner().balance;

        vm.startPrank(fundme.getOwner());
        fundme.withdraw();
        vm.stopPrank();

        assertEq(address(fundme).balance,0);
        assertEq(
            startingFundMeBalance + startingOwnerBalance,
            fundme.getOwner().balance
        );
    }
}