// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract TariffManagerAmericaOceanía {
    address public admin;
    uint256 public maxDeclaredValue = 2500; // Valor máximo permitido a declarar en USD

    struct Tariff {
        uint256 minWeight; // Peso mínimo del rango (en kg)
        uint256 maxWeight; // Peso máximo del rango (en kg)
        uint256 price;     // Precio fijo para el rango (en USD con 2 decimales, por ejemplo, 23400 = $234)
    }

    Tariff[] public americaOceaniaTariffs; // Tarifas para envíos entre América y Oceanía

    uint256 public pricePerKgOver21 = 1090; // Precio por kilogramo adicional para >20kg (en centavos de USD)
    uint256 public insuranceRate = 359;    // Porcentaje del seguro, base 10000 (3.59%)

    // Lista de países de América
    string[] public validCountriesAmerica = [
        "Canada", "United States", "Mexico", "Guatemala", "Belize", "El Salvador", "Honduras", 
        "Costa Rica", "Nicaragua", "Panama", "Colombia", "Venezuela", "Ecuador", "Peru", 
        "Chile", "Argentina", "Brazil", "Bolivia", "Paraguay", "Uruguay", "Guyana", 
        "Suriname", "French Guiana", "Cuba", "Jamaica", "Dominican Republic", "Haiti", 
        "Puerto Rico", "Barbados", "Trinidad and Tobago", "Saint Lucia", "Saint Vincent and the Grenadines",
        "Grenada", "Saint Kitts and Nevis", "Antigua and Barbuda", "Dominica", "Saint Pierre and Miquelon",
        "Montserrat", "Aruba", "Curacao", "Bonaire", "Saint Barthelemy", "Saint Martin", "Sint Maarten"
    ];

    // Lista de países de Oceanía
    string[] public validCountriesOceania = [
        "Australia", "Fiji", "Kiribati", "Marshall Islands", "Micronesia", "Nauru", "New Zealand", "Palau", "Papua New Guinea",
        "Samoa", "Solomon Islands", "Tonga", "Tuvalu", "Vanuatu"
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

        // Inicializamos las tarifas para envíos entre América y Oceanía
        americaOceaniaTariffs.push(Tariff(0, 1, 23400));    // 1 kg => $234
        americaOceaniaTariffs.push(Tariff(1, 2, 30800));    // 2 kg => $308
        americaOceaniaTariffs.push(Tariff(2, 3, 37000));    // 3 kg => $370
        americaOceaniaTariffs.push(Tariff(3, 4, 42000));    // 4 kg => $420
        americaOceaniaTariffs.push(Tariff(4, 5, 47500));    // 5 kg => $475
        americaOceaniaTariffs.push(Tariff(5, 6, 51000));    // 6 kg => $510
        americaOceaniaTariffs.push(Tariff(6, 7, 56000));    // 7 kg => $560
        americaOceaniaTariffs.push(Tariff(7, 8, 60500));    // 8 kg => $605
        americaOceaniaTariffs.push(Tariff(8, 9, 66200));    // 9 kg => $662
        americaOceaniaTariffs.push(Tariff(9, 10, 68900));   // 10 kg => $689
        americaOceaniaTariffs.push(Tariff(11, 15, 83500));  // 11-15 kg => $835
        americaOceaniaTariffs.push(Tariff(16, 20, 103800)); // 16-20 kg => $1038
    }

    /// @notice Calcula el costo total del envío, incluido el seguro
    /// @param weight Peso del paquete (en kg con dos decimales, por ejemplo 10.25 kg = 1025)
    /// @param declaredValue Valor declarado del paquete (en USD con 2 decimales, por ejemplo $100.50 = 10050)
    /// @param senderCountry País del remitente
    /// @param recipientCountry País del destinatario
    /// @param isAmericaOceania Indica si el envío es entre América y Oceanía (true) o no (false)
    /// @return shippingCost Costo del envío en centavos de USD
    /// @return insuranceCost Costo del seguro en centavos de USD
    /// @return totalCost Costo total (envío + seguro) en centavos de USD
    function calculateShippingCost(uint256 weight, uint256 declaredValue, string memory senderCountry, string memory recipientCountry, bool isAmericaOceania)
        public
        view
        returns (uint256 shippingCost, uint256 insuranceCost, uint256 totalCost)
    {
        require(declaredValue <= maxDeclaredValue * 100, "El valor declarado supera el limite permitido");

        // Verificamos que los países estén en las listas válidas
        if (isAmericaOceania) {
            bool isValidCountry = false;
            for (uint256 i = 0; i < validCountriesAmerica.length; i++) {
                if (keccak256(bytes(validCountriesAmerica[i])) == keccak256(bytes(senderCountry))) {
                    for (uint256 j = 0; j < validCountriesOceania.length; j++) {
                        if (keccak256(bytes(validCountriesOceania[j])) == keccak256(bytes(recipientCountry))) {
                            isValidCountry = true;
                            break;
                        }
                    }
                }
            }

            if (!isValidCountry) {
                emit InvalidCountry(senderCountry);
                revert("El envio solo es valido entre paises de America y Oceanía");
            }

            // Para envíos entre América y Oceanía, buscamos la tarifa correspondiente
            for (uint256 i = 0; i < americaOceaniaTariffs.length; i++) {
                if (weight > americaOceaniaTariffs[i].minWeight * 100 && weight <= americaOceaniaTariffs[i].maxWeight * 100) {
                    shippingCost = americaOceaniaTariffs[i].price;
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

        // Costo total = Costo de envío + Costo del seguro
        totalCost = shippingCost + insuranceCost;
    }

    // Funciones para actualizar tarifas y otros parámetros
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
