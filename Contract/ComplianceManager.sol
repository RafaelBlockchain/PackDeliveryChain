// SPDX-License-Identifier: MIT 
pragma solidity ^0.8.0;

contract ComplianceManager {
    address public admin; // Dirección del administrador
    mapping(address => bool) public registeredEntities; // Mapeo de entidades registradas y su estado de cumplimiento
    mapping(address => string) public entityComplianceStatus; // Estado de cumplimiento de la entidad (Ej. "Cumple", "No cumple", "Pendiente")

    event EntityRegistered(address indexed entity, string status);
    event EntityAudited(address indexed entity, bool isCompliant, string report);
    event ComplianceStatusUpdated(address indexed entity, string status);

    modifier onlyAdmin() {
        require(msg.sender == admin, "Solo el administrador puede realizar esta acción");
        _;
    }

    // Constructor: El creador del contrato es el administrador
    constructor() {
        admin = msg.sender;
    }

    // Función para registrar una entidad con su estado de cumplimiento
    function registerEntity(address _entity, string memory _status) public onlyAdmin {
        require(bytes(_status).length > 0, "El estado de cumplimiento no puede estar vacío");
        require(!registeredEntities[_entity], "La entidad ya está registrada");

        registeredEntities[_entity] = true;
        entityComplianceStatus[_entity] = _status;

        emit EntityRegistered(_entity, _status); // Emitir evento de registro
    }

    // Función para auditar una entidad
    function auditEntity(address _entity, bool _isCompliant, string memory _report) public onlyAdmin {
        require(registeredEntities[_entity], "La entidad no está registrada");
        
        // Actualizar el estado de cumplimiento de la entidad
        if (_isCompliant) {
            entityComplianceStatus[_entity] = "Cumple";
        } else {
            entityComplianceStatus[_entity] = "No cumple";
        }

        emit EntityAudited(_entity, _isCompliant, _report); // Emitir evento de auditoría
    }

    // Función para actualizar el estado de cumplimiento de una entidad
    function updateComplianceStatus(address _entity, string memory _status) public onlyAdmin {
        require(registeredEntities[_entity], "La entidad no está registrada");
        require(bytes(_status).length > 0, "El estado de cumplimiento no puede estar vacío");

        entityComplianceStatus[_entity] = _status;
        emit ComplianceStatusUpdated(_entity, _status); // Emitir evento de actualización
    }

    // Función para obtener el estado de cumplimiento de una entidad
    function getComplianceStatus(address _entity) public view returns (string memory) {
        require(registeredEntities[_entity], "La entidad no está registrada");
        return entityComplianceStatus[_entity];
    }

    // Función para verificar si una entidad está registrada
    function isEntityRegistered(address _entity) public view returns (bool) {
        return registeredEntities[_entity];
    }

    // Función para generar un reporte de cumplimiento
    function generateComplianceReport(address _entity) public view returns (string memory) {
        require(registeredEntities[_entity], "La entidad no está registrada");
        string memory status = entityComplianceStatus[_entity];

        if (keccak256(abi.encodePacked(status)) == keccak256(abi.encodePacked("Cumple"))) {
            return "La entidad cumple con las regulaciones.";
        } else if (keccak256(abi.encodePacked(status)) == keccak256(abi.encodePacked("No cumple"))) {
            return "La entidad no cumple con las regulaciones.";
        } else {
            return "La entidad está pendiente de revisión.";
        }
    }
}

