// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract PackageManager {
    struct Package {
        uint256 id;
        string description;
        uint256 timestamp;
        string status;
        uint256 deliveryDate;
    }
    
    mapping(uint256 => Package) public packages;
    uint256 public packageCount;
    
    event PackageCreated(uint256 id, string description, uint256 timestamp, uint256 deliveryDate);
    event PackageUpdated(uint256 id, string status, uint256 deliveryDate);
    
    function createPackage(string memory _description, uint256 _deliveryDate) public returns (uint256) {
        packageCount++;
        packages[packageCount] = Package(packageCount, _description, block.timestamp, "Pending", _deliveryDate);
        emit PackageCreated(packageCount, _description, block.timestamp, _deliveryDate);
        return packageCount;
    }
    
    function updatePackageStatus(uint256 _packageId, string memory _status, uint256 _deliveryDate) public {
        require(_packageId > 0 && _packageId <= packageCount, "Package does not exist");
        packages[_packageId].status = _status;
        packages[_packageId].deliveryDate = _deliveryDate;
        emit PackageUpdated(_packageId, _status, _deliveryDate);
    }

    function getPackageDetails(uint256 _packageId) public view returns (string memory description, string memory status, uint256 timestamp, uint256 deliveryDate) {
        require(_packageId > 0 && _packageId <= packageCount, "Package does not exist");
        Package memory package = packages[_packageId];
        return (package.description, package.status, package.timestamp, package.deliveryDate);
    }
}
