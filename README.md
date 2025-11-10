# Blockchain-Based Student Research Submission System

A blockchain-powered research submission and plagiarism tracking system designed to protect intellectual property and verify the originality of academic work.

## Overview

This system leverages blockchain technology to create an immutable, transparent record of research submissions. By timestamping and hashing research content on the blockchain, students and institutions can prove authorship, track submission history, and verify originality against previously submitted work.

## Key Features

### Research Registry
- **Immutable Record Keeping**: All research submissions are permanently recorded on the blockchain
- **Timestamp Verification**: Each submission includes verifiable timestamps proving when research was submitted
- **Author Attribution**: Clear, tamper-proof records linking researchers to their work
- **Metadata Storage**: Store essential information including title, abstract, keywords, and author details

### Plagiarism Proof System
- **Hash-Based Verification**: Research content is hashed and compared against existing blockchain records
- **Originality Scoring**: Automated checks against previously submitted research hashes
- **Prior Art Detection**: References and identifies similar or duplicate submissions
- **Integrity Validation**: Ensures research content hasn't been modified after submission

## Smart Contracts

### 1. Research Registry Contract
Handles the registration and storage of research submissions with complete metadata and verification.

**Core Functions:**
- Submit new research with author information
- Retrieve research details by ID
- Verify research authenticity
- Track submission history

### 2. Plagiarism Proof Contract
Manages originality verification by comparing research hashes against the blockchain record.

**Core Functions:**
- Check research originality
- Store content hashes
- Query similar submissions
- Validate research uniqueness

## Use Cases

- **Academic Institutions**: Verify student thesis and dissertation submissions
- **Research Organizations**: Track and validate research output
- **Students**: Protect intellectual property and prove authorship
- **Publishers**: Verify originality before publication
- **Grant Committees**: Validate research proposals and outcomes

## Technical Architecture

Built on the Stacks blockchain using Clarity smart contracts, this system provides:
- Transparent and auditable research records
- Decentralized storage of submission metadata
- Cryptographic proof of authorship and timing
- Tamper-proof plagiarism detection

## Benefits

- **Protection**: Safeguard intellectual property with cryptographic proofs
- **Trust**: Create verifiable records that can't be altered or disputed
- **Transparency**: All submissions are auditable and traceable
- **Efficiency**: Automated plagiarism checks reduce manual review time
- **Fairness**: Equal access to verification for all researchers

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Node.js and npm
- Git

### Installation
```bash
git clone <repository-url>
cd blockchain-based-student-research-submission-system
npm install
```

### Testing
```bash
clarinet check
clarinet test
```

## License

MIT License - See LICENSE file for details

## Contributing

Contributions are welcome! Please submit pull requests or open issues for bugs and feature requests.

## Support

For questions or support, please open an issue in the repository.
