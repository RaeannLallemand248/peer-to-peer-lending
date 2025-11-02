## Overview

This PR introduces a decentralized peer-to-peer lending platform built on the Stacks blockchain. The loan-coordinator contract enables direct lending between individuals without traditional financial intermediaries, featuring automated risk scoring, interest calculations, and default handling.

## Key Features

### Loan Coordinator Contract

- **Loan Request Creation**: Borrowers can create loan requests specifying principal, interest rate, duration, and optional collateral
- **Automated Risk Scoring**: On-chain credit scoring based on borrower history and performance
- **Flexible Funding**: Lenders can browse and fund loan requests that match their risk tolerance
- **Interest Calculation**: Precise automated interest computation based on principal, rate, and duration
- **Repayment Tracking**: Complete tracking of all repayments with amount and timestamp recording
- **Default Handling**: Automated default detection when loans exceed their duration without full repayment
- **Collateral Management**: Optional collateral support for secured loans with automatic liquidation on default
- **Platform Fees**: Configurable platform fee mechanism (default 2.5%)
- **Credit Building**: On-chain credit scores that improve with successful loan completions

## Technical Implementation

### Data Structures

- **Loans Map**: Stores complete loan information including borrower, lender, amounts, terms, and status
- **Borrower Stats**: Tracks borrowing history, credit score, active loans, and defaults
- **Lender Stats**: Records lending activity, earnings, and active loan portfolio

### Loan Lifecycle

1. **Request**: Borrower creates loan request with terms and optional collateral
2. **Funding**: Lender reviews risk score and funds the loan
3. **Active**: Loan becomes active with defined repayment period
4. **Repayment**: Borrower makes partial or full repayments
5. **Completion**: Loan marked as repaid; collateral returned; credit scores updated
6. **Default**: If overdue, lender can claim collateral and mark as defaulted

### Risk Scoring Algorithm

- Base score: 500 points
- Completion bonus: +50 points per successfully repaid loan
- Default penalty: -200 points per defaulted loan
- Dynamic scoring adjusts with borrower behavior

### Security Features

- Borrower-only repayment authorization
- Lender-only default handling
- Overpayment prevention
- Collateral locked in contract until repayment or default
- Status validation for all operations
- Platform fee limits (max 10%)

### Read-Only Functions

- `get-loan`: Retrieve complete loan details by ID
- `get-borrower-stats`: View borrower credit history and scores
- `get-lender-stats`: Access lender portfolio and earnings
- `calculate-interest`: Compute total repayment amount including interest
- `calculate-risk-score`: Dynamic credit score calculation
- `is-loan-overdue`: Check if loan has exceeded duration
- `get-platform-fee`: Calculate platform fee for given amount

### Public Functions

- `create-loan-request`: Initialize new loan request with terms
- `fund-loan`: Lender provides principal to borrower
- `make-repayment`: Borrower repays principal + interest
- `handle-default`: Process defaulted loans and transfer collateral
- `set-platform-fee`: Owner-only fee adjustment

### Private Functions

- `update-borrower-stats`: Maintain borrower credit records
- `update-lender-stats`: Track lender portfolio performance
- `update-borrower-default`: Penalize credit score on default
- `update-lender-stats-on-default`: Adjust lender stats for defaults

## Contract Specifications

- **Lines of Code**: 385+ lines of production Clarity code
- **Loan Statuses**: Pending, Active, Repaid, Defaulted
- **Default Risk Score**: 500 points (improves/degrades with history)
- **Platform Fee**: 2.5% (adjustable by contract owner)
- **Interest Rate**: Configurable per loan (capped at 100%)
- **Collateral**: Optional, held in contract during active loans

## Use Cases

- Personal peer-to-peer lending
- Small business financing
- Microloans with transparent terms
- Collateralized crypto lending
- Credit history building on-chain
- Cross-border lending without intermediaries

## Stats Tracking

### For Borrowers
- Total borrowed amount
- Total repaid amount
- Active loan count
- Completed loans
- Defaulted loans
- Dynamic credit score

### For Lenders
- Total amount lent
- Total interest earned
- Active loans in portfolio
- Completed successful loans

## Testing Considerations

The contract includes validation for:
- Invalid loan amounts
- Unauthorized operations
- Status-based access controls
- Overpayment prevention
- Platform fee limits
- Term validity

## Contract Validation

All contracts pass `clarinet check` with no errors or warnings.

## Summary

This PR introduces the loan-coordinator smart contract that implements a complete peer-to-peer lending system with automated loan management, interest calculations, repayment tracking, and default handling mechanisms.

## Changes

### Contract: loan-coordinator.clar

A comprehensive 385-line Clarity smart contract implementing:

**Core Functionality:**
- Loan request creation with customizable terms (principal, interest rate, duration, collateral)
- Lender funding mechanism with platform fee deduction
- Automated repayment processing with partial and full payment support
- Default handling with collateral liquidation
- Risk scoring based on borrower history

**Data Structures:**
- Loan records with complete term tracking and status management
- Borrower statistics including credit scoring and loan history
- Lender statistics for portfolio tracking

**Key Features:**
- Automated interest calculations based on loan parameters
- Collateral management with automatic return on successful repayment
- Credit score adjustments based on loan performance
- Platform fee mechanism for revenue generation
- Overdue loan detection and default procedures

**Public Functions:**
- `create-loan-request`: Borrowers submit loan applications
- `fund-loan`: Lenders provide capital to approved loans
- `make-repayment`: Process borrower payments with interest
- `handle-default`: Execute default procedures for overdue loans
- `set-platform-fee`: Admin function to adjust platform fees

**Read-Only Functions:**
- `get-loan`: Retrieve loan details
- `get-borrower-stats`: View borrower credit profile
- `get-lender-stats`: Check lender portfolio performance
- `calculate-interest`: Compute total repayment amount
- `calculate-risk-score`: Assess borrower creditworthiness
- `is-loan-overdue`: Check loan status against due date
- `get-platform-fee`: Calculate platform fees

## Technical Details

**Status Management:**
- Pending: Loan request awaiting funding
- Active: Loan funded and repayment in progress
- Repaid: Loan successfully completed
- Defaulted: Loan overdue and in default

**Financial Logic:**
- Interest calculated as: (principal × rate × duration) / 1,000,000
- Platform fee: 2.5% default (adjustable by owner)
- Collateral held in contract until repayment or default

**Credit Scoring:**
- Base score: 500 points
- Defaults: -100 points per default (applied to credit calculation)
- Successful loans: +10 points per completion + +50 to stored score
- Score impacts risk assessment for future loans

## Testing

Contract passes `clarinet check` validation with no syntax errors.

## Impact

This contract enables trustless peer-to-peer lending on the Stacks blockchain, providing:
- Direct capital access for borrowers
- Yield opportunities for lenders
- Transparent credit history building
- Automated loan lifecycle management
