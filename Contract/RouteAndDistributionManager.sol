// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "./CustodianRegistry.sol";

contract RouteAndDistributionManager {
    // ** Estructuras y variables de distribución **
    CustodianRegistry public custodianRegistry;
    address public admin;
    uint256 public totalDistributionAmount;

    struct Distribution {
        address custodianAddress;
        uint256 percentage; // Porcentaje que el custodio recibirá (en base a 100)
    }

    mapping(string => Distribution[]) public customDistributions;
    
    event DistributionMade(address indexed to, uint256 amount);

    // ** Estructuras y variables de rutas **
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

    // Constructor
    constructor(address _custodianRegistryAddress) {
        custodianRegistry = CustodianRegistry(_custodianRegistryAddress);
        admin = msg.sender;
    }

    // ** Funciones de Distribución **
    function setTotalDistributionAmount(uint256 amount) public onlyAdmin {
        totalDistributionAmount = amount;
    }

    function setCustomDistribution(
        string memory country,
        address[] memory custodians,
        uint256[] memory percentages
    ) public onlyAdmin {
        require(custodians.length == percentages.length, "Las longitudes deben coincidir");
        delete customDistributions[country];

        for (uint256 i = 0; i < custodians.length; i++) {
            require(percentages[i] > 0, "El porcentaje debe ser mayor a 0");
            customDistributions[country].push(Distribution({
                custodianAddress: custodians[i],
                percentage: percentages[i]
            }));
        }
    }

    function distributeToCustomCustodians(string memory country) public onlyAdmin {
        uint256 totalPercentage = 0;
        Distribution[] memory distributions = customDistributions[country];

        for (uint256 i = 0; i < distributions.length; i++) {
            totalPercentage += distributions[i].percentage;
        }

        require(totalPercentage == 100, "El porcentaje total debe ser igual a 100");

        for (uint256 i = 0; i < distributions.length; i++) {
            uint256 amount = (totalDistributionAmount * distributions[i].percentage) / 100;
            payable(distributions[i].custodianAddress).transfer(amount);
            emit DistributionMade(distributions[i].custodianAddress, amount);
        }
    }

    receive() external payable {}

    function withdrawFunds(uint256 amount) public onlyAdmin {
        require(address(this).balance >= amount, "Fondos insuficientes");
        payable(admin).transfer(amount);
    }

    // ** Funciones de Rutas **
    function createRoute(
        string memory origin,
        string memory destination,
        address[] memory transporters,
        uint256 estimatedTime
    ) public returns (uint256) {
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
    ) public onlyActiveRoute(routeId) {
        Route storage route = routes[routeId];
        route.origin = origin;
        route.destination = destination;
        route.transporters = transporters;
        route.estimatedTime = estimatedTime;

        emit RouteUpdated(routeId, origin, destination);
    }

    function assignRouteToPackage(uint256 packageId, uint256 routeId) public onlyActiveRoute(routeId) {
        packageRoutes[packageId].push(routeId);
        emit RouteAssignedToPackage(packageId, routeId);
    }

    function deactivateRoute(uint256 routeId) public onlyActiveRoute(routeId) {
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
