// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract TariffManagerAfricaArabe {
    address public admin;

    struct Tariff {
        uint256 minWeight; // Peso mínimo del rango (en kg)
        uint256 maxWeight; // Peso máximo del rango (en kg)
        uint256 price;     // Precio fijo para el rango (en centavos de USD)
    }

    Tariff[] public africaArabeTariffs; // Tarifas para envíos entre África y países árabes
    uint256 public pricePerKgOver21 = 890; // Precio por kilogramo adicional para >20kg (en centavos de USD)

    // Lista de países africanos
    string[] public validCountriesAfrica = [
        "Algeria", "Angola", "Benin", "Botswana", "Burkina Faso", "Burundi", "Cabo Verde", "Cameroon", 
        "Central African Republic", "Chad", "Comoros", "Congo", "Democratic Republic of the Congo", 
        "Djibouti", "Egypt", "Equatorial Guinea", "Eritrea", "Eswatini", "Ethiopia", "Gabon", "Gambia", 
        "Ghana", "Guinea", "Guinea-Bissau", "Ivory Coast", "Kenya", "Lesotho", "Liberia", "Libya", 
        "Madagascar", "Malawi", "Mali", "Mauritania", "Mauritius", "Morocco", "Mozambique", "Namibia", 
        "Niger", "Nigeria", "Rwanda", "Sao Tome and Principe", "Senegal", "Seychelles", "Sierra Leone", 
        "Somalia", "South Africa", "South Sudan", "Sudan", "Togo", "Tunisia", "Uganda", "Zambia", "Zimbabwe"
    ];

    // Lista de países árabes
    string[] public validCountriesArabe = [
        "Afghanistan", "Armenia", "Azerbaijan", "Bahrain", "Comoros", "Djibouti", "Egypt", "Jordan",
        "Kuwait", "Lebanon", "Libya", "Oman", "Palestine", "Qatar", "Saudi Arabia", 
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

        // Inicializamos las tarifas para envíos entre África y países árabes
        africaArabeTariffs.push(Tariff(0, 1, 17400));    // 1 kg => $174
        africaArabeTariffs.push(Tariff(1, 2, 26800));   // 2 kg => $268
        africaArabeTariffs.push(Tariff(2, 3, 34000));   // 3 kg => $340
        africaArabeTariffs.push(Tariff(3, 4, 38000));   // 4 kg => $380
        africaArabeTariffs.push(Tariff(4, 5, 42500));   // 5 kg => $425
        africaArabeTariffs.push(Tariff(5, 6, 45000));   // 6 kg => $450
        africaArabeTariffs.push(Tariff(6, 7, 49000));   // 7 kg => $490
        africaArabeTariffs.push(Tariff(7, 8, 53000));   // 8 kg => $530
        africaArabeTariffs.push(Tariff(8, 9, 56200));   // 9 kg => $562
        africaArabeTariffs.push(Tariff(9, 10, 58900));  // 10 kg => $589
        africaArabeTariffs.push(Tariff(11, 15, 70500)); // 11-15 kg => $705
        africaArabeTariffs.push(Tariff(16, 20, 83800)); // 16-20 kg => $838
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
        bool isSenderValid = isCountryInRegion(senderCountry, validCountriesAfrica) || 
                             isCountryInRegion(senderCountry, validCountriesArabe);
        bool isRecipientValid = isCountryInRegion(recipientCountry, validCountriesAfrica) || 
                                isCountryInRegion(recipientCountry, validCountriesArabe);

        require(isSenderValid && isRecipientValid, "Envios solo entre Africa y paises arabes");

        // Buscamos la tarifa correspondiente según el peso
        for (uint256 i = 0; i < africaArabeTariffs.length; i++) {
            if (weight > africaArabeTariffs[i].minWeight * 100 && weight <= africaArabeTariffs[i].maxWeight * 100) {
                shippingCost = africaArabeTariffs[i].price;
                return shippingCost;
            }
        }

        // Para pesos mayores a 20 kg, se agrega un cargo adicional por kilogramo
        if (weight > 2000) {
            uint256 extraWeight = weight - 2000; // Peso adicional en gramos
            shippingCost = africaArabeTariffs[africaArabeTariffs.length - 1].price; // Base de 16-20 kg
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
        require(index < africaArabeTariffs.length, "Indice de tarifa no valido");
        africaArabeTariffs[index] = Tariff(minWeight, maxWeight, price);
        emit TariffUpdated(index, minWeight, maxWeight, price);
    }
}
