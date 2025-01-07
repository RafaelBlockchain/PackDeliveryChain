// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "./CustodianRegistry.sol";  // Suponemos que el contrato de custodia es un archivo separado

contract DistributionManager {
    CustodianRegistry public custodianRegistry;
    address public admin;

    // Estructura para almacenar los detalles de las tarifas distribuidas
    struct Distribution {
        uint256 totalAmount;        // Monto total a distribuir
        uint256 primaryAmount;      // Monto destinado a custodios principales
        uint256 secondaryAmount;    // Monto destinado a custodios secundarios
    }

    // Mapping de distribuciones por país
    mapping(string => Distribution) public distributions;

    // Eventos para realizar un seguimiento de las distribuciones
    event DistributionCreated(string country, uint256 totalAmount, uint256 primaryAmount, uint256 secondaryAmount);
    event FundsDistributed(string country, uint256 primaryAmount, uint256 secondaryAmount);

    modifier onlyAdmin() {
        require(msg.sender == admin, "Solo el administrador puede realizar esta acción");
        _;
    }

    constructor(address _custodianRegistry) {
        custodianRegistry = CustodianRegistry(_custodianRegistry);
        admin = msg.sender;
    }

    // Crear una distribución de tarifas para un país
    function createDistribution(
        string memory country,
        uint256 totalAmount,
        uint256 primaryAmount,
        uint256 secondaryAmount
    ) public onlyAdmin {
        require(totalAmount > 0, "El monto total debe ser mayor a cero");
        require(primaryAmount + secondaryAmount == totalAmount, "La suma de las tarifas no coincide con el monto total");

        distributions[country] = Distribution({
            totalAmount: totalAmount,
            primaryAmount: primaryAmount,
            secondaryAmount: secondaryAmount
        });

        emit DistributionCreated(country, totalAmount, primaryAmount, secondaryAmount);
    }

    // Distribuir fondos a los custodios principales y secundarios de un país
    function distributeFunds(string memory country) public onlyAdmin {
        Distribution memory distribution = distributions[country];

        require(distribution.totalAmount > 0, "No se ha creado una distribución para este pais");
        
        // Obtener la cantidad de custodios principales y secundarios
        uint256 primaryCount = custodianRegistry.primaryCustodiansCount(country);
        uint256 secondaryCount = 0;
        // Contar los custodios secundarios por ciudad dentro del país
        for (uint256 i = 0; i < custodianRegistry.getCities(country).length; i++) {
            secondaryCount += custodianRegistry.secondaryCustodiansCount(country, custodianRegistry.getCities(country)[i]);
        }

        // Distribuir a los custodios principales
        if (primaryCount > 0) {
            uint256 primaryShare = distribution.primaryAmount / primaryCount;
            for (uint256 i = 0; i < primaryCount; i++) {
                address custodianAddress = custodianRegistry.getPrimaryCustodianAddress(country, i);
                payable(custodianAddress).transfer(primaryShare);
            }
        }

        // Distribuir a los custodios secundarios
        if (secondaryCount > 0) {
            uint256 secondaryShare = distribution.secondaryAmount / secondaryCount;
            for (uint256 i = 0; i < secondaryCount; i++) {
                address custodianAddress = custodianRegistry.getSecondaryCustodianAddress(country, i);
                payable(custodianAddress).transfer(secondaryShare);
            }
        }

        emit FundsDistributed(country, distribution.primaryAmount, distribution.secondaryAmount);
    }

    // Función para recibir fondos del contrato
    receive() external payable {}

    // Obtener la cantidad total de fondos en el contrato
    function getContractBalance() public view returns (uint256) {
        return address(this).balance;
    }
}

