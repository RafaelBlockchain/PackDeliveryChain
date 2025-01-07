// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "./PackDeliveryMain.sol";
import "./CustodianRegistry.sol";
import "./PackageManager.sol";

contract PackageDelivery {
    address public owner;
    address public packDeliveryMain;

    modifier onlyOwner() {
        require(msg.sender == owner, "Only owner can call this");
        _;
    }

    constructor(address _packDeliveryMain) {
        owner = msg.sender;
        packDeliveryMain = _packDeliveryMain;
    }

    function createPackage(
        address recipient,
        string memory origin,
        string memory destination,
        address secondaryCustodian
    ) public returns (uint256) {
        return PackDeliveryMain(packDeliveryMain).registerPackage(recipient, origin, destination, secondaryCustodian);
    }

    function assignTransporter(uint256 packageId, address transporter) public {
        PackDeliveryMain(packDeliveryMain).assignTransporter(packageId, transporter);
    }

    function markPackageAsDelivered(uint256 packageId) public {
        PackDeliveryMain(packDeliveryMain).markPackageAsDelivered(packageId);
    }

    function getPackageDetails(uint256 packageId) public view returns (
        address sender,
        address recipient,
        string memory origin,
        string memory destination,
        address assignedTransporter,
        address assignedSecondaryCustodian,
        uint256 timestampRegistered,
        uint256 timestampDelivered,
        PackageManager.PackageStatus status
    ) {
        PackageManager.Package memory pkg = PackageManager(packDeliveryMain).packages(packageId);
        return (
            pkg.sender,
            pkg.recipient,
            pkg.origin,
            pkg.destination,
            pkg.assignedTransporter,
            pkg.assignedSecondaryCustodian,
            pkg.timestampRegistered,
            pkg.timestampDelivered,
            pkg.status
        );
    }

    function getPackageTracking(uint256 packageId) public view returns (PackageManager.TrackingEvent[] memory) {
        return PackDeliveryMain(packDeliveryMain).getPackageTracking(packageId);
    }
}
