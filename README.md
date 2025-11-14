
PropChain is a transparent, immutable ledger system built on the Stacks blockchain for verifying and tracking production supply sourcing. This smart contract solution enables manufacturers, suppliers, distributors, and auditors to maintain an authenticated record of product origins, movements, and ownership throughout the supply chain.

## Overview

PropChain solves the critical challenge of supply chain transparency by creating an on-chain verification system for prop and material sourcing. Every item registered in the system receives a unique identifier, tracked from origin through each step of the production process.

## Core Features

### Supply Item Registration
- Register new items with detailed sourcing information
- Record origin location, supplier details, and initial timestamps
- Generate unique item identifiers for tracking

### Ownership & Transfer Management
- Transfer ownership between verified participants
- Maintain complete transfer history for each item
- Record transfer timestamps and involved parties

### Verification & Authentication
- Mark items as verified by authorized validators
- Record verification timestamps and validator identities
- Track verification status throughout item lifecycle

### Batch Operations
- Group related items into batches for efficient management
- Link multiple items to production runs
- Track batch-level metadata and statuses

### Participant Management
- Register suppliers, manufacturers, and distributors
- Role-based access controls
- Maintain participant credentials and verification status

### Quality Tracking
- Record quality inspection results
- Associate inspections with specific items
- Track inspector identities and inspection dates

### Location History
- Log every location change for items
- Timestamp all movements through the supply chain
- Build comprehensive location audit trails

## Technical Implementation

The supply-ledger contract implements:
- Persistent data storage using maps
- Sequential ID generation for items, batches, and participants
- Public functions for registration, transfers, and updates
- Read-only functions for querying ledger state
- Event logging through print statements
- Access control mechanisms

## Data Structures

- **Supply Items**: ID, name, origin, supplier, current owner, status
- **Participants**: ID, address, name, role, verification status
- **Batches**: ID, creation timestamp, status, item count
- **Transfers**: From/to addresses, timestamps, item references
- **Verifications**: Validator, timestamp, verification status
- **Quality Records**: Inspector, results, inspection dates
- **Location Logs**: Location strings, timestamps, item associations

## Usage

### For Suppliers
1. Register as a participant with supplier role
2. Register items with origin and sourcing details
3. Transfer items to manufacturers upon shipment

### For Manufacturers
1. Register as a participant
2. Receive items from suppliers
3. Create batches for production runs
4. Update item statuses through production

### For Distributors
1. Register as a participant
2. Receive items from manufacturers
3. Transfer items through distribution channels
4. Log location changes

### For Auditors
1. Verify participant credentials
2. Validate item authenticity
3. Record quality inspections
4. Access complete item histories

## Benefits

- **Transparency**: Complete visibility into item origins and movements
- **Immutability**: Tamper-proof records on the blockchain
- **Traceability**: End-to-end tracking from source to destination
- **Accountability**: Clear ownership and responsibility at each stage
- **Compliance**: Auditable records for regulatory requirements
- **Trust**: Verifiable authenticity for all stakeholders

## Smart Contract Details

- **Language**: Clarity
- **Blockchain**: Stacks
- **Contract Name**: supply-ledger
- **Version**: 1.0.0

## Development

```bash
# Check contract syntax
clarinet check

# Run tests
npm install
npm test

# Deploy to devnet
clarinet integrate
```

## Security Considerations

- Only contract deployer can verify participants
- Item transfers require current owner authorization
- Verification functions restricted to authorized validators
- All state changes are permanently recorded
- No cross-contract dependencies

## Future Enhancements

- Multi-signature transfer approvals
- Time-locked transfers
- Automated compliance checking
- Integration with IoT sensors
- Enhanced metadata storage
- Search and filtering capabilities

## License

MIT License

## Contact

For questions, issues, or contributions, please refer to the project repository.
