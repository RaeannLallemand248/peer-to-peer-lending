# Peer-to-Peer Lending

A decentralized lending platform built on the Stacks blockchain, enabling direct peer-to-peer loans with automated risk scoring, repayment tracking, and default handling.

## Overview

Peer-to-Peer Lending eliminates traditional financial intermediaries by connecting borrowers directly with lenders through smart contracts. The platform automates loan management, tracks repayments, calculates interest, and handles defaults transparently on-chain.

## Features

- **Direct Lending**: Connect borrowers and lenders without intermediaries
- **Risk Scoring**: Automated on-chain risk assessment for borrowers
- **Flexible Loan Terms**: Customizable interest rates, durations, and amounts
- **Automated Repayments**: Smart contract-managed payment schedules
- **Interest Calculation**: Precise interest computation and tracking
- **Default Handling**: Automated default detection and liquidation
- **Collateral Management**: Optional collateral support for secured loans
- **Transparent History**: Complete on-chain loan history and credit records

## Architecture

### Loan Coordinator Contract

The core contract manages the complete loan lifecycle:

- Creates and initializes loan agreements
- Manages loan terms and conditions
- Tracks repayment schedules and status
- Calculates interest and outstanding balances
- Handles default scenarios and liquidations
- Maintains borrower credit history
- Manages collateral for secured loans

## Use Cases

1. **Personal Loans**: Direct peer-to-peer lending for individuals
2. **Business Financing**: Small business loans without banks
3. **Credit Building**: On-chain credit history development
4. **Microfinance**: Small-scale lending with transparent terms
5. **Collateralized Lending**: Secured loans with digital assets
6. **Cross-border Lending**: International loans without currency barriers

## Technical Stack

- **Blockchain**: Stacks
- **Smart Contract Language**: Clarity
- **Development Framework**: Clarinet
- **Testing**: Clarinet test suite

## Getting Started

### Prerequisites

- Clarinet installed
- Node.js and npm
- Stacks wallet

### Installation

```bash
# Clone the repository
git clone https://github.com/RaeannLallemand248/peer-to-peer-lending.git

# Navigate to project directory
cd peer-to-peer-lending

# Install dependencies
npm install

# Check contract syntax
clarinet check
```

### Configuration

Edit `Clarinet.toml` to configure deployment settings for different networks (Devnet, Testnet, Mainnet).

## Usage

### For Lenders

1. Browse available loan requests
2. Review borrower risk scores and history
3. Fund approved loans
4. Receive automated repayments with interest
5. Claim collateral in case of default

### For Borrowers

1. Create loan request with terms
2. Provide collateral (if required)
3. Receive loan funds once approved
4. Make scheduled repayments
5. Build on-chain credit history

## Loan Parameters

- **Principal Amount**: Loan amount in STX
- **Interest Rate**: Annual percentage rate
- **Duration**: Loan term in blocks
- **Repayment Schedule**: Payment frequency
- **Collateral**: Optional secured assets
- **Risk Score**: Automated borrower assessment

## Security Considerations

- All loan terms are immutable once agreed
- Automated repayment enforcement
- Transparent default handling
- Collateral protection for lenders
- On-chain verification of all transactions
- Risk mitigation through scoring algorithms

## Development

```bash
# Create new contract
clarinet contract new <contract-name>

# Run tests
clarinet test

# Console for interactive testing
clarinet console
```

## License

MIT License

## Contributing

Contributions are welcome! Please open an issue or submit a pull request.

## Contact

For questions or support, please open an issue in the repository.

---

**Note**: This is experimental software. Thoroughly assess risks before using for real loans.

# Peer-to-Peer Lending Platform

A decentralized peer-to-peer lending platform built on the Stacks blockchain using Clarity smart contracts. This system enables direct lending between parties with automated risk scoring, interest calculations, and repayment tracking.

## Overview

The peer-to-peer lending platform facilitates trustless lending relationships without traditional financial intermediaries. Borrowers can request loans with customized terms, while lenders can fund these loans based on risk assessments and expected returns.

## Features

- **Loan Creation**: Borrowers can create loan requests with specified amounts, interest rates, and repayment periods
- **Risk Scoring**: Automated risk assessment based on borrower history and loan parameters
- **Automated Repayments**: Smart contract-enforced repayment schedules with automatic interest calculations
- **Default Handling**: Built-in mechanisms to handle loan defaults and protect lender interests
- **Collateral Management**: Optional collateral requirements for higher-risk loans
- **Transparent Terms**: All loan terms and conditions stored immutably on-chain

## Smart Contracts

### loan-coordinator

The primary contract managing the entire lending lifecycle:

- Loan origination and term negotiation
- Repayment tracking and processing
- Interest calculation and distribution
- Default detection and resolution
- Credit history management

## Technical Architecture

### Data Structures

- **Loans**: Comprehensive loan records with terms, status, and payment history
- **Borrowers**: Credit profiles and borrowing history
- **Lenders**: Investment portfolios and return tracking
- **Repayment Schedules**: Automated payment timelines

### Key Functions

- `create-loan-request`: Submit a new loan application
- `fund-loan`: Lender commits capital to a loan
- `make-repayment`: Process borrower payments
- `calculate-interest`: Compute accrued interest
- `handle-default`: Execute default procedures

## Getting Started

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Stacks wallet for testnet/mainnet deployment

### Installation

```bash
# Clone the repository
git clone https://github.com/DanicaGettys9595/peer-to-peer-lending.git

# Navigate to project directory
cd peer-to-peer-lending

# Check contract syntax
clarinet check
```

### Testing

```bash
# Run contract tests
clarinet test

# Run integration tests
npm test
```

### Deployment

```bash
# Deploy to testnet
clarinet deploy --testnet

# Deploy to mainnet
clarinet deploy --mainnet
```

## Use Cases

1. **Personal Loans**: Direct peer-to-peer personal lending
2. **Business Financing**: Small business capital access
3. **Invoice Financing**: Short-term working capital
4. **Credit Building**: Alternative credit history for underbanked users

## Security Considerations

- All loan terms are immutable once agreed upon
- Repayment enforcement through smart contract logic
- Risk mitigation through collateral requirements
- Transparent default handling procedures

## Future Enhancements

- Multi-party syndicated loans
- Secondary market for loan trading
- Enhanced credit scoring algorithms
- Integration with decentralized identity systems
- Cross-chain lending capabilities

## Contributing

Contributions are welcome! Please submit pull requests with comprehensive test coverage.

## License

MIT License

## Contact

For questions and support, please open an issue on GitHub.
