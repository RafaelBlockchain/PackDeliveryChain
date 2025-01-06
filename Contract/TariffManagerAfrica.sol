// SPDX-License-Identifier: MIT 
pragma solidity ^0.8.0;

contract TariffManagerAfrica {
    address public admin;
    uint256 public maxDeclaredValue = 2500; // Valor máximo permitido a declarar

    struct Tariff {
        uint256 minWeight; // Peso mínimo del rango (en kg)
        uint256 maxWeight; // Peso máximo del rango (en kg)
        uint256 price;     // Precio fijo para el rango (en USD con 2 decimales)
    }

    Tariff[] public africanTariffs; // Tarifas para países africanos
    uint256 public pricePerKgOver21 = 699; // Precio por kilogramo adicional para >20kg (en centavos de USD)
    uint256 public insuranceRate = 359;  // Porcentaje del seguro como base 10000 (3.59%)

    string[] public validCountries = [
        "Algeria", "Angola", "Benin", "Botswana", "Burkina Faso", "Burundi", "Cabo Verde", "Cameroon", "Central African Republic",
        "Chad", "Comoros", "Congo", "Democratic Republic of the Congo", "Djibouti", "Egypt", "Equatorial Guinea", "Eritrea",
        "Eswatini", "Ethiopia", "Gabon", "Gambia", "Ghana", "Guinea", "Guinea-Bissau", "Ivory Coast", "Kenya", "Lesotho", 
        "Liberia", "Libya", "Madagascar", "Malawi", "Mali", "Mauritania", "Mauritius", "Morocco", "Mozambique", "Namibia", 
        "Niger", "Nigeria", "Rwanda", "São Tomé and Príncipe", "Senegal", "Seychelles", "Sierra Leone", "Somalia", "South Africa", 
        "South Sudan", "Sudan", "Togo", "Tunisia", "Uganda", "Zambia", "Zimbabwe"
    ];

    event TariffUpdated(uint256 index, uint256 minWeight, uint256 maxWeight, uint256 price);
    event MaxDeclaredValueUpdated(uint256 newMaxDeclaredValue);
    event InsuranceRateUpdated(uint256 newInsuranceRate);
    event PricePerKgOver21Updated(uint256 newPricePerKg);
    event InvalidCountry(string country);

    modifier onlyAdmin() {
        require(msg.sender == admin, "Solo el administrador puede realizar esta accion");
        _;
    }

    constructor() {
        admin = msg.sender;

        // Inicializamos las tarifas para países africanos
        africanTariffs.push(Tariff(0, 1, 8700));    // USD $87.00 para 0-1 kg
        africanTariffs.push(Tariff(1, 2, 14400));   // USD $144.00 para 1.1-2 kg
        africanTariffs.push(Tariff(2, 3, 18000));   // USD $180.00 para 2.1-3 kg
        africanTariffs.push(Tariff(3, 4, 20800));   // USD $208.00 para 3.1-4 kg
        africanTariffs.push(Tariff(4, 5, 22500));   // USD $225.00 para 4.1-5 kg
        africanTariffs.push(Tariff(5, 6, 24700));   // USD $247.00 para 5.1-6 kg
        africanTariffs.push(Tariff(6, 7, 26700));   // USD $267.00 para 6.1-7 kg
        africanTariffs.push(Tariff(7, 8, 28400));   // USD $284.00 para 7.1-8 kg
        africanTariffs.push(Tariff(8, 9, 29200));   // USD $292.00 para 8.1-9 kg
        africanTariffs.push(Tariff(9, 10, 29900));  // USD $299.00 para 9.1-10 kg
        africanTariffs.push(Tariff(11, 15, 36900)); // USD $369.00 para 11-15 kg
        africanTariffs.push(Tariff(16, 20, 41900)); // USD $419.00 para 16-20 kg
    }

    /// @notice Calcula el costo total del envío, incluido el seguro
    /// @param weight Peso del paquete (en kg con dos decimales, por ejemplo 10.25 kg = 1025)
    /// @param declaredValue Valor declarado del paquete (en USD con 2 decimales, por ejemplo $100.50 = 10050)
    /// @param senderCountry País del remitente
    /// @param recipientCountry País del destinatario
    /// @param isAfrican Indica si el envío es entre países africanos (true) o no (false)
    /// @return shippingCost Costo del envío en centavos de USD
    /// @return insuranceCost Costo del seguro en centavos de USD
    /// @return totalCost Costo total (envío + seguro) en centavos de USD
    function calculateShippingCost(uint256 weight, uint256 declaredValue, string memory senderCountry, string memory recipientCountry, bool isAfrican)
        public
        view
        returns (uint256 shippingCost, uint256 insuranceCost, uint256 totalCost)
    {
        require(declaredValue <= maxDeclaredValue * 100, "El valor declarado supera el limite permitido");

        // Verificamos que los paises esten en la lista de paises validos
        if (isAfrican) {
            bool isValidCountry = false;
            for (uint256 i = 0; i < validCountries.length; i++) {
                if (keccak256(bytes(validCountries[i])) == keccak256(bytes(senderCountry)) && keccak256(bytes(validCountries[i])) == keccak256(bytes(recipientCountry))) {
                    isValidCountry = true;
                    break;
                }
            }
            if (!isValidCountry) {
                emit InvalidCountry(senderCountry);
                revert("El envio africano solo es valido entre paises africanos");
            }

            // Para envios africanos, buscamos la tarifa correspondiente
            for (uint256 i = 0; i < africanTariffs.length; i++) {
                if (weight > africanTariffs[i].minWeight * 100 && weight <= africanTariffs[i].maxWeight * 100) {
                    shippingCost = africanTariffs[i].price;
                    break;
                }
            }
            // Para pesos mayores a 20 kg, se agrega un cargo adicional por kilogramo
            if (weight > 2000) {
                uint256 extraWeight = weight - 2000;
                shippingCost += (extraWeight * pricePerKgOver21) / 100;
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
    function updatePricePerKgOver21(uint256 newPricePerKg) public onlyAdmin {
        pricePerKgOver21 = newPricePerKg;
        emit PricePerKgOver21Updated(newPricePerKg);
    }
}
