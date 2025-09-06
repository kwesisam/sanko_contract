// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC721/extensions/ERC721URIStorage.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

contract SankofaNFT is ERC721URIStorage, Ownable {
    uint256 private _tokenIdCounter;

    constructor() ERC721("SankofaNFT", "SNFT") Ownable(msg.sender) {
        _tokenIdCounter = 0;
    }

    function mint(address to, string memory tokenURI) public onlyOwner returns (uint256) {
        uint256 tokenId = _tokenIdCounter;
        _safeMint(to, tokenId);
        _setTokenURI(tokenId, tokenURI);
        _tokenIdCounter += 1;
        return tokenId;
    }

    function getTokenURI(uint256 tokenId) public view returns (string memory) {
        return tokenURI(tokenId);
    }

    function getOwnerOf(uint256 tokenId) public view returns (address) {
        return ownerOf(tokenId);
    }

    /// @notice Transfer NFT from one address to another
    function transferNFT(address from, address to, uint256 tokenId) public {
        require(
            _isAuthorized(msg.sender, tokenId),
            "Caller is not owner nor approved"
        );
        _safeTransfer(from, to, tokenId, "");
    }

    /// @dev Checks if the caller is owner or approved
    function _isAuthorized(address caller, uint256 tokenId) internal view returns (bool) {
        address owner = ownerOf(tokenId);
        return (
            caller == owner ||
            getApproved(tokenId) == caller ||
            isApprovedForAll(owner, caller)
        );
    }
}
