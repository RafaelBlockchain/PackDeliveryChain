// SPDX-License-Identifier: MIT 
pragma solidity ^0.8.0;

contract TariffManagerAmerica {
    address public admin;
    uint256 public maxDeclaredValue = 2500; // Valor máximo permitido a declarar

    struct Tariff {
        uint256 minWeight; // Peso mínimo del rango (en kg)
        uint256 maxWeight; // Peso máximo del rango (en kg)
        uint256 price;     // Precio fijo para el rango (en USD con 2 decimales)
    }

    Tariff[] public nationalTariffs; // Tarifas nacionales
    Tariff[] public internationalTariffs; // Tarifas internacionales
    uint256 public pricePerKgOver25 = 899; // Precio por kilogramo adicional para >20kg (en centavos de USD)
    uint256 public insuranceRate = 359;  // Porcentaje del seguro como base 10000 (3.59%)

    string[] public validCountries = [
        "Canada", "United States", "Mexico", "Guatemala", "Belize", "El Salvador", "Honduras", 
        "Costa Rica", "Nicaragua", "Panama", "Colombia", "Venezuela", "Ecuador", "Peru", 
        "Chile", "Argentina", "Brazil", "Bolivia", "Paraguay", "Uruguay", "Guyana", 
        "Suriname", "French Guiana", "Cuba", "Jamaica", "Dominican Republic", "Haiti", 
        "Puerto Rico", "Barbados", "Trinidad and Tobago", "Saint Lucia", "Saint Vincent and the Grenadines",
        "Grenada", "Saint Kitts and Nevis", "Antigua and Barbuda", "Dominica", "Saint Pierre and Miquelon",
        "Montserrat", "Aruba", "Curacao", "Bonaire", "Saint Barthelemy", "Saint Martin", "Sint Maarten"
    ];

    event TariffUpdated(uint256 index, uint256 minWeight, uint256 maxWeight, uint256 price, bool isInternational);
    event MaxDeclaredValueUpdated(uint256 newMaxDeclaredValue);
    event InsuranceRateUpdated(uint256 newInsuranceRate);
    event PricePerKgOver25Updated(uint256 newPricePerKg);
    event InvalidCountry(string country);

    modifier onlyAdmin() {
        require(msg.sender == admin, "Solo el administrador puede realizar esta accion");
        _;
    }

    constructor() {
        admin = msg.sender;

        // Inicializamos las tarifas nacionales
        nationalTariffs.push(Tariff(0, 1, 695));        // USD $6.95 para 0-1 kg
        nationalTariffs.push(Tariff(1, 3, 895));        // USD $8.95 para 1.1-3 kg
        nationalTariffs.push(Tariff(3, 10, 1095));      // USD $10.95 para 3.1-10 kg
        nationalTariffs.push(Tariff(10, 25, 1295));     // USD $12.95 para 10.1-25 kg

        // Inicializamos las tarifas internacionales (América)
        internationalTariffs.push(Tariff(0, 1, 8700));   // USD $87.00 para 0-1 kg
        internationalTariffs.push(Tariff(1, 2, 14400));  // USD $144.00 para 1.1-2 kg
        internationalTariffs.push(Tariff(2, 3, 18000));  // USD $180.00 para 2.1-3 kg
        internationalTariffs.push(Tariff(3, 4, 20800));  // USD $208.00 para 3.1-4 kg
        internationalTariffs.push(Tariff(4, 5, 22500));  // USD $225.00 para 4.1-5 kg
        internationalTariffs.push(Tariff(5, 6, 24700));  // USD $247.00 para 5.1-6 kg
        internationalTariffs.push(Tariff(6, 7, 26700));  // USD $267.00 para 6.1-7 kg
        internationalTariffs.push(Tariff(7, 8, 28400));  // USD $284.00 para 7.1-8 kg
        internationalTariffs.push(Tariff(8, 9, 29200));  // USD $292.00 para 8.1-9 kg
        internationalTariffs.push(Tariff(9, 10, 29900)); // USD $299.00 para 9.1-10 kg
        internationalTariffs.push(Tariff(11, 15, 36900)); // USD $369.00 para 11-15 kg
        internationalTariffs.push(Tariff(16, 20, 41900)); // USD $419.00 para 16-20 kg
    }

    /// @notice Calcula el costo total del envío, incluido el seguro
    /// @param weight Peso del paquete (en kg con dos decimales, por ejemplo 10.25 kg = 1025)
    /// @param declaredValue Valor declarado del paquete (en USD con 2 decimales, por ejemplo $100.50 = 10050)
    /// @param senderCountry País del remitente
    /// @param recipientCountry País del destinatario
    /// @param isInternational Indica si el envío es internacional (true) o nacional (false)
    /// @return shippingCost Costo del envío en centavos de USD
    /// @return insuranceCost Costo del seguro en centavos de USD
    /// @return totalCost Costo total (envío + seguro) en centavos de USD
    function calculateShippingCost(uint256 weight, uint256 declaredValue, string memory senderCountry, string memory recipientCountry, bool isInternational)
        public
        view
        returns (uint256 shippingCost, uint256 insuranceCost, uint256 totalCost)
    {
        require(declaredValue <= maxDeclaredValue * 100, "El valor declarado supera el limite permitido");

        // Verificamos que los paises esten en la lista de paises validos
        if (isInternational) {
            bool isValidCountry = false;
            for (uint256 i = 0; i < validCountries.length; i++) {
                if (keccak256(bytes(validCountries[i])) == keccak256(bytes(senderCountry)) && keccak256(bytes(validCountries[i])) == keccak256(bytes(recipientCountry))) {
                    isValidCountry = true;
                    break;
                }
            }
            if (!isValidCountry) {
                emit InvalidCountry(senderCountry);
                revert("El envio internacional solo es valido entre paises de America");
            }

            // Para envios internacionales, buscamos la tarifa correspondiente
            for (uint256 i = 0; i < internationalTariffs.length; i++) {
                if (weight > internationalTariffs[i].minWeight * 100 && weight <= internationalTariffs[i].maxWeight * 100) {
                    shippingCost = internationalTariffs[i].price;
                    break;
                }
            }
            // Para pesos mayores a 20 kg, se agrega un cargo adicional por kilogramo
            if (weight > 2000) {
                uint256 extraWeight = weight - 2000;
                shippingCost += (extraWeight * pricePerKgOver25) / 100;
            }
        } else {
            // Para envios nacionales, buscamos la tarifa correspondiente
            for (uint256 i = 0; i < nationalTariffs.length; i++) {
                if (weight > nationalTariffs[i].minWeight * 100 && weight <= nationalTariffs[i].maxWeight * 100) {
                    shippingCost = nationalTariffs[i].price;
                    break;
                }
            }
        }

        // Calculamos el costo del seguro (3.59% del valor declarado)
        insuranceCost = (declaredValue * insuranceRate) / 10000;

        // Costo total = Costo de envio + Costo del seguro
        totalCost = shippingCost + insuranceCost;
    }

    // Funciones para actualizar tarifas y otros parametros
    function updateMaxDeclaredValue(uint256 newMaxDeclaredValue) public onlyAdmin {
        maxDeclaredValue = newMaxDeclaredValue;
        emit MaxDeclaredValueUpdated(newMaxDeclaredValue);
    }

    function updateInsuranceRate(uint256 newInsuranceRate) public onlyAdmin {
        insuranceRate = newInsuranceRate;
        emit InsuranceRateUpdated(newInsuranceRate);
    }

    /// @param newPricePerKg Nuevo precio por kilogramo adicional para >20 kg (en centavos de USD)
    function updatePricePerKgOver25(uint256 newPricePerKg) public onlyAdmin {
        pricePerKgOver25 = newPricePerKg;
        emit PricePerKgOver25Updated(newPricePerKg);
    }
}
