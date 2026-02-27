// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.20;
import "./Multisig.sol";

contract MultisigFactory {
    address[] public multisigWallets;

    event MultisigWalletCreated(address indexed walletAddress, address[] owners, uint required);

    function createChild (address[] memory _owners, uint8 _required) external {
        Multisig multisig = new Multisig(_owners, _required);

        multisigWallets.push(address(multisig));

        emit MultisigWalletCreated(address(multisig), _owners, _required);
    }

    function getMultisigWallets() public view returns (address[] memory) {
        return multisigWallets;
    }
   
}
