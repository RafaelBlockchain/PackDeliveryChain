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

    Tariff[] public nationalTariffs; // Tarifas nacionales
    Tariff[] public internationalTariffs; // Tarifas internacionales
    uint256 public pricePerKgOver25 = 49; // Precio por kilogramo adicional para >25kg (en centavos de USD)
    uint256 public insuranceRate = 359;  // Porcentaje del seguro como base 10000 (3.59%)

    event TariffUpdated(uint256 index, uint256 minWeight, uint256 maxWeight, uint256 price, bool isInternational);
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
        nationalTariffs.push(Tariff(0, 1, 695));        // USD $6.95 para 0-1 kg
        nationalTariffs.push(Tariff(1, 3, 895));        // USD $8.95 para 1.1-3 kg
        nationalTariffs.push(Tariff(3, 10, 1095));      // USD $10.95 para 3.1-10 kg
        nationalTariffs.push(Tariff(10, 25, 1295));     // USD $12.95 para 10.1-25 kg

        // Inicializamos las tarifas internacionales (ejemplo con tarifas ficticias)
        internationalTariffs.push(Tariff(0, 1, 1500));  // USD $15.00 para 0-1 kg
        internationalTariffs.push(Tariff(1, 3, 2000));  // USD $20.00 para 1.1-3 kg
        internationalTariffs.push(Tariff(3, 10, 2500)); // USD $25.00 para 3.1-10 kg
        internationalTariffs.push(Tariff(10, 25, 3000)); // USD $30.00 para 10.1-25 kg
    }

    /// @notice Calcula el costo total del envío, incluido el seguro
    /// @param weight Peso del paquete (en kg con dos decimales, por ejemplo 10.25 kg = 1025)
    /// @param declaredValue Valor declarado del paquete (en USD con 2 decimales, por ejemplo $100.50 = 10050)
    /// @param isInternational Indica si el envío es internacional (true) o nacional (false)
    /// @return shippingCost Costo del envío en centavos de USD
    /// @return insuranceCost Costo del seguro en centavos de USD
    /// @return totalCost Costo total (envío + seguro) en centavos de USD
    function calculateShippingCost(uint256 weight, uint256 declaredValue, bool isInternational)
        public
        view
        returns (uint256 shippingCost, uint256 insuranceCost, uint256 totalCost)
    {
        require(declaredValue <= maxDeclaredValue * 100, "El valor declarado supera el límite permitido");

        // Determinamos el costo base del envío según el peso y si es nacional o internacional
        if (isInternational) {
            // Para envíos internacionales, buscamos la tarifa correspondiente
            for (uint256 i = 0; i < internationalTariffs.length; i++) {
                if (weight > internationalTariffs[i].minWeight * 100 && weight <= internationalTariffs[i].maxWeight * 100) {
                    shippingCost = internationalTariffs[i].price;
                    break;
                }
            }
        } else {
            // Para envíos nacionales, buscamos la tarifa correspondiente
            for (uint256 i = 0; i < nationalTariffs.length; i++) {
                if (weight > nationalTariffs[i].minWeight * 100 && weight <= nationalTariffs[i].maxWeight * 100) {
                    shippingCost = nationalTariffs[i].price;
                    break;
                }
            }
        }

        // Para pesos mayores a 25 kg (tanto nacional como internacional), calculamos el costo adicional por kg
        if (weight > 2500) {
            uint256 extraWeight = weight - 2500;
            shippingCost += (extraWeight * pricePerKgOver25) / 100;
        }

        // Calculamos el costo del seguro (3.59% del valor declarado)
        insuranceCost = (declaredValue * insuranceRate) / 10000;

        // Costo total = Costo de envío + Costo del seguro
        totalCost = shippingCost + insuranceCost;
    }

    /// @notice Permite al administrador actualizar las tarifas nacionales
    /// @param index Índice de la tarifa en la lista de tarifas nacionales
    /// @param minWeight Nuevo peso mínimo (en kg)
    /// @param maxWeight Nuevo peso máximo (en kg)
    /// @param price Nuevo precio (en centavos de USD)
    function updateNationalTariff(uint256 index, uint256 minWeight, uint256 maxWeight, uint256 price) public onlyAdmin {
        require(index < nationalTariffs.length, "Índice de tarifa no válido");

        nationalTariffs[index] = Tariff(minWeight, maxWeight, price);
        emit TariffUpdated(index, minWeight, maxWeight, price, false);
    }

    /// @notice Permite al administrador actualizar las tarifas internacionales
    /// @param index Índice de la tarifa en la lista de tarifas internacionales
    /// @param minWeight Nuevo peso mínimo (en kg)
    /// @param maxWeight Nuevo peso máximo (en kg)
    /// @param price Nuevo precio (en centavos de USD)
    function updateInternationalTariff(uint256 index, uint256 minWeight, uint256 maxWeight, uint256 price) public onlyAdmin {
        require(index < internationalTariffs.length, "Índice de tarifa no válido");

        internationalTariffs[index] = Tariff(minWeight, maxWeight, price);
        emit TariffUpdated(index, minWeight, maxWeight, price, true);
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
