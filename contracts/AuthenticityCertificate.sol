// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {ERC721} from "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import {ERC721URIStorage} from "@openzeppelin/contracts/token/ERC721/extensions/ERC721URIStorage.sol";
import {AccessControl} from "@openzeppelin/contracts/access/AccessControl.sol";

contract AuthenticityCertificate is ERC721, ERC721URIStorage, AccessControl {
    uint256 private _tokenIds;

    struct Certificate {
        address artisan;
        string craftId;
        string metadataURI;
        uint64 issuedAt;
    }

    mapping(uint256 => Certificate) private _certificates;
    mapping(address => uint256[]) private _artisanCertificates;

    event CertificateMinted(
        uint256 indexed tokenId,
        address indexed artisan,
        address indexed buyer,
        string craftId,
        string metadataURI
    );

    event CertificateBurned(uint256 indexed tokenId);

    constructor(address admin) ERC721("Authenticity Certificate", "AUTH") {
        _grantRole(DEFAULT_ADMIN_ROLE, admin);
    }

    function _mintCertificate(
        address buyer,
        string calldata craftId,
        string calldata metadataURI
    ) internal returns (uint256 tokenId) {
        require(buyer != address(0), "Invalid buyer");
        require(bytes(craftId).length > 0, "craftId required");
        require(bytes(metadataURI).length > 0, "metadataURI required");

        _tokenIds += 1;
        tokenId = _tokenIds;

        _safeMint(buyer, tokenId);
        _setTokenURI(tokenId, metadataURI);

        _certificates[tokenId] = Certificate({
            artisan: msg.sender,
            craftId: craftId,
            metadataURI: metadataURI,
            issuedAt: uint64(block.timestamp)
        });

        _artisanCertificates[msg.sender].push(tokenId);

        emit CertificateMinted(tokenId, msg.sender, buyer, craftId, metadataURI);
    }

    // ✅ Public mint functions
    function mintCertificate(
        address buyer,
        string calldata craftId,
        string calldata metadataURI
    ) external returns (uint256 tokenId) {
        return _mintCertificate(buyer, craftId, metadataURI);
    }

    function mintCertificatesBatch(
        address[] calldata buyers,
        string[] calldata craftIds,
        string[] calldata metadataURIs
    ) external {
        require(
            buyers.length == craftIds.length &&
            buyers.length == metadataURIs.length,
            "Arrays must match"
        );

        for (uint256 i = 0; i < buyers.length; i++) {
            _mintCertificate(buyers[i], craftIds[i], metadataURIs[i]);
        }
    }

    function burnCertificate(uint256 tokenId) external {
        require(_ownerOf(tokenId) != address(0), "Nonexistent token");
        require(
            ownerOf(tokenId) == msg.sender || hasRole(DEFAULT_ADMIN_ROLE, msg.sender),
            "Not authorized to burn"
        );

        address artisan = _certificates[tokenId].artisan;

        delete _certificates[tokenId];

        uint256[] storage artisanTokens = _artisanCertificates[artisan];
        for (uint256 i = 0; i < artisanTokens.length; i++) {
            if (artisanTokens[i] == tokenId) {
                artisanTokens[i] = artisanTokens[artisanTokens.length - 1];
                artisanTokens.pop();
                break;
            }
        }

        _burn(tokenId);
        emit CertificateBurned(tokenId);
    }

    // Views
    function certificate(uint256 tokenId)
        external
        view
        returns (
            address artisan,
            string memory craftId,
            string memory metadataURI,
            uint64 issuedAt
        )
    {
        require(_ownerOf(tokenId) != address(0), "Nonexistent token");
        Certificate memory c = _certificates[tokenId];
        return (c.artisan, c.craftId, c.metadataURI, c.issuedAt);
    }

    function totalMinted() external view returns (uint256) {
        return _tokenIds;
    }

    function getCertificatesByArtisan(address artisan)
        external
        view
        returns (uint256[] memory tokenIds)
    {
        return _artisanCertificates[artisan];
    }

    // Admin functions remain for management
    function updateTokenURI(uint256 tokenId, string calldata newURI)
        external
        onlyRole(DEFAULT_ADMIN_ROLE)
    {
        require(_ownerOf(tokenId) != address(0), "Nonexistent token");
        _setTokenURI(tokenId, newURI);
        _certificates[tokenId].metadataURI = newURI;
    }

    // Necessary overrides
    function tokenURI(uint256 tokenId)
        public
        view
        override(ERC721, ERC721URIStorage)
        returns (string memory)
    {
        return super.tokenURI(tokenId);
    }

    function supportsInterface(bytes4 interfaceId)
        public
        view
        override(ERC721, ERC721URIStorage, AccessControl)
        returns (bool)
    {
        return super.supportsInterface(interfaceId);
    }
}
