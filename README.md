# SUIHub - Freelancing Platform

This is a comprehensive SUI Move project that implements a complete freelancing platform with player cards, marketplace, and token economy.

## Project Structure

```
suihub/
├── Move.toml                    # Project configuration
├── sources/                     # Move source files
│   ├── player_card.move        # Player card system with rarity
│   ├── marketplace.move        # Service marketplace
│   └── token_economy.move      # SKILL token economy
├── tests/                      # Test files
│   └── hello_world_tests.move  # Tests for hello_world module
├── scripts/                    # Deployment scripts
│   └── deploy.sh              # Build and deploy script
└── README.md                   # This file
```

## Modules

### 1. Player Card Module (`sources/player_card.move`)

A sophisticated player card system that demonstrates:
- Object creation with `UID` and `ID`
- Rarity system (Common, Uncommon, Rare)
- Registry management with tables
- Event emission
- Upgrade mechanics

**Key Features:**
- **PlayerCard**: Represents a freelancer with stats (reliability, quality, total_gigs, average_rating)
- **Rarity System**: Cards automatically get rarity based on performance metrics
- **Registry**: Tracks all cards by owner and rarity
- **Upgrade System**: Players can upgrade their cards with better stats

**Key Concepts:**
- `table::Table` - Efficient storage for large collections
- `vector<ID>` - Dynamic arrays of object IDs
- `event::emit()` - Blockchain events for frontend integration
- Conditional rarity assignment based on performance

### 2. Marketplace Module (`sources/marketplace.move`)

A service marketplace that demonstrates:
- Service listings and bookings
- Payment handling with SUI coins
- Table-based storage for scalability

**Key Features:**
- **ServiceListing**: Freelancers can create service offerings
- **Booking**: Clients can book services with SUI payments
- **Marketplace**: Central registry for all services and bookings

**Key Concepts:**
- `coin::Coin<sui::sui::SUI>` - Native SUI token handling
- `table::add()` and `table::borrow()` - Efficient data access
- Payment validation and processing

### 3. Token Economy Module (`sources/token_economy.move`)

A custom token system that demonstrates:
- Custom coin creation
- Mint and burn capabilities
- Treasury management

**Key Features:**
- **SKILL Token**: Custom token for the platform
- **TokenTreasury**: Central treasury with mint/burn capabilities
- **Token Distribution**: Automated token minting and distribution

**Key Concepts:**
- `coin::create_currency()` - Custom token creation
- `MintCapability` and `BurnCapability` - Token supply control
- `transfer::public_transfer()` - Token distribution

## Getting Started

### Prerequisites

1. **Install Rust and Cargo:**
   ```bash
   curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y
   source "$HOME/.cargo/env"
   ```

2. **Install Build Tools:**
   ```bash
   apt update && apt install -y build-essential pkg-config libssl-dev
   ```

3. **Install SUI CLI:**
   ```bash
   cargo install --locked --git https://github.com/MystenLabs/sui.git --branch devnet sui
   ```

### Building and Testing

1. **Build the project:**
   ```bash
   sui move build
   ```

2. **Run tests:**
   ```bash
   sui move test
   ```

3. **Deploy to testnet:**
   ```bash
   sui client publish --gas-budget 10000000
   ```

## Platform Workflow

### 1. **Initialization**
```bash
# Initialize the platform components
sui client call --package <PACKAGE_ID> --module token_economy --function init_treasury --gas-budget 10000000
sui client call --package <PACKAGE_ID> --module player_card --function init_registry --gas-budget 10000000
sui client call --package <PACKAGE_ID> --module marketplace --function init_market --gas-budget 10000000
```

### 2. **Player Card Creation**
```bash
# Mint a player card for a freelancer
sui client call --package <PACKAGE_ID> --module player_card --function mint_player_card \
  --args <REGISTRY_ID> 85 90 30 48 --gas-budget 10000000
```

### 3. **Service Creation**
```bash
# Create a service listing
sui client call --package <PACKAGE_ID> --module marketplace --function create_service \
  --args <MARKETPLACE_ID> 5000 --gas-budget 10000000
```

### 4. **Token Distribution**
```bash
# Mint SKILL tokens for a user
sui client call --package <PACKAGE_ID> --module token_economy --function mint_tokens \
  --args <TREASURY_ID> <RECIPIENT_ADDRESS> 1000000000 --gas-budget 10000000
```

## Advanced SUI Move Concepts

### 1. **Tables and Collections**
- `table::Table<K, V>` - Efficient key-value storage
- `vector<T>` - Dynamic arrays
- `option::Option<T>` - Optional values

### 2. **Events and Notifications**
- `event::emit()` - Blockchain events for frontend integration
- Event structs with `copy, drop` capabilities

### 3. **Custom Coins**
- `coin::create_currency()` - Custom token creation
- `MintCapability` and `BurnCapability` - Supply control
- `coin::Coin<T>` - Token handling

### 4. **Registry Patterns**
- Centralized object tracking
- Efficient indexing by multiple criteria
- Scalable data management

## Platform Features

### 🎯 **Player Cards**
- **Rarity System**: Automatic rarity assignment based on performance
- **Upgrade Mechanics**: Players can improve their cards
- **Registry Tracking**: Efficient card management and indexing

### 🛒 **Marketplace**
- **Service Listings**: Freelancers can create service offerings
- **Booking System**: Clients can book services with SUI payments
- **Payment Processing**: Secure payment handling

### 💰 **Token Economy**
- **SKILL Token**: Platform-specific currency
- **Treasury Management**: Centralized token control
- **Distribution System**: Automated token minting

## Next Steps

1. **Extend the Platform:**
   - Add review and rating system
   - Implement escrow functionality
   - Create governance mechanisms

2. **Build Frontend:**
   - React/Next.js dApp
   - Wallet integration
   - Real-time updates

3. **Advanced Features:**
   - Dispute resolution
   - Automated payments
   - Reputation system

## Resources

- [SUI Documentation](https://docs.sui.io/)
- [SUI Framework](https://docs.sui.io/references/sui-framework)
- [SUI GitHub](https://github.com/MystenLabs/sui)
- [SUI Discord](https://discord.gg/sui) 