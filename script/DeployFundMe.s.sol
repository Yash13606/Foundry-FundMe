// SPDX-License-Identifier: MIT
pragma solidity 0.8.19;

import "forge-std/Script.sol";
import {FundMe} from "../src/Fundme.sol";
import {HelpConfig} from "./HelpConfig.s.sol";

contract DeployFundMe is Script{

    function run() external returns (FundMe){
        HelpConfig helpConfig = new HelpConfig();
        (address priceFeed) = helpConfig.activeNetworkConfig();
        vm.startBroadcast();
        FundMe fundme = new FundMe(priceFeed);
        vm.stopBroadcast();
        return fundme;
    }
}