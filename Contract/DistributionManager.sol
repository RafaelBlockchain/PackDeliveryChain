// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "./CustodianRegistry.sol";

contract DistributionManager {
    CustodianRegistry public custodianRegistry;
    address public admin;
    uint256 public totalDistributionAmount;

    struct Distribution {
        address custodianAddress;
        uint256 percentage; // Porcentaje que el custodio recibirá (en base a 100)
    }

    mapping(string => Distribution[]) public customDistributions;

    event DistributionMade(address indexed to, uint256 amount);

    modifier onlyAdmin() {
        require(msg.sender == admin, "Solo el administrador puede realizar esta acción");
        _;
    }

    constructor(address _custodianRegistryAddress) {
        custodianRegistry = CustodianRegistry(_custodianRegistryAddress);
        admin = msg.sender;
    }

    // ** Funciones de Distribución **
    function setTotalDistributionAmount(uint256 amount) public onlyAdmin {
        totalDistributionAmount = amount;
    }

    function setCustomDistribution(
        string memory country,
        address[] memory custodians,
        uint256[] memory percentages
    ) public onlyAdmin {
        require(custodians.length == percentages.length, "Las longitudes deben coincidir");
        delete customDistributions[country];

        for (uint256 i = 0; i < custodians.length; i++) {
            require(percentages[i] > 0, "El porcentaje debe ser mayor a 0");
            customDistributions[country].push(Distribution({
                custodianAddress: custodians[i],
                percentage: percentages[i]
            }));
        }
    }

    function distributeToCustomCustodians(string memory country) public onlyAdmin {
        uint256 totalPercentage = 0;
        Distribution[] memory distributions = customDistributions[country];

        for (uint256 i = 0; i < distributions.length; i++) {
            totalPercentage += distributions[i].percentage;
        }

        require(totalPercentage == 100, "El porcentaje total debe ser igual a 100");

        for (uint256 i = 0; i < distributions.length; i++) {
            uint256 amount = (totalDistributionAmount * distributions[i].percentage) / 100;
            payable(distributions[i].custodianAddress).transfer(amount);
            emit DistributionMade(distributions[i].custodianAddress, amount);
        }
    }

    receive() external payable {}

    function withdrawFunds(uint256 amount) public onlyAdmin {
        require(address(this).balance >= amount, "Fondos insuficientes");
        payable(admin).transfer(amount);
    }
}
