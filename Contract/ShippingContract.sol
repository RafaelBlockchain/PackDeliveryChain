// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract  {
    struct Package {
        string originRegion;
        string destinationRegion;
        uint256 weight; // Weight in kilograms
        uint256 declaredValue; // Value declared for the package
        bool express; // Express shipping option
    }

    // Tarifas base por región
    mapping(string => mapping(string => uint256)) public baseRates;

    // Tarifas por kilogramo
    uint256[] public weightRates = [
        87,   // 1 kg
        144,  // 2 kg
        180,  // 3 kg
        208,  // 4 kg
        225,  // 5 kg
        247,  // 6 kg
        267,  // 7 kg
        284,  // 8 kg
        292,  // 9 kg
        299   // 10 kg
    ];
    uint256 public weightRate11To15 = 369;
    uint256 public weightRate16To20 = 419;
    uint256 public additionalRatePerKg = 899; // $8.99 in cents

    // Costos adicionales
    uint256 public declaredValueFee = 25; // 2.5% in basis points
    uint256 public expressFee = 30; // 30% in basis points

    // Eventos
    event ShippingCostCalculated(address indexed user, uint256 totalCost);

    constructor() {
        // Inicialización de tarifas base por región
        baseRates["North America & Central America"]["North America & Central America"] = 15;
        baseRates["North America & Central America"]["South America"] = 20;
        baseRates["North America & Central America"]["Caribbean"] = 18;
        baseRates["North America & Central America"]["Europe"] = 25;
        baseRates["North America & Central America"]["Africa"] = 30;
        baseRates["North America & Central America"]["Asia"] = 35;
        baseRates["North America & Central America"]["MENA"] = 28;
        baseRates["North America & Central America"]["Oceania"] = 40;

        // Añadir las tarifas para otras regiones aquí...
        // Ejemplo:
        baseRates["South America"]["North America & Central America"] = 20;
        baseRates["South America"]["South America"] = 15;
        // Y así sucesivamente...
    }

    function calculateShippingCost(Package memory pkg) public view returns (uint256) {
        // Verificar tarifa base
        uint256 baseRate = baseRates[pkg.originRegion][pkg.destinationRegion];
        require(baseRate > 0, "Tarifa base no disponible para las regiones seleccionadas");

        // Calcular tarifa por peso
        uint256 weightCost = 0;
        if (pkg.weight >= 1 && pkg.weight <= 10) {
            weightCost = weightRates[pkg.weight - 1];
        } else if (pkg.weight >= 11 && pkg.weight <= 15) {
            weightCost = weightRate11To15;
        } else if (pkg.weight >= 16 && pkg.weight <= 20) {
            weightCost = weightRate16To20;
        } else if (pkg.weight > 20) {
            weightCost = weightRate16To20 + ((pkg.weight - 20) * additionalRatePerKg) / 100; // Convert cents to dollars
        } else {
            revert("Peso inválido");
        }

        // Calcular costo adicional por valor declarado
        uint256 valueCost = (pkg.declaredValue * declaredValueFee) / 1000; // Dividir por 1000 para usar basis points

        // Calcular costo total
        uint256 totalCost = baseRate + weightCost + valueCost;

        // Agregar costo express si aplica
        if (pkg.express) {
            totalCost += (totalCost * expressFee) / 100;
        }

        return totalCost;
    }

    function getEstimatedDeliveryTime(uint256 weight, bool express) public pure returns (string memory) {
        if (weight >= 1 && weight <= 5) {
            return express ? "5-7 dias habiles" : "10-15 dias habiles";
        } else if (weight >= 6 && weight <= 20) {
            return express ? "8-10 dias habiles" : "15-20 dias habiles";
        } else if (weight > 20) {
            return express ? "12-15 dias habiles" : "20-25 dias habiles";
        } else {
            revert("Peso inválido para estimar tiempo de entrega");
        }
    }

    function calculateShipping(Package memory pkg) public returns (uint256) {
        uint256 totalCost = calculateShippingCost(pkg);
        emit ShippingCostCalculated(msg.sender, totalCost);
        return totalCost;
    }
}
