# Limerence - Virtual Pet Evolution System

A sophisticated blockchain-based virtual pet platform built on Stacks featuring breeding mechanics, genetic inheritance, evolution systems, and integrated DeFi functionality.

## Overview

Limerence enables users to mint, breed, evolve, and trade unique virtual pets with hereditary traits and stats. Each pet is a non-fungible digital asset with its own genetic makeup, evolutionary path, and economic value within the platform's ecosystem.

## Core Features

### Pet Creation & Genetics
- **Genesis Minting**: Create first-generation pets with randomized traits and base stats
- **Genetic System**: Five-trait genome including primary, secondary, and tertiary traits
- **Trait Rarity**: Progressive rarity system from Common to Legendary
- **Mutation Mechanics**: 5% chance of mutations during breeding for unique traits
- **Stat System**: Five core attributes - Strength, Intelligence, Agility, Vitality, and Charisma

### Breeding System
- **Genetic Inheritance**: Offspring inherit traits from both parents with Mendelian-style dominance
- **Generation Tracking**: Up to 10 generations with increasing breeding costs per generation
- **Breeding Cooldown**: 144 blocks (~24 hours) between breeding sessions
- **Lineage System**: Track ancestry and hereditary bonuses
- **Cross-Breeding**: Combine different trait combinations for diverse outcomes

### Evolution & Progression
- **Multi-Stage Evolution**: Five evolution stages with increasing requirements
- **Experience System**: Gain XP through staking, training, and activities
- **Stat Amplification**: Evolution boosts all stats by 10-50% based on stage
- **Rarity Enhancement**: Evolution increases trait rarity and mutation count
- **Stage Requirements**: Each stage requires specific XP, generation, and rarity thresholds

### Staking & Rewards
- **Pet Staking**: Lock pets to earn passive STX rewards
- **Power-Based Multipliers**: Higher total power increases reward rates
- **Reward Accumulation**: Claim rewards anytime or auto-compound on unstake
- **XP Generation**: Staked pets earn experience over time
- **Flexible Unstaking**: Remove pets from staking pool whenever needed

### Training System
- **Targeted Training**: Focus on specific stat improvements
- **Five Training Types**: Strength, Intelligence, Agility, Vitality, Charisma
- **XP Rewards**: Each training session grants 10 experience points
- **Training Cost**: 0.1 STX per training session
- **Stat Progression**: Permanent +1 boost to chosen stat per training

### Marketplace
- **Direct Sales**: List pets for sale at custom prices
- **Platform Fee**: 2% marketplace fee on all transactions
- **Active Listings**: Sellers can cancel listings anytime
- **Instant Transfers**: Automatic ownership transfer on purchase
- **Price Discovery**: Market-driven pricing for rare traits and high stats

### Breeding Offers
- **Stud Service**: Offer pets for breeding to other users
- **Custom Fees**: Set your own stud fees
- **Breeding Limits**: Define maximum number of breeding sessions
- **Cross-Owner Breeding**: Offspring belongs to the mate owner
- **Fee Split**: Stud owner receives full stud fee, platform gets breeding fee

## Economic Model

### Costs
- **Genesis Minting**: Free
- **Base Breeding**: 1 STX + (1 STX × generation)
- **Evolution Stage 1**: 2 STX
- **Evolution Stage 2**: 5 STX
- **Evolution Stage 3**: 10 STX
- **Evolution Stage 4**: 20 STX
- **Evolution Stage 5**: 50 STX
- **Training Session**: 0.1 STX
- **Marketplace Fee**: 2% of sale price

### Revenue Streams
- Breeding fees collected by protocol treasury
- Evolution costs for stage upgrades
- Training fees for stat improvements
- Marketplace fees on pet sales
- Stud fees for breeding offers (owner revenue)

## Contract Architecture

### Data Structures

**Pets Map**: Core pet data including ownership, generation, parents, birth block, breeding history, evolution stage, experience, and staking status

**Pet Genome Map**: Genetic information with three visible traits, mutation count, and calculated trait rarity

**Pet Stats Map**: Five attributes (Strength, Intelligence, Agility, Vitality, Charisma) plus total power calculation

**Pet Lineage Map**: Ancestry tracking with lineage score and generation bonuses

**Staking Rewards Map**: Accumulated rewards, last claim block, and boost multipliers

**Breeding History Map**: Complete record of all breeding events with parent IDs and offspring

**Marketplace Listings Map**: Active pet sales with price, seller, listing block, and status

**Breeding Offers Map**: Available stud services with fees, limits, and completion tracking

### Key Functions

#### Read-Only Functions
- `get-pet-info`: Retrieve complete pet data
- `get-pet-genome`: Access genetic information
- `get-pet-stats`: View all attributes and power
- `get-pet-lineage`: Check ancestry and lineage score
- `get-owner-pet-count`: Count pets owned by address
- `calculate-staking-rewards`: Preview pending rewards
- `can-pet-evolve`: Check evolution eligibility
- `get-evolution-cost`: Calculate evolution price
- `get-breeding-fee`: Get current breeding costs
- `get-marketplace-listing`: View active listings
- `get-breeding-offer`: Check stud availability

#### Public Functions
- `mint-genesis-pet`: Create new first-generation pet
- `breed-pets`: Combine two pets to create offspring
- `evolve-pet`: Upgrade pet to next evolution stage
- `stake-pet`: Lock pet for rewards
- `unstake-pet`: Withdraw pet and claim rewards
- `claim-staking-rewards`: Collect accumulated rewards
- `train-pet`: Improve specific stat
- `list-pet-for-sale`: Add pet to marketplace
- `buy-pet`: Purchase listed pet
- `cancel-listing`: Remove pet from marketplace
- `create-breeding-offer`: Offer pet for stud service
- `accept-breeding-offer`: Breed with offered pet
- `cancel-breeding-offer`: Disable stud service
- `transfer-pet`: Send pet to another address

#### Admin Functions
- `set-evolution-requirement`: Configure evolution stage requirements
- `toggle-evolution`: Enable/disable evolution system
- `set-breeding-fee`: Adjust base breeding cost
- `set-protocol-treasury`: Update fee collection address
- `withdraw-treasury`: Extract accumulated platform fees

## Genetic System Details

### Trait Inheritance
Offspring traits are calculated using a genetic algorithm that considers:
- **Dominant traits**: 75% inheritance probability
- **Recessive traits**: 25% inheritance probability
- **Mutation chance**: 5% probability of trait advancement
- **Seed randomness**: Block height and parent IDs generate unique outcomes

### Rarity Calculation
Trait rarity is determined by trait values and mutation count:
- **Common**: Trait value 1-10
- **Uncommon**: Trait value 11-25
- **Rare**: Trait value 26-50
- **Epic**: Trait value 51-75
- **Legendary**: Trait value 76+
- **Bonus**: +1 rarity per 3 mutations

### Stat Inheritance
Offspring stats are calculated as:
- Average of both parents' stats
- Random variance (0-5 points per stat)
- Rarity bonus applied to all stats
- Recalculated total power

## Evolution Requirements

### Stage 1
- Minimum XP: 100
- Minimum Generation: 0
- Required Rarity: Common
- Cost: 2 STX

### Stage 2
- Minimum XP: 300
- Minimum Generation: 1
- Required Rarity: Uncommon
- Cost: 5 STX

### Stage 3
- Minimum XP: 700
- Minimum Generation: 2
- Required Rarity: Rare
- Cost: 10 STX

### Stage 4
- Minimum XP: 1,500
- Minimum Generation: 3
- Required Rarity: Epic
- Cost: 20 STX

### Stage 5
- Minimum XP: 3,000
- Minimum Generation: 5
- Required Rarity: Legendary
- Cost: 50 STX

## Staking Mechanics

### Reward Calculation
- Base reward: 1 token per 10 blocks staked
- Multiplier: 1 + (total power / 100)
- Accumulation: Rewards accumulate until claimed
- Example: Pet with 500 total power = 6x multiplier

### XP Generation
- Passive XP: 1 XP per 10 blocks staked
- Added on unstake
- Can enable evolution through staking alone

### Restrictions
- Cannot breed while staked
- Cannot evolve while staked
- Cannot list on marketplace while staked
- Cannot transfer while staked

## Game Theory & Strategy

### Breeding Strategy
- Higher generation pets cost more to breed but potentially have better traits
- Breeding pets with complementary traits can produce superior offspring
- Mutation chance makes every breeding potentially valuable
- Cooldown management is crucial for active breeders

### Evolution Timing
- Early evolution provides immediate stat boosts
- Waiting for higher generation can yield better base stats for evolution
- XP requirements increase significantly per stage
- Evolution cost scales with both stage and generation

### Staking Optimization
- Higher power pets earn more staking rewards
- Staking provides passive XP for evolution
- Balance between liquidity and reward accumulation
- Strategic unstaking before major breeding events

### Marketplace Dynamics
- Rare traits and high stats command premium prices
- Generation 0 pets are limited and may become collectibles
- High evolution stage pets are expensive to create
- Legendary rarity pets represent significant investment

## Smart Contract Security

### Access Controls
- Owner-only admin functions
- Pet ownership validation on all operations
- Treasury withdrawal restricted to contract owner
- Evolution toggle for emergency pause capability

### Economic Safety
- Breeding fees scale with generation to prevent inflation
- Maximum generation cap prevents infinite breeding
- Cooldowns prevent spam and manipulation
- Marketplace fees ensure protocol sustainability

### State Management
- Atomic operations prevent race conditions
- Proper error handling throughout
- Validated inputs on all public functions
- Immutable breeding history for transparency

## Development Roadmap

### Phase 1: Core Platform (Current)
- Genesis minting
- Breeding system
- Evolution mechanics
- Basic marketplace

### Phase 2: Enhanced Features
- Pet battles and competitions
- Trait-based abilities
- Breeding pools
- Enhanced marketplace filters

### Phase 3: DeFi Integration
- Liquidity mining with pet NFTs
- Fractionalized pet ownership
- Pet-backed lending
- Governance token distribution

### Phase 4: Social & Metaverse
- Pet guilds and alliances
- Virtual pet shows
- Breeding tournaments
- Metaverse integration

## Community & Governance

### Initial Governance
- Contract owner sets initial parameters
- Treasury managed by core team
- Fee adjustments based on market conditions
- Community feedback incorporation

### Future Governance
- Transition to DAO structure
- Token-based voting on fees
- Community-driven feature development
- Decentralized treasury management

## Technical Specifications

### Blockchain
- **Network**: Stacks (Bitcoin Layer 2)
- **Language**: Clarity
- **Token Standard**: SIP-009 compatible principles
- **Currency**: STX (Stacks tokens)

### Constants
- Maximum Generation: 10
- Breeding Cooldown: 144 blocks (~24 hours)
- Evolution Cooldown: 432 blocks (~72 hours)
- Mutation Chance: 5%
- Marketplace Fee: 2%

### Optimization
- Efficient map lookups
- Minimal storage overhead
- Gas-optimized calculations
- Batch operation support where possible

## Use Cases

### Collectors
- Acquire rare trait combinations
- Build legendary lineages
- Collect generation 0 pets
- Showcase evolution achievements

### Breeders
- Specialize in trait optimization
- Offer premium stud services
- Create breeding programs
- Build genetic diversity

### Traders
- Flip undervalued pets
- Market-make on rare traits
- Arbitrage breeding costs
- Provide marketplace liquidity

### Gamers
- Build powerful pet teams
- Compete in future battle systems
- Achievement hunting
- Leaderboard climbing