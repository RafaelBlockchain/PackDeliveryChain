// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract TransporterRegistry {
    struct Transporter {
        uint id;
        address transporterAddress;
        string name;
        string location;
        string transportType; // Ejemplo: "Camión", "Barco", "Avión", etc.
        bool isActive;
    }

    address public admin;
    uint public transporterCount;
    mapping(uint => Transporter) public transporters;

    event TransporterRegistered(uint transporterId, address transporterAddress, string name);
    event TransporterUpdated(uint transporterId, string name, string location, string transportType, bool isActive);

    modifier onlyAdmin() {
        require(msg.sender == admin, "Solo el administrador puede realizar esta acción");
        _;
    }

    constructor() {
        admin = msg.sender;
        transporterCount = 0;
    }

    function registerTransporter(
        address _transporterAddress,
        string memory _name,
        string memory _location,
        string memory _transportType
    ) public onlyAdmin {
        transporterCount++;
        transporters[transporterCount] = Transporter(
            transporterCount,
            _transporterAddress,
            _name,
            _location,
            _transportType,
            true
        );
        emit TransporterRegistered(transporterCount, _transporterAddress, _name);
    }

    function updateTransporter(
        uint _transporterId,
        string memory _name,
        string memory _location,
        string memory _transportType,
        bool _isActive
    ) public onlyAdmin {
        Transporter storage transporter = transporters[_transporterId];
        transporter.name = _name;
        transporter.location = _location;
        transporter.transportType = _transportType;
        transporter.isActive = _isActive;
        emit TransporterUpdated(_transporterId, _name, _location, _transportType, _isActive);
    }

    function getTransporter(uint _transporterId) public view returns (
        address transporterAddress,
        string memory name,
        string memory location,
        string memory transportType,
        bool isActive
    ) {
        Transporter memory transporter = transporters[_transporterId];
        return (
            transporter.transporterAddress,
            transporter.name,
            transporter.location,
            transporter.transportType,
            transporter.isActive
        );
    }

    function getTotalTransporters() public view returns (uint) {
        return transporterCount;
    }
}
