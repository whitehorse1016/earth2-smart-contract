// SPDX-License-Identifier: MIT

pragma solidity ^0.8.20;

import {IERC20} from "https://github.com/OpenZeppelin/openzeppelin-contracts/blob/master/contracts/token/ERC20/IERC20.sol";
import {IERC20Errors} from "https://github.com/OpenZeppelin/openzeppelin-contracts/blob/master/contracts/interfaces/draft-IERC6093.sol";

contract TransferBatching is IERC20Errors {
    struct Transfer {
        address account;
        uint256 value;
    }

    /**
     * @dev Indicates that the requested batch has too many items.
     * @param length Actual size of the batch sent.
     * @param maxLength Maximum size of the batch allowed.
     */
    error BatchTooLarge(uint length, uint maxLength);

    IERC20 private immutable _erc20;

    /**
     * @dev Sets {_erc20} reference
     */
    constructor(address tokenContract) {
        _erc20 = IERC20(tokenContract);
    }

    /**
     * @dev Sends all transfers from a batch
     */
    function transferBatch(Transfer[] calldata batch) public virtual returns (bool) {
        uint batchLength = batch.length;
        if (batchLength > type(uint).max) {
            revert BatchTooLarge(batchLength, type(uint).max);
        }

        unchecked {
            for (uint i = 0; i < batch.length; i++) {
                _erc20.transferFrom(msg.sender, batch[i].account, batch[i].value);
            }
        }

        return true;
    }
}
