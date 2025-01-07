// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract TariffManagerAsiaArabe {
    address public admin;

    struct Tariff {
        uint256 minWeight; // Peso mínimo del rango (en kg)
        uint256 maxWeight; // Peso máximo del rango (en kg)
        uint256 price;     // Precio fijo para el rango (en centavos de USD)
    }

    Tariff[] public asiaArabeTariffs; // Tarifas para envíos entre Asia y países árabes
    uint256 public pricePerKgOver21 = 890; // Precio por kilogramo adicional para >20kg (en centavos de USD)

    // Lista de países asiáticos
    string[] public validCountriesAsia = [
    "Bangladesh", "Bhutan", "Brunei", "Cambodia", "China", "Georgia", "India",
    "Indonesia", "Japan", "Kazakhstan", "Kyrgyzstan", "Laos", "Malaysia", "Maldives", "Mongolia", "Myanmar", 
    "Nepal", "North Korea", "Pakistan", "Philippines", "Singapore", "South Korea", "Sri Lanka", "Tajikistan",
    "Thailand", "Taiwan", "Timor-Leste", "Turkmenistan", "Uzbekistan", "Vietnam"
    ];

    // Lista de países árabes
    string[] public validCountriesArabe = [
        "Afghanistan", "Armenia", "Azerbaijan", "Algeria", "Bahrain", "Comoros", "Djibouti", "Egypt", "Jordan",
        "Kuwait", "Lebanon", "Libya", "Mauritania", "Morocco", "Oman", "Palestine", "Qatar", "Saudi Arabia", 
        "Somalia", "Sudan", "Syria", "Tunisia", "United Arab Emirates", "Yemen" "Iran", "Iraq", "Israel", 
        "Jordan", "Kuwait", "Lebanon", 
    ];

    event TariffUpdated(uint256 index, uint256 minWeight, uint256 maxWeight, uint256 price);
    event PricePerKgOver21Updated(uint256 newPricePerKg);
    event InvalidCountry(string country);

    modifier onlyAdmin() {
        require(msg.sender == admin, "Solo el administrador puede realizar esta acción");
        _;
    }

    constructor() {
        admin = msg.sender;

        // Inicializamos las tarifas para envíos entre Asia y países árabes
        asiaArabeTariffs.push(Tariff(0, 1, 17400));    // 1 kg => $174
        asiaArabeTariffs.push(Tariff(1, 2, 26800));   // 2 kg => $268
        asiaArabeTariffs.push(Tariff(2, 3, 34000));   // 3 kg => $340
        asiaArabeTariffs.push(Tariff(3, 4, 38000));   // 4 kg => $380
        asiaArabeTariffs.push(Tariff(4, 5, 42500));   // 5 kg => $425
        asiaArabeTariffs.push(Tariff(5, 6, 45000));   // 6 kg => $450
        asiaArabeTariffs.push(Tariff(6, 7, 49000));   // 7 kg => $490
        asiaArabeTariffs.push(Tariff(7, 8, 53000));   // 8 kg => $530
        asiaArabeTariffs.push(Tariff(8, 9, 56200));   // 9 kg => $562
        asiaArabeTariffs.push(Tariff(9, 10, 58900));  // 10 kg => $589
        asiaArabeTariffs.push(Tariff(11, 15, 70500)); // 11-15 kg => $705
        asiaArabeTariffs.push(Tariff(16, 20, 83800)); // 16-20 kg => $838
    }

    /// @notice Calcula el costo total del envío
    /// @param weight Peso del paquete (en kg con dos decimales, por ejemplo, 10.25 kg = 1025)
    /// @param senderCountry País del remitente
    /// @param recipientCountry País del destinatario
    /// @return shippingCost Costo del envío en centavos de USD
    function calculateShippingCost(
        uint256 weight, 
        string memory senderCountry, 
        string memory recipientCountry
    ) public view returns (uint256 shippingCost) {
        // Validamos que los países sean válidos
        bool isSenderValid = isCountryInRegion(senderCountry, validCountriesAsia) || 
                             isCountryInRegion(senderCountry, validCountriesArabe);
        bool isRecipientValid = isCountryInRegion(recipientCountry, validCountriesAsia) || 
                                isCountryInRegion(recipientCountry, validCountriesArabe);

        require(isSenderValid && isRecipientValid, "Envios solo entre Asia y países árabes");

        // Buscamos la tarifa correspondiente según el peso
        for (uint256 i = 0; i < asiaArabeTariffs.length; i++) {
            if (weight > asiaArabeTariffs[i].minWeight * 100 && weight <= asiaArabeTariffs[i].maxWeight * 100) {
                shippingCost = asiaArabeTariffs[i].price;
                return shippingCost;
            }
        }

        // Para pesos mayores a 20 kg, se agrega un cargo adicional por kilogramo
        if (weight > 2000) {
            uint256 extraWeight = weight - 2000; // Peso adicional en gramos
            shippingCost = asiaArabeTariffs[asiaArabeTariffs.length - 1].price; // Base de 16-20 kg
            shippingCost += (extraWeight * pricePerKgOver21) / 100;
        }
    }

    /// @notice Comprueba si un país está en una región específica
    /// @param country País a validar
    /// @param region Lista de países válidos
    /// @return isValid `true` si el país está en la lista, de lo contrario `false`
    function isCountryInRegion(string memory country, string[] memory region) internal pure returns (bool isValid) {
        for (uint256 i = 0; i < region.length; i++) {
            if (keccak256(bytes(region[i])) == keccak256(bytes(country))) {
                return true;
            }
        }
        return false;
    }

    /// @notice Actualiza el precio por kilogramo adicional para >20kg
    /// @param newPricePerKg Nuevo precio por kilogramo adicional (en centavos de USD)
    function updatePricePerKgOver21(uint256 newPricePerKg) public onlyAdmin {
        pricePerKgOver21 = newPricePerKg;
        emit PricePerKgOver21Updated(newPricePerKg);
    }

    /// @notice Actualiza una tarifa existente
    /// @param index Índice de la tarifa en el array
    /// @param minWeight Nuevo peso mínimo (en kg)
    /// @param maxWeight Nuevo peso máximo (en kg)
    /// @param price Nuevo precio (en centavos de USD)
    function updateTariff(
        uint256 index, 
        uint256 minWeight, 
        uint256 maxWeight, 
        uint256 price
    ) public onlyAdmin {
        require(index < asiaArabeTariffs.length, "Indice de tarifa no valido");
        asiaArabeTariffs[index] = Tariff(minWeight, maxWeight, price);
        emit TariffUpdated(index, minWeight, maxWeight, price);
    }
}
