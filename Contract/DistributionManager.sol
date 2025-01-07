// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "./CustodianRegistry.sol";

contract DistributionManager {
    CustodianRegistry public custodianRegistry;

    // Evento para notificar la distribución
    event DistributionMade(address indexed to, uint256 amount);

    // Monto de distribución disponible
    uint256 public totalDistributionAmount;
    
    // Administrador del contrato
    address public admin;

    // Estructura para almacenar el porcentaje de distribución de cada custodio
    struct Distribution {
        address custodianAddress;
        uint256 percentage; // Porcentaje que el custodio recibirá (en base a 100)
    }

    // Mapeo de país -> distribución personalizada de custodios
    mapping(string => Distribution[]) public customDistributions;

    modifier onlyAdmin() {
        require(msg.sender == admin, "Solo el administrador puede realizar esta acción");
        _;
    }

    constructor(address _custodianRegistryAddress) {
        custodianRegistry = CustodianRegistry(_custodianRegistryAddress);
        admin = msg.sender;
    }

    // Establecer el monto total de distribución
    function setTotalDistributionAmount(uint256 amount) public onlyAdmin {
        totalDistributionAmount = amount;
    }

    // Establecer la distribución personalizada para un país
    function setCustomDistribution(
        string memory country,
        address[] memory custodians,
        uint256[] memory percentages
    ) public onlyAdmin {
        require(custodians.length == percentages.length, "Las longitudes deben coincidir");

        delete customDistributions[country]; // Limpiar la distribución anterior

        // Asignar la distribución personalizada
        for (uint256 i = 0; i < custodians.length; i++) {
            require(percentages[i] > 0, "El porcentaje debe ser mayor a 0");
            customDistributions[country].push(Distribution({
                custodianAddress: custodians[i],
                percentage: percentages[i]
            }));
        }
    }

    // Distribuir a los custodios con distribución personalizada para un país
    function distributeToCustomCustodians(string memory country) public onlyAdmin {
        uint256 totalPercentage = 0;
        Distribution[] memory distributions = customDistributions[country];

        // Calcular el porcentaje total asignado
        for (uint256 i = 0; i < distributions.length; i++) {
            totalPercentage += distributions[i].percentage;
        }

        require(totalPercentage == 100, "El porcentaje total debe ser igual a 100");

        // Distribuir los fondos
        for (uint256 i = 0; i < distributions.length; i++) {
            uint256 amount = (totalDistributionAmount * distributions[i].percentage) / 100;
            payable(distributions[i].custodianAddress).transfer(amount);
            emit DistributionMade(distributions[i].custodianAddress, amount);
        }
    }

    // Permite al contrato recibir fondos (para distribución)
    receive() external payable {}

    // Retirar fondos por el administrador
    function withdrawFunds(uint256 amount) public onlyAdmin {
        require(address(this).balance >= amount, "Fondos insuficientes");
        payable(admin).transfer(amount);
    }
}
