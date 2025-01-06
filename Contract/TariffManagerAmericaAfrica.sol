// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract TariffManagerAmericaAfrica {
    address public admin;
    uint256 public maxDeclaredValue = 2500; // Valor máximo permitido a declarar en USD

    struct Tariff {
        uint256 minWeight; // Peso mínimo del rango (en kg)
        uint256 maxWeight; // Peso máximo del rango (en kg)
        uint256 price;     // Precio fijo para el rango (en USD con 2 decimales, por ejemplo, 17400 = $174)
    }

    Tariff[] public americaAfricaTariffs; // Tarifas para envíos entre América y África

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

    // Lista de países de África
    string[] public validCountriesAfrica = [
        "Algeria", "Angola", "Benin", "Botswana", "Burkina Faso", "Burundi", "Cabo Verde", "Cameroon", "Central African Republic",
        "Chad", "Comoros", "Congo", "Democratic Republic of the Congo", "Djibouti", "Egypt", "Equatorial Guinea", "Eritrea",
        "Eswatini", "Ethiopia", "Gabon", "Gambia", "Ghana", "Guinea", "Guinea-Bissau", "Ivory Coast", "Kenya", "Lesotho", "Liberia",
        "Libya", "Madagascar", "Malawi", "Mali", "Mauritania", "Mauritius", "Morocco", "Mozambique", "Namibia", "Niger", "Nigeria",
        "Rwanda", "São Tomé and Príncipe", "Senegal", "Seychelles", "Sierra Leone", "Somalia", "South Africa", "South Sudan", "Sudan",
        "Togo", "Tunisia", "Uganda", "Zambia", "Zimbabwe"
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

        // Inicializamos las tarifas para envíos entre América y África
        americaAfricaTariffs.push(Tariff(0, 1, 17400));    // 1 kg => $174
        americaAfricaTariffs.push(Tariff(1, 2, 26800));    // 2 kg => $268
        americaAfricaTariffs.push(Tariff(2, 3, 34000));    // 3 kg => $340
        americaAfricaTariffs.push(Tariff(3, 4, 38000));    // 4 kg => $380
        americaAfricaTariffs.push(Tariff(4, 5, 42500));    // 5 kg => $425
        americaAfricaTariffs.push(Tariff(5, 6, 45000));    // 6 kg => $450
        americaAfricaTariffs.push(Tariff(6, 7, 49000));    // 7 kg => $490
        americaAfricaTariffs.push(Tariff(7, 8, 53000));    // 8 kg => $530
        americaAfricaTariffs.push(Tariff(8, 9, 56200));    // 9 kg => $562
        americaAfricaTariffs.push(Tariff(9, 10, 58900));   // 10 kg => $589
        americaAfricaTariffs.push(Tariff(11, 15, 70500));  // 11-15 kg => $705
        americaAfricaTariffs.push(Tariff(16, 20, 83800));  // 16-20 kg => $838
    }

    /// @notice Calcula el costo total del envío, incluido el seguro
    /// @param weight Peso del paquete (en kg con dos decimales, por ejemplo 10.25 kg = 1025)
    /// @param declaredValue Valor declarado del paquete (en USD con 2 decimales, por ejemplo $100.50 = 10050)
    /// @param senderCountry País del remitente
    /// @param recipientCountry País del destinatario
    /// @param isAmericaAfrica Indica si el envío es entre América y África (true) o no (false)
    /// @return shippingCost Costo del envío en centavos de USD
    /// @return insuranceCost Costo del seguro en centavos de USD
    /// @return totalCost Costo total (envío + seguro) en centavos de USD
    function calculateShippingCost(uint256 weight, uint256 declaredValue, string memory senderCountry, string memory recipientCountry, bool isAmericaAfrica)
        public
        view
        returns (uint256 shippingCost, uint256 insuranceCost, uint256 totalCost)
    {
        require(declaredValue <= maxDeclaredValue * 100, "El valor declarado supera el limite permitido");

        // Verificamos que los países estén en las listas válidas
        if (isAmericaAfrica) {
            bool isValidCountry = false;
            for (uint256 i = 0; i < validCountriesAmerica.length; i++) {
                if (keccak256(bytes(validCountriesAmerica[i])) == keccak256(bytes(senderCountry))) {
                    for (uint256 j = 0; j < validCountriesAfrica.length; j++) {
                        if (keccak256(bytes(validCountriesAfrica[j])) == keccak256(bytes(recipientCountry))) {
                            isValidCountry = true;
                            break;
                        }
                    }
                }
            }

            if (!isValidCountry) {
                emit InvalidCountry(senderCountry);
                revert("El envio solo es valido entre paises de America y Africa");
            }

            // Para envíos entre América y África, buscamos la tarifa correspondiente
            for (uint256 i = 0; i < americaAfricaTariffs.length; i++) {
                if (weight > americaAfricaTariffs[i].minWeight * 100 && weight <= americaAfricaTariffs[i].maxWeight * 100) {
                    shippingCost = americaAfricaTariffs[i].price;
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
