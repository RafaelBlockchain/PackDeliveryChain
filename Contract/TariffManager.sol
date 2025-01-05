// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract TariffManager {
    address public admin;
    uint256 public maxDeclaredValue = 2500; // Valor máximo permitido a declarar

    struct Tariff {
        uint256 minWeight; // Peso mínimo del rango (en kg)
        uint256 maxWeight; // Peso máximo del rango (en kg)
        uint256 price;     // Precio fijo para el rango (en USD con 2 decimales)
    }

    Tariff[] public tariffs;
    uint256 public pricePerKgOver25 = 49; // Precio por kilogramo adicional para >25kg (en centavos de USD)
    uint256 public insuranceRate = 359;  // Porcentaje del seguro como base 10000 (3.59%)

    event TariffUpdated(uint256 index, uint256 minWeight, uint256 maxWeight, uint256 price);
    event MaxDeclaredValueUpdated(uint256 newMaxDeclaredValue);
    event InsuranceRateUpdated(uint256 newInsuranceRate);
    event PricePerKgOver25Updated(uint256 newPricePerKg);

    modifier onlyAdmin() {
        require(msg.sender == admin, "Solo el administrador puede realizar esta acción");
        _;
    }

    constructor() {
        admin = msg.sender;

        // Inicializamos las tarifas nacionales
        tariffs.push(Tariff(0, 1, 695));        // USD $6.95 para 0-1 kg
        tariffs.push(Tariff(1, 3, 895));        // USD $8.95 para 1.1-3 kg
        tariffs.push(Tariff(3, 10, 1095));      // USD $10.95 para 3.1-10 kg
        tariffs.push(Tariff(10, 25, 1295));     // USD $12.95 para 10.1-25 kg
    }

    /// @notice Calcula el costo total del envío, incluido el seguro
    /// @param weight Peso del paquete (en kg con dos decimales, por ejemplo 10.25 kg = 1025)
    /// @param declaredValue Valor declarado del paquete (en USD con 2 decimales, por ejemplo $100.50 = 10050)
    /// @return shippingCost Costo del envío en centavos de USD
    /// @return insuranceCost Costo del seguro en centavos de USD
    /// @return totalCost Costo total (envío + seguro) en centavos de USD
    function calculateShippingCost(uint256 weight, uint256 declaredValue)
        public
        view
        returns (uint256 shippingCost, uint256 insuranceCost, uint256 totalCost)
    {
        require(declaredValue <= maxDeclaredValue * 100, "El valor declarado supera el límite permitido");

        // Determinamos el costo base del envío según el peso
        if (weight > 2500) {
            // Para pesos >25 kg, calculamos el costo base por kg adicional
            uint256 extraWeight = weight - 2500; // Peso por encima de 25 kg
            shippingCost = tariffs[3].price + (extraWeight * pricePerKgOver25) / 100; // Sumamos tarifa base + extra
        } else {
            // Para pesos <=25 kg, buscamos la tarifa correspondiente
            for (uint256 i = 0; i < tariffs.length; i++) {
                if (weight > tariffs[i].minWeight * 100 && weight <= tariffs[i].maxWeight * 100) {
                    shippingCost = tariffs[i].price;
                    break;
                }
            }
        }

        // Calculamos el costo del seguro (3.59% del valor declarado)
        insuranceCost = (declaredValue * insuranceRate) / 10000;

        // Costo total = Costo de envío + Costo del seguro
        totalCost = shippingCost + insuranceCost;
    }

    /// @notice Permite al administrador actualizar las tarifas
    /// @param index Índice de la tarifa en la lista
    /// @param minWeight Nuevo peso mínimo (en kg)
    /// @param maxWeight Nuevo peso máximo (en kg)
    /// @param price Nuevo precio (en centavos de USD)
    function updateTariff(uint256 index, uint256 minWeight, uint256 maxWeight, uint256 price) public onlyAdmin {
        require(index < tariffs.length, "Índice de tarifa no válido");

        tariffs[index] = Tariff(minWeight, maxWeight, price);
        emit TariffUpdated(index, minWeight, maxWeight, price);
    }

    /// @notice Permite al administrador actualizar el valor máximo declarado permitido
    /// @param newMaxDeclaredValue Nuevo valor máximo (en USD)
    function updateMaxDeclaredValue(uint256 newMaxDeclaredValue) public onlyAdmin {
        maxDeclaredValue = newMaxDeclaredValue;
        emit MaxDeclaredValueUpdated(newMaxDeclaredValue);
    }

    /// @notice Permite al administrador actualizar el porcentaje del seguro
    /// @param newInsuranceRate Nuevo porcentaje del seguro (en base 10000, por ejemplo, 359 = 3.59%)
    function updateInsuranceRate(uint256 newInsuranceRate) public onlyAdmin {
        insuranceRate = newInsuranceRate;
        emit InsuranceRateUpdated(newInsuranceRate);
    }

    /// @notice Permite al administrador actualizar el costo por kilogramo adicional >25kg
    /// @param newPricePerKg Nuevo costo por kg (en centavos de USD)
    function updatePricePerKgOver25(uint256 newPricePerKg) public onlyAdmin {
        pricePerKgOver25 = newPricePerKg;
        emit PricePerKgOver25Updated(newPricePerKg);
    }
}

