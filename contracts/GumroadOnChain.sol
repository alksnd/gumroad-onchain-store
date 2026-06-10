// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract GumroadOnChain {
    struct Product {
        address payable seller;
        uint256 price;
        string downloadUrl; // IPFS or encrypted link
        bool exists;
    }

    mapping(uint256 => Product> public products;
    mapping(address => mapping(uint256 => bool)) public purchased;

    uint256 public productCount = 0;

    event ProductCreated(uint256 productId, address seller, uint256 price);
    event ProductPurchased(uint256 productId, address buyer, uint256 price);

    function createProduct(uint256 price, string memory downloadUrl) external {
        require(price > 0, "Price must be > 0");

        productCount++;
        products[productCount] = Product(
            payable(msg.sender),
            price,
            downloadUrl,
            true
        );

        emit ProductCreated(productCount, msg.sender, price);
    }

    function buyProduct(uint256 productId) external payable {
        Product memory p = products[productId];
        require(p.exists, "Product does not exist");
        require(msg.value == p.price, "Incorrect payment");
        require(!purchased[msg.sender][productId], "Already purchased");

        purchased[msg.sender][productId] = true;
        p.seller.transfer(msg.value);

        emit ProductPurchased(productId, msg.sender, msg.value);
    }

    function getDownloadUrl(uint256 productId) external view returns (string memory) {
        require(purchased[msg.sender][productId], "Not purchased");
        return products[productId].downloadUrl;
    }
}
