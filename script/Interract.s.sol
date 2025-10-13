//SPDX-License-Identifier: MIT

pragma solidity 0.8.24; 

import { Script } from "forge-std/Script.sol";
import { DevOpsTools } from "foundry-devops/src/DevOpsTools.sol";
import { MerkleAirdrop } from "../src/MerkleAirdrop.sol"; // Relative path to your MerkleAirdrop contract


contract ClaimAirdrop is Script {
    error  __ClaimAirdropScript_invalidSignature();


        address CLAIMING_ADDRESS = 0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266; // ANVIL
        uint256 CLAIMING_AMOUNT = 25 * 1e18;
        bytes32 PROOF_ONE = 0x0fd7c981d39bece61f7499702bf59b3114a90e66b51ba2c53abdf7b62986c00a; // Example proof element
        bytes32 PROOF_TWO = 0xe5ebd1e1b5a5478a944ecab36a9a954ac3b6b8216875f6524caa7a1d87096576; // Example proof element
        bytes32[] proof = [PROOF_ONE, PROOF_TWO];
        bytes private SIGNATURE = hex"69d7542ee5cb89aebcd328b8d737dca3a75ada1f98ea6c4a687039357d5dd0ae2faa4b4eb8ea44bbd6ffc8e6f565e949b46203365b5312465c76933ded6c65de1b";


    function claimAirdrop(address airdrop) public {
        (uint8 v, bytes32 r, bytes32 s) = splitSignature(SIGNATURE);
        vm.startBroadcast();
        MerkleAirdrop(airdrop).claim(CLAIMING_ADDRESS, CLAIMING_AMOUNT, proof, v, r, s);
        vm.stopBroadcast();
    }

    function splitSignature(bytes memory sig) public pure returns(uint8 v, bytes32 r, bytes32 s) {
        if (sig.length !=65) {
            revert __ClaimAirdropScript_invalidSignature();
        }

        assembly {
        r := mload(add(sig, 32))
        s := mload(add(sig, 64))
        v := byte(0, mload(add(sig, 96)))

        }

    }


    function run() external{
        address mostRecentlyDeployed = DevOpsTools.get_most_recent_deployment("MerkleAirdrop", block.chainid);
        claimAirdrop(mostRecentlyDeployed);

    }


}