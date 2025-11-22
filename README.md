# RealEstateChain - Tokenized Real Estate Investment Platform

A blockchain-based platform for fractional real estate ownership built on Stacks using Clarity smart contracts. RealEstateChain enables property tokenization, democratized real estate investment, automated rental income distribution, and transparent secondary market trading—making real estate investment accessible to everyone.

## Overview

RealEstateChain revolutionizes real estate investment by tokenizing properties into fractional shares, allowing investors to own portions of properties with as little capital as they choose. The platform eliminates traditional barriers to real estate investment while providing automated rental income distribution, transparent ownership tracking, and a liquid secondary market for share trading.

## Key Features

### For Property Owners
- **Property Tokenization**: Convert properties into tradeable fractional shares
- **Capital Raising**: Sell shares to fund acquisitions or improvements
- **Rental Management**: Distribute rental income automatically to shareholders
- **Flexible Pricing**: Update share prices based on market conditions
- **Property Control**: Activate/deactivate listings as needed
- **Verification Status**: Build credibility through platform verification

### For Investors
- **Fractional Ownership**: Invest in real estate with any budget
- **Portfolio Diversification**: Own shares across multiple properties
- **Passive Income**: Receive proportional rental income automatically
- **Secondary Trading**: Buy and sell shares on the platform
- **Transparent Holdings**: Track all investments on-chain
- **Low Barriers**: No minimum investment requirements

### Platform Features
- **Property Verification**: Admin-controlled property validation
- **Share Trading**: Peer-to-peer secondary market
- **Income Distribution**: Automated rental payment calculations
- **Transaction History**: Complete audit trail of all trades
- **Platform Statistics**: Real-time metrics and analytics
- **Fee Management**: Transparent 2% platform fee structure

## Architecture

### Data Structures

#### Properties
- Unique property ID and owner identity
- Physical address/location
- Share structure (total, available, price)
- Property valuation
- Rental income metrics
- Verification and active status
- Income collection history

#### Share Holdings
- Property-holder relationship mapping
- Current share ownership count
- Updated with every transaction

#### Rental Distributions
- Per-shareholder income tracking
- Total received amount
- Last claim timestamp
- Pending payment calculation

#### Share Transactions
- Complete trade history
- Seller and buyer identity
- Share quantity and price
- Transaction timestamp
- Immutable record keeping

#### Property Managers
- Manager credentials (future use)
- Commission rate structure
- Properties under management

#### Shareholder Votes
- Governance voting records (future use)
- Vote direction and power
- Proposal tracking

## Smart Contract Functions

### Property Management

#### `list-property`
```clarity
(list-property (address-location (string-ascii 256)) 
               (total-shares uint) 
               (share-price uint) 
               (property-value uint) 
               (rental-income uint))
```
List a new property for fractional investment.

**Parameters:**
- `address-location`: Property address or description
- `total-shares`: Total number of shares to create
- `share-price`: Price per share in micro-STX
- `property-value`: Total property valuation
- `rental-income`: Expected monthly rental income

**Returns:** Property ID

**Validations:**
- Total shares must be greater than 0
- Share price must be greater than 0

**Example:**
```clarity
;; List a $500K property as 1000 shares at 500 STX each
(contract-call? .realestatechain list-property 
  "123 Main St, New York, NY 10001 - 2BR Condo" 
  u1000 
  u500000000 
  u500000000000 
  u3000000000)
;; => (ok u1)
```

#### `verify-property`
```clarity
(verify-property (property-id uint))
```
Verify property authenticity and ownership (admin only).

**Parameters:**
- `property-id`: Property to verify

**Returns:** Success confirmation

**Access:** Contract owner only

**Example:**
```clarity
(contract-call? .realestatechain verify-property u1)
;; => (ok true)
```

#### `update-property-status`
```clarity
(update-property-status (property-id uint) (active bool))
```
Activate or deactivate property listing.

**Parameters:**
- `property-id`: Property to update
- `active`: true to activate, false to deactivate

**Returns:** Success confirmation

**Access:** Property owner only

**Example:**
```clarity
;; Deactivate property temporarily
(contract-call? .realestatechain update-property-status u1 false)
;; => (ok true)
```

#### `update-share-price`
```clarity
(update-share-price (property-id uint) (new-price uint))
```
Update the price per share for available shares.

**Parameters:**
- `property-id`: Property to update
- `new-price`: New share price in micro-STX

**Returns:** Success confirmation

**Access:** Property owner only

**Validations:**
- New price must be greater than 0

**Example:**
```clarity
;; Increase share price due to property appreciation
(contract-call? .realestatechain update-share-price u1 u550000000)
;; => (ok true)
```

### Share Trading

#### `buy-shares`
```clarity
(buy-shares (property-id uint) (share-count uint))
```
Purchase shares of a property (primary market).

**Parameters:**
- `property-id`: Property to invest in
- `share-count`: Number of shares to purchase

**Returns:** Success confirmation

**Validations:**
- Property must be active
- Sufficient shares must be available
- Share count must not exceed available shares

**Effects:**
- Increases holder's share count
- Decreases available shares
- Creates/updates shareholder record

**Example:**
```clarity
;; Buy 10 shares of property #1
(contract-call? .realestatechain buy-shares u1 u10)
;; => (ok true)
```

#### `transfer-shares`
```clarity
(transfer-shares (property-id uint) 
                 (recipient principal) 
                 (share-count uint) 
                 (price-per-share uint))
```
Transfer shares to another investor (secondary market).

**Parameters:**
- `property-id`: Property shares to transfer
- `recipient`: Buyer's wallet address
- `share-count`: Number of shares to transfer
- `price-per-share`: Agreed price per share

**Returns:** Transaction ID

**Validations:**
- Property must be active
- Sender must own sufficient shares
- Share count must be greater than 0

**Effects:**
- Reduces sender's share count
- Increases recipient's share count
- Records transaction for audit trail
- Increments transaction counter

**Example:**
```clarity
;; Sell 5 shares to another investor at 520 STX each
(contract-call? .realestatechain transfer-shares 
  u1 
  'ST1BUY3R123 
  u5 
  u520000000)
;; => (ok u1)
```

### Rental Income Management

#### `distribute-rental-income`
```clarity
(distribute-rental-income (property-id uint) (amount uint))
```
Record rental income collection for distribution to shareholders.

**Parameters:**
- `property-id`: Property that generated income
- `amount`: Total rental income collected (micro-STX)

**Returns:** Success confirmation

**Access:** Property owner only

**Effects:**
- Adds to property's total income collected
- Updates platform-wide rental income statistics
- Makes income available for shareholder claims

**Example:**
```clarity
;; Distribute $3,000 monthly rent
(contract-call? .realestatechain distribute-rental-income 
  u1 
  u3000000000)
;; => (ok true)
```

#### `claim-rental-income`
```clarity
(claim-rental-income (property-id uint))
```
Claim accumulated rental income as a shareholder.

**Parameters:**
- `property-id`: Property to claim income from

**Returns:** Success confirmation

**Validations:**
- Caller must be a shareholder (own at least 1 share)

**Effects:**
- Updates last claim timestamp
- Resets pending amount to zero
- Records claim in distribution history

**Example:**
```clarity
(contract-call? .realestatechain claim-rental-income u1)
;; => (ok true)
```

#### `calculate-rental-share`
```clarity
(calculate-rental-share (property-id uint) (holder principal))
```
Calculate total rental income owed to a shareholder.

**Parameters:**
- `property-id`: Property to calculate for
- `holder`: Shareholder address

**Returns:** Total income amount owed

**Calculation:**
```
Shareholder Income = (Total Income × Shares Held) / Total Shares
```

**Example:**
```clarity
(contract-call? .realestatechain calculate-rental-share 
  u1 
  'ST1HOLD3R456)
;; => (ok u300000000)  ;; 10% ownership = $300 of $3000 rent
```

### Read-Only Functions

#### `get-property`
```clarity
(get-property (property-id uint))
```
Retrieve complete property details.

**Returns:** Property data structure or none

**Example:**
```clarity
(contract-call? .realestatechain get-property u1)
;; => (some {owner: ST1..., address-location: "123 Main St...", ...})
```

#### `get-shares`
```clarity
(get-shares (property-id uint) (holder principal))
```
Get number of shares owned by a holder.

**Returns:** Share count

**Example:**
```clarity
(contract-call? .realestatechain get-shares u1 'ST1HOLD3R456)
;; => (ok u10)
```

#### `get-shareholder-info`
```clarity
(get-shareholder-info (property-id uint) (holder principal))
```
Get complete shareholder information including distributions.

**Returns:**
```clarity
{
  shares: uint,
  distribution: (optional distribution-data)
}
```

**Example:**
```clarity
(contract-call? .realestatechain get-shareholder-info 
  u1 
  'ST1HOLD3R456)
;; => (ok {shares: u10, distribution: (some {...})})
```

#### `get-transaction`
```clarity
(get-transaction (transaction-id uint))
```
Retrieve transaction details by ID.

**Returns:** Transaction data or none

#### `get-platform-stats`
```clarity
(get-platform-stats)
```
Get overall platform statistics.

**Returns:**
```clarity
{
  total-properties: uint,
  total-income: uint,
  total-transactions: uint
}
```

**Example:**
```clarity
(contract-call? .realestatechain get-platform-stats)
;; => (ok {total-properties: u25, total-income: u75000000000, total-transactions: u342})
```

#### `calculate-platform-fee`
```clarity
(calculate-platform-fee (amount uint))
```
Calculate platform fee for a given amount.

**Formula:** `Fee = Amount × 2 / 100`

**Returns:** Fee amount

**Example:**
```clarity
(contract-call? .realestatechain calculate-platform-fee u1000000000)
;; => (ok u20000000)  ;; 2% of 1000 STX = 20 STX
```

## Constants & Configuration

### Platform Parameters
- **Platform Fee**: 2% of transactions
- **Default Verification**: Properties start unverified
- **Default Status**: Properties start active

### Error Codes
- `u100` (`err-owner-only`): Operation restricted to contract owner
- `u101` (`err-not-found`): Property or entity not found
- `u102` (`err-unauthorized`): Caller lacks required permissions
- `u103` (`err-insufficient-shares`): Not enough shares owned or available
- `u104` (`err-invalid-amount`): Invalid numeric input
- `u105` (`err-property-inactive`): Property is not active
- `u106` (`err-already-verified`): Property already verified
- `u107` (`err-insufficient-payment`): Payment amount too low
- `u108` (`err-not-shareholder`): Caller doesn't own shares

## Usage Examples

### Complete Investment Workflow

```clarity
;; PHASE 1: Property Listing

;; Owner lists a condo for fractional investment
(contract-call? .realestatechain list-property 
  "456 Park Ave, Miami, FL - Beachfront 3BR Condo" 
  u1000                    ;; 1000 shares
  u750000000               ;; 750 STX per share
  u750000000000            ;; $750K valuation
  u5000000000)             ;; $5K monthly rent
;; => (ok u1)

;; Admin verifies property documentation
(contract-call? .realestatechain verify-property u1)
;; => (ok true)

;; PHASE 2: Initial Investment (Primary Market)

;; Alice buys 100 shares (10% ownership)
(contract-call? .realestatechain buy-shares u1 u100)
;; => (ok true)
;; Cost: 100 × 750 = 75,000 STX

;; Bob buys 50 shares (5% ownership)
(contract-call? .realestatechain buy-shares u1 u50)
;; => (ok true)
;; Cost: 50 × 750 = 37,500 STX

;; Carol buys 150 shares (15% ownership)
(contract-call? .realestatechain buy-shares u1 u150)
;; => (ok true)
;; Cost: 150 × 750 = 112,500 STX

;; PHASE 3: Rental Income Distribution

;; Owner collects monthly rent and distributes
(contract-call? .realestatechain distribute-rental-income 
  u1 
  u5000000000)  ;; $5K rent
;; => (ok true)

;; Calculate each shareholder's portion
(contract-call? .realestatechain calculate-rental-share u1 'ST1AL1C3)
;; => (ok u500000000)  ;; 10% of $5K = $500

(contract-call? .realestatechain calculate-rental-share u1 'ST1B0B456)
;; => (ok u250000000)  ;; 5% of $5K = $250

(contract-call? .realestatechain calculate-rental-share u1 'ST1CAR0L789)
;; => (ok u750000000)  ;; 15% of $5K = $750

;; Shareholders claim their income
(contract-call? .realestatechain claim-rental-income u1)
;; => (ok true)

;; PHASE 4: Secondary Market Trading

;; Bob wants to exit, sells shares to Dave at premium
(contract-call? .realestatechain transfer-shares 
  u1 
  'ST1DAV3789 
  u50 
  u800000000)  ;; Selling at 800 STX (6.7% gain)
;; => (ok u1)

;; PHASE 5: Property Management

;; Owner needs to update listing temporarily
(contract-call? .realestatechain update-property-status u1 false)
;; => (ok true)

;; Property value increased, update share price
(contract-call? .realestatechain update-share-price u1 u825000000)
;; => (ok true)
```

### Multi-Property Portfolio

```clarity
;; Investor builds diversified portfolio

;; Property 1: Residential condo
(contract-call? .realestatechain buy-shares u1 u50)

;; Property 2: Commercial office space
(contract-call? .realestatechain buy-shares u2 u25)

;; Property 3: Vacation rental
(contract-call? .realestatechain buy-shares u3 u75)

;; Check holdings across all properties
(contract-call? .realestatechain get-shareholder-info u1 'ST1INVESTOR)
(contract-call? .realestatechain get-shareholder-info u2 'ST1INVESTOR)
(contract-call? .realestatechain get-shareholder-info u3 'ST1INVESTOR)
```

### Income Tracking Example

```clarity
;; Month 1
(contract-call? .realestatechain distribute-rental-income u1 u5000000000)

;; Month 2
(contract-call? .realestatechain distribute-rental-income u1 u5000000000)

;; Month 3
(contract-call? .realestatechain distribute-rental-income u1 u5200000000)

;; Check total income collected
(contract-call? .realestatechain get-property u1)
;; => {total-income-collected: u15200000000, ...}

;; Calculate shareholder's total earnings
(contract-call? .realestatechain calculate-rental-share u1 'ST1AL1C3)
;; => (ok u1520000000)  ;; 10% of $15,200 = $1,520
```

## Financial Model

### ROI Calculation

**Example Investment:**
```
Purchase: 100 shares @ 750 STX = 75,000 STX
Property: $750K condo, $5K/month rent
Ownership: 10% (100/1000 shares)
```

**Annual Returns:**
```
Monthly Rent: $5,000 × 10% = $500
Annual Rental Income: $500 × 12 = $6,000
Annual ROI: $6,000 / $75,000 = 8%
```

**With Appreciation:**
```
Property Value Increase: 5% annually = $37,500
Share Value Increase: $37,500 × 10% = $3,750
Total Annual Return: $6,000 + $3,750 = $9,750
Total ROI: $9,750 / $75,000 = 13%
```

### Share Pricing Strategy

**Initial Pricing:**
```clarity
Total Property Value: $750,000
Total Shares: 1,000
Price Per Share: $750,000 / 1,000 = $750
```

**Dynamic Pricing (Year 2):**
```clarity
Appreciated Value: $787,500 (5% increase)
New Share Price: $787,500 / 1,000 = $787.50
Price Increase: 5%
```

### Income Distribution

**Proportional Distribution:**
```
Total Monthly Rent: $5,000
Total Shares: 1,000
Rent Per Share: $5,000 / 1,000 = $5

Shareholder with 100 shares: 100 × $5 = $500
Shareholder with 50 shares: 50 × $5 = $250
Shareholder with 150 shares: 150 × $5 = $750
```

## Security Considerations

### Access Control
- Property owners control their listings
- Only shareholders can claim income
- Admin approval required for verification
- Share transfers validated against ownership

### Financial Security
- Share availability validated before purchase
- Transfer amounts validated before execution
- No negative share counts possible
- Income calculations prevent division by zero

### Data Integrity
- Immutable transaction history
- Permanent ownership records
- Transparent income distribution
- Auditable share transfers

### Anti-Fraud Mechanisms
- Property verification process
- Admin oversight on listings
- On-chain transaction trail
- Public shareholder visibility

## Integration Examples

### Property Documentation Storage

```javascript
// Store property documents off-chain
const propertyDocs = {
  deed: 'deed.pdf',
  inspection: 'inspection_report.pdf',
  appraisal: 'appraisal.pdf',
  photos: ['front.jpg', 'interior1.jpg', 'interior2.jpg']
};

const encryptedDocs = await encrypt(propertyDocs);
const docsHash = sha256(encryptedDocs);

// Store in IPFS
await ipfs.store(docsHash, encryptedDocs);

// List property with document reference
await contractCall({
  functionName: 'list-property',
  functionArgs: [addressWithDocsHash, shares, price, value, rent]
});
```

### Automated Rental Distribution

```javascript
// Monthly cron job to distribute rent
async function distributeMonthlyRent(propertyId) {
  const property = await getProperty(propertyId);
  const rentCollected = await getRentFromBankAccount(propertyId);
  
  // Distribute via smart contract
  await contractCall({
    functionName: 'distribute-rental-income',
    functionArgs: [propertyId, rentCollected]
  });
  
  // Notify all shareholders
  const shareholders = await getAllShareholders(propertyId);
  await notifyIncome(shareholders, propertyId, rentCollected);
}
```

### Investment Dashboard

```javascript
// Calculate portfolio performance
async function getPortfolioMetrics(investorAddress) {
  const properties = await getAllProperties();
  let totalInvested = 0;
  let totalIncome = 0;
  let holdings = [];
  
  for (const prop of properties) {
    const shares = await getShares(prop.id, investorAddress);
    if (shares > 0) {
      const investment = shares * prop.sharePrice;
      const income = await calculateRentalShare(prop.id, investorAddress);
      
      totalInvested += investment;
      totalIncome += income;
      holdings.push({propertyId: prop.id, shares, investment, income});
    }
  }
  
  return {
    totalInvested,
    totalIncome,
    roi: totalIncome / totalInvested,
    holdings
  };
}
```

## Testing Recommendations

### Unit Tests
- [x] Property listing with valid parameters
- [x] Property listing with invalid parameters (should fail)
- [x] Share purchase with sufficient availability
- [x] Share purchase exceeding availability (should fail)
- [x] Share transfer with sufficient ownership
- [x] Share transfer exceeding ownership (should fail)
- [x] Rental income distribution by owner
- [x] Rental income distribution by non-owner (should fail)
- [x] Income claim by shareholder
- [x] Income claim by non-shareholder (should fail)
- [x] Property verification by admin
- [x] Property verification by non-admin (should fail)
- [x] Share price updates
- [x] Property status updates
- [x] Rental share calculations

### Integration Tests
- [ ] Complete investment lifecycle
- [ ] Multiple shareholders on same property
- [ ] Secondary market trading scenarios
- [ ] Multi-month rental distributions
- [ ] Property appreciation and repricing
- [ ] Portfolio diversification across properties

### Financial Tests
- [ ] Income distribution accuracy
- [ ] Share price calculations
- [ ] ROI calculations
- [ ] Platform fee calculations
- [ ] Edge case: zero shares (division by zero)
- [ ] Fractional share scenarios

### Security Tests
- [ ] Unauthorized access attempts
- [ ] Share manipulation attempts
- [ ] Income claim without ownership
- [ ] Transfer more shares than owned
- [ ] Negative amount handling

## Known Limitations & Future Enhancements

### Current Limitations
1. **No Actual Payments**: Contract tracks but doesn't transfer STX
2. **Manual Income Distribution**: Owner must trigger distributions
3. **No Voting Mechanism**: Governance structure incomplete
4. **Limited Property Metadata**: Basic information only
5. **No Property Management Fees**: Commission structure not implemented
6. **No Secondary Market Pricing**: No orderbook or automated matching
7. **No Dividend History**: Can't query historical income

### Planned Enhancements

**Phase 1: Core Improvements**
- [ ] Implement actual STX transfers for share purchases
- [ ] Automated rental income transfers to shareholders
- [ ] Complete voting system for property decisions
- [ ] Enhanced property metadata (photos, docs)
- [ ] Property manager commission automation

**Phase 2: Market Features**
- [ ] Orderbook for secondary market
- [ ] Automated price discovery
- [ ] Limit orders for share trading
- [ ] Market-making mechanisms
- [ ] Share price history tracking

**Phase 3: Advanced Features**
- [ ] Property insurance integration
- [ ] Loan/mortgage tokenization
- [ ] REITs (pooled property funds)
- [ ] Fractional flipping (buy-renovate-sell)
- [ ] Cross-chain compatibility
- [ ] Stablecoin integration (USDA)

**Phase 4: Ecosystem**
- [ ] Property management marketplace
- [ ] Oracle integration for valuations
- [ ] Legal document automation
- [ ] KYC/AML compliance
- [ ] Institutional investor features
- [ ] Multi-property portfolios (basket tokens)

## Regulatory Considerations

**IMPORTANT:** Tokenized real estate involves significant regulatory considerations:

### Securities Regulation
- Shares may be considered securities
- Requires compliance with SEC regulations (US)
- May need registration or exemption (Reg D, Reg A+, Reg CF)
- KYC/AML requirements likely apply

### Real Estate Law
- Property ownership transfer regulations
- Local property laws and restrictions
- Deed recording requirements
- Rental income tax implications

### Recommendations
1. Consult securities lawyers
2. Implement KYC/AML procedures
3. Ensure proper property title structure
4. Comply with tax reporting requirements
5. Consider jurisdictional differences
6. Establish legal entity structure (LLC, Trust)

## Deployment

### Prerequisites
- Clarinet CLI
- Stacks wallet with STX
- Legal structure for property holding
- Property ownership documentation
- KYC/AML procedures

### Deployment Steps

```bash
# 1. Test thoroughly
clarinet test

# 2. Validate contract
clarinet check

# 3. Deploy to testnet
clarinet deploy --testnet

# 4. Verify functionality
clarinet console --testnet

# 5. Production deployment
clarinet deploy --mainnet
```

## License

MIT License - See LICENSE file for details

## Disclaimer

This smart contract is provided for educational purposes. It is NOT a complete real estate investment solution. Users must:

- Comply with securities regulations
- Follow real estate laws
- Implement proper legal structure
- Conduct due diligence on properties
- Understand investment risks
- Seek legal and financial advice
- Implement KYC/AML procedures
- Handle tax obligations

**Tokenized real estate involves significant legal and financial risks. Consult professionals before implementation.**

## Support & Contributing

- GitHub: [repository-url]
- Documentation: [docs-link]
- Legal Resources: [legal-link]
- Discord: [community-link]

## Acknowledgments

Built to democratize real estate investment through blockchain technology. Special thanks to the Stacks community for enabling innovative financial applications.
