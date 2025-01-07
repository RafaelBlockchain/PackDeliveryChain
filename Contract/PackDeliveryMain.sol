// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "./PackageManager.sol";
import "./RouteManager.sol";

contract PackDeliveryMain {
    address public owner;
    address public packageManager;
    address public routeManager;

    modifier onlyOwner() {
        require(msg.sender == owner, "Only owner can call this");
        _;
    }

    constructor(address _packageManager, address _routeManager) {
        owner = msg.sender;
        packageManager = _packageManager;
        routeManager = _routeManager;
    }

    function registerPackage(
        address recipient,
        string memory origin,
        string memory destination,
        address secondaryCustodian
    ) public returns (uint256) {
        return PackageManager(packageManager).registerPackage(recipient, origin, destination, secondaryCustodian);
    }

    function assignRouteToPackage(uint256 packageId, uint256 routeId) public {
        PackageManager(packageManager).assignRouteToPackage(packageId, routeId);
    }

    function updatePackageStatus(
        uint256 packageId,
        PackageManager.PackageStatus status,
        string memory description
    ) public {
        PackageManager(packageManager).updatePackageStatus(packageId, status, description);
    }

    function createRoute(
        string memory origin,
        string memory destination,
        address[] memory transporters,
        uint256 estimatedTime
    ) public returns (uint256) {
        return RouteManager(routeManager).createRoute(origin, destination, transporters, estimatedTime);
    }

    function updateRoute(
        uint256 routeId,
        string memory origin,
        string memory destination,
        address[] memory transporters,
        uint256 estimatedTime
    ) public {
        RouteManager(routeManager).updateRoute(routeId, origin, destination, transporters, estimatedTime);
    }

    function deactivateRoute(uint256 routeId) public {
        RouteManager(routeManager).deactivateRoute(routeId);
    }

    function getRoute(uint256 routeId) public view returns (RouteManager.Route memory) {
        return RouteManager(routeManager).getRoute(routeId);
    }

    function getPackageRoutes(uint256 packageId) public view returns (uint256[] memory) {
        return PackageManager(packageManager).getPackageRoutes(packageId);
    }
}
