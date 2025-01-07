// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract AuthorizationManager {
    // Estructura que define un rol con sus permisos
    struct Role {
        string name; // Nombre del rol (ej. "admin", "custodian", "transporter")
        mapping(string => bool) permissions; // Mapeo de permisos asociados a este rol
    }

    address public admin; // Dirección del administrador
    mapping(address => string) public userRoles; // Mapeo de direcciones de usuario a roles
    mapping(string => Role) public roles; // Mapeo de roles a su definición

    event RoleAssigned(address indexed user, string role);
    event RolePermissionsUpdated(string role, string permission, bool isGranted);

    // Modificador que asegura que solo el administrador puede ejecutar ciertas funciones
    modifier onlyAdmin() {
        require(msg.sender == admin, "Solo el administrador puede realizar esta acción");
        _;
    }

    // Constructor que establece al creador del contrato como el administrador
    constructor() {
        admin = msg.sender;
    }

    // Función para registrar un nuevo rol
    function registerRole(string memory _roleName) public onlyAdmin {
        require(bytes(roles[_roleName].name).length == 0, "Este rol ya existe");

        roles[_roleName].name = _roleName;
    }

    // Función para asignar un rol a un usuario
    function assignRole(address _user, string memory _roleName) public onlyAdmin {
        require(bytes(roles[_roleName].name).length != 0, "Este rol no existe");

        userRoles[_user] = _roleName;

        emit RoleAssigned(_user, _roleName); // Emitir evento
    }

    // Función para actualizar los permisos de un rol
    function updateRolePermissions(
        string memory _roleName,
        string memory _permission,
        bool _isGranted
    ) public onlyAdmin {
        require(bytes(roles[_roleName].name).length != 0, "Este rol no existe");

        roles[_roleName].permissions[_permission] = _isGranted;

        emit RolePermissionsUpdated(_roleName, _permission, _isGranted); // Emitir evento
    }

    // Función para verificar si una dirección tiene un permiso específico
    function hasPermission(address _user, string memory _permission) public view returns (bool) {
        string memory role = userRoles[_user];

        // Verificar si el rol asignado tiene el permiso solicitado
        return roles[role].permissions[_permission];
    }

    // Función para verificar si un usuario tiene el rol adecuado para una acción
    function isAuthorized(address _user, string memory _permission) public view returns (bool) {
        return hasPermission(_user, _permission);
    }

    // Función para obtener el rol asignado a una dirección de usuario
    function getUserRole(address _user) public view returns (string memory) {
        return userRoles[_user];
    }
}

