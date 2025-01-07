// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "./TransporterRegistry.sol";
import "./PackageManager.sol";

contract TransporterOperations {
    TransporterRegistry public transporterRegistry;
    PackageManager public packageManager;

    mapping(uint => uint[]) public transporterPackages; // Transportista ID => Lista de paquetes

    event PackageAssigned(uint transporterId, uint packageId);
    event PackageReceived(uint transporterId, uint packageId);
    event PackageDelivered(uint transporterId, uint packageId);

    constructor(address _transporterRegistry, address _packageManager) {
        transporterRegistry = TransporterRegistry(_transporterRegistry);
        packageManager = PackageManager(_packageManager);
    }

    modifier onlyActiveTransporter(uint _transporterId) {
        (, , , , bool isActive) = transporterRegistry.getTransporter(_transporterId);
        require(isActive, "Transportista no está activo");
        _;
    }

    function assignPackageToTransporter(uint _transporterId, uint _packageId) public {
        (, address transporterAddress, , , ) = transporterRegistry.getTransporter(_transporterId);

        // Asignar el transportista al paquete
        packageManager.assignTransporter(_packageId, transporterAddress);

        // Registrar el paquete asignado
        transporterPackages[_transporterId].push(_packageId);

        emit PackageAssigned(_transporterId, _packageId);
    }

    function confirmPackageReception(uint _transporterId, uint _packageId) public onlyActiveTransporter(_transporterId) {
        // Confirmar recepción de paquete por el transportista
        packageManager.updatePackageStatus(_packageId, "In Transit");
        emit PackageReceived(_transporterId, _packageId);
    }

    function confirmPackageDelivery(uint _transporterId, uint _packageId) public onlyActiveTransporter(_transporterId) {
        // Confirmar entrega del paquete al destinatario
        packageManager.updatePackageStatus(_packageId, "Delivered");
        emit PackageDelivered(_transporterId, _packageId);
    }

    function getAssignedPackages(uint _transporterId) public view returns (uint[] memory) {
        return transporterPackages[_transporterId];
    }
}
