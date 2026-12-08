// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import "@openzeppelin/contracts/access/Ownable.sol";
import "./IEventgate.sol";

contract EventGate is ERC20, Ownable, IEventGateToken {
    mapping(address => bool) private _admins;
    mapping(address => bool) private _organizers;
    uint256 private _maxResalePercentage = 120;

    // K1
    constructor(address initialRecipient)
        ERC20("Eventora", "EVT")
        Ownable(msg.sender)
    {
        _mint(initialRecipient, 1_000_000 * 10 ** decimals());
    }

    // K1
    // Uloga: bilo koja adresa. SPEC: K1.
    function name() public view override(ERC20, IEventGateToken) returns (string memory) {
        return super.name();
    }

    // K1
    // Uloga: bilo koja adresa.
    function symbol() public view override(ERC20, IEventGateToken) returns (string memory) {
        return super.symbol();
    }

    // K1
    // Uloga: bilo koja adresa. SPEC: K1.
    function decimals() public view override(ERC20, IEventGateToken) returns (uint8) {
        return super.decimals();
    }

    // K1
    // Uloga: bilo koja adresa. SPEC: K1.
    function totalSupply() public view override(ERC20, IEventGateToken) returns (uint256) {
        return super.totalSupply();
    }

    // K5
    // Uloga: bilo koja adresa.
    function owner() public view override(Ownable, IEventGateToken) returns (address) {
        return super.owner();
    }

    // K2
    // Uloga: bilo koja adresa.
    function allowance(address tokenOwner, address spender)
        public
        view
        override(ERC20, IEventGateToken)
        returns (uint256)
    {
        return super.allowance(tokenOwner, spender);
    }

    // K2
    // Uloga: kupac/nositelj EVT-a.
    function approve(address spender, uint256 amount)
        public
        override(ERC20, IEventGateToken)
        returns (bool)
    {
        return super.approve(spender, amount);
    }

    // K1, K3, K4
    // Uloga: bilo koja adresa.
    function balanceOf(address account)
        public
        view
        override(ERC20, IEventGateToken)
        returns (uint256)
    {
        return super.balanceOf(account);
    }

    // K2
    // Uloga: kupac/nositelj EVT-a. SPEC: K2.
    function transfer(address, uint256) public pure override(ERC20, IEventGateToken) returns (bool) {
        revert("Token not transferable");
    }

    // K2
    // Uloga: kupac/nositelj EVT-a. SPEC: K2.
    function transferFrom(address, address, uint256)
        public
        pure
        override(ERC20, IEventGateToken)
        returns (bool)
    {
        revert("Token not transferable");
    }

    // K5
    // Uloga: vlasnik ugovora. SPEC: K5.
    function addAdmin(address admin) external override {
        require(msg.sender == owner(), "Caller is not the owner");
        _admins[admin] = true;
        emit AdminAdded(admin);
    }

    // K5, K6
    // Uloga: vlasnik ugovora. SPEC: K5, K6.
    function removeAdmin(address admin) external override {
        require(msg.sender == owner(), "Caller is not the owner");
        require(admin != owner(), "Owner cannot be removed");
        _admins[admin] = false;
        emit AdminRemoved(admin);
    }

    // K5
    // Uloga: bilo koja adresa.
    function isAdmin(address account) external view override returns (bool) {
        return _admins[account];
    }

    // K7, K13
    // Uloga: administrator. SPEC: K7.
    function setMaxResalePercentage(uint256 percentage) external override {
        require(_admins[msg.sender], "Caller is not an administrator");
        require(percentage <= 120, "Resale percentage exceeds limit");
        _maxResalePercentage = percentage;
        emit MaxResalePercentageUpdated(percentage);
    }

    // K13
    // Uloga: bilo koja adresa. SPEC: K13.
    function maxResalePercentage() external view override returns (uint256) {
        return _maxResalePercentage;
    }

    // K7
    // Uloga: administrator. SPEC: K7.
    function authorizeOrganizer(address organizer) external override {
        require(_admins[msg.sender], "Caller is not an administrator");
        _organizers[organizer] = true;
        emit OrganizerAuthorized(organizer);
    }

    // K7
    // Uloga: administrator. SPEC: K7.
    function removeOrganizer(address organizer) external override {
        require(_admins[msg.sender], "Caller is not an administrator");
        _organizers[organizer] = false;
        emit OrganizerRemoved(organizer);
    }

    // K7
    // Uloga: bilo koja adresa.
    function isOrganizer(address account) external view override returns (bool) {
        return _organizers[account];
    }

    // K3, K4
    // Uloga: nositelj EVT-a. SPEC: K3, K4.
    function burn(uint256 amount) external override {
        require(balanceOf(msg.sender) >= amount, "Insufficient token balance");
        _burn(msg.sender, amount);
        emit TokensBurned(msg.sender, amount);
    }
}
