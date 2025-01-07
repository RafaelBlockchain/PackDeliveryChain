// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "./AuthorizationManager.sol";
import "./ComplianceManager.sol";
import "./CustodianRegistry.sol";
import "./DistributionManager.sol";
import "./PackDeliveryMain.sol";
import "./PackageDelivery.sol";
import "./PackageManager.sol";
import "./RouteManager.sol";
import "./TariffManager.sol";

contract PackDeliveryIntegrator {
    AuthorizationManager public authManager;
    ComplianceManager public complianceManager;
    CustodianRegistry public custodianRegistry;
    DistributionManager public distributionManager;
    PackDeliveryMain public packDeliveryMain;
    PackageDelivery public packageDelivery;
    PackageManager public packageManager;
    RouteManager public routeManager;

    // Nuevos contratos de tarifas
    TariffManager public tariffManagerAfricaArabe;
    TariffManager public tariffManagerAfricaOceania;
    TariffManager public tariffManagerAmerica;
    TariffManager public tariffManagerAmericaAfrica;
    TariffManager public tariffManagerAmericaArabe;
    TariffManager public tariffManagerAmericaAsia;
    TariffManager public tariffManagerAmericaEuropa;
    TariffManager public tariffManagerAmericaOceania;
    TariffManager public tariffManagerArabe;
    TariffManager public tariffManagerAsia;
    TariffManager public tariffManagerAsiaAfrica;
    TariffManager public tariffManagerAsiaArabe;
    TariffManager public tariffManagerAsiaOceania;
    TariffManager public tariffManagerEuropa;
    TariffManager public tariffManagerEuropaAfrica;
    TariffManager public tariffManagerEuropaArabe;
    TariffManager public tariffManagerEuropaAsia;
    TariffManager public tariffManagerEuropaOceania;
    TariffManager public tariffManagerOceaniaArabe;
    TariffManager public tariffManagerOceanía;

    address public owner;

    constructor(
        address _authManager,
        address _complianceManager,
        address _custodianRegistry,
        address _distributionManager,
        address _packDeliveryMain,
        address _packageDelivery,
        address _packageManager,
        address _routeManager,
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
        address _tariffManagerOceanía
    ) {
        owner = msg.sender;
        authManager = AuthorizationManager(_authManager);
        complianceManager = ComplianceManager(_complianceManager);
        custodianRegistry = CustodianRegistry(_custodianRegistry);
        distributionManager = DistributionManager(_distributionManager);
        packDeliveryMain = PackDeliveryMain(_packDeliveryMain);
        packageDelivery = PackageDelivery(_packageDelivery);
        packageManager = PackageManager(_packageManager);
        routeManager = RouteManager(_routeManager);

        tariffManagerAfricaArabe = TariffManager(_tariffManagerAfricaArabe);
        tariffManagerAfricaOceania = TariffManager(_tariffManagerAfricaOceania);
        tariffManagerAmerica = TariffManager(_tariffManagerAmerica);
        tariffManagerAmericaAfrica = TariffManager(_tariffManagerAmericaAfrica);
        tariffManagerAmericaArabe = TariffManager(_tariffManagerAmericaArabe);
        tariffManagerAmericaAsia = TariffManager(_tariffManagerAmericaAsia);
        tariffManagerAmericaEuropa = TariffManager(_tariffManagerAmericaEuropa);
        tariffManagerAmericaOceania = TariffManager(_tariffManagerAmericaOceania);
        tariffManagerArabe = TariffManager(_tariffManagerArabe);
        tariffManagerAsia = TariffManager(_tariffManagerAsia);
        tariffManagerAsiaAfrica = TariffManager(_tariffManagerAsiaAfrica);
        tariffManagerAsiaArabe = TariffManager(_tariffManagerAsiaArabe);
        tariffManagerAsiaOceania = TariffManager(_tariffManagerAsiaOceania);
        tariffManagerEuropa = TariffManager(_tariffManagerEuropa);
        tariffManagerEuropaAfrica = TariffManager(_tariffManagerEuropaAfrica);
        tariffManagerEuropaArabe = TariffManager(_tariffManagerEuropaArabe);
        tariffManagerEuropaAsia = TariffManager(_tariffManagerEuropaAsia);
        tariffManagerEuropaOceania = TariffManager(_tariffManagerEuropaOceania);
        tariffManagerOceaniaArabe = TariffManager(_tariffManagerOceaniaArabe);
        tariffManagerOceanía = TariffManager(_tariffManagerOceanía);
    }

    modifier onlyOwner() {
        require(msg.sender == owner, "Not authorized");
        _;
    }

    // Función para crear un paquete y asignar ruta
    function createPackage(address _custodian, uint256 _weight, string memory _destination) public {
        // Verificar autorización
        require(authManager.isAuthorized(msg.sender), "Not authorized to create packages");

        // Verificar cumplimiento normativo
        require(complianceManager.isCompliant(msg.sender), "User does not comply with regulations");

        // Crear paquete
        packageManager.createPackage(msg.sender, _weight, _destination);

        // Asignar ruta
        routeManager.assignRoute(_destination);
    }

    // Función para consultar tarifas según región
    function getTariff(string memory _region) public view returns (uint256) {
        if (keccak256(abi.encodePacked(_region)) == keccak256("AfricaArabe")) {
            return tariffManagerAfricaArabe.getTariff();
        } else if (keccak256(abi.encodePacked(_region)) == keccak256("AfricaOceania")) {
            return tariffManagerAfricaOceania.getTariff();
        } else if (keccak256(abi.encodePacked(_region)) == keccak256("America")) {
            return tariffManagerAmerica.getTariff();
        } else if (keccak256(abi.encodePacked(_region)) == keccak256("AmericaAfrica")) {
            return tariffManagerAmericaAfrica.getTariff();
        } else if (keccak256(abi.encodePacked(_region)) == keccak256("AmericaArabe")) {
            return tariffManagerAmericaArabe.getTariff();
        } else if (keccak256(abi.encodePacked(_region)) == keccak256("AmericaAsia")) {
            return tariffManagerAmericaAsia.getTariff();
        } else if (keccak256(abi.encodePacked(_region)) == keccak256("AmericaEuropa")) {
            return tariffManagerAmericaEuropa.getTariff();
        } else if (keccak256(abi.encodePacked(_region)) == keccak256("AmericaOceania")) {
            return tariffManagerAmericaOceania.getTariff();
        } else if (keccak256(abi.encodePacked(_region)) == keccak256("Arabe")) {
            return tariffManagerArabe.getTariff();
        } else if (keccak256(abi.encodePacked(_region)) == keccak256("Asia")) {
            return tariffManagerAsia.getTariff();
        } else if (keccak256(abi.encodePacked(_region)) == keccak256("AsiaAfrica")) {
            return tariffManagerAsiaAfrica.getTariff();
        } else if (keccak256(abi.encodePacked(_region)) == keccak256("AsiaArabe")) {
            return tariffManagerAsiaArabe.getTariff();
        } else if (keccak256(abi.encodePacked(_region)) == keccak256("AsiaOceania")) {
            return tariffManagerAsiaOceania.getTariff();
        } else if (keccak256(abi.encodePacked(_region)) == keccak256("Europa")) {
            return tariffManagerEuropa.getTariff();
        } else if (keccak256(abi.encodePacked(_region)) == keccak256("EuropaAfrica")) {
            return tariffManagerEuropaAfrica.getTariff();
        } else if (keccak256(abi.encodePacked(_region)) == keccak256("EuropaArabe")) {
            return tariffManagerEuropaArabe.getTariff();
        } else if (keccak256(abi.encodePacked(_region)) == keccak256("EuropaAsia")) {
            return tariffManagerEuropaAsia.getTariff();
        } else if (keccak256(abi.encodePacked(_region)) == keccak256("EuropaOceania")) {
            return tariffManagerEuropaOceania.getTariff();
        } else if (keccak256(abi.encodePacked(_region)) == keccak256("OceaniaArabe")) {
            return tariffManagerOceaniaArabe.getTariff();
        } else if (keccak256(abi.encodePacked(_region)) == keccak256("Oceanía")) {
            return tariffManagerOceanía.getTariff();
        } else {
            revert("Region not found");
        }
    }

    // Función para modificar tarifas por región (solo el propietario puede modificar tarifas)
    function setTariff(string memory _region, uint256 _newTariff) public onlyOwner {
        if (keccak256(abi.encodePacked(_region)) == keccak256("AfricaArabe")) {
            tariffManagerAfricaArabe.setTariff(_newTariff);
        } else if (keccak256(abi.encodePacked(_region)) == keccak256("AfricaOceania")) {
            tariffManagerAfricaOceania.setTariff(_newTariff);
        } else if (keccak256(abi.encodePacked(_region)) == keccak256("America")) {
            tariffManagerAmerica.setTariff(_newTariff);
        } else if (keccak256(abi.encodePacked(_region)) == keccak256("AmericaAfrica")) {
            tariffManagerAmericaAfrica.setTariff(_newTariff);
        } else if (keccak256(abi.encodePacked(_region)) == keccak256("AmericaArabe")) {
            tariffManagerAmericaArabe.setTariff(_newTariff);
        } else if (keccak256(abi.encodePacked(_region)) == keccak256("AmericaAsia")) {
            tariffManagerAmericaAsia.setTariff(_newTariff);
        } else if (keccak256(abi.encodePacked(_region)) == keccak256("AmericaEuropa")) {
            tariffManagerAmericaEuropa.setTariff(_newTariff);
        } else if (keccak256(abi.encodePacked(_region)) == keccak256("AmericaOceania")) {
            tariffManagerAmericaOceania.setTariff(_newTariff);
        } else if (keccak256(abi.encodePacked(_region)) == keccak256("Arabe")) {
            tariffManagerArabe.setTariff(_newTariff);
        } else if (keccak256(abi.encodePacked(_region)) == keccak256("Asia")) {
            tariffManagerAsia.setTariff(_newTariff);
        } else if (keccak256(abi.encodePacked(_region)) == keccak256("AsiaAfrica")) {
            tariffManagerAsiaAfrica.setTariff(_newTariff);
        } else if (keccak256(abi.encodePacked(_region)) == keccak256("AsiaArabe")) {
            tariffManagerAsiaArabe.setTariff(_newTariff);
        } else if (keccak256(abi.encodePacked(_region)) == keccak256("AsiaOceania")) {
            tariffManagerAsiaOceania.setTariff(_newTariff);
        } else if (keccak256(abi.encodePacked(_region)) == keccak256("Europa")) {
            tariffManagerEuropa.setTariff(_newTariff);
        } else if (keccak256(abi.encodePacked(_region)) == keccak256("EuropaAfrica")) {
            tariffManagerEuropaAfrica.setTariff(_newTariff);
        } else if (keccak256(abi.encodePacked(_region)) == keccak256("EuropaArabe")) {
            tariffManagerEuropaArabe.setTariff(_newTariff);
        } else if (keccak256(abi.encodePacked(_region)) == keccak256("EuropaAsia")) {
            tariffManagerEuropaAsia.setTariff(_newTariff);
        } else if (keccak256(abi.encodePacked(_region)) == keccak256("EuropaOceania")) {
            tariffManagerEuropaOceania.setTariff(_newTariff);
        } else if (keccak256(abi.encodePacked(_region)) == keccak256("OceaniaArabe")) {
            tariffManagerOceaniaArabe.setTariff(_newTariff);
        } else if (keccak256(abi.encodePacked(_region)) == keccak256("Oceanía")) {
            tariffManagerOceanía.setTariff(_newTariff);
        } else {
            revert("Region not found");
        }
    }
}
