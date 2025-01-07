// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "./PackageManager.sol";  // Importar el contrato de gestión de paquetes.

contract TransporterManager {
    struct Transporter {
        address transporterAddress;
        string name;
        uint256 assignedPackageId;
        string status;
    }

    mapping(address => Transporter) public transporters;
    mapping(uint256 => address) public packageToTransporter;  // Relacionamos paquetes con transportistas.
    
    event TransporterAssigned(uint256 packageId, address transporter);
    event TransporterStatusUpdated(address transporter, string status);
    
    PackageManager public packageManager;
    
    constructor(address _packageManagerAddress) {
        packageManager = PackageManager(_packageManagerAddress);
    }

    function assignTransporterToPackage(uint256 _packageId, address _transporter) public {
        require(_packageId > 0, "Invalid package ID");
        require(packageManager.packages(_packageId).timestamp != 0, "Package not found");
        
        Transporter storage transporter = transporters[_transporter];
        transporter.transporterAddress = _transporter;
        transporter.assignedPackageId = _packageId;
        transporter.status = "Assigned";
        
        packageToTransporter[_packageId] = _transporter;
        emit TransporterAssigned(_packageId, _transporter);
    }

    function updateTransporterStatus(address _transporter, string memory _status) public {
        require(bytes(transporters[_transporter].name).length > 0, "Transporter not assigned");
        
        transporters[_transporter].status = _status;
        emit TransporterStatusUpdated(_transporter, _status);
    }

    function getTransporterDetails(address _transporter) public view returns (string memory name, uint256 assignedPackageId, string memory status) {
        require(bytes(transporters[_transporter].name).length > 0, "Transporter not assigned");
        Transporter memory transporter = transporters[_transporter];
        return (transporter.name, transporter.assignedPackageId, transporter.status);
    }
}
