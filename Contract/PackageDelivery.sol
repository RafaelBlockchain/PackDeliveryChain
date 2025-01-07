// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract PackageDelivery {
    enum PackageStatus { Pending, InTransit, Delivered }

    struct Package {
        uint256 id;
        string originCountry;
        string destinationCountry;
        string currentLocation;
        address currentCustodian;
        address sender; // Remitente del paquete
        address recipient; // Destinatario del paquete
        PackageStatus status;
        uint256 timestamp; // Marca de tiempo para validaciones
    }

    mapping(uint256 => Package) public packages;
    uint256 public packageCount;

    address public admin;

    event PackageCreated(uint256 packageId, string origin, string destination);
    event PackageTransferred(
        uint256 packageId,
        address indexed fromCustodian,
        address indexed toCustodian,
        string location
    );
    event PackageDelivered(uint256 packageId, string finalLocation, address recipient);

    modifier onlyCustodian() {
        require(isCustodian(msg.sender), "Solo custodios pueden realizar esta acción");
        _;
    }

    modifier onlyAdmin() {
        require(msg.sender == admin, "Solo el administrador puede realizar esta acción");
        _;
    }

    constructor() {
        admin = msg.sender;
    }

    // Validar si un custodio (principal o secundario) está registrado
    function isCustodian(address custodian) public view returns (bool) {
        // Aquí llamaríamos al contrato de custodia para validar el registro
        // Ejemplo: CustodianRegistry(custodianRegistry).isRegistered(custodian);
        return true; // Placeholder
    }

    // Crear un nuevo paquete
    function createPackage(
        string memory originCountry,
        string memory destinationCountry,
        address sender,
        address recipient,
        address custodian
    ) public onlyCustodian returns (uint256) {
        require(isCustodian(custodian), "El custodio inicial no está registrado");

        packageCount++;
        packages[packageCount] = Package({
            id: packageCount,
            originCountry: originCountry,
            destinationCountry: destinationCountry,
            currentLocation: originCountry,
            currentCustodian: custodian,
            sender: sender,
            recipient: recipient,
            status: PackageStatus.Pending,
            timestamp: block.timestamp
        });

        emit PackageCreated(packageCount, originCountry, destinationCountry);
        return packageCount;
    }

    // Transferir un paquete entre custodios
    function transferPackage(
        uint256 packageId,
        address toCustodian,
        string memory newLocation
    ) public onlyCustodian {
        Package storage package = packages[packageId];

        require(package.status == PackageStatus.InTransit || package.status == PackageStatus.Pending, 
            "El paquete no está disponible para transferencia");

        require(isCustodian(toCustodian), "El custodio de destino no está registrado");

        // Lógica de validación del flujo de paquetes
        if (
            keccak256(abi.encodePacked(package.originCountry)) ==
            keccak256(abi.encodePacked(package.destinationCountry))
        ) {
            // Envío nacional: permitido entre custodios secundarios
            require(
                isSecondaryCustodian(msg.sender) && isSecondaryCustodian(toCustodian),
                "Solo custodios secundarios pueden manejar paquetes nacionales"
            );
        } else {
            // Envío internacional: debe pasar por custodios principales
            if (keccak256(abi.encodePacked(package.currentLocation)) ==
                keccak256(abi.encodePacked(package.originCountry))
            ) {
                require(
                    isPrimaryCustodian(msg.sender),
                    "Un custodio principal debe manejar la salida del país de origen"
                );
            }

            if (keccak256(abi.encodePacked(newLocation)) ==
                keccak256(abi.encodePacked(package.destinationCountry))
            ) {
                require(
                    isPrimaryCustodian(toCustodian),
                    "Un custodio principal debe manejar la entrada al país de destino"
                );
            }
        }

        // Actualizar información del paquete
        package.currentCustodian = toCustodian;
        package.currentLocation = newLocation;
        package.timestamp = block.timestamp;

        emit PackageTransferred(packageId, msg.sender, toCustodian, newLocation);
    }

    // Finalizar la entrega del paquete
    function deliverPackage(uint256 packageId, string memory finalLocation) public onlyCustodian {
        Package storage package = packages[packageId];

        require(package.status == PackageStatus.InTransit, "El paquete no está en tránsito");
        require(
            keccak256(abi.encodePacked(package.destinationCountry)) == 
                keccak256(abi.encodePacked(finalLocation)),
            "La ubicación final no coincide con el país de destino"
        );

        package.status = PackageStatus.Delivered;
        package.currentLocation = finalLocation;
        package.timestamp = block.timestamp;

        emit PackageDelivered(packageId, finalLocation, package.recipient);
    }

    // Validar si un custodio es secundario (placeholder para demo)
    function isSecondaryCustodian(address custodian) internal pure returns (bool) {
        // Lógica para validar custodio secundario
        return true;
    }

    // Validar si un custodio es principal (placeholder para demo)
    function isPrimaryCustodian(address custodian) internal pure returns (bool) {
        // Lógica para validar custodio principal
        return true;
    }
}
