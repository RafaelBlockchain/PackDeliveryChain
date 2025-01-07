// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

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
import "./TariffManagerOceania.sol";
import "./CustodianRegistry.sol";

contract ContractManager {
    address public admin;

    // Instancias de los contratos de tarifas
    TariffManager public tariffManager;
    TariffManagerAfrica public tariffManagerAfrica;
    TariffManagerAfricaArabe public tariffManagerAfricaArabe;
    TariffManagerAfricaOceania public tariffManagerAfricaOceania;
    TariffManagerAmerica public tariffManagerAmerica;
    TariffManagerAmericaAfrica public tariffManagerAmericaAfrica;
    TariffManagerAmericaArabe public tariffManagerAmericaArabe;
    TariffManagerAmericaAsia public tariffManagerAmericaAsia;
    TariffManagerAmericaEuropa public tariffManagerAmericaEuropa;
    TariffManagerAmericaOceania public tariffManagerAmericaOceania;
    TariffManagerArabe public tariffManagerArabe;
    TariffManagerAsia public tariffManagerAsia;
    TariffManagerAsiaAfrica public tariffManagerAsiaAfrica;
    TariffManagerAsiaArabe public tariffManagerAsiaArabe;
    TariffManagerAsiaOceania public tariffManagerAsiaOceania;
    TariffManagerEuropa public tariffManagerEuropa;
    TariffManagerEuropaAfrica public tariffManagerEuropaAfrica;
    TariffManagerEuropaArabe public tariffManagerEuropaArabe;
    TariffManagerEuropaAsia public tariffManagerEuropaAsia;
    TariffManagerEuropaOceania public tariffManagerEuropaOceania;
    TariffManagerOceaniaArabe public tariffManagerOceaniaArabe;
    TariffManagerOceania public tariffManagerOceania;

    // Instancia del contrato de CustodianRegistry
    CustodianRegistry public custodianRegistry;

    // Modificador solo administrador
    modifier onlyAdmin() {
        require(msg.sender == admin, "Solo el administrador puede realizar esta acción");
        _;
    }

    // Constructor que asigna al creador del contrato como administrador
    constructor(
        address _tariffManager,
        address _tariffManagerAfrica,
        address _tariffManagerAfricaArabe,
        address _tariffManagerAfricaOceania,
        address _tariffManagerAmerica,
        address _tariffManagerAmericaAfrica,
        address _tariffManagerAmericaArabe,
        address _tariffManagerAmericaAsia,
        address _tariffManagerAmericaEuropa,
        address _tariffManagerAmericaOceania,
        address _tariffManagerArabe,
        address _tariffManagerAsia,
        address _tariffManagerAsiaAfrica,
        address _tariffManagerAsiaArabe,
        address _tariffManagerAsiaOceania,
        address _tariffManagerEuropa,
        address _tariffManagerEuropaAfrica,
        address _tariffManagerEuropaArabe,
        address _tariffManagerEuropaAsia,
        address _tariffManagerEuropaOceania,
        address _tariffManagerOceaniaArabe,
        address _tariffManagerOceania,
        address _custodianRegistry
    ) {
        admin = msg.sender;
        
        // Inicializar las instancias de contratos de tarifas
        tariffManager = TariffManager(_tariffManager);
        tariffManagerAfrica = TariffManagerAfrica(_tariffManagerAfrica);
        tariffManagerAfricaArabe = TariffManagerAfricaArabe(_tariffManagerAfricaArabe);
        tariffManagerAfricaOceania = TariffManagerAfricaOceania(_tariffManagerAfricaOceania);
        tariffManagerAmerica = TariffManagerAmerica(_tariffManagerAmerica);
        tariffManagerAmericaAfrica = TariffManagerAmericaAfrica(_tariffManagerAmericaAfrica);
        tariffManagerAmericaArabe = TariffManagerAmericaArabe(_tariffManagerAmericaArabe);
        tariffManagerAmericaAsia = TariffManagerAmericaAsia(_tariffManagerAmericaAsia);
        tariffManagerAmericaEuropa = TariffManagerAmericaEuropa(_tariffManagerAmericaEuropa);
        tariffManagerAmericaOceania = TariffManagerAmericaOceania(_tariffManagerAmericaOceania);
        tariffManagerArabe = TariffManagerArabe(_tariffManagerArabe);
        tariffManagerAsia = TariffManagerAsia(_tariffManagerAsia);
        tariffManagerAsiaAfrica = TariffManagerAsiaAfrica(_tariffManagerAsiaAfrica);
        tariffManagerAsiaArabe = TariffManagerAsiaArabe(_tariffManagerAsiaArabe);
        tariffManagerAsiaOceania = TariffManagerAsiaOceania(_tariffManagerAsiaOceania);
        tariffManagerEuropa = TariffManagerEuropa(_tariffManagerEuropa);
        tariffManagerEuropaAfrica = TariffManagerEuropaAfrica(_tariffManagerEuropaAfrica);
        tariffManagerEuropaArabe = TariffManagerEuropaArabe(_tariffManagerEuropaArabe);
        tariffManagerEuropaAsia = TariffManagerEuropaAsia(_tariffManagerEuropaAsia);
        tariffManagerEuropaOceania = TariffManagerEuropaOceania(_tariffManagerEuropaOceania);
        tariffManagerOceaniaArabe = TariffManagerOceaniaArabe(_tariffManagerOceaniaArabe);
        tariffManagerOceania = TariffManagerOceania(_tariffManagerOceania);

        // Inicializar la instancia de CustodianRegistry
        custodianRegistry = CustodianRegistry(_custodianRegistry);
    }

    // Funciones para interactuar con los contratos de tarifas
    function getTariffDetails(address tariffContract) public view returns (string memory) {
        // Aquí se podrían agregar lógicas para consultar tarifas específicas
        return "Detalles de tarifas";
    }

    // Funciones para interactuar con los contratos de CustodianRegistry
    function registerPrimaryCustodian(
        address custodianAddress,
        string memory location,
        string memory country
    ) public onlyAdmin {
        custodianRegistry.registerPrimaryCustodian(custodianAddress, location, country);
    }

    function registerSecondaryCustodian(
        address custodianAddress,
        string memory city,
        string memory country
    ) public onlyAdmin {
        custodianRegistry.registerSecondaryCustodian(custodianAddress, city, country);
    }

    function getCustodianInfo(address custodianAddress) public view returns (CustodianRegistry.Custodian memory) {
        return custodianRegistry.getCustodianInfo(custodianAddress);
    }
}

