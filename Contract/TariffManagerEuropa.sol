// SPDX-License-Identifier: MIT 
pragma solidity ^0.8.0;

contract TariffManagerEuropa {
    address public admin;
    uint256 public maxDeclaredValue = 2500; // Valor máximo permitido a declarar

    struct Tariff {
        uint256 minWeight; // Peso mínimo del rango (en kg)
        uint256 maxWeight; // Peso máximo del rango (en kg)
        uint256 price;     // Precio fijo para el rango (en USD con 2 decimales)
    }

    Tariff[] public europeanTariffs; // Tarifas para Europa
    uint256 public pricePerKgOver21 = 599; // Precio por kilogramo adicional para >20kg (en centavos de USD)
    uint256 public insuranceRate = 359;  // Porcentaje del seguro como base 10000 (3.59%)

    string[] public validCountries = [
        "Albania", "Andorra", "Armenia", "Austria", "Azerbaijan", "Belarus", "Belgium", 
        "Bosnia and Herzegovina", "Bulgaria", "Croatia", "Cyprus", "Czech Republic", 
        "Denmark", "Estonia", "Finland", "Georgia", "Germany", "Greece", "Hungary", "Iceland", 
        "Ireland", "Italy", "Kazakhstan", "Kosovo", "Latvia", "Liechtenstein", "Lithuania", 
        "Luxembourg", "Malta", "Moldova", "Monaco", "Montenegro", "Netherlands", "North Macedonia", 
        "Norway", "Poland", "Portugal", "Romania", "Russia", "San Marino", "Serbia", "Slovakia", 
        "Slovenia", "Spain", "Sweden", "Switzerland", "Turkey", "Ukraine", "United Kingdom", 
        "Vatican City"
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

        // Inicializamos las tarifas para Europa
        europeanTariffs.push(Tariff(0, 1, 4300));    // USD $43.00 para 0-1 kg
        europeanTariffs.push(Tariff(1, 2, 7200));    // USD $72.00 para 1.1-2 kg
        europeanTariffs.push(Tariff(2, 3, 9000));    // USD $90.00 para 2.1-3 kg
        europeanTariffs.push(Tariff(3, 4, 10400));   // USD $104.00 para 3.1-4 kg
        europeanTariffs.push(Tariff(4, 5, 11200));   // USD $112.00 para 4.1-5 kg
        europeanTariffs.push(Tariff(5, 6, 12400));   // USD $124.00 para 5.1-6 kg
        europeanTariffs.push(Tariff(6, 7, 13500));   // USD $135.00 para 6.1-7 kg
        europeanTariffs.push(Tariff(7, 8, 14200));   // USD $142.00 para 7.1-8 kg
        europeanTariffs.push(Tariff(8, 9, 14600));   // USD $146.00 para 8.1-9 kg
        europeanTariffs.push(Tariff(9, 10, 14900));  // USD $149.00 para 9.1-10 kg
        europeanTariffs.push(Tariff(11, 15, 18500)); // USD $185.00 para 11-15 kg
        europeanTariffs.push(Tariff(16, 20, 20900)); // USD $209.00 para 16-20 kg
    }

    /// @notice Calcula el costo total del envío, incluido el seguro
    /// @param weight Peso del paquete (en kg con dos decimales, por ejemplo 10.25 kg = 1025)
    /// @param declaredValue Valor declarado del paquete (en USD con 2 decimales, por ejemplo $100.50 = 10050)
    /// @param senderCountry País del remitente
    /// @param recipientCountry País del destinatario
    /// @param isEuropean Indica si el envío es entre países de Europa (true) o no (false)
    /// @return shippingCost Costo del envío en centavos de USD
    /// @return insuranceCost Costo del seguro en centavos de USD
    /// @return totalCost Costo total (envío + seguro) en centavos de USD
    function calculateShippingCost(uint256 weight, uint256 declaredValue, string memory senderCountry, string memory recipientCountry, bool isEuropean)
        public
        view
        returns (uint256 shippingCost, uint256 insuranceCost, uint256 totalCost)
    {
        require(declaredValue <= maxDeclaredValue * 100, "El valor declarado supera el limite permitido");

        // Verificamos que los paises esten en la lista de paises validos
        if (isEuropean) {
            bool isValidCountry = false;
            for (uint256 i = 0; i < validCountries.length; i++) {
                if (keccak256(bytes(validCountries[i])) == keccak256(bytes(senderCountry)) && keccak256(bytes(validCountries[i])) == keccak256(bytes(recipientCountry))) {
                    isValidCountry = true;
                    break;
                }
            }
            if (!isValidCountry) {
                emit InvalidCountry(senderCountry);
                revert("El envio europeo solo es valido entre paises de Europa");
            }

            // Para envios europeos, buscamos la tarifa correspondiente
            for (uint256 i = 0; i < europeanTariffs.length; i++) {
                if (weight > europeanTariffs[i].minWeight * 100 && weight <= europeanTariffs[i].maxWeight * 100) {
                    shippingCost = europeanTariffs[i].price;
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
