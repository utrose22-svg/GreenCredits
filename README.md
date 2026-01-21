# GreenCredits

A decentralized carbon offset marketplace built on the Stacks blockchain, connecting sustainable businesses with verified environmental projects through transparent, immutable carbon credit tracking.

## Overview

GreenCredits provides a blockchain-based infrastructure for carbon credit management, enabling organizations to participate in environmental offset programs with full transparency and verifiability. The platform ensures that carbon credits from verified environmental projects are properly tracked, traded, and retired with immutable audit trails.

## System Architecture

The GreenCredits system consists of two core smart contracts:

### 1. Offset Registry (`offset-registry.clar`)
The Offset Registry serves as the foundation for carbon credit management, providing:
- **Immutable Record Keeping**: All carbon credits from verified environmental projects are recorded on-chain
- **Project Verification**: Track the source and verification status of environmental projects
- **Credit Issuance**: Mint new carbon credits from approved environmental initiatives
- **Audit Trail**: Complete transparency of credit origin and lifecycle
- **Transfer Management**: Secure transfer of credits between participants

### 2. Retirement Manager (`retirement-manager.clar`)
The Retirement Manager handles the lifecycle completion of carbon credits:
- **Credit Retirement**: Permanent removal of carbon credits from circulation once used
- **Burndown Tracking**: Comprehensive tracking of retired credits for reporting
- **Retirement Certificates**: Proof of environmental impact for businesses
- **Historical Records**: Complete history of all retired credits
- **Compliance Reporting**: Data for regulatory and voluntary reporting requirements

## Key Features

- **Transparency**: All transactions and credit movements are recorded on-chain
- **Verification**: Only credits from verified environmental projects enter the system
- **Immutability**: Once recorded, credit data cannot be altered or deleted
- **Traceability**: Complete audit trail from credit issuance to retirement
- **Security**: Built on Stacks blockchain with Clarity smart contracts
- **Compliance Ready**: Structured data for environmental reporting standards

## Use Cases

### For Businesses
- Purchase verified carbon credits to offset emissions
- Demonstrate environmental commitment with transparent records
- Meet sustainability goals and regulatory requirements
- Access verified environmental projects globally

### For Environmental Projects
- Issue carbon credits for verified environmental initiatives
- Reach a global marketplace of sustainability-focused businesses
- Maintain transparent records of environmental impact
- Build credibility through blockchain verification

### For Regulators & Auditors
- Access complete, immutable records of carbon credit lifecycle
- Verify compliance with environmental regulations
- Track market activity and environmental impact
- Ensure no double-counting of credits

## Technical Details

- **Blockchain**: Stacks
- **Smart Contract Language**: Clarity
- **Development Framework**: Clarinet
- **Contract Architecture**: Modular, single-purpose contracts
- **Security Model**: Ownership-based access control

## Smart Contract Functions

### Offset Registry
- Register new environmental projects
- Issue carbon credits from verified projects
- Transfer credits between participants
- Query credit ownership and history
- Verify project authenticity

### Retirement Manager
- Retire purchased carbon credits
- Generate retirement certificates
- Query retirement history
- Calculate total retired credits by entity
- Provide compliance reporting data

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Node.js and npm
- Stacks wallet for deployment

### Installation

```bash
# Clone the repository
git clone https://github.com/utrose22-svg/GreenCredits.git

# Navigate to project directory
cd GreenCredits

# Install dependencies
npm install

# Run contract checks
clarinet check

# Run tests
clarinet test
```

### Development

```bash
# Start Clarinet console
clarinet console

# Deploy contracts to devnet
clarinet integrate

# Run specific tests
npm test
```

## Project Structure

```
GreenCredits/
├── contracts/
│   ├── offset-registry.clar
│   └── retirement-manager.clar
├── tests/
│   ├── offset-registry.test.ts
│   └── retirement-manager.test.ts
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml
├── package.json
└── README.md
```

## Environmental Impact

By providing transparent, verifiable carbon credit infrastructure, GreenCredits enables:
- Direct connection between businesses and environmental projects
- Reduced administrative overhead in carbon markets
- Increased trust in carbon offset programs
- Greater participation in environmental initiatives
- Measurable, verifiable environmental impact

## Security Considerations

- All contracts follow Clarity best practices
- No cross-contract calls to minimize attack surface
- Ownership verification for critical operations
- Immutable records prevent tampering
- Regular security audits recommended before mainnet deployment

## Contributing

We welcome contributions to improve GreenCredits. Please follow these guidelines:
1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass with `clarinet test`
5. Submit a pull request with clear description

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Roadmap

- [ ] Enhanced project verification mechanisms
- [ ] Integration with international carbon registries
- [ ] Multi-signature approval for large transactions
- [ ] Detailed analytics dashboard
- [ ] API for third-party integrations
- [ ] Mobile application for credit management

## Support

For questions, issues, or contributions:
- Open an issue on GitHub
- Contact the development team
- Review documentation in `/docs` directory

## Acknowledgments

Built with support from the Stacks ecosystem and environmental sustainability advocates committed to transparent carbon markets.

---

**GreenCredits** - Making carbon offsetting transparent, verifiable, and accessible to all.
