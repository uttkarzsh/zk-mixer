//SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import { Test, console } from "forge-std/Test.sol";
import { Mixer } from "../src/Mixer.sol";
import { HonkVerifier } from "../src/Verifier.sol";
import { IncrementalMerkleTree, Poseidon2 } from "../src/IncrementalMerkleTree.sol";

contract MixerTest is Test {

    Mixer public mixer;
    HonkVerifier public verifier;
    Poseidon2 public hasher;

    uint32 public constant MERKLE_TREE_DEPTH = 20;

    address public recipient = makeAddr("user");

    function setUp() public {
        hasher = new Poseidon2();
        verifier = new HonkVerifier();

        mixer = new Mixer(verifier, MERKLE_TREE_DEPTH, hasher);
    }

    function _getCommitment() public returns(bytes32 _commitment, bytes32 _nullifier, bytes32 _secret){
        string[] memory inputs = new string[](3);
        inputs[0] = "npx";
        inputs[1] = "tsx";
        inputs[2] = "js-scripts/generateCommitment.ts";

        bytes memory result = vm.ffi(inputs);

        (_commitment, _nullifier, _secret) = abi.decode(result, (bytes32, bytes32, bytes32));
    }

    function _getProof(bytes32 _nullifier, bytes32 _secret, address _recipient, bytes32[] memory _leaves) public returns(bytes memory proof, bytes32[] memory publicInputs){
        string[] memory inputs = new string[](6 + _leaves.length);
        inputs[0] = "npx";
        inputs[1] = "tsx";
        inputs[2] = "js-scripts/generateProof.ts";
        inputs[3] = vm.toString(_nullifier);
        inputs[4] = vm.toString(_secret);
        inputs[5] = vm.toString(bytes32(uint256(uint160(_recipient))));

        for(uint256 i = 0; i < _leaves.length; i++){
            inputs[6+i] = vm.toString(_leaves[i]);
        }

        bytes memory result = vm.ffi(inputs);

        (proof, publicInputs) = abi.decode(result, (bytes, bytes32[]));
    }

    function testDeposit() public {
        (bytes32 _commitment,,) = _getCommitment();
        console.log("Commitment: ");
        console.logBytes32(_commitment);

        vm.expectEmit(true, false, false, true);
        emit Mixer.Deposit(_commitment, 0, block.timestamp);
        mixer.deposit{value: 0.001 ether}(_commitment);
        assertEq(address(mixer).balance, 0.001 ether);
    }

    function testWithdraw() public {
        //make deposit
        (bytes32 _commitment, bytes32 _nullifier, bytes32 _secret) = _getCommitment();
        console.log("Commitment: ");
        console.logBytes32(_commitment);

        vm.expectEmit(true, false, false, true);
        emit Mixer.Deposit(_commitment, 0, block.timestamp);
        mixer.deposit{value: 0.001 ether}(_commitment);
        assertEq(address(mixer).balance, 0.001 ether);

        bytes32[] memory leaves = new bytes32[](1);
        leaves[0] = _commitment;

        //get proof

        (bytes memory proof, bytes32[] memory publicInputs) =  _getProof(_nullifier, _secret, recipient, leaves);

        //withdraw
        assertTrue(verifier.verify(proof, publicInputs));
        mixer.withdraw(proof, publicInputs[0], publicInputs[1], address(uint160(uint256(publicInputs[2]))));
        assertEq(recipient.balance, 0.001 ether);
    }
}