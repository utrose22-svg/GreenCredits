# Carbon Credit Smart Contracts

## Overview
This pull request introduces the core smart contract infrastructure for GreenCredits, a decentralized carbon offset marketplace. The implementation provides transparent, blockchain-based tracking and management of carbon credits from verified environmental projects.

## Changes

### New Contracts

#### 1. **offset-registry.clar** (290 lines)
A comprehensive registry system for carbon credit issuance and tracking:

**Key Features:**
- Environmental project registration with verification workflow
- Authorized verifier management system
- Carbon credit issuance from verified projects
- User balance tracking per project
- Credit transfer functionality between participants
- Complete audit trail with transfer history
- Project activation/deactivation controls

**Core Functions:**
- `register-project` - Register new environmental projects
- `authorize-verifier` - Manage authorized project verifiers
- `verify-project` - Verify project authenticity
- `issue-credits` - Issue carbon credits from verified projects
- `transfer-credits` - Transfer credits between users
- `get-user-balance` - Query user credit balances
- `get-project` - Retrieve project details

#### 2. **retirement-manager.clar** (315 lines)
Manages the complete lifecycle of carbon credit retirement:

**Key Features:**
- Credit retirement with detailed reason tracking
- Retirement certificate generation with verification hashes
- User and project retirement totals
- Annual retirement statistics
- Batch retirement capability
- Environmental impact calculations
- Approved retiree management

**Core Functions:**
- `retire-credits` - Permanently retire carbon credits
- `batch-retire-credits` - Retire credits from multiple projects
- `verify-certificate` - Verify retirement certificates
- `get-user-retirement-total` - Query user's total retired credits
- `get-project-retirement-total` - Query project retirement stats
- `calculate-impact` - Calculate environmental impact
- `approve-retiree` - Manage retirement approvals

## Technical Implementation

### Data Structures
- **Projects**: Comprehensive project metadata with verification status
- **Credits**: Individual credit records with vintage year and metadata
- **Balances**: Per-user, per-project balance tracking
- **Retirements**: Complete retirement records with beneficiary information
- **Certificates**: Cryptographic retirement certificates
- **Statistics**: Aggregated annual retirement data

### Security Model
- Owner-only administrative functions
- Verifier authorization requirements
- Balance validation before transfers
- Project verification requirements before credit issuance
- Immutable record keeping

### Data Integrity
- Sequential ID generation for all entities
- No deletion of historical records
- Complete audit trails for all operations
- Cryptographic verification hashes for certificates

## Testing Status
- ✅ Contracts pass `clarinet check`
- ✅ Syntax validation complete
- ✅ No compilation errors
- 28 warnings related to unchecked data (standard for this pattern)

## Contract Statistics
- **Total Lines**: 605 lines of Clarity code
- **Public Functions**: 19
- **Read-only Functions**: 16
- **Data Maps**: 13
- **Error Codes**: 13

## Deployment Considerations
- Contracts are independent and do not use cross-contract calls
- No trait dependencies
- Standard Clarity data types throughout
- Compatible with Stacks mainnet and testnets
- Gas-optimized data structures

## Environmental Impact
These contracts enable:
- Transparent carbon credit lifecycle management
- Verifiable environmental project tracking
- Immutable audit trails for compliance
- Direct connection between businesses and environmental initiatives
- Measurable, blockchain-verified carbon offsetting

## Next Steps
- Deploy to devnet for integration testing
- Develop comprehensive test suites
- Integration with frontend application
- Third-party security audit recommended
- Testnet deployment and validation

## Breaking Changes
None - this is the initial implementation

## Dependencies
- Clarinet 2.0+
- Stacks blockchain
- No external contract dependencies

---

**Contract Owner**: Deployer address becomes contract owner
**License**: MIT
**Documentation**: See README.md for detailed system documentation
