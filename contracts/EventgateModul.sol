// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {IERC721Errors} from "@openzeppelin/contracts/interfaces/draft-IERC6093.sol";
import {IERC721} from "@openzeppelin/contracts/token/ERC721/IERC721.sol";
import {IERC721Metadata} from "@openzeppelin/contracts/token/ERC721/extensions/IERC721Metadata.sol";
import {IERC165} from "@openzeppelin/contracts/utils/introspection/IERC165.sol";
import {Address} from "@openzeppelin/contracts/utils/Address.sol";
import {Base64} from "@openzeppelin/contracts/utils/Base64.sol";
import {Strings} from "@openzeppelin/contracts/utils/Strings.sol";
import {IEventGateToken, IEventgateNFT} from "./IEventgate.sol";

// OpenZeppelin ERC721 se ne nasljeduje jer njegov safeTransferFrom(address,address,uint256)
// nije virtual i deklarira iste evente kao IEventgateNFT.
contract EventgateModul is IEventgateNFT, IERC721Errors {
    struct Membership {
        address holder;
        address issuer;
        uint256 eventId;
        string projectName;
        string eventName;
        string membershipType;
        uint64 validFrom;
        uint64 validUntil;
        bool revoked;
    }

    struct Ticket {
        uint256 eventId;
        uint256 originalPrice;
        address owner;
        bool resold;
    }

    struct ResaleOffer {
        uint256 price;
        bool active;
    }

    uint256 private constant MAX_TICKETS_PER_EVENT = 5;

    IEventGateToken private immutable _token;
    uint256 private immutable _ticketPrice;
    address payable private immutable _paymentRecipient;

    // Identifikatori pocinju od 1; 0 znaci da zapis ne postoji.
    uint256 private _lastMembershipId;
    uint256 private _lastTicketId;

    mapping(uint256 => Membership) private _memberships;
    // holder => eventId => zadnja izdana iskaznica
    mapping(address => mapping(uint256 => uint256)) private _latestMembership;

    mapping(address => uint256) private _balances;
    mapping(uint256 => address) private _tokenApprovals;
    mapping(address => mapping(address => bool)) private _operatorApprovals;

    mapping(uint256 => Ticket) private _tickets;
    mapping(uint256 => ResaleOffer) private _resaleOffers;
    // buyer => eventId => broj kupljenih ulaznica
    mapping(address => mapping(uint256 => uint256)) private _purchased;

    // Nema kriterija.
    // ticketPrice_ je cijena jedne ulaznice u wei, ista za sve dogadaje.
    constructor(address tokenAddress, uint256 ticketPrice_, address payable paymentRecipient) {
        _token = IEventGateToken(tokenAddress);
        _ticketPrice = ticketPrice_;
        _paymentRecipient = paymentRecipient;
    }

    // ------------------------------------------------------------------
    // Clanske iskaznice
    // ------------------------------------------------------------------

    // K8, K9, K10
    function issueMembership(
        address holder,
        uint256 eventId,
        string calldata projectName,
        string calldata eventName,
        string calldata membershipType,
        uint64 validFrom,
        uint64 validUntil
    ) external override returns (uint256 tokenId) {
        require(_token.isOrganizer(msg.sender), "Organizer not authorized");
        if (holder == address(0)) revert ERC721InvalidReceiver(address(0));
        require(validUntil > validFrom, "Invalid validity period");
        require(!_blocksNewMembership(_latestMembership[holder][eventId]), "Active membership already exists");

        tokenId = ++_lastMembershipId;

        Membership storage m = _memberships[tokenId];
        m.holder = holder;
        m.issuer = msg.sender;
        m.eventId = eventId;
        m.projectName = projectName;
        m.eventName = eventName;
        m.membershipType = membershipType;
        m.validFrom = validFrom;
        m.validUntil = validUntil;

        _latestMembership[holder][eventId] = tokenId;
        _balances[holder] += 1;

        emit Transfer(address(0), holder, tokenId);
        _emitMembershipIssued(tokenId);
    }

    // K18
    function revokeMembership(uint256 tokenId) external override {
        Membership storage m = _existingMembership(tokenId);
        require(
            _token.isAdmin(msg.sender) || (msg.sender == m.issuer && _token.isOrganizer(msg.sender)),
            "Not authorized to revoke"
        );
        require(!m.revoked, "Membership already revoked");

        m.revoked = true;
        emit MembershipRevoked(tokenId, m.holder, m.eventId);
    }

    // K11, K18
    function hasActiveMembership(address holder, uint256 eventId) public view override returns (bool) {
        uint256 tokenId = _latestMembership[holder][eventId];
        if (tokenId == 0) return false;

        Membership storage m = _memberships[tokenId];
        return !m.revoked && block.timestamp >= m.validFrom && block.timestamp <= m.validUntil;
    }

    // K8, K18
    function membershipValidity(uint256 tokenId)
        external
        view
        override
        returns (
            address holder,
            uint256 eventId,
            string memory projectName,
            string memory eventName,
            string memory membershipType,
            uint64 validFrom,
            uint64 validUntil,
            bool revoked
        )
    {
        Membership storage m = _existingMembership(tokenId);
        holder = m.holder;
        eventId = m.eventId;
        projectName = m.projectName;
        eventName = m.eventName;
        membershipType = m.membershipType;
        validFrom = m.validFrom;
        validUntil = m.validUntil;
        revoked = m.revoked;
    }

    // ------------------------------------------------------------------
    // ERC-721
    // ------------------------------------------------------------------

    // Nema kriterija.
    function name() external pure override returns (string memory) {
        return "Eventora Membership";
    }

    // Nema kriterija.
    function symbol() external pure override returns (string memory) {
        return "EVTM";
    }

    // K8
    function tokenURI(uint256 tokenId) external view override returns (string memory) {
        Membership storage m = _existingMembership(tokenId);

        bytes memory names = abi.encodePacked(
            '{"projectName":"',
            Strings.escapeJSON(m.projectName),
            '","eventName":"',
            Strings.escapeJSON(m.eventName),
            '","membershipType":"',
            Strings.escapeJSON(m.membershipType)
        );
        bytes memory json = abi.encodePacked(
            names,
            '","validFrom":',
            Strings.toString(m.validFrom),
            ',"validUntil":',
            Strings.toString(m.validUntil),
            "}"
        );

        return string.concat("data:application/json;base64,", Base64.encode(json));
    }

    // Nema kriterija.
    function balanceOf(address owner) external view override returns (uint256) {
        if (owner == address(0)) revert ERC721InvalidOwner(address(0));
        return _balances[owner];
    }

    // Nema kriterija.
    function ownerOf(uint256 tokenId) public view override returns (address) {
        return _existingMembership(tokenId).holder;
    }

    // K16
    function safeTransferFrom(address, address, uint256, bytes calldata) external pure override {
        revert("Membership not transferable");
    }

    // K16
    function safeTransferFrom(address, address, uint256) external pure override {
        revert("Membership not transferable");
    }

    // K16
    function transferFrom(address, address, uint256) external pure override {
        revert("Membership not transferable");
    }

    // Nema kriterija.
    function approve(address to, uint256 tokenId) external override {
        address holder = ownerOf(tokenId);
        if (msg.sender != holder && !_operatorApprovals[holder][msg.sender]) {
            revert ERC721InvalidApprover(msg.sender);
        }
        _tokenApprovals[tokenId] = to;
        emit Approval(holder, to, tokenId);
    }

    // Nema kriterija.
    function getApproved(uint256 tokenId) external view override returns (address) {
        _existingMembership(tokenId);
        return _tokenApprovals[tokenId];
    }

    // Nema kriterija.
    function setApprovalForAll(address operator, bool approved) external override {
        if (operator == address(0)) revert ERC721InvalidOperator(address(0));
        _operatorApprovals[msg.sender][operator] = approved;
        emit ApprovalForAll(msg.sender, operator, approved);
    }

    // Nema kriterija.
    function isApprovedForAll(address owner, address operator) external view override returns (bool) {
        return _operatorApprovals[owner][operator];
    }

    // Nema kriterija.
    function supportsInterface(bytes4 interfaceId) external pure override returns (bool) {
        return interfaceId == type(IERC165).interfaceId || interfaceId == type(IERC721).interfaceId
            || interfaceId == type(IERC721Metadata).interfaceId;
    }

    // ------------------------------------------------------------------
    // Ulaznice
    // ------------------------------------------------------------------

    // K11, K12
    function buyPresaleTickets(uint256 eventId, uint256 quantity)
        external
        payable
        override
        returns (uint256[] memory ticketIds)
    {
        require(hasActiveMembership(msg.sender, eventId), "Membership required for presale");

        ticketIds = _createTickets(eventId, quantity);
        emit PresaleTicketsPurchased(msg.sender, eventId, quantity, msg.value);
        Address.sendValue(_paymentRecipient, msg.value);
    }

    // K12
    function buyTickets(uint256 eventId, uint256 quantity)
        external
        payable
        override
        returns (uint256[] memory ticketIds)
    {
        ticketIds = _createTickets(eventId, quantity);
        emit TicketsPurchased(msg.sender, eventId, quantity, msg.value);
        Address.sendValue(_paymentRecipient, msg.value);
    }

    // K13, K14, K15, K17
    // Nudi ulaznicu na preprodaju; vlasnik se mijenja tek kad je netko kupi.
    function resellTicket(uint256 ticketId, uint256 resalePrice) external override {
        Ticket storage t = _existingTicket(ticketId);
        if (msg.sender != t.owner) {
            require(!_token.isAdmin(msg.sender), "Administrator cannot manage tickets or funds");
            revert("Only ticket owner can resell");
        }
        require(!t.resold, "Ticket can only be resold once");
        require(
            resalePrice <= (t.originalPrice * _token.maxResalePercentage()) / 100, "Resale price exceeds limit"
        );

        t.resold = true;
        _resaleOffers[ticketId] = ResaleOffer(resalePrice, true);
        emit TicketResold(ticketId, msg.sender, resalePrice);
    }

    // K12, K19, K20
    function buyResaleTicket(uint256 ticketId) external payable override {
        Ticket storage t = _existingTicket(ticketId);
        ResaleOffer memory offer = _resaleOffers[ticketId];
        require(offer.active, "Ticket not for sale");
        require(_purchased[msg.sender][t.eventId] < MAX_TICKETS_PER_EVENT, "Ticket limit exceeded");
        require(msg.value == offer.price, "Incorrect payment amount");

        address seller = t.owner;
        delete _resaleOffers[ticketId];
        t.owner = msg.sender;
        _purchased[msg.sender][t.eventId] += 1;

        emit ResaleTicketPurchased(ticketId, msg.sender, seller, msg.value);
        Address.sendValue(payable(seller), msg.value);
    }

    // Nema kriterija.
    function ticket(uint256 ticketId)
        external
        view
        override
        returns (uint256 eventId, uint256 originalPrice, address owner, bool resold)
    {
        Ticket storage t = _existingTicket(ticketId);
        return (t.eventId, t.originalPrice, t.owner, t.resold);
    }

    // K12
    function ticketsPurchased(address buyer, uint256 eventId) external view override returns (uint256) {
        return _purchased[buyer][eventId];
    }

    // ------------------------------------------------------------------
    // Interno
    // ------------------------------------------------------------------

    // Nema kriterija.
    function _existingMembership(uint256 tokenId) private view returns (Membership storage m) {
        m = _memberships[tokenId];
        require(m.holder != address(0), "Membership does not exist");
    }

    // Nema kriterija.
    function _existingTicket(uint256 ticketId) private view returns (Ticket storage t) {
        t = _tickets[ticketId];
        require(t.owner != address(0), "Ticket does not exist");
    }

    // K10, K18
    // Novu iskaznicu blokira neopozvana i neistekla, i kad jos nije pocela vrijediti.
    function _blocksNewMembership(uint256 tokenId) private view returns (bool) {
        if (tokenId == 0) return false;

        Membership storage m = _memberships[tokenId];
        return !m.revoked && block.timestamp <= m.validUntil;
    }

    // K8
    // Zasebna funkcija zbog ogranicenja velicine stoga (stack too deep).
    function _emitMembershipIssued(uint256 tokenId) private {
        Membership storage m = _memberships[tokenId];
        emit MembershipIssued(
            tokenId, m.holder, m.eventId, m.projectName, m.eventName, m.membershipType, m.validFrom, m.validUntil
        );
    }

    // K12
    function _createTickets(uint256 eventId, uint256 quantity) private returns (uint256[] memory ticketIds) {
        require(quantity > 0, "Quantity must be greater than zero");
        require(quantity <= MAX_TICKETS_PER_EVENT - _purchased[msg.sender][eventId], "Ticket limit exceeded");
        require(msg.value == _ticketPrice * quantity, "Incorrect payment amount");

        _purchased[msg.sender][eventId] += quantity;

        ticketIds = new uint256[](quantity);
        for (uint256 i = 0; i < quantity; i++) {
            uint256 ticketId = ++_lastTicketId;
            _tickets[ticketId] = Ticket(eventId, _ticketPrice, msg.sender, false);
            ticketIds[i] = ticketId;
        }
    }
}
