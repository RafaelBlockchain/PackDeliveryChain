// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "./RouteManager.sol";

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
        uint256[] assignedRoutes;  // Rutas asignadas al paquete
    }

    struct TrackingEvent {
        uint256 packageId;
        string eventDescription;
        uint256 timestamp;
    }

    mapping(uint256 => Package) public packages;
    mapping(uint256 => TrackingEvent[]) public trackingEvents;
    uint256 public packageCounter;
    
    RouteManager routeManager;

    event PackageRegistered(uint256 indexed packageId, address sender, address recipient, string origin, string destination);
    event TransporterAssigned(uint256 indexed packageId, address transporter);
    event PackageStatusUpdated(uint256 indexed packageId, PackageStatus status, string description);
    event RouteAssignedToPackage(uint256 indexed packageId, uint256 routeId);

    modifier onlyAssignedTransporter(uint256 packageId) {
        require(packages[packageId].assignedTransporter == msg.sender, "Not the assigned transporter");
        _;
    }

    constructor(address _routeManager) {
        routeManager = RouteManager(_routeManager);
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
            status: PackageStatus.Registered,
            assignedRoutes: new uint256   // Inicia sin rutas asignadas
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

    function assignRouteToPackage(uint256 packageId, uint256 routeId) public {
        routeManager.assignRouteToPackage(packageId, routeId);
        packages[packageId].assignedRoutes.push(routeId);
        emit RouteAssignedToPackage(packageId, routeId);
    }

    function getPackageTracking(uint256 packageId) public view returns (TrackingEvent[] memory) {
        return trackingEvents[packageId];
    }

    function getPackageRoutes(uint256 packageId) public view returns (uint256[] memory) {
        return packages[packageId].assignedRoutes;
    }
}
