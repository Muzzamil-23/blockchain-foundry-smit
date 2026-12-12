// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract StorageProxy {
    error Unauthorized();
    error InvalidImplementation();
    error DelegateCallFailed();

    bytes32 private constant IMPLEMENTATION_SLOT = keccak256("StorageProxy.implementation");
    bytes32 private constant OWNER_SLOT = keccak256("StorageProxy.owner");

    constructor(address implementation_) {
        if (implementation_ == address(0)) revert InvalidImplementation();
        _setImplementation(implementation_);
        _setOwner(msg.sender);
    }

    modifier onlyOwner() {
        if (msg.sender != owner()) revert Unauthorized();
        _;
    }

    function owner() public view returns (address ownerAddress) {
        bytes32 slot = OWNER_SLOT;
        assembly {
            ownerAddress := sload(slot)
        }
    }

    function implementation() public view returns (address implementationAddress) {
        bytes32 slot = IMPLEMENTATION_SLOT;
        assembly {
            implementationAddress := sload(slot)
        }
    }

    function upgrade(address newImplementation) external onlyOwner {
        if (newImplementation == address(0)) revert InvalidImplementation();
        _setImplementation(newImplementation);
    }

    receive() external payable {}

    fallback() external payable {
        address implementationAddress = implementation();
        assembly {
            calldatacopy(0, 0, calldatasize())
            let result := delegatecall(gas(), implementationAddress, 0, calldatasize(), 0, 0)
            returndatacopy(0, 0, returndatasize())
            switch result
            case 0 {
                revert(0, returndatasize())
            }
            default {
                return(0, returndatasize())
            }
        }
    }

    function _setImplementation(address implementationAddress) private {
        bytes32 slot = IMPLEMENTATION_SLOT;
        assembly {
            sstore(slot, implementationAddress)
        }
    }

    function _setOwner(address ownerAddress) private {
        bytes32 slot = OWNER_SLOT;
        assembly {
            sstore(slot, ownerAddress)
        }
    }
}
