// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

// Importa todos los contratos TariffManager
import "./TariffManager.sol";
import "./TariffManagerAfrica.sol";
import "./TariffManagerAfricaArabe.sol";
import "./TariffManagerAfricaOceania.sol";
import "./TariffManagerAmerica.sol";
import "./TariffManagerAmericaAfrica.sol";
import "./TariffManagerAmericaArabe.sol";
import "./TariffManagerAmericaAsia.sol";
import "./TariffManagerAmericaEuropa.sol";
import "./TariffManagerAmericaOceania.sol";
import "./TariffManagerArabe.sol";
import "./TariffManagerAsia.sol";
import "./TariffManagerAsiaAfrica.sol";
import "./TariffManagerAsiaArabe.sol";
import "./TariffManagerAsiaOceania.sol";
import "./TariffManagerEuropa.sol";
import "./TariffManagerEuropaAfrica.sol";
import "./TariffManagerEuropaArabe.sol";
import "./TariffManagerEuropaAsia.sol";
import "./TariffManagerEuropaOceania.sol";
import "./TariffManagerOceaniaArabe.sol";
import "./TariffManagerOceanía.sol"; // Todos los contratos

contract TariffManagerIntegration {
    address public admin;

    // Instancias de todos los contratos específicos de tarifas
    TariffManager public general;
    TariffManagerAfrica public africa;
    TariffManagerAfricaArabe public africaArabe;
    TariffManagerAfricaOceania public africaOceania;
    TariffManagerAmerica public america;
    TariffManagerAmericaAfrica public americaAfrica;
    TariffManagerAmericaArabe public americaArabe;
    TariffManagerAmericaAsia public americaAsia;
    TariffManagerAmericaEuropa public americaEuropa;
    TariffManagerAmericaOceania public americaOceania;
    TariffManagerArabe public arabe;
    TariffManagerAsia public asia;
    TariffManagerAsiaAfrica public asiaAfrica;
    TariffManagerAsiaArabe public asiaArabe;
    TariffManagerAsiaOceania public asiaOceania;
    TariffManagerEuropa public europa;
    TariffManagerEuropaAfrica public europaAfrica;
    TariffManagerEuropaArabe public europaArabe;
    TariffManagerEuropaAsia public europaAsia;
    TariffManagerEuropaOceania public europaOceania;
    TariffManagerOceaniaArabe public oceaniaArabe;
    TariffManagerOceanía public oceania; 

    event ShippingCostCalculated(uint256 shippingCost);

    modifier onlyAdmin() {
        require(msg.sender == admin, "Solo el administrador puede realizar esta acción");
        _;
    }

    constructor(
        address _general,
        address _africa,
        address _africaArabe,
        address _africaOceania,
        address _america,
        address _americaAfrica,
        address _americaArabe,
        address _americaAsia,
        address _americaEuropa,
        address _americaOceania,
        address _arabe,
        address _asia,
        address _asiaAfrica,
        address _asiaArabe,
        address _asiaOceania,
        address _europa,
        address _europaAfrica,
        address _europaArabe,
        address _europaAsia,
        address _europaOceania,
        address _oceaniaArabe,
        address _oceania
    ) {
        admin = msg.sender;

        // Inicialización de todos los contratos de tarifas
        general = TariffManager(_general);
        africa = TariffManagerAfrica(_africa);
        africaArabe = TariffManagerAfricaArabe(_africaArabe);
        africaOceania = TariffManagerAfricaOceania(_africaOceania);
        america = TariffManagerAmerica(_america);
        americaAfrica = TariffManagerAmericaAfrica(_americaAfrica);
        americaArabe = TariffManagerAmericaArabe(_americaArabe);
        americaAsia = TariffManagerAmericaAsia(_americaAsia);
        americaEuropa = TariffManagerAmericaEuropa(_americaEuropa);
        americaOceania = TariffManagerAmericaOceania(_americaOceania);
        arabe = TariffManagerArabe(_arabe);
        asia = TariffManagerAsia(_asia);
        asiaAfrica = TariffManagerAsiaAfrica(_asiaAfrica);
        asiaArabe = TariffManagerAsiaArabe(_asiaArabe);
        asiaOceania = TariffManagerAsiaOceania(_asiaOceania);
        europa = TariffManagerEuropa(_europa);
        europaAfrica = TariffManagerEuropaAfrica(_europaAfrica);
        europaArabe = TariffManagerEuropaArabe(_europaArabe);
        europaAsia = TariffManagerEuropaAsia(_europaAsia);
        europaOceania = TariffManagerEuropaOceania(_europaOceania);
        oceaniaArabe = TariffManagerOceaniaArabe(_oceaniaArabe);
        oceania = TariffManagerOceanía(_oceania);
    }

    /// @notice Calcula el costo de envío desde un país de origen hacia un país de destino
    /// @param weight Peso del paquete (en kg)
    /// @param senderCountry País del remitente
    /// @param recipientCountry País del destinatario
    /// @param region Código de la región (ej. "AsiaAfrica", "AsiaOceania", etc.)
    /// @return shippingCost Costo del envío en centavos de USD
    function calculateShippingCost(
        uint256 weight,
        string memory senderCountry,
        string memory recipientCountry,
        string memory region
    ) public returns (uint256 shippingCost) {
        if (keccak256(bytes(region)) == keccak256(bytes("General"))) {
            shippingCost = general.calculateShippingCost(weight, senderCountry, recipientCountry);
        } else if (keccak256(bytes(region)) == keccak256(bytes("Africa"))) {
            shippingCost = africa.calculateShippingCost(weight, senderCountry, recipientCountry);
        } else if (keccak256(bytes(region)) == keccak256(bytes("AfricaArabe"))) {
            shippingCost = africaArabe.calculateShippingCost(weight, senderCountry, recipientCountry);
        } else if (keccak256(bytes(region)) == keccak256(bytes("AfricaOceania"))) {
            shippingCost = africaOceania.calculateShippingCost(weight, senderCountry, recipientCountry);
        } else if (keccak256(bytes(region)) == keccak256(bytes("America"))) {
            shippingCost = america.calculateShippingCost(weight, senderCountry, recipientCountry);
        } else if (keccak256(bytes(region)) == keccak256(bytes("AmericaAfrica"))) {
            shippingCost = americaAfrica.calculateShippingCost(weight, senderCountry, recipientCountry);
        } else if (keccak256(bytes(region)) == keccak256(bytes("AmericaArabe"))) {
            shippingCost = americaArabe.calculateShippingCost(weight, senderCountry, recipientCountry);
        } else if (keccak256(bytes(region)) == keccak256(bytes("AmericaAsia"))) {
            shippingCost = americaAsia.calculateShippingCost(weight, senderCountry, recipientCountry);
        } else if (keccak256(bytes(region)) == keccak256(bytes("AmericaEuropa"))) {
            shippingCost = americaEuropa.calculateShippingCost(weight, senderCountry, recipientCountry);
        } else if (keccak256(bytes(region)) == keccak256(bytes("AmericaOceania"))) {
            shippingCost = americaOceania.calculateShippingCost(weight, senderCountry, recipientCountry);
        } else if (keccak256(bytes(region)) == keccak256(bytes("Arabe"))) {
            shippingCost = arabe.calculateShippingCost(weight, senderCountry, recipientCountry);
        } else if (keccak256(bytes(region)) == keccak256(bytes("Asia"))) {
            shippingCost = asia.calculateShippingCost(weight, senderCountry, recipientCountry);
        } else if (keccak256(bytes(region)) == keccak256(bytes("AsiaAfrica"))) {
            shippingCost = asiaAfrica.calculateShippingCost(weight, senderCountry, recipientCountry);
        } else if (keccak256(bytes(region)) == keccak256(bytes("AsiaArabe"))) {
            shippingCost = asiaArabe.calculateShippingCost(weight, senderCountry, recipientCountry);
        } else if (keccak256(bytes(region)) == keccak256(bytes("AsiaOceania"))) {
            shippingCost = asiaOceania.calculateShippingCost(weight, senderCountry, recipientCountry);
        } else if (keccak256(bytes(region)) == keccak256(bytes("Europa"))) {
            shippingCost = europa.calculateShippingCost(weight, senderCountry, recipientCountry);
        } else if (keccak256(bytes(region)) == keccak256(bytes("EuropaAfrica"))) {
            shippingCost = europaAfrica.calculateShippingCost(weight, senderCountry, recipientCountry);
        } else if (keccak256(bytes(region)) == keccak256(bytes("EuropaArabe"))) {
            shippingCost = europaArabe.calculateShippingCost(weight, senderCountry, recipientCountry);
        } else if (keccak256(bytes(region)) == keccak256(bytes("EuropaAsia"))) {
            shippingCost = europaAsia.calculateShippingCost(weight, senderCountry, recipientCountry);
        } else if (keccak256(bytes(region)) == keccak256(bytes("EuropaOceania"))) {
            shippingCost = europaOceania.calculateShippingCost(weight, senderCountry, recipientCountry);
        } else if (keccak256(bytes(region)) == keccak256(bytes("OceaniaArabe"))) {
            shippingCost = oceaniaArabe.calculateShippingCost(weight, senderCountry, recipientCountry);
        } else if (keccak256(bytes(region)) == keccak256(bytes("Oceanía"))) {
            shippingCost = oceania.calculateShippingCost(weight, senderCountry, recipientCountry);
        } else {
            revert("Región desconocida");
        }

        emit ShippingCostCalculated(shippingCost);
        return shippingCost;
    }

    // Función para actualizar el contrato de tarifas en caso de necesidad
    function updateTariffManager(
        address _general,
        address _africa,
        address _africaArabe,
        address _africaOceania,
        address _america,
        address _americaAfrica,
        address _americaArabe,
        address _americaAsia,
        address _americaEuropa,
        address _americaOceania,
        address _arabe,
        address _asia,
        address _asiaAfrica,
        address _asiaArabe,
        address _asiaOceania,
        address _europa,
        address _europaAfrica,
        address _europaArabe,
        address _europaAsia,
        address _europaOceania,
        address _oceaniaArabe,
        address _oceania
    ) public onlyAdmin {
        // Actualiza las instancias de los contratos de tarifas
        general = TariffManager(_general);
        africa = TariffManagerAfrica(_africa);
        africaArabe = TariffManagerAfricaArabe(_africaArabe);
        africaOceania = TariffManagerAfricaOceania(_africaOceania);
        america = TariffManagerAmerica(_america);
        americaAfrica = TariffManagerAmericaAfrica(_americaAfrica);
        americaArabe = TariffManagerAmericaArabe(_americaArabe);
        americaAsia = TariffManagerAmericaAsia(_americaAsia);
        americaEuropa = TariffManagerAmericaEuropa(_americaEuropa);
        americaOceania = TariffManagerAmericaOceania(_americaOceania);
        arabe = TariffManagerArabe(_arabe);
        asia = TariffManagerAsia(_asia);
        asiaAfrica = TariffManagerAsiaAfrica(_asiaAfrica);
        asiaArabe = TariffManagerAsiaArabe(_asiaArabe);
        asiaOceania = TariffManagerAsiaOceania(_asiaOceania);
        europa = TariffManagerEuropa(_europa);
        europaAfrica = TariffManagerEuropaAfrica(_europaAfrica);
        europaArabe = TariffManagerEuropaArabe(_europaArabe);
        europaAsia = TariffManagerEuropaAsia(_europaAsia);
        europaOceania = TariffManagerEuropaOceania(_europaOceania);
        oceaniaArabe = TariffManagerOceaniaArabe(_oceaniaArabe);
        oceania = TariffManagerOceanía(_oceania);
    }
}
