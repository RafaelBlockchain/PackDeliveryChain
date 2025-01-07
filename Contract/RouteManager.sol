// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract RouteManager {
    address public admin;

    struct Route {
        uint256 id;
        string origin;
        string destination;
        address[] transporters;
        uint256 estimatedTime;
        bool isActive;
    }

    uint256 public routeCounter;
    mapping(uint256 => Route) public routes;
    mapping(uint256 => uint256[]) public packageRoutes;

    event RouteCreated(uint256 routeId, string origin, string destination);
    event RouteUpdated(uint256 routeId, string origin, string destination);
    event RouteDeactivated(uint256 routeId);
    event RouteAssignedToPackage(uint256 packageId, uint256 routeId);

    modifier onlyAdmin() {
        require(msg.sender == admin, "Solo el administrador puede realizar esta acción");
        _;
    }

    modifier onlyActiveRoute(uint256 routeId) {
        require(routes[routeId].isActive, "Route is not active");
        _;
    }

    constructor() {
        admin = msg.sender;
    }

    // ** Funciones de Rutas **
    function createRoute(
        string memory origin,
        string memory destination,
        address[] memory transporters,
        uint256 estimatedTime
    ) public onlyAdmin returns (uint256) {
        routeCounter++;
        routes[routeCounter] = Route({
            id: routeCounter,
            origin: origin,
            destination: destination,
            transporters: transporters,
            estimatedTime: estimatedTime,
            isActive: true
        });

        emit RouteCreated(routeCounter, origin, destination);
        return routeCounter;
    }

    function updateRoute(
        uint256 routeId,
        string memory origin,
        string memory destination,
        address[] memory transporters,
        uint256 estimatedTime
    ) public onlyActiveRoute(routeId) onlyAdmin {
        Route storage route = routes[routeId];
        route.origin = origin;
        route.destination = destination;
        route.transporters = transporters;
        route.estimatedTime = estimatedTime;

        emit RouteUpdated(routeId, origin, destination);
    }

    function assignRouteToPackage(uint256 packageId, uint256 routeId) public onlyActiveRoute(routeId) onlyAdmin {
        packageRoutes[packageId].push(routeId);
        emit RouteAssignedToPackage(packageId, routeId);
    }

    function deactivateRoute(uint256 routeId) public onlyActiveRoute(routeId) onlyAdmin {
        routes[routeId].isActive = false;
        emit RouteDeactivated(routeId);
    }

    function getRoute(uint256 routeId) public view returns (Route memory) {
        return routes[routeId];
    }

    function getPackageRoutes(uint256 packageId) public view returns (uint256[] memory) {
        return packageRoutes[packageId];
    }
}
