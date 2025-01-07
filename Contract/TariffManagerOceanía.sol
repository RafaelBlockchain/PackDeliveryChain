// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract TariffManagerOceanía {
    address public admin;

    struct Tariff {
        uint256 minWeight; // Peso mínimo del rango (en kg)
        uint256 maxWeight; // Peso máximo del rango (en kg)
        uint256 price;     // Precio fijo para el rango (en USD con 2 decimales, por ejemplo, $87 = 8700)
    }

    Tariff[] public oceaníaTariffs; // Tarifas para envíos dentro de Oceanía
    uint256 public pricePerKgOver21 = 899; // Precio por kilogramo adicional para >20kg (en centavos de USD)

    // Lista de países de Oceanía
    string[] public validCountriesOceania = [
        "Australia", "Fiji", "Kiribati", "Marshall Islands", "Micronesia", "Nauru", 
        "New Zealand", "Palau", "Papua New Guinea", "Samoa", "Solomon Islands", 
        "Tonga", "Tuvalu", "Vanuatu"
    ];

    event TariffUpdated(uint256 index, uint256 minWeight, uint256 maxWeight, uint256 price);
    event PricePerKgOver21Updated(uint256 newPricePerKg);
    event InvalidCountry(string country);

    modifier onlyAdmin() {
        require(msg.sender == admin, "Solo el administrador puede realizar esta accion");
        _;
    }

    constructor() {
        admin = msg.sender;

        // Inicializamos las tarifas para envíos dentro de Oceanía
        oceaníaTariffs.push(Tariff(0, 1, 8700));    // 1 kg => $87
        oceaníaTariffs.push(Tariff(1, 2, 14400));   // 2 kg => $144
        oceaníaTariffs.push(Tariff(2, 3, 18000));   // 3 kg => $180
        oceaníaTariffs.push(Tariff(3, 4, 20800));   // 4 kg => $208
        oceaníaTariffs.push(Tariff(4, 5, 22500));   // 5 kg => $225
        oceaníaTariffs.push(Tariff(5, 6, 24700));   // 6 kg => $247
        oceaníaTariffs.push(Tariff(6, 7, 26700));   // 7 kg => $267
        oceaníaTariffs.push(Tariff(7, 8, 28400));   // 8 kg => $284
        oceaníaTariffs.push(Tariff(8, 9, 29200));   // 9 kg => $292
        oceaníaTariffs.push(Tariff(9, 10, 29900));  // 10 kg => $299
        oceaníaTariffs.push(Tariff(11, 15, 36900)); // 11-15 kg => $369
        oceaníaTariffs.push(Tariff(16, 20, 41900)); // 16-20 kg => $419
    }

    /// @notice Calcula el costo total del envío
    /// @param weight Peso del paquete (en kg con dos decimales, por ejemplo 10.25 kg = 1025)
    /// @param senderCountry País del remitente
    /// @param recipientCountry País del destinatario
    /// @return shippingCost Costo del envío en centavos de USD
    function calculateShippingCost(
        uint256 weight, 
        string memory senderCountry, 
        string memory recipientCountry
    ) public view returns (uint256 shippingCost) {
        // Validamos que los países sean de Oceanía
        bool isSenderValid = false;
        bool isRecipientValid = false;

        for (uint256 i = 0; i < validCountriesOceania.length; i++) {
            if (keccak256(bytes(validCountriesOceania[i])) == keccak256(bytes(senderCountry))) {
                isSenderValid = true;
            }
            if (keccak256(bytes(validCountriesOceania[i])) == keccak256(bytes(recipientCountry))) {
                isRecipientValid = true;
            }
        }

        require(isSenderValid && isRecipientValid, "Envios solo entre paises de Oceanía");

        // Buscamos la tarifa correspondiente según el peso
        for (uint256 i = 0; i < oceaníaTariffs.length; i++) {
            if (weight > oceaníaTariffs[i].minWeight * 100 && weight <= oceaníaTariffs[i].maxWeight * 100) {
                shippingCost = oceaníaTariffs[i].price;
                return shippingCost;
            }
        }

        // Para pesos mayores a 20 kg, se agrega un cargo adicional por kilogramo
        if (weight > 2000) {
            uint256 extraWeight = weight - 2000; // Peso adicional en gramos
            shippingCost = oceaníaTariffs[oceaníaTariffs.length - 1].price; // Base de 16-20 kg
            shippingCost += (extraWeight * pricePerKgOver21) / 100;
        }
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
        require(index < oceaníaTariffs.length, "Indice de tarifa no valido");
        oceaníaTariffs[index] = Tariff(minWeight, maxWeight, price);
        emit TariffUpdated(index, minWeight, maxWeight, price);
    }
}
