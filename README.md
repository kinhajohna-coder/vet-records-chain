
A blockchain-based system for managing pet medical histories, vaccination records, and treatment documentation with immutable storage and cryptographic verification.

## Overview

This smart contract provides a decentralized solution for storing and managing veterinary records on the Stacks blockchain. Each pet's medical history is permanently recorded, ensuring transparency, authenticity, and easy access for authorized veterinarians and pet owners.

## Core Features

- **Pet Registration**: Register pets with owner information, species, breed, and identification details
- **Medical History Tracking**: Comprehensive logging of diagnoses, treatments, and medical observations
- **Vaccination Management**: Complete vaccination records with dates, vaccine types, and batch numbers
- **Treatment Documentation**: Detailed treatment logs including medications, procedures, and costs
- **Veterinary Authorization**: Role-based access control for veterinarians and clinic staff
- **Owner Verification**: Pet owners can view and verify all medical records for their animals
- **Immutable Records**: All medical data is permanently stored on-chain with timestamps

## Contract Functions

### Administrative Functions
- `register-veterinarian`: Add authorized veterinary professionals to the system
- `revoke-veterinarian`: Remove veterinarian access privileges
- `update-contract-owner`: Transfer contract ownership

### Pet Management
- `register-pet`: Create new pet profile with owner and basic information
- `update-pet-info`: Modify pet details (weight, microchip, etc.)
- `transfer-ownership`: Transfer pet ownership to another address

### Medical Records
- `add-medical-record`: Log new medical events, diagnoses, or observations
- `add-vaccination`: Record vaccination administration with complete details
- `add-treatment`: Document treatments, procedures, and medications
- `add-prescription`: Create medication prescriptions with dosage instructions

### Query Functions
- `get-pet-info`: Retrieve complete pet profile information
- `get-medical-records`: Access all medical history for a specific pet
- `get-vaccinations`: View vaccination history
- `get-treatments`: Review treatment logs
- `is-veterinarian`: Check if an address has veterinary privileges
- `get-pet-owner`: Verify pet ownership

## Data Structure

Each pet record contains:
- Unique pet identifier
- Owner principal address
- Pet name, species, breed
- Birth date and weight
- Microchip number
- Registration timestamp

Medical records include:
- Sequential record ID
- Timestamp
- Veterinarian principal
- Diagnosis or condition
- Treatment notes
- Severity level
- Follow-up requirements

Vaccination records track:
- Vaccine name and type
- Administration date
- Batch number
- Next due date
- Veterinarian administered by

## Security

- Only authorized veterinarians can create medical records
- Pet owners have read-only access to their pets' data
- Contract owner manages veterinarian authorizations
- All actions are cryptographically signed and verified
- Immutable blockchain storage prevents tampering

## Development

Built with Clarinet for Stacks blockchain development.

### Commands
```bash
# Check contract syntax
clarinet check

# Run contract tests
clarinet test

# Deploy to testnet
clarinet deploy --testnet
```

## License

MIT License
