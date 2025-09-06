// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

contract EscrowContract {
    enum Status { Pending, Delivered }

    struct Escrow {
        address buyer;
        address seller;
        uint256 amount;
        Status status;
    }

    mapping(bytes32 => Escrow) public escrows;

    function createEscrow(bytes32 escrowId, address seller) external payable {
        require(msg.value > 0, "Send ETH for escrow");
        escrows[escrowId] = Escrow({
            buyer: msg.sender,
            seller: seller,
            amount: msg.value,
            status: Status.Pending
        });
    }

    function confirmDelivery(bytes32 escrowId) external {
        Escrow storage e = escrows[escrowId];
        require(msg.sender == e.buyer, "Only buyer can confirm");
        require(e.status == Status.Pending, "Already confirmed");

        e.status = Status.Delivered;

        // Send ETH to seller
        (bool sent, ) = e.seller.call{value: e.amount}("");
        require(sent, "Failed to send ETH to seller");
    }

    function getEscrow(bytes32 escrowId) external view returns (
        address buyer, address seller, uint256 amount, uint8 status
    ) {
        Escrow storage e = escrows[escrowId];
        return (e.buyer, e.seller, e.amount, uint8(e.status));
    }
}
