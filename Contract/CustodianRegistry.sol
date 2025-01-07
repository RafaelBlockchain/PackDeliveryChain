// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract CustodianRegistry {
    struct Custodian {
        address custodianAddress;
        string location; // Ciudad o puerto
        string country;
        bool isPrimary; // True si es custodio principal
    }

    mapping(address => Custodian) public custodians;
    mapping(string => uint256) public primaryCustodiansCount; // País -> cantidad de custodios principales
    mapping(string => mapping(string => uint256)) public secondaryCustodiansCount; // País -> Ciudad -> cantidad de custodios secundarios
    mapping(string => string[]) public countryCities; // País -> lista de ciudades con custodios secundarios

    uint256 public constant MAX_PRIMARY_CUSTODIANS_PER_COUNTRY = 3;
    uint256 public constant MAX_SECONDARY_CUSTODIANS_PER_CITY = 2;

    address public admin;

    event CustodianRegistered(
        address indexed custodianAddress,
        string location,
        string country,
        bool isPrimary
    );

    event AdditionalPrimaryCustodianAuthorized(
        string country,
        address indexed custodianAddress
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
            isPrimary: true
        });

        primaryCustodiansCount[country]++;
        emit CustodianRegistered(custodianAddress, location, country, true);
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
            isPrimary: true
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
            isPrimary: false
        });

        // Asegurarse de que la ciudad esté registrada en el país
        bool cityExists = false;
        for (uint256 i = 0; i < countryCities[country].length; i++) {
            if (keccak256(bytes(countryCities[country][i])) == keccak256(bytes(city))) {
                cityExists = true;
                break;
            }
        }
        if (!cityExists) {
            countryCities[country].push(city); // Agregar la ciudad si no existe
        }

        secondaryCustodiansCount[country][city]++;
        emit CustodianRegistered(custodianAddress, city, country, false);
    }

    // Validar si una dirección es un custodio registrado
    function isCustodian(address custodianAddress) public view returns (bool) {
        return custodians[custodianAddress].custodianAddress != address(0);
    }

    // Obtener la información de un custodio
    function getCustodianInfo(address custodianAddress) public view returns (Custodian memory) {
        require(isCustodian(custodianAddress), "El custodio no está registrado");
        return custodians[custodianAddress];
    }

    // Obtener todas las ciudades que tienen custodios secundarios en un país
    function getCities(string memory country) public view returns (string[] memory) {
        return countryCities[country];
    }

    // Obtener la dirección de un custodio principal dado su índice
    function getPrimaryCustodianAddress(string memory country, uint256 index) public view returns (address) {
        require(index < primaryCustodiansCount[country], "Índice fuera de rango");
        address[] memory primaryCustodians = new address[](primaryCustodiansCount[country]);
        uint256 count = 0;

        // Recopilar las direcciones de los custodios principales en el país
        for (uint256 i = 0; i < address(this).balance; i++) {
            if (custodians[address(i)].isPrimary && keccak256(bytes(custodians[address(i)].country)) == keccak256(bytes(country))) {
                primaryCustodians[count] = address(i);
                count++;
                if (count == primaryCustodiansCount[country]) {
                    break;
                }
            }
        }
        return primaryCustodians[index];
    }

    // Obtener la dirección de un custodio secundario dado su índice y ciudad
    function getSecondaryCustodianAddress(string memory country, string memory city, uint256 index) public view returns (address) {
        require(index < secondaryCustodiansCount[country][city], "Índice fuera de rango");
        address[] memory secondaryCustodians = new address[](secondaryCustodiansCount[country][city]);
        uint256 count = 0;

        // Recopilar las direcciones de los custodios secundarios en el país y la ciudad
        for (uint256 i = 0; i < address(this).balance; i++) {
            if (!custodians[address(i)].isPrimary && keccak256(bytes(custodians[address(i)].country)) == keccak256(bytes(country)) && keccak256(bytes(custodians[address(i)].location)) == keccak256(bytes(city))) {
                secondaryCustodians[count] = address(i);
                count++;
                if (count == secondaryCustodiansCount[country][city]) {
                    break;
                }
            }
        }
        return secondaryCustodians[index];
    }
}
