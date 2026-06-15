pragma solidity ^0.8.20;

contract PropertyRegistry {

    struct Property {
        uint256 propertyId;
        string location;
        uint256 area;
        string propertyType;
        address currentOwner;
        bool registered;

        address[] ownershipHistory;
        uint256[] transferDates;
    }

    address public admin;

    mapping(uint256 => Property) private properties;

    event PropertyRegistered(
        uint256 indexed propertyId,
        address indexed owner
    );

    event OwnershipTransferred(
        uint256 indexed propertyId,
        address indexed oldOwner,
        address indexed newOwner
    );

    error OnlyAdmin();
    error PropertyAlreadyExists(uint256 propertyId);
    error PropertyNotFound(uint256 propertyId);
    error OnlyPropertyOwner();
    error InvalidOwner();

    modifier onlyAdmin() {
        if (msg.sender != admin) revert OnlyAdmin();
        _;
    }

    modifier propertyExists(uint256 propertyId) {
        if (!properties[propertyId].registered) {
            revert PropertyNotFound(propertyId);
        }
        _;
    }

    modifier onlyPropertyOwner(uint256 propertyId) {
        if (properties[propertyId].currentOwner != msg.sender) {
            revert OnlyPropertyOwner();
        }
        _;
    }

    constructor() {
        admin = msg.sender;
    }

    function registerProperty(
        uint256 propertyId,
        string memory location,
        uint256 area,
        string memory propertyType,
        address initialOwner
    ) external onlyAdmin {

        if (properties[propertyId].registered) {
            revert PropertyAlreadyExists(propertyId);
        }

        Property storage p = properties[propertyId];

        p.propertyId = propertyId;
        p.location = location;
        p.area = area;
        p.propertyType = propertyType;
        p.currentOwner = initialOwner;
        p.registered = true;

        p.ownershipHistory.push(initialOwner);
        p.transferDates.push(block.timestamp);

        emit PropertyRegistered(propertyId, initialOwner);
    }

    function transferOwnership(
        uint256 propertyId,
        address newOwner
    )
        external
        propertyExists(propertyId)
        onlyPropertyOwner(propertyId)
    {
        if (newOwner == address(0) || newOwner == msg.sender) {
            revert InvalidOwner();
        }

        address oldOwner = properties[propertyId].currentOwner;

        properties[propertyId].currentOwner = newOwner;
        properties[propertyId].ownershipHistory.push(newOwner);
        properties[propertyId].transferDates.push(block.timestamp);

        emit OwnershipTransferred(
            propertyId,
            oldOwner,
            newOwner
        );
    }

    function getPropertyInfo(
        uint256 propertyId
    )
        external
        view
        propertyExists(propertyId)
        returns (
            string memory location,
            uint256 area,
            string memory propertyType,
            address currentOwner
        )
    {
        Property storage p = properties[propertyId];

        return (
            p.location,
            p.area,
            p.propertyType,
            p.currentOwner
        );
    }

    function getOwnershipHistory(
        uint256 propertyId
    )
        external
        view
        propertyExists(propertyId)
        returns (
            address[] memory owners,
            uint256[] memory dates
        )
    {
        Property storage p = properties[propertyId];

        return (
            p.ownershipHistory,
            p.transferDates
        );
    }
}