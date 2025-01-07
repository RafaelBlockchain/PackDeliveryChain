// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract PackageManager {
    struct Package {
        uint id;
        address sender;
        address recipient;
        address transporter;
        string status; // Ejemplo: "Created", "In Transit", "Delivered"
        string details;
    }

    address public admin;
    uint public packageCount;
    mapping(uint => Package) public packages;

    event PackageCreated(uint packageId, address sender, address recipient, string details);
    event PackageStatusUpdated(uint packageId, string status);

    modifier onlyAdmin() {
        require(msg.sender == admin, "Solo el administrador puede realizar esta acción");
        _;
    }

    constructor() {
        admin = msg.sender;
        packageCount = 0;
    }

    function createPackage(address _recipient, string memory _details) public {
        packageCount++;
        packages[packageCount] = Package(
            packageCount,
            msg.sender,
            _recipient,
            address(0), // Transportista inicialmente no asignado
            "Created", // Estado inicial
            _details
        );

        emit PackageCreated(packageCount, msg.sender, _recipient, _details);
    }

    function updatePackageStatus(uint _packageId, string memory _status) public {
        packages[_packageId].status = _status;
        emit PackageStatusUpdated(_packageId, _status);
    }

    function assignTransporter(uint _packageId, address _transporterAddress) public {
        packages[_packageId].transporter = _transporterAddress;
    }

    function getPackage(uint _packageId) public view returns (
        uint id,
        address sender,
        address recipient,
        address transporter,
        string memory status,
        string memory details
    ) {
        Package memory package = packages[_packageId];
        return (
            package.id,
            package.sender,
            package.recipient,
            package.transporter,
            package.status,
            package.details
        );
    }
}
