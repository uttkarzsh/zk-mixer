//SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import { Test } from "forge-std/Test.sol";
import { Mixer } from "../src/Mixer.sol";
import { HonkVerifier } from "../src/Verifier.sol";
import { IncrementalMerkleTree, Poseidon2 } from "../src/IncrementalMerkleTree.sol";

contract MixerTest is Test {

    Mixer public mixer;
    HonkVerifier public verifier;
    Poseidon2 public hasher;

    uint32 public constant MERKLE_TREE_DEPTH = 20;

    address public recipient = makeAddr("user");

    function setup() public {
        hasher = new Poseidon2();
        verifier = new HonkVerifier();

        mixer = new Mixer(verifier, MERKLE_TREE_DEPTH, hasher);
    }

    function testDeposit() public {

    }

    function testWithdraw() public {
        
    }
}