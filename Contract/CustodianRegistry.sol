// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract CustodianRegistry {
    struct Custodian {
        address custodianAddress;
        string location; // Ciudad o puerto
        string country;
        bool isPrimary; // True si es custodio principal
        string complianceStatus; // "Cumple", "No Cumple"
        uint256 lastAuditDate; // Fecha de la última auditoría
    }

    mapping(address => Custodian) public custodians;
    mapping(string => uint256) public primaryCustodiansCount; // País -> cantidad de custodios principales
    mapping(string => mapping(string => uint256)) public secondaryCustodiansCount; // País -> Ciudad -> cantidad de custodios secundarios
    mapping(address => uint256) public sanctions; // Mapeo de custodios con sanciones

    uint256 public constant MAX_PRIMARY_CUSTODIANS_PER_COUNTRY = 3;
    uint256 public constant MAX_SECONDARY_CUSTODIANS_PER_CITY = 2;

    address public admin;

    event CustodianRegistered(
        address indexed custodianAddress,
        string location,
        string country,
        bool isPrimary,
        string complianceStatus,
        uint256 lastAuditDate
    );

    event AdditionalPrimaryCustodianAuthorized(
        string country,
        address indexed custodianAddress
    );

    event CustodianAudited(
        address indexed custodianAddress,
        string complianceStatus,
        uint256 auditDate
    );

    event CustodianSanctioned(
        address indexed custodianAddress,
        uint256 sanctionAmount
    );

    modifier onlyAdmin() {
        require(msg.sender == admin, "Solo el administrador puede realizar esta acción");
        _;
    }

    constructor() {
        admin = msg.sender;
    }

    // Registrar un custodio principal (dentro del límite permitido)
    function registerPrimaryCustodian(
        address custodianAddress,
        string memory location,
        string memory country
    ) public onlyAdmin {
        require(primaryCustodiansCount[country] < MAX_PRIMARY_CUSTODIANS_PER_COUNTRY, "Se alcanzó el límite de custodios principales en este país");

        custodians[custodianAddress] = Custodian({
            custodianAddress: custodianAddress,
            location: location,
            country: country,
            isPrimary: true,
            complianceStatus: "Pendiente", // Estado inicial de cumplimiento
            lastAuditDate: block.timestamp // Fecha actual
        });

        primaryCustodiansCount[country]++;
        emit CustodianRegistered(custodianAddress, location, country, true, "Pendiente", block.timestamp);
    }

    // Registrar un custodio principal adicional (sobrepasando el límite permitido)
    function authorizeAdditionalPrimaryCustodian(
        address custodianAddress,
        string memory location,
        string memory country
    ) public onlyAdmin {
        custodians[custodianAddress] = Custodian({
            custodianAddress: custodianAddress,
            location: location,
            country: country,
            isPrimary: true,
            complianceStatus: "Pendiente", // Estado inicial de cumplimiento
            lastAuditDate: block.timestamp // Fecha actual
        });

        primaryCustodiansCount[country]++;
        emit AdditionalPrimaryCustodianAuthorized(country, custodianAddress);
    }

    // Registrar un custodio secundario
    function registerSecondaryCustodian(
        address custodianAddress,
        string memory city,
        string memory country
    ) public onlyAdmin {
        require(
            secondaryCustodiansCount[country][city] < MAX_SECONDARY_CUSTODIANS_PER_CITY,
            "Se alcanzó el límite de custodios secundarios en esta ciudad"
        );

        custodians[custodianAddress] = Custodian({
            custodianAddress: custodianAddress,
            location: city,
            country: country,
            isPrimary: false,
            complianceStatus: "Pendiente", // Estado inicial de cumplimiento
            lastAuditDate: block.timestamp // Fecha actual
        });

        secondaryCustodiansCount[country][city]++;
        emit CustodianRegistered(custodianAddress, city, country, false, "Pendiente", block.timestamp);
    }

    // Función para auditar un custodio
    function auditCustodian(address custodianAddress, string memory complianceStatus) public onlyAdmin {
        require(custodians[custodianAddress].custodianAddress != address(0), "El custodio no está registrado");

        custodians[custodianAddress].complianceStatus = complianceStatus;
        custodians[custodianAddress].lastAuditDate = block.timestamp;

        emit CustodianAudited(custodianAddress, complianceStatus, block.timestamp);
    }

    // Función para sancionar a un custodio
    function sanctionCustodian(address custodianAddress, uint256 sanctionAmount) public onlyAdmin {
        require(custodians[custodianAddress].custodianAddress != address(0), "El custodio no está registrado");

        sanctions[custodianAddress] += sanctionAmount;
        emit CustodianSanctioned(custodianAddress, sanctionAmount);
    }

    // Función para validar si una dirección es un custodio registrado
    function isCustodian(address custodianAddress) public view returns (bool) {
        return custodians[custodianAddress].custodianAddress != address(0);
    }

    // Función para obtener la información de un custodio
    function getCustodianInfo(address custodianAddress) public view returns (Custodian memory) {
        require(isCustodian(custodianAddress), "El custodio no está registrado");
        return custodians[custodianAddress];
    }

    // Función para obtener el estado de sanciones de un custodio
    function getCustodianSanctions(address custodianAddress) public view returns (uint256) {
        return sanctions[custodianAddress];
    }
}
