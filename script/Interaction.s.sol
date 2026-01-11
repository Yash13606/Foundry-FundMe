// SPDX-License-Identifier: MIT
// 1. Pragma
pragma solidity 0.8.19;

import "forge-std/Script.sol";
import {FundMe} from "../src/Fundme.sol";
import {HelpConfig} from "./HelpConfig.s.sol";
import {DevOpsTools} from "lib/foundry-devops/src/DevOpsTools.sol";




contract FundFundMe is Script {
    function fundFundMe(address mostRecentlyDeployed, uint256 value) public {
        FundMe(payable(mostRecentlyDeployed)).fund{value: value}();
    }

    function run() external {
        address mostRecentlyDeployed = DevOpsTools.get_most_recent_deployment("FundMe", block.chainid);
        fundFundMe(mostRecentlyDeployed, 0.1 ether);
    }
}

contract WithdrawFundMe is Script {
    function withdrawFunds(address mostRecentlyDeployed) public {
        FundMe(payable(mostRecentlyDeployed)).withdraw();
    }

    function run() external {
        address mostRecentlyDeployed = DevOpsTools.get_most_recent_deployment("FundMe", block.chainid);
        withdrawFunds(mostRecentlyDeployed);
    }
}