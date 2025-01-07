// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract PackageManager {
    enum PackageStatus { Registered, InTransit, AtCustodianSecondary, AtCustodianPrimary, Delivered, Failed }

    struct Package {
        uint256 id;
        address sender;
        address recipient;
        string origin;
        string destination;
        address assignedTransporter;
        address assignedSecondaryCustodian;
        uint256 timestampRegistered;
        uint256 timestampDelivered;
        PackageStatus status;
    }

    struct TrackingEvent {
        uint256 packageId;
        string eventDescription;
        uint256 timestamp;
    }

    mapping(uint256 => Package) public packages;
    mapping(uint256 => TrackingEvent[]) public trackingEvents;
    uint256 public packageCounter;

    event PackageRegistered(uint256 indexed packageId, address sender, address recipient, string origin, string destination);
    event TransporterAssigned(uint256 indexed packageId, address transporter);
    event PackageStatusUpdated(uint256 indexed packageId, PackageStatus status, string description);

    modifier onlyAssignedTransporter(uint256 packageId) {
        require(packages[packageId].assignedTransporter == msg.sender, "Not the assigned transporter");
        _;
    }

    function registerPackage(
        address recipient,
        string memory origin,
        string memory destination,
        address secondaryCustodian
    ) public returns (uint256) {
        packageCounter++;

        packages[packageCounter] = Package({
            id: packageCounter,
            sender: msg.sender,
            recipient: recipient,
            origin: origin,
            destination: destination,
            assignedTransporter: address(0),
            assignedSecondaryCustodian: secondaryCustodian,
            timestampRegistered: block.timestamp,
            timestampDelivered: 0,
            status: PackageStatus.Registered
        });

        emit PackageRegistered(packageCounter, msg.sender, recipient, origin, destination);
        return packageCounter;
    }

    function updatePackageStatus(
        uint256 packageId,
        PackageStatus status,
        string memory description
    ) public {
        packages[packageId].status = status;

        trackingEvents[packageId].push(TrackingEvent({
            packageId: packageId,
            eventDescription: description,
            timestamp: block.timestamp
        }));

        emit PackageStatusUpdated(packageId, status, description);
    }

    function getPackageTracking(uint256 packageId) public view returns (TrackingEvent[] memory) {
        return trackingEvents[packageId];
    }

    function assignTransporter(uint256 packageId, address transporter) public {
        require(packages[packageId].assignedTransporter == address(0), "Transporter already assigned");
        packages[packageId].assignedTransporter = transporter;

        emit TransporterAssigned(packageId, transporter);
    }

    function markPackageAsDelivered(uint256 packageId) public {
        require(packages[packageId].status != PackageStatus.Delivered, "Package already delivered");

        packages[packageId].status = PackageStatus.Delivered;
        packages[packageId].timestampDelivered = block.timestamp;

        trackingEvents[packageId].push(TrackingEvent({
            packageId: packageId,
            eventDescription: "Package Delivered",
            timestamp: block.timestamp
        }));

        emit PackageStatusUpdated(packageId, PackageStatus.Delivered, "Package Delivered");
    }

    function getPackageStatus(uint256 packageId) public view returns (PackageStatus) {
        return packages[packageId].status;
    }
}
