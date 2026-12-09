// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

interface IEventGateToken {
    // Uloga: kupac/nositelj EVT-a. SPEC: K2.
    // Svaki poziv transfer mora vratiti Token not transferable.
    function transfer(address to, uint256 amount) external returns (bool);

    // Uloga: kupac/nositelj EVT-a. SPEC: K2.
    // Svaki poziv transferFrom mora vratiti Token not transferable.
    function transferFrom(address from, address to, uint256 amount) external returns (bool);

    // Uloga: kupac/nositelj EVT-a.
    function approve(address spender, uint256 amount) external returns (bool);

    // Uloga: bilo koja adresa. SPEC: K1.
    function totalSupply() external view returns (uint256);

    // Uloga: bilo koja adresa. SPEC: K1.
    function balanceOf(address account) external view returns (uint256);

    // Uloga: bilo koja adresa.
    function allowance(address owner, address spender) external view returns (uint256);

    // Uloga: bilo koja adresa.
    function name() external view returns (string memory);

    // Uloga: bilo koja adresa.
    function symbol() external view returns (string memory);

    // Uloga: bilo koja adresa. SPEC: K1.
    function decimals() external view returns (uint8);

    // Uloga: vlasnik ugovora. SPEC: K5.
    // Pozivatelj koji nije vlasnik mora vratiti Caller is not the owner.
    function addAdmin(address admin) external;

    // Uloga: vlasnik ugovora. SPEC: K5, K6.
    // Pozivatelj koji nije vlasnik mora vratiti Caller is not the owner.
    // Uklanjanje vlasnika mora vratiti Owner cannot be removed.
    function removeAdmin(address admin) external;

    // Uloga: bilo koja adresa.
    function isAdmin(address account) external view returns (bool);

    // Uloga: bilo koja adresa.
    function owner() external view returns (address);

    // Uloga: administrator. SPEC: K7.
    // Pozivatelj koji nije administrator mora vratiti Caller is not an administrator.
    function setMaxResalePercentage(uint256 percentage) external;

    // Uloga: bilo koja adresa. SPEC: K13.
    function maxResalePercentage() external view returns (uint256);

    // Uloga: administrator. SPEC: K7.
    // Pozivatelj koji nije administrator mora vratiti Caller is not an administrator.
    function authorizeOrganizer(address organizer) external;

    // Uloga: administrator. SPEC: K7.
    // Pozivatelj koji nije administrator mora vratiti Caller is not an administrator.
    function removeOrganizer(address organizer) external;

    // Uloga: bilo koja adresa.
    function isOrganizer(address account) external view returns (bool);

    // Uloga: nositelj EVT-a. SPEC: K3, K4.
    // Spaljivanje iznad vlastitog stanja mora vratiti Insufficient token balance.
    function burn(uint256 amount) external;

    // Uloga: vlasnik ugovora. SPEC: K5.
    event AdminAdded(address indexed admin);

    // Uloga: vlasnik ugovora. SPEC: K5, K6.
    event AdminRemoved(address indexed admin);

    // Uloga: administrator. SPEC: K7.
    event MaxResalePercentageUpdated(uint256 percentage);

    // Uloga: administrator. SPEC: K7.
    event OrganizerAuthorized(address indexed organizer);

    // Uloga: administrator. SPEC: K7.
    event OrganizerRemoved(address indexed organizer);

    // Uloga: nositelj EVT-a. SPEC: K3.
    event TokensBurned(address indexed account, uint256 amount);
}

interface IEventgateNFT {
    // Uloga: bilo koja adresa.
    function balanceOf(address owner) external view returns (uint256);

    // Uloga: bilo koja adresa.
    function ownerOf(uint256 tokenId) external view returns (address);

    // Uloga: nijedan korisnik. SPEC: K16.
    // Svaki poziv mora vratiti Membership not transferable.
    function safeTransferFrom(address from, address to, uint256 tokenId, bytes calldata data) external;

    // Uloga: nijedan korisnik. SPEC: K16.
    // Svaki poziv mora vratiti Membership not transferable.
    function safeTransferFrom(address from, address to, uint256 tokenId) external;

    // Uloga: nijedan korisnik. SPEC: K16.
    // Svaki poziv mora vratiti Membership not transferable.
    function transferFrom(address from, address to, uint256 tokenId) external;

    // Uloga: bilo koja adresa.
    function approve(address to, uint256 tokenId) external;

    // Uloga: bilo koja adresa.
    function getApproved(uint256 tokenId) external view returns (address);

    // Uloga: bilo koja adresa.
    function setApprovalForAll(address operator, bool approved) external;

    // Uloga: bilo koja adresa.
    function isApprovedForAll(address owner, address operator) external view returns (bool);

    // Uloga: bilo koja adresa.
    function supportsInterface(bytes4 interfaceId) external view returns (bool);

    // Uloga: bilo koja adresa.
    function name() external view returns (string memory);

    // Uloga: bilo koja adresa.
    function symbol() external view returns (string memory);

    // Uloga: bilo koja adresa.
    function tokenURI(uint256 tokenId) external view returns (string memory);

    // Uloga: ovlašteni organizator. SPEC: K8, K9, K10.
    // Neovlašten poziv mora vratiti Organizer not authorized.
    // Aktivna duplikatna iskaznica mora vratiti Active membership already exists.
    function issueMembership(
        address holder,
        uint256 eventId,
        string calldata projectName,
        string calldata eventName,
        string calldata membershipType,
        uint64 validFrom,
        uint64 validUntil
    ) external returns (uint256 tokenId);

    // Uloga: administrator ili ovlašteni organizator izdavatelj. SPEC: K8.
    function revokeMembership(uint256 tokenId) external;

    // Uloga: bilo koja adresa.
    function hasActiveMembership(address holder, uint256 eventId) external view returns (bool);

    // Uloga: bilo koja adresa.
    function membershipValidity(uint256 tokenId)
        external
        view
        returns (
            address holder,
            uint256 eventId,
            string memory projectName,
            string memory eventName,
            string memory membershipType,
            uint64 validFrom,
            uint64 validUntil,
            bool revoked
        );

    // Uloga: kupac s aktivnom iskaznicom. SPEC: K11, K12.
    // Nedostajuća iskaznica mora vratiti Membership required for presale.
    // Premašeno ograničenje mora vratiti Ticket limit exceeded.
    // Administrator ne smije upravljati tuđim kupnjama.
    function buyPresaleTickets(uint256 eventId, uint256 quantity) external payable returns (uint256[] memory ticketIds);

    // Uloga: kupac. SPEC: K12.
    // Premašeno ograničenje mora vratiti Ticket limit exceeded.
    // Administrator ne smije upravljati tuđim kupnjama.
    function buyTickets(uint256 eventId, uint256 quantity) external payable returns (uint256[] memory ticketIds);

    // Uloga: trenutačni vlasnik ulaznice. SPEC: K13, K14, K15.
    // Neovlasni poziv mora vratiti Only ticket owner can resell.
    // Ponovna preprodaja mora vratiti Ticket can only be resold once.
    // Preskupo mora vratiti Resale price exceeds limit.
    function resellTicket(uint256 ticketId, uint256 resalePrice) external;

    // Uloga: kupac. SPEC: K12.
    // Ulaznica koja nije ponudena na preprodaju mora vratiti Ticket not for sale.
    // Premaseno ogranicenje mora vratiti Ticket limit exceeded.
    // Pogresan uplaceni iznos mora vratiti Incorrect payment amount.
    function buyResaleTicket(uint256 ticketId) external payable;

    // Uloga: bilo koja adresa.
    function ticket(uint256 ticketId)
        external
        view
        returns (uint256 eventId, uint256 originalPrice, address owner, bool resold);

    // Uloga: bilo koja adresa. SPEC: K12.
    function ticketsPurchased(address buyer, uint256 eventId) external view returns (uint256);

    // Uloga: bilo koja adresa.
    event Transfer(address indexed from, address indexed to, uint256 indexed tokenId);

    // Uloga: bilo koja adresa.
    event Approval(address indexed owner, address indexed approved, uint256 indexed tokenId);

    // Uloga: bilo koja adresa.
    event ApprovalForAll(address indexed owner, address indexed operator, bool approved);

    // Uloga: ovlašteni organizator. SPEC: K8.
    event MembershipIssued(
        uint256 indexed tokenId,
        address indexed holder,
        uint256 indexed eventId,
        string projectName,
        string eventName,
        string membershipType,
        uint64 validFrom,
        uint64 validUntil
    );

    // Uloga: administrator ili ovlašteni organizator izdavatelj.
    event MembershipRevoked(uint256 indexed tokenId, address indexed holder, uint256 indexed eventId);

    // Uloga: kupac s aktivnom iskaznicom. SPEC: K11, K12.
    event PresaleTicketsPurchased(
        address indexed buyer,
        uint256 indexed eventId,
        uint256 quantity,
        uint256 totalPrice
    );

    // Uloga: kupac. SPEC: K12.
    event TicketsPurchased(address indexed buyer, uint256 indexed eventId, uint256 quantity, uint256 totalPrice);

    // Uloga: trenutačni vlasnik ulaznice. SPEC: K13, K14, K15.
    event TicketResold(
        uint256 indexed ticketId,
        address indexed seller,
        uint256 resalePrice
    );

    // Uloga: kupac.
    event ResaleTicketPurchased(
        uint256 indexed ticketId,
        address indexed buyer,
        address indexed seller,
        uint256 price
    );
}
