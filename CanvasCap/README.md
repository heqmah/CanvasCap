# CanvasCap 

A decentralized art gallery investment platform built on Stacks blockchain, connecting art collectors with gallery owners for exhibition funding opportunities.

## Overview

CanvasCap revolutionizes art gallery financing by creating a trustless marketplace where gallery owners can propose exhibitions and art collectors can invest in them for guaranteed returns. The smart contract automates the entire investment lifecycle from proposal to payout.

## Features

### For Gallery Owners
- **Propose Exhibitions**: Create investment opportunities with custom terms
- **Receive Funding**: Get immediate capital injection for exhibitions
- **Automated Payouts**: Returns are automatically distributed when exhibitions mature

### For Art Collectors/Investors
- **Browse Opportunities**: Discover gallery exhibitions seeking investment
- **Transparent Terms**: Clear investment amounts, return percentages, and durations
- **Guaranteed Returns**: Smart contract ensures automatic payout upon exhibition completion
- **Portfolio Tracking**: Monitor your investment portfolio and available capital

## How It Works

1. **Exhibition Proposal**: Gallery owners propose exhibitions with investment terms
2. **Investment**: Collectors fund exhibitions that match their investment criteria
3. **Exhibition Period**: Galleries run their exhibitions for the specified duration
4. **Returns Collection**: After the exhibition period ends, returns are automatically distributed

## Smart Contract Functions

### Public Functions

#### `propose-exhibition`
Creates a new exhibition proposal seeking investment.

```clarity
(propose-exhibition investment-amount return-percentage exhibition-duration)
```

**Parameters:**
- `investment-amount` (uint): Required investment in STX microtokens
- `return-percentage` (uint): Percentage return offered to investors
- `exhibition-duration` (uint): Duration in blocks for the exhibition

**Returns:** Exhibition ID on success

#### `invest-in-exhibition`
Allows collectors to invest in proposed exhibitions.

```clarity
(invest-in-exhibition exhibition-id)
```

**Parameters:**
- `exhibition-id` (uint): ID of the exhibition to invest in

**Requirements:**
- Exhibition must be seeking investment
- Investor must have sufficient capital
- Only one investor per exhibition

#### `collect-returns`
Enables gallery owners to distribute returns to investors after exhibition completion.

```clarity
(collect-returns exhibition-id)
```

**Parameters:**
- `exhibition-id` (uint): ID of the completed exhibition

**Requirements:**
- Must be called by gallery owner
- Exhibition must be running
- Exhibition duration must be complete
- Gallery must have sufficient capital for returns

### Read-Only Functions

#### `get-exhibition`
Retrieves exhibition details by ID.

```clarity
(get-exhibition exhibition-id)
```

#### `get-portfolio-balance`
Returns the available capital for a collector.

```clarity
(get-portfolio-balance collector-principal)
```

## Data Structures

### Exhibition Map
Each exhibition contains:
- `gallery-owner`: Principal of the gallery owner
- `art-investor`: Optional principal of the investor
- `investment-amount`: Required investment amount
- `return-percentage`: Promised return percentage
- `exhibition-duration`: Duration in blocks
- `opening-block`: Block when investment was received
- `exhibition-status`: Current status ("SEEKING_INVESTOR", "RUNNING", "COMPLETED")

### Portfolio Map
Tracks available capital for each participant in the platform.

## Exhibition Lifecycle

### 1. Seeking Investment
- Status: `SEEKING_INVESTOR`
- Gallery owner has proposed terms
- Awaiting collector investment

### 2. Running
- Status: `RUNNING`
- Collector has invested
- Exhibition is active for specified duration

### 3. Completed
- Status: `COMPLETED`
- Exhibition duration has elapsed
- Returns have been distributed

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | `ERR-NOT-GALLERY-OWNER` | Caller is not the gallery owner |
| u101 | `ERR-EXHIBITION-FUNDED` | Exhibition already has an investor |
| u102 | `ERR-INSUFFICIENT-CAPITAL` | Insufficient funds for operation |
| u103 | `ERR-EXHIBITION-INACTIVE` | Exhibition doesn't exist or isn't active |
| u104 | `ERR-EXHIBITION-NOT-MATURE` | Exhibition hasn't reached maturity |

## Example Usage

### Gallery Owner Workflow

1. **Propose an Exhibition**
```clarity
;; Propose exhibition requiring 1000 STX with 15% return over 1000 blocks
(contract-call? .canvascap propose-exhibition u1000000000 u15 u1000)
```

2. **Collect Returns After Exhibition**
```clarity
;; Distribute returns after exhibition period
(contract-call? .canvascap collect-returns u1)
```

### Collector Workflow

1. **Check Exhibition Details**
```clarity
;; View exhibition information
(contract-call? .canvascap get-exhibition u1)
```

2. **Invest in Exhibition**
```clarity
;; Invest in exhibition ID 1
(contract-call? .canvascap invest-in-exhibition u1)
```

3. **Check Portfolio Balance**
```clarity
;; Check available capital
(contract-call? .canvascap get-portfolio-balance 'SP1HTBVD3JG9C05J7HBJTHGR0GGW7KXW28M5JS8QE)
```

## Security Features

- **Trustless Operation**: No intermediaries required for fund management
- **Automated Returns**: Smart contract ensures guaranteed payouts
- **Single Investor Model**: Each exhibition limited to one investor for simplicity
- **Ownership Verification**: Only gallery owners can collect returns
- **Duration Enforcement**: Returns only available after exhibition completion

## Getting Started

### Prerequisites
- Stacks wallet (Hiro Wallet, Xverse, etc.)
- STX tokens for transactions and investments
- Basic understanding of Clarity smart contracts

### Deployment
1. Deploy the contract to Stacks blockchain
2. Initialize with starting exhibition counter at 0
3. Begin proposing or investing in exhibitions

### Testing
Test the contract on Stacks testnet before mainnet deployment:
1. Deploy to testnet
2. Create test exhibitions with small amounts
3. Verify investment and return flows
4. Check error handling scenarios

## Use Cases

### Gallery Owners
- **Emerging Galleries**: Access capital without traditional bank loans
- **Special Exhibitions**: Fund high-profile or experimental shows
- **Cash Flow Management**: Bridge gaps between sales and expenses

### Art Collectors
- **Passive Income**: Earn returns on art market knowledge
- **Gallery Support**: Support galleries and artists they believe in
- **Portfolio Diversification**: Add art-backed investments to crypto portfolios

## Roadmap

### Phase 1 (Current)
- ✅ Basic exhibition proposal and investment system
- ✅ Automated return distribution
- ✅ Portfolio management

### Phase 2 (Planned)
- Multi-investor exhibitions
- Partial investment capabilities
- Exhibition performance metrics
- Gallery reputation system

### Phase 3 (Future)
- NFT integration for exhibition pieces
- Fractional ownership of artworks
- Secondary market for investment positions
- Cross-chain compatibility

## Contributing

We welcome contributions to CanvasCap! Please:

1. Fork the repository
2. Create a feature branch
3. Add comprehensive tests
4. Submit a pull request with detailed description
