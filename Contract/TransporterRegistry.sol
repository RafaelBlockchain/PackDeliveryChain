// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract TransporterRegistry {
    // Estructura que almacena la información del transportista
    struct Transporter {
        uint id;
        address transporterAddress;
        string name;
        string location;
        string transportType; // Ejemplo: "Camión", "Barco", "Avión", etc.
        bool isActive; // Indica si el transportista está activo
    }

    address public admin; // Dirección del administrador del contrato
    uint public transporterCount; // Contador de transportistas registrados

    // Mapeo que vincula el ID de un transportista con su información
    mapping(uint => Transporter) public transporters;
    
    // Evento que se emite cuando se registra un nuevo transportista
    event TransporterRegistered(uint transporterId, address transporterAddress, string name);
    
    // Evento que se emite cuando se actualiza la información de un transportista
    event TransporterUpdated(uint transporterId, string name, string location, string transportType, bool isActive);
    
    // Modificador solo administrador
    modifier onlyAdmin() {
        require(msg.sender == admin, "Solo el administrador puede realizar esta acción");
        _;
    }

    // Constructor que establece al creador del contrato como administrador
    constructor() {
        admin = msg.sender;
        transporterCount = 0; // Inicializamos el contador de transportistas
    }

    // Función para registrar un nuevo transportista
    function registerTransporter(
        address _transporterAddress,
        string memory _name,
        string memory _location,
        string memory _transportType
    ) public onlyAdmin {
        transporterCount++; // Incrementar el contador de transportistas
        transporters[transporterCount] = Transporter(
            transporterCount,
            _transporterAddress,
            _name,
            _location,
            _transportType,
            true // El transportista está activo por defecto
        );

        emit TransporterRegistered(transporterCount, _transporterAddress, _name); // Emitir evento de registro
    }

    // Función para actualizar la información de un transportista
    function updateTransporter(
        uint _transporterId,
        string memory _name,
        string memory _location,
        string memory _transportType,
        bool _isActive
    ) public onlyAdmin {
        Transporter storage transporter = transporters[_transporterId]; // Acceder a los datos del transportista

        transporter.name = _name;
        transporter.location = _location;
        transporter.transportType = _transportType;
        transporter.isActive = _isActive;

        emit TransporterUpdated(_transporterId, _name, _location, _transportType, _isActive); // Emitir evento de actualización
    }

    // Función para consultar la información de un transportista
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

    // Función para obtener la cantidad de transportistas registrados
    function getTotalTransporters() public view returns (uint) {
        return transporterCount;
    }
}

