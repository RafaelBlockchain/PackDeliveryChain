// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract PackageDelivery {

    enum Status { Pending, InTransit, Delivered }
    enum ShipmentType { Domestic, International }
    enum Role { Sender, Transporter, Custodian }

    struct Package {
        uint id;
        address sender;
        address receiver;
        ShipmentType shipmentType;
        uint[] transportersAssigned; // IDs de los transportistas asignados a cada etapa
        uint[] custodiansAssigned; // IDs de los custodios asignados a cada etapa
        Status status;
        uint creationTime;
        uint finalDeliveryTime;
    }

    struct Transporter {
        uint id;
        address transporterAddress;
        string name;
        string location;
        bool isActive;
    }

    struct Custodian {
        uint id;
        address custodianAddress;
        string name;
        string location;
        bool isActive;
    }

    address public admin;
    uint public packageCount;
    uint public transporterCount;
    uint public custodianCount;

    mapping(uint => Package) public packages;
    mapping(uint => Transporter) public transporters;
    mapping(uint => Custodian) public custodians;

    event PackageCreated(uint packageId, address sender, address receiver, ShipmentType shipmentType);
    event PackageStatusUpdated(uint packageId, Status status);
    event TransporterAssigned(uint packageId, uint transporterId);
    event CustodianAssigned(uint packageId, uint custodianId);
    event TransporterAssignedForPickup(uint packageId, uint transporterId, string city);
    event TransporterAssignedForDelivery(uint packageId, uint transporterId, string city);

    modifier onlyAdmin() {
        require(msg.sender == admin, "Solo el administrador puede realizar esta accion");
        _;
    }

    modifier onlySender(uint packageId) {
        require(msg.sender == packages[packageId].sender, "Solo el remitente puede realizar esta accion");
        _;
    }

    modifier onlyCustodian(uint packageId, string memory city) {
        // Verifica si el custodio es de la ciudad correspondiente (origen o destino)
        for (uint i = 0; i < packages[packageId].custodiansAssigned.length; i++) {
            if (keccak256(abi.encodePacked(custodians[packages[packageId].custodiansAssigned[i]].location)) == keccak256(abi.encodePacked(city))) {
                return;
            }
        }
        revert("El custodio no está autorizado para esta acción en esta ciudad");
    }

    modifier taskExists(uint packageId) {
        require(packageId > 0 && packageId <= packageCount, "El paquete no existe");
        _;
    }

    constructor() {
        admin = msg.sender;
        packageCount = 0;
        transporterCount = 0;
        custodianCount = 0;
    }

    function createPackage(
        address _receiver,
        ShipmentType _shipmentType
    ) public {
        packageCount++;
        packages[packageCount] = Package({
            id: packageCount,
            sender: msg.sender,
            receiver: _receiver,
            shipmentType: _shipmentType,
            transportersAssigned: new uint          custodiansAssigned: new uint ,
       status: Status.Pending,
            creationTime: block.timestamp,
            finalDeliveryTime: 0
        });

        emit PackageCreated(packageCount, msg.sender, _receiver, _shipmentType);
    }

    function assignTransporterForPickup(uint _packageId, uint _transporterId, string memory city) public taskExists(_packageId) onlyCustodian(_packageId, city) {
        Package storage package = packages[_packageId];
        package.transportersAssigned.push(_transporterId);
        emit TransporterAssignedForPickup(_packageId, _transporterId, city);
    }

    function assignTransporterForDelivery(uint _packageId, uint _transporterId, string memory city) public taskExists(_packageId) onlyCustodian(_packageId, city) {
        Package storage package = packages[_packageId];
        package.transportersAssigned.push(_transporterId);
        emit TransporterAssignedForDelivery(_packageId, _transporterId, city);
    }

    function assignCustodian(uint _packageId, uint _custodianId) public onlyAdmin taskExists(_packageId) {
        Package storage package = packages[_packageId];
        package.custodiansAssigned.push(_custodianId);
        emit CustodianAssigned(_packageId, _custodianId);
    }

    function updatePackageStatus(uint _packageId, Status _status) public taskExists(_packageId) {
        Package storage package = packages[_packageId];
        package.status = _status;
        if (_status == Status.Delivered) {
            package.finalDeliveryTime = block.timestamp;
        }
        emit PackageStatusUpdated(_packageId, _status);
    }

    function getPackageDetails(uint _packageId) public view taskExists(_packageId) returns (
        address sender,
        address receiver,
        ShipmentType shipmentType,
        Status status,
        uint creationTime,
        uint finalDeliveryTime
    ) {
        Package memory package = packages[_packageId];
        return (package.sender, package.receiver, package.shipmentType, package.status, package.creationTime, package.finalDeliveryTime);
    }

    // Función para agregar un nuevo transportista
    function addTransporter(address _transporterAddress, string memory _name, string memory _location) public onlyAdmin {
        transporterCount++;
        transporters[transporterCount] = Transporter(transporterCount, _transporterAddress, _name, _location, true);
    }

    // Función para agregar un nuevo custodio
    function addCustodian(address _custodianAddress, string memory _name, string memory _location) public onlyAdmin {
        custodianCount++;
        custodians[custodianCount] = Custodian(custodianCount, _custodianAddress, _name, _location, true);
    }
}
