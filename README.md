# Decentralized HR Platform

A blockchain-based human resources management system built on the Stacks blockchain. This platform revolutionizes HR operations by providing secure employment verification, transparent payroll processing, automated benefits administration, and portable work history for the decentralized workforce.

## Overview

The Decentralized HR Platform creates an immutable and verifiable record of employment history, enabling workers to own their career data while providing employers with trustworthy verification services. The system streamlines HR operations through smart contract automation and eliminates traditional intermediaries.

## Features

### Employment Registry
- **Employment Verification**: Maintain verified employment records with cryptographic proof
- **Job Title Tracking**: Record job titles, roles, and responsibilities with timestamps
- **Employment Duration**: Track start dates, end dates, and employment status
- **Reference Services**: Provide automated reference verification for future employers
- **Skill Documentation**: Record professional skills and certifications

### Payroll Management
- **Automated Payments**: Process recurring payroll payments through smart contracts
- **Payment History**: Maintain transparent and immutable payment records
- **Multi-currency Support**: Handle payments in STX and other supported tokens
- **Tax Documentation**: Generate verifiable payment records for tax purposes

### Benefits Administration
- **Benefits Enrollment**: Manage employee benefits selection and enrollment
- **Contribution Tracking**: Track employer and employee benefit contributions
- **Benefits History**: Maintain complete benefits utilization records
- **Portable Benefits**: Enable benefits portability across employers

### Work History Portability
- **Career Timeline**: Comprehensive, portable employment history
- **Credential Verification**: Third-party verification of work history
- **Privacy Controls**: Employee-controlled data sharing permissions
- **Interoperability**: Export and share verified credentials across platforms

## Smart Contracts

### employment-registry.clar
The core contract managing employment records, job titles, employment duration tracking, and reference verification services for decentralized HR operations.

## Architecture

```
Employer → Register Employee → Employment Record Created
                    ↓
           Job Details & Start Date
                    ↓
         Update Roles & Responsibilities
                    ↓
              Payroll Processing
                    ↓
           Benefits Administration
                    ↓
        Employment End (if applicable)
                    ↓
      Verification Available for References
```

## Getting Started

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Stacks wallet for testnet/mainnet deployment
- Node.js for running tests

### Installation

```bash
# Clone the repository
git clone https://github.com/OsmundWhiles/decentralized-hr-platform.git
cd decentralized-hr-platform

# Check contract syntax
clarinet check

# Run tests
npm test
```

### Local Development

```bash
# Start Clarinet console
clarinet console

# Deploy contracts locally
clarinet integrate
```

## Contract Functions

### Register Employment
```clarity
(register-employment (employee principal) (job-title (string-ascii 100)) (start-date uint))
```

### Update Job Details
```clarity
(update-job-details (employment-id uint) (new-title (string-ascii 100)) (responsibilities (string-ascii 500)))
```

### Verify Employment
```clarity
(verify-employment (employment-id uint))
```

## Use Cases

- **Freelance Workers**: Build verifiable work history across multiple clients
- **Remote Teams**: Manage global workforce with transparent employment records
- **Background Checks**: Instant verification for hiring processes
- **Visa Applications**: Provide verifiable employment documentation
- **Loan Applications**: Demonstrate stable employment history
- **Professional Networking**: Share verified career credentials
- **Payroll Services**: Automated and transparent payroll processing
- **Benefits Providers**: Streamlined benefits enrollment and management

## Security Considerations

- Employment records are immutable once created
- Only authorized employers can create employment records
- Employees control access to their employment history
- All payroll transactions are transparent and auditable
- Reference checks require employee consent
- Privacy-preserving verification protocols

## Benefits

### For Employees
- Own and control your employment data
- Portable work history across jobs
- Instant reference verification
- Transparent payroll records
- Simplified benefits management

### For Employers
- Streamlined HR operations
- Reduced administrative overhead
- Trustworthy background verification
- Automated payroll processing
- Compliance and audit trails

### For Society
- Reduced employment fraud
- Faster hiring processes
- More equitable access to opportunities
- Transparent labor markets
- Global workforce mobility

## Roadmap

- [ ] Skills and certification tracking
- [ ] Performance review integration
- [ ] Multi-signature employer verification
- [ ] Integration with professional licensing boards
- [ ] Decentralized reputation scoring
- [ ] Cross-chain employment verification
- [ ] GDPR and privacy compliance features

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## License

MIT License

## Contact

For questions and support, please open an issue in the GitHub repository.
