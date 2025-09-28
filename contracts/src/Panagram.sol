// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {IVerifier} from "./Verifier.sol";
import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";
import {ERC1155} from "@openzeppelin/contracts/token/ERC1155/ERC1155.sol";

contract Panagram is ERC1155, Ownable {
    uint256 public constant MIN_DURATION = 10800; // 3 hours

    IVerifier public s_verifier;
    bytes32 public s_answer;
    uint256 public s_currentRound;
    uint256 public s_roundStartTime;
    address public s_currentRoundWinner;
    mapping(address => uint256) public s_lastCorrectGuessRound;

    event Panagram__VerifierSet(IVerifier verifier);
    event Panagram__NewRoundStarted(bytes32 answer);
    event Panagram__WinnerCrowned(address winner);
    event Panagram__RunnerUpCrowned(address runnerUp);

    error Panagram__RoundNotExpired();
    error Panagram__NoRoundWinner();
    error Panagram__FirstPanagramNotSet();
    error Panagram__AlreadyGuessed();
    error Panagram__InvalidProof();

    constructor(IVerifier verifier) ERC1155("") Ownable(msg.sender) {
        s_verifier = verifier;
    }

    function newRound(bytes32 answer) external onlyOwner {
        if (s_roundStartTime == 0) {
            s_answer = answer;
            s_roundStartTime = block.timestamp;
        } else {
            if (s_roundStartTime + MIN_DURATION > block.timestamp)
                revert Panagram__RoundNotExpired();
            if (s_currentRoundWinner == address(0))
                revert Panagram__NoRoundWinner();
            s_answer = answer;
            s_roundStartTime = block.timestamp;
            s_currentRoundWinner = address(0);
        }

        s_currentRound++;

        emit Panagram__NewRoundStarted(answer);
    }

    function makeGuess(bytes memory proof) external returns (bool) {
        if (s_currentRound == 0) revert Panagram__FirstPanagramNotSet();
        if (s_lastCorrectGuessRound[msg.sender] == s_currentRound)
            revert Panagram__AlreadyGuessed();

        bytes32[] memory publicInputs = new bytes32[](2);
        publicInputs[0] = s_answer;
        publicInputs[1] = bytes32(uint256(uint160(msg.sender)));
        bool proofResult = s_verifier.verify(proof, publicInputs);

        if (!proofResult) {
            revert Panagram__InvalidProof();
        }

        s_lastCorrectGuessRound[msg.sender] = s_currentRound;

        if (s_currentRoundWinner == address(0)) {
            s_currentRoundWinner = msg.sender;
            _mint(msg.sender, 0, 1, "");
            emit Panagram__WinnerCrowned(msg.sender);
        } else {
            _mint(msg.sender, 1, 1, "");
            emit Panagram__RunnerUpCrowned(msg.sender);
        }

        return proofResult;
    }

    function setVerifier(IVerifier verifier) external onlyOwner {
        s_verifier = verifier;
        emit Panagram__VerifierSet(verifier);
    }
}
