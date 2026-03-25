//SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import {Script, console} from "lib/forge-std/src/Script.sol";
//import {MinimalAccount} from "../src/MinimalAccount.sol";
import {EntryPoint} from "lib/account-abstraction/contracts/core/EntryPoint.sol";

contract HelperConfig is Script{

    error HelperConfig__InvalidChainId();

    struct NetworkConfig{
        address entryPoint;
        address account;
    }

    /*//////////////////////////////////////////////////////////////
                            STATE VARIABLES
    //////////////////////////////////////////////////////////////*/

    uint256 public constant SEPOLIA_CHAIN_ID = 11155111;
    uint256 public constant ZKSYNC_SEPOLIA_CHAIN_ID = 300;
    uint256 public constant LOCAL_CHAIN_ID = 31337;
    address public constant BURNER_WALLET = 0x9fDBBe3bB33882c4289189BC301017078430a934;
    address public constant FOUNDRY_DEFAULT_WALLET = 0x1804c8AB1F12E6bbf3894d4083f33e07309d1f38;

    NetworkConfig public localNetworkConfig;

    mapping(uint256 => NetworkConfig) public networkConfigs;


    constructor(){
        networkConfigs[SEPOLIA_CHAIN_ID] = getSepoliaEthConfig();
    }

    function getConfig() public returns(NetworkConfig memory){
        return getConfigByChainId(block.chainid);
    }

    function getConfigByChainId(uint256 chainId) public returns(NetworkConfig memory){
        if(chainId == LOCAL_CHAIN_ID){
            return getOrCreateAnvilEthConfig();
    }else if(networkConfigs[chainId].account != address(0)){
        return networkConfigs[chainId];
    } else {
        revert HelperConfig__InvalidChainId();  
    }
    }

    function getSepoliaEthConfig() public view returns(NetworkConfig memory){
        return NetworkConfig({
            entryPoint: 0x0576a174D229E3cFA37253523E645A78A0C91B57, account: BURNER_WALLET
        });
    }

    function getZkSyncSepoliaConfig() public view returns(NetworkConfig memory){
        return NetworkConfig({
            entryPoint: address(0), account: BURNER_WALLET
        });
    }

    function getOrCreateAnvilEthConfig() public returns(NetworkConfig memory){
        if(localNetworkConfig.account != address(0)){
            return localNetworkConfig;
        }

    console.log("Deploying Mocks...");
    vm.startBroadcast(FOUNDRY_DEFAULT_WALLET);
    EntryPoint entryPoint = new EntryPoint();
    vm.stopBroadcast();


        return NetworkConfig({
            entryPoint: address(entryPoint), account: FOUNDRY_DEFAULT_WALLET
        });
    }


} 


