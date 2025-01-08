// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract CustodianRegistry {
    struct Custodian {
        address custodianAddress;
        string location; // Capital or DownTown
        string country;
        bool isPrimary; // True if primary custodian
    }

    struct Transporter {
        address transporterAddress;
        string city; // City where the transporter operates
        address assignedCustodian; // Secondary custodian who registered the transporter
    }

    mapping(address => Custodian) public custodians;
    mapping(string => uint256) public primaryCustodiansCount; // Country -> number of primary custodians
    mapping(string => mapping(string => uint256)) public secondaryCustodiansCount; // Country -> City -> number of secondary custodians
    mapping(string => string[]) public countryCities; // Country -> list of cities with secondary custodians
    mapping(address => Transporter[]) public secondaryCustodianTransporters; // Secondary custodians -> list of transporters
    mapping(address => address) public transporterToCustodian; // Transporter -> Secondary custodian

    uint256 public constant MAX_PRIMARY_CUSTODIANS_PER_COUNTRY = 1; // Only one primary custodian per country
    uint256 public constant MAX_SECONDARY_CUSTODIANS_PER_CITY = 1; // Only one secondary custodian per city
    uint256 public constant MAX_TRANSPORTERS_PER_SECONDARY_CUSTODIAN = 100; // Limit to 100 transporters per secondary custodian

    address public admin;

    event CustodianRegistered(
        address indexed custodianAddress,
        string location,
        string country,
        bool isPrimary
    );

    event TransporterRegistered(
        address indexed transporterAddress,
        address indexed secondaryCustodian,
        string city
    );

    event CustodianSecondaryRegistered(
        address indexed primaryCustodian,
        address indexed secondaryCustodian
    );

    modifier onlyAdmin() {
        require(msg.sender == admin, "Only the admin can perform this action");
        _;
    }

    modifier onlyPrimaryCustodian() {
        require(custodians[msg.sender].isPrimary, "Only a primary custodian can perform this action");
        _;
    }

    modifier onlySecondaryCustodian() {
        require(!custodians[msg.sender].isPrimary, "Only a secondary custodian can perform this action");
        _;
    }

    constructor() {
        admin = msg.sender;
    }

    // Register a primary custodian (one custodian per country)
    function registerPrimaryCustodian(
        address custodianAddress,
        string memory country
    ) public onlyAdmin {
        require(primaryCustodiansCount[country] == 0, "There can only be one primary custodian per country");

        custodians[custodianAddress] = Custodian({
            custodianAddress: custodianAddress,
            location: "Capital", // The capital is the primary custodian's address
            country: country,
            isPrimary: true
        });

        primaryCustodiansCount[country]++;
        emit CustodianRegistered(custodianAddress, "Capital", country, true);
    }

    // Register a secondary custodian for cities with more than 500,000 inhabitants
    function registerSecondaryCustodian(
        address custodianAddress,
        string memory city,
        string memory country,
        uint256 population
    ) public onlyPrimaryCustodian {
        require(population > 500000, "City must have more than 500,000 inhabitants");

        require(
            secondaryCustodiansCount[country][city] < MAX_SECONDARY_CUSTODIANS_PER_CITY,
            "There can only be one secondary custodian per city"
        );

        custodians[custodianAddress] = Custodian({
            custodianAddress: custodianAddress,
            location: "DownTown", // DownTown is the secondary custodian's address
            country: country,
            isPrimary: false
        });

        // Ensure the city is registered in the country
        bool cityExists = false;
        for (uint256 i = 0; i < countryCities[country].length; i++) {
            if (keccak256(bytes(countryCities[country][i])) == keccak256(bytes(city))) {
                cityExists = true;
                break;
            }
        }
        if (!cityExists) {
            countryCities[country].push(city); // Add the city if it doesn't exist
        }

        secondaryCustodiansCount[country][city]++;
        emit CustodianRegistered(custodianAddress, "DownTown", country, false);
        emit CustodianSecondaryRegistered(msg.sender, custodianAddress);
    }

    // Register a transporter by a secondary custodian
    function registerTransporter(address transporterAddress, string memory city) public onlySecondaryCustodian {
        require(secondaryCustodianTransporters[msg.sender].length < MAX_TRANSPORTERS_PER_SECONDARY_CUSTODIAN, "Max number of transporters reached");

        secondaryCustodianTransporters[msg.sender].push(Transporter({
            transporterAddress: transporterAddress,
            city: city,
            assignedCustodian: msg.sender
        }));

        transporterToCustodian[transporterAddress] = msg.sender;
        emit TransporterRegistered(transporterAddress, msg.sender, city);
    }

    // Validate if an address is a registered custodian
    function isCustodian(address custodianAddress) public view returns (bool) {
        return custodians[custodianAddress].custodianAddress != address(0);
    }

    // Validate if an address is a registered transporter
    function isTransporter(address transporterAddress) public view returns (bool) {
        return transporterToCustodian[transporterAddress] != address(0);
    }

    // Get transporter information
    function getTransporterInfo(address transporterAddress) public view returns (Transporter memory) {
        require(isTransporter(transporterAddress), "Transporter is not registered");
        return secondaryCustodianTransporters[transporterToCustodian[transporterAddress]][0]; // Assumes one transporter registered
    }
}
