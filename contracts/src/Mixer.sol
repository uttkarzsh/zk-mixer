//SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

contract Mixer{

    IVerifier public immutable i_verifier;

    mapping(bytes32 => bool) public s_commitments;

    uint256 public constant DENOMINATION = 0.001 ether;

    error Mixer__InvalidAmount(uint256 amountSent, uint256 amountExpected);
    error Mixer__CommitmentAlreadyAdded(bytes32 commitment);

    constructor(IVerifier _verifier){
        i_verifier = _verifier;
    }

    function deposit(bytes32 _commitment) payable external{
        if(msg.value != 0.001 ether){
            revert Mixer__InvalidAmount(msg.value, DENOMINATION);
        }
        if(s_commitments[_commitment]){
            revert Mixer__CommitmentAlreadyAdded(_commitment);
        }
        _insert(_commitment);
        s_commitments[_commitment] = true;
    }

    function withdraw(bytes _proof ) external{

    }
}