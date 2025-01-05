// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "./CustodianRegistry.sol";
import "./PackageManager.sol";

contract PackDeliveryMain {
    address public owner;
    address public custodianRegistry;
    address public packageManager;

    modifier onlyOwner() {
        require(msg.sender == owner, "Only owner can call this");
        _;
    }

    constructor(address _custodianRegistry, address _packageManager) {
        owner = msg.sender;
        custodianRegistry = _custodianRegistry;
        packageManager = _packageManager;
    }

    function registerPackage(
        address recipient,
        string memory origin,
        string memory destination
    ) public returns (uint256) {
        return PackageManager(packageManager).registerPackage(recipient, origin, destination);
    }

    function assignTransporter(uint256 packageId, address transporter) public {
        PackageManager(packageManager).assignTransporter(packageId, transporter);
    }

    function markPackageAsDelivered(uint256 packageId) public {
        PackageManager(packageManager).markAsDelivered(packageId);
    }

    function getPackageStatus(uint256 packageId) public view returns (PackageManager.PackageStatus) {
        return PackageManager(packageManager).getPackageStatus(packageId);
    }
}
