# Agricultural Supply Chain Finance System

A comprehensive blockchain-based platform that provides farmers with access to credit, working capital, and crop insurance while reducing risk for lenders and enabling automated payments throughout the agricultural supply chain.

## System Overview

This system consists of five interconnected smart contracts that work together to create a complete agricultural finance ecosystem:

### Core Contracts

1. **Farmer Registry** (`farmer-registry.clar`)
    - Manages farmer profiles and verification
    - Tracks farming history and creditworthiness
    - Handles farmer onboarding and KYC data

2. **Credit Manager** (`credit-manager.clar`)
    - Provides credit scoring and loan management
    - Handles loan applications and approvals
    - Manages repayment schedules and defaults

3. **Crop Finance** (`crop-finance.clar`)
    - Enables pre-season crop financing
    - Manages harvest-based payment schedules
    - Handles crop delivery confirmations

4. **Insurance Manager** (`insurance-manager.clar`)
    - Provides crop insurance coverage
    - Automates weather-based payouts
    - Manages premium collections and claims

5. **Supply Chain** (`supply-chain.clar`)
    - Tracks crop movement from farm to market
    - Manages buyer-seller relationships
    - Handles automated payments upon delivery

## Key Features

### For Farmers
- **Access to Credit**: Get loans based on farming history and crop projections
- **Pre-financing**: Receive funds before planting season
- **Insurance Protection**: Automated payouts for weather-related crop losses
- **Market Access**: Direct connection to buyers and guaranteed payments
- **Credit Building**: Build credit history through successful farming cycles

### For Lenders
- **Risk Assessment**: Comprehensive farmer profiles and credit scoring
- **Automated Repayment**: Harvest-based repayment schedules
- **Insurance Backing**: Crop insurance reduces default risk
- **Transparent Tracking**: Full visibility into crop production and sales

### For Buyers
- **Quality Assurance**: Verified crop quality and origin tracking
- **Guaranteed Supply**: Pre-contracted crop deliveries
- **Automated Payments**: Smart contract-based payment execution
- **Supply Chain Transparency**: Complete traceability from farm to market

## System Workflow

1. **Farmer Registration**: Farmers register with basic information and farming history
2. **Credit Assessment**: System evaluates creditworthiness based on multiple factors
3. **Loan Application**: Farmers apply for seasonal loans or working capital
4. **Insurance Enrollment**: Optional crop insurance with automated weather payouts
5. **Crop Planning**: Farmers specify crop types, quantities, and expected harvest dates
6. **Pre-financing**: Approved farmers receive funds for seeds, fertilizers, and equipment
7. **Crop Monitoring**: System tracks crop progress and weather conditions
8. **Harvest Recording**: Farmers record harvest quantities and quality metrics
9. **Market Matching**: System connects farmers with verified buyers
10. **Delivery Confirmation**: Buyers confirm receipt and quality of crops
11. **Automated Payment**: Smart contracts execute payments to all parties
12. **Loan Repayment**: Harvest proceeds automatically repay outstanding loans

## Data Structures

### Farmer Profile
- Personal information and contact details
- Farm size, location, and soil quality metrics
- Crop history and yield performance
- Credit score and repayment history
- Insurance claims and payout history

### Loan Record
- Loan amount, interest rate, and term
- Repayment schedule and current balance
- Collateral information and risk assessment
- Default status and recovery actions

### Crop Contract
- Crop type, quantity, and quality specifications
- Planting and expected harvest dates
- Pre-agreed pricing and payment terms
- Buyer information and delivery requirements

### Insurance Policy
- Coverage amount and premium payments
- Covered risks (weather, pests, disease)
- Claim triggers and payout calculations
- Policy status and claim history

## Security Features

- Multi-signature requirements for large transactions
- Time-locked contracts for harvest-based payments
- Oracle integration for weather data verification
- Fraud detection and prevention mechanisms
- Dispute resolution and arbitration processes

## Getting Started

1. Deploy all five contracts to the Stacks blockchain
2. Initialize system parameters and admin accounts
3. Register the first batch of farmers and lenders
4. Set up weather data oracles and market price feeds
5. Begin onboarding farmers for the current growing season

## Testing

The system includes comprehensive tests covering:
- Contract deployment and initialization
- Farmer registration and verification
- Loan application and approval processes
- Insurance enrollment and claim processing
- Crop financing and harvest payments
- Supply chain tracking and buyer payments

Run tests with: \`npm test\`

## Configuration

System parameters can be configured through admin functions:
- Interest rates and loan terms
- Insurance premium rates and coverage limits
- Credit scoring weights and thresholds
- Market price feeds and oracle addresses
- System fees and revenue sharing

## Support

This system is designed to support smallholder farmers in developing markets while providing institutional lenders with reduced risk and automated processes. The blockchain-based approach ensures transparency, reduces intermediary costs, and enables global participation in agricultural finance.
