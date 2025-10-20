;; Limerence - Virtual Pet Evolution System
;; A sophisticated breeding and evolution platform with DeFi mechanics

;; ============================================
;; Constants and Error Codes
;; ============================================

(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u100))
(define-constant ERR_NOT_FOUND (err u101))
(define-constant ERR_ALREADY_EXISTS (err u102))
(define-constant ERR_INVALID_PARAMS (err u103))
(define-constant ERR_INSUFFICIENT_BALANCE (err u104))
(define-constant ERR_COOLDOWN_ACTIVE (err u105))
(define-constant ERR_INCOMPATIBLE_PETS (err u106))
(define-constant ERR_MAX_GENERATION (err u107))
(define-constant ERR_NOT_EVOLVED (err u108))
(define-constant ERR_ALREADY_STAKED (err u109))
(define-constant ERR_NOT_STAKED (err u110))
(define-constant ERR_EVOLUTION_LOCKED (err u111))
(define-constant ERR_INSUFFICIENT_XP (err u112))

;; Breeding and evolution constants
(define-constant MAX_GENERATION u10)
(define-constant BREEDING_COOLDOWN u144) ;; ~24 hours in blocks
(define-constant EVOLUTION_COOLDOWN u432) ;; ~72 hours in blocks
(define-constant BASE_BREEDING_COST u1000000) ;; 1 STX
(define-constant MUTATION_CHANCE u5) ;; 5% chance

;; Trait rarities
(define-constant RARITY_COMMON u1)
(define-constant RARITY_UNCOMMON u2)
(define-constant RARITY_RARE u3)
(define-constant RARITY_EPIC u4)
(define-constant RARITY_LEGENDARY u5)

;; ============================================
;; Data Variables
;; ============================================

(define-data-var next-pet-id uint u1)
(define-data-var breeding-fee uint BASE_BREEDING_COST)
(define-data-var evolution-enabled bool true)
(define-data-var protocol-treasury principal CONTRACT_OWNER)
(define-data-var total-pets-minted uint u0)
(define-data-var total-breedings uint u0)
(define-data-var total-evolutions uint u0)

;; ============================================
;; Data Maps - Pet Core Data
;; ============================================

(define-map pets
  { pet-id: uint }
  {
    owner: principal,
    generation: uint,
    parent1: (optional uint),
    parent2: (optional uint),
    birth-block: uint,
    last-bred-block: uint,
    evolution-stage: uint,
    experience: uint,
    is-staked: bool,
    stake-start-block: uint
  }
)

;; ============================================
;; Data Maps - Genetic System
;; ============================================

(define-map pet-genome
  { pet-id: uint }
  {
    primary-trait: uint,
    secondary-trait: uint,
    tertiary-trait: uint,
    mutation-count: uint,
    trait-rarity: uint
  }
)

(define-map pet-stats
  { pet-id: uint }
  {
    strength: uint,
    intelligence: uint,
    agility: uint,
    vitality: uint,
    charisma: uint,
    total-power: uint
  }
)

;; ============================================
;; Data Maps - Evolution & Progression
;; ============================================

(define-map evolution-requirements
  { stage: uint }
  {
    min-experience: uint,
    min-generation: uint,
    required-trait-rarity: uint,
    evolution-cost: uint
  }
)

(define-map pet-lineage
  { pet-id: uint }
  {
    lineage-score: uint,
    generation-bonus: uint
  }
)

;; ============================================
;; Data Maps - Economy & Staking
;; ============================================

(define-map staking-rewards
  { pet-id: uint }
  {
    accumulated-rewards: uint,
    last-claim-block: uint,
    boost-multiplier: uint
  }
)

(define-map breeding-history
  { breeding-id: uint }
  {
    parent1: uint,
    parent2: uint,
    offspring: uint,
    breeding-block: uint
  }
)

;; ============================================
;; Data Maps - Ownership & Permissions
;; ============================================

(define-map owner-pet-count
  { owner: principal }
  uint
)

;; ============================================
;; Data Maps - Marketplace & Trading
;; ============================================

(define-map trait-market-listings
  { pet-id: uint }
  {
    price: uint,
    seller: principal,
    listed-block: uint,
    is-active: bool
  }
)

(define-map breeding-offers
  { pet-id: uint }
  {
    stud-fee: uint,
    available: bool,
    max-breedings: uint,
    completed-breedings: uint
  }
)

;; ============================================
;; Private Helper Functions - Random Generation
;; ============================================

(define-private (generate-random-seed (pet1-id uint) (pet2-id uint))
  (let (
    (combined (+ pet1-id (* pet2-id u1000)))
    (block-factor (mod stacks-block-height u1000000))
  )
    (+ combined (* block-factor u7919))
  )
)

;; ============================================
;; Private Helper Functions - Genetics
;; ============================================

(define-private (calculate-offspring-trait (parent1-trait uint) (parent2-trait uint) (random-seed uint))
  (let (
    (dominant-trait (if (> parent1-trait parent2-trait) parent1-trait parent2-trait))
    (recessive-trait (if (< parent1-trait parent2-trait) parent1-trait parent2-trait))
    (mutation-roll (mod random-seed u100))
  )
    (if (< mutation-roll MUTATION_CHANCE)
      ;; Mutation occurs
      (+ dominant-trait u1)
      ;; Standard inheritance - 75% dominant, 25% recessive
      (if (< (mod (/ random-seed u10) u100) u75)
        dominant-trait
        recessive-trait
      )
    )
  )
)

(define-private (calculate-trait-rarity (trait-value uint) (mutation-count uint))
  (let (
    (base-rarity (if (<= trait-value u10) RARITY_COMMON
                  (if (<= trait-value u25) RARITY_UNCOMMON
                  (if (<= trait-value u50) RARITY_RARE
                  (if (<= trait-value u75) RARITY_EPIC
                  RARITY_LEGENDARY)))))
    (bonus-rarity (/ mutation-count u3))
  )
    (+ base-rarity bonus-rarity)
  )
)

;; ============================================
;; Private Helper Functions - Stats
;; ============================================

(define-private (calculate-offspring-stats 
  (parent1-stats {strength: uint, intelligence: uint, agility: uint, vitality: uint, charisma: uint, total-power: uint})
  (parent2-stats {strength: uint, intelligence: uint, agility: uint, vitality: uint, charisma: uint, total-power: uint})
  (trait-rarity uint)
  (seed uint))
  (let (
    (avg-strength (/ (+ (get strength parent1-stats) (get strength parent2-stats)) u2))
    (avg-intelligence (/ (+ (get intelligence parent1-stats) (get intelligence parent2-stats)) u2))
    (avg-agility (/ (+ (get agility parent1-stats) (get agility parent2-stats)) u2))
    (avg-vitality (/ (+ (get vitality parent1-stats) (get vitality parent2-stats)) u2))
    (avg-charisma (/ (+ (get charisma parent1-stats) (get charisma parent2-stats)) u2))
  )
    {
      strength: (+ avg-strength (mod seed u5) trait-rarity),
      intelligence: (+ avg-intelligence (mod (/ seed u7) u5) trait-rarity),
      agility: (+ avg-agility (mod (/ seed u11) u5) trait-rarity),
      vitality: (+ avg-vitality (mod (/ seed u13) u5) trait-rarity),
      charisma: (+ avg-charisma (mod (/ seed u17) u5) trait-rarity),
      total-power: u0
    }
  )
)

(define-private (calculate-total-power (stats {strength: uint, intelligence: uint, agility: uint, vitality: uint, charisma: uint, total-power: uint}))
  (+ (get strength stats)
     (get intelligence stats)
     (get agility stats)
     (get vitality stats)
     (get charisma stats))
)

;; ============================================
;; Private Helper Functions - Validation
;; ============================================

(define-private (is-pet-owner (pet-id uint) (user principal))
  (match (map-get? pets {pet-id: pet-id})
    pet-data (is-eq (get owner pet-data) user)
    false
  )
)

(define-private (can-breed (pet-id uint))
  (match (map-get? pets {pet-id: pet-id})
    pet-data 
      (let (
        (blocks-since-breed (- stacks-block-height (get last-bred-block pet-data)))
      )
        (and
          (>= blocks-since-breed BREEDING_COOLDOWN)
          (not (get is-staked pet-data))
          (< (get generation pet-data) MAX_GENERATION)
        )
      )
    false
  )
)

(define-private (get-breeding-cost (generation uint))
  (+ (var-get breeding-fee) 
     (* (var-get breeding-fee) generation))
)

;; ============================================
;; Read-Only Functions - Pet Information
;; ============================================

(define-read-only (get-pet-info (pet-id uint))
  (map-get? pets {pet-id: pet-id})
)

(define-read-only (get-pet-genome (pet-id uint))
  (map-get? pet-genome {pet-id: pet-id})
)

(define-read-only (get-pet-stats (pet-id uint))
  (map-get? pet-stats {pet-id: pet-id})
)

(define-read-only (get-pet-lineage (pet-id uint))
  (map-get? pet-lineage {pet-id: pet-id})
)

(define-read-only (get-owner-pet-count (owner principal))
  (default-to u0 (map-get? owner-pet-count {owner: owner}))
)

(define-read-only (get-staking-rewards (pet-id uint))
  (map-get? staking-rewards {pet-id: pet-id})
)

(define-read-only (get-breeding-offer (pet-id uint))
  (map-get? breeding-offers {pet-id: pet-id})
)

;; ============================================
;; Read-Only Functions - Contract State
;; ============================================

(define-read-only (get-next-pet-id)
  (var-get next-pet-id)
)

(define-read-only (get-total-pets)
  (var-get total-pets-minted)
)

(define-read-only (get-total-breedings)
  (var-get total-breedings)
)

(define-read-only (get-breeding-fee)
  (var-get breeding-fee)
)

(define-read-only (is-evolution-enabled)
  (var-get evolution-enabled)
)

(define-read-only (get-marketplace-listing (pet-id uint))
  (map-get? trait-market-listings {pet-id: pet-id})
)

;; ============================================
;; Read-Only Functions - Advanced Queries
;; ============================================

(define-read-only (calculate-staking-rewards (pet-id uint))
  (match (map-get? pets {pet-id: pet-id})
    pet-data
      (if (get is-staked pet-data)
        (match (map-get? staking-rewards {pet-id: pet-id})
          reward-data
            (let (
              (blocks-staked (- stacks-block-height (get last-claim-block reward-data)))
              (base-reward (/ blocks-staked u10))
              (multiplier (get boost-multiplier reward-data))
              (accumulated (get accumulated-rewards reward-data))
            )
              (ok (+ accumulated (* base-reward multiplier)))
            )
          (ok u0)
        )
        (ok u0)
      )
    ERR_NOT_FOUND
  )
)

(define-read-only (get-evolution-cost (pet-id uint))
  (match (map-get? pets {pet-id: pet-id})
    pet-data
      (let (
        (stage (get evolution-stage pet-data))
        (generation (get generation pet-data))
      )
        (ok (* (+ u1 stage) (* BASE_BREEDING_COST (+ u1 generation))))
      )
    ERR_NOT_FOUND
  )
)

(define-read-only (can-pet-evolve (pet-id uint))
  (match (map-get? pets {pet-id: pet-id})
    pet-data
      (match (map-get? evolution-requirements {stage: (+ (get evolution-stage pet-data) u1)})
        requirements
          (ok (and
            (>= (get experience pet-data) (get min-experience requirements))
            (>= (get generation pet-data) (get min-generation requirements))
            (var-get evolution-enabled)
            (not (get is-staked pet-data))
          ))
        (ok false)
      )
    ERR_NOT_FOUND
  )
)

;; ============================================
;; Public Functions - Pet Creation (Genesis)
;; ============================================

(define-public (mint-genesis-pet)
  (let (
    (pet-id (var-get next-pet-id))
    (seed (generate-random-seed pet-id u0))
  )
    ;; Create pet record
    (map-set pets
      {pet-id: pet-id}
      {
        owner: tx-sender,
        generation: u0,
        parent1: none,
        parent2: none,
        birth-block: stacks-block-height,
        last-bred-block: u0,
        evolution-stage: u0,
        experience: u0,
        is-staked: false,
        stake-start-block: u0
      }
    )
    
    ;; Generate random genome for genesis pet
    (map-set pet-genome
      {pet-id: pet-id}
      {
        primary-trait: (+ (mod seed u20) u1),
        secondary-trait: (+ (mod (/ seed u7) u20) u1),
        tertiary-trait: (+ (mod (/ seed u13) u20) u1),
        mutation-count: u0,
        trait-rarity: RARITY_COMMON
      }
    )
    
    ;; Generate base stats
    (let (
      (base-stats {
        strength: (+ (mod seed u10) u5),
        intelligence: (+ (mod (/ seed u7) u10) u5),
        agility: (+ (mod (/ seed u11) u10) u5),
        vitality: (+ (mod (/ seed u13) u10) u5),
        charisma: (+ (mod (/ seed u17) u10) u5),
        total-power: u0
      })
    )
      (map-set pet-stats
        {pet-id: pet-id}
        (merge base-stats {total-power: (calculate-total-power base-stats)})
      )
    )
    
    ;; Initialize lineage
    (map-set pet-lineage
      {pet-id: pet-id}
      {
        lineage-score: u0,
        generation-bonus: u0
      }
    )
    
    ;; Update ownership
    (map-set owner-pet-count 
      {owner: tx-sender} 
      (+ (get-owner-pet-count tx-sender) u1))
    
    ;; Update counters
    (var-set next-pet-id (+ pet-id u1))
    (var-set total-pets-minted (+ (var-get total-pets-minted) u1))
    
    (ok pet-id)
  )
)

;; ============================================
;; Public Functions - Breeding System
;; ============================================

(define-public (breed-pets (parent1-id uint) (parent2-id uint))
  (let (
    (parent1 (unwrap! (map-get? pets {pet-id: parent1-id}) ERR_NOT_FOUND))
    (parent2 (unwrap! (map-get? pets {pet-id: parent2-id}) ERR_NOT_FOUND))
    (genome1 (unwrap! (map-get? pet-genome {pet-id: parent1-id}) ERR_NOT_FOUND))
    (genome2 (unwrap! (map-get? pet-genome {pet-id: parent2-id}) ERR_NOT_FOUND))
    (stats1 (unwrap! (map-get? pet-stats {pet-id: parent1-id}) ERR_NOT_FOUND))
    (stats2 (unwrap! (map-get? pet-stats {pet-id: parent2-id}) ERR_NOT_FOUND))
    (offspring-id (var-get next-pet-id))
    (seed (generate-random-seed parent1-id parent2-id))
    (new-generation (+ u1 (if (> (get generation parent1) (get generation parent2))
                              (get generation parent1)
                              (get generation parent2))))
  )
    ;; Validation checks
    (asserts! (is-pet-owner parent1-id tx-sender) ERR_UNAUTHORIZED)
    (asserts! (is-pet-owner parent2-id tx-sender) ERR_UNAUTHORIZED)
    (asserts! (can-breed parent1-id) ERR_COOLDOWN_ACTIVE)
    (asserts! (can-breed parent2-id) ERR_COOLDOWN_ACTIVE)
    (asserts! (not (is-eq parent1-id parent2-id)) ERR_INVALID_PARAMS)
    (asserts! (<= new-generation MAX_GENERATION) ERR_MAX_GENERATION)
    
    ;; Pay breeding fee
    (try! (stx-transfer? (get-breeding-cost new-generation) tx-sender (var-get protocol-treasury)))
    
    ;; Calculate offspring genome
    (let (
      (offspring-primary (calculate-offspring-trait (get primary-trait genome1) (get primary-trait genome2) seed))
      (offspring-secondary (calculate-offspring-trait (get secondary-trait genome1) (get secondary-trait genome2) (+ seed u17)))
      (offspring-tertiary (calculate-offspring-trait (get tertiary-trait genome1) (get tertiary-trait genome2) (+ seed u31)))
      (mutation-count (+ (get mutation-count genome1) (get mutation-count genome2) 
                        (if (< (mod seed u100) MUTATION_CHANCE) u1 u0)))
      (offspring-rarity (calculate-trait-rarity offspring-primary mutation-count))
    )
      ;; Create offspring
      (map-set pets
        {pet-id: offspring-id}
        {
          owner: tx-sender,
          generation: new-generation,
          parent1: (some parent1-id),
          parent2: (some parent2-id),
          birth-block: stacks-block-height,
          last-bred-block: u0,
          evolution-stage: u0,
          experience: u0,
          is-staked: false,
          stake-start-block: u0
        }
      )
      
      (map-set pet-genome
        {pet-id: offspring-id}
        {
          primary-trait: offspring-primary,
          secondary-trait: offspring-secondary,
          tertiary-trait: offspring-tertiary,
          mutation-count: mutation-count,
          trait-rarity: offspring-rarity
        }
      )
      
      ;; Calculate and set offspring stats
      (let (
        (offspring-stats (calculate-offspring-stats stats1 stats2 offspring-rarity seed))
      )
        (map-set pet-stats
          {pet-id: offspring-id}
          (merge offspring-stats {total-power: (calculate-total-power offspring-stats)})
        )
      )
      
      ;; Update lineage
      (map-set pet-lineage
        {pet-id: offspring-id}
        {
          lineage-score: (+ (default-to u0 (get lineage-score (map-get? pet-lineage {pet-id: parent1-id})))
                           (default-to u0 (get lineage-score (map-get? pet-lineage {pet-id: parent2-id})))
                           u1),
          generation-bonus: new-generation
        }
      )
      
      ;; Update parent cooldowns
      (map-set pets
        {pet-id: parent1-id}
        (merge parent1 {last-bred-block: stacks-block-height})
      )
      (map-set pets
        {pet-id: parent2-id}
        (merge parent2 {last-bred-block: stacks-block-height})
      )
      
      ;; Update ownership
      (map-set owner-pet-count 
        {owner: tx-sender} 
        (+ (get-owner-pet-count tx-sender) u1))
      
      ;; Record breeding history
      (map-set breeding-history
        {breeding-id: (var-get total-breedings)}
        {
          parent1: parent1-id,
          parent2: parent2-id,
          offspring: offspring-id,
          breeding-block: stacks-block-height
        }
      )
      
      ;; Update counters
      (var-set next-pet-id (+ offspring-id u1))
      (var-set total-pets-minted (+ (var-get total-pets-minted) u1))
      (var-set total-breedings (+ (var-get total-breedings) u1))
      
      (ok offspring-id)
    )
  )
)

;; ============================================
;; Public Functions - Evolution System
;; ============================================

(define-public (evolve-pet (pet-id uint))
  (let (
    (pet-data (unwrap! (map-get? pets {pet-id: pet-id}) ERR_NOT_FOUND))
    (genome (unwrap! (map-get? pet-genome {pet-id: pet-id}) ERR_NOT_FOUND))
    (stats (unwrap! (map-get? pet-stats {pet-id: pet-id}) ERR_NOT_FOUND))
    (current-stage (get evolution-stage pet-data))
    (next-stage (+ current-stage u1))
    (requirements (unwrap! (map-get? evolution-requirements {stage: next-stage}) ERR_NOT_EVOLVED))
    (evolution-cost (unwrap! (get-evolution-cost pet-id) ERR_NOT_FOUND))
  )
    ;; Validation
    (asserts! (is-pet-owner pet-id tx-sender) ERR_UNAUTHORIZED)
    (asserts! (var-get evolution-enabled) ERR_EVOLUTION_LOCKED)
    (asserts! (not (get is-staked pet-data)) ERR_ALREADY_STAKED)
    (asserts! (>= (get experience pet-data) (get min-experience requirements)) ERR_INSUFFICIENT_XP)
    (asserts! (>= (get generation pet-data) (get min-generation requirements)) ERR_INVALID_PARAMS)
    
    ;; Pay evolution cost
    (try! (stx-transfer? evolution-cost tx-sender (var-get protocol-treasury)))
    
    ;; Apply evolution boost to stats
    (let (
      (evolution-multiplier (+ u10 (* next-stage u5)))
      (boosted-stats {
        strength: (+ (get strength stats) (/ (* (get strength stats) evolution-multiplier) u100)),
        intelligence: (+ (get intelligence stats) (/ (* (get intelligence stats) evolution-multiplier) u100)),
        agility: (+ (get agility stats) (/ (* (get agility stats) evolution-multiplier) u100)),
        vitality: (+ (get vitality stats) (/ (* (get vitality stats) evolution-multiplier) u100)),
        charisma: (+ (get charisma stats) (/ (* (get charisma stats) evolution-multiplier) u100)),
        total-power: u0
      })
    )
      (map-set pet-stats
        {pet-id: pet-id}
        (merge boosted-stats {total-power: (calculate-total-power boosted-stats)})
      )
    )
    
    ;; Update pet evolution stage
    (map-set pets
      {pet-id: pet-id}
      (merge pet-data {evolution-stage: next-stage})
    )
    
    ;; Enhance genome
    (map-set pet-genome
      {pet-id: pet-id}
      (merge genome {
        trait-rarity: (+ (get trait-rarity genome) u1),
        mutation-count: (+ (get mutation-count genome) u1)
      })
    )
    
    (var-set total-evolutions (+ (var-get total-evolutions) u1))
    (ok next-stage)
  )
)

;; ============================================
;; Public Functions - Staking System
;; ============================================

(define-public (stake-pet (pet-id uint))
  (let (
    (pet-data (unwrap! (map-get? pets {pet-id: pet-id}) ERR_NOT_FOUND))
    (stats (unwrap! (map-get? pet-stats {pet-id: pet-id}) ERR_NOT_FOUND))
  )
    (asserts! (is-pet-owner pet-id tx-sender) ERR_UNAUTHORIZED)
    (asserts! (not (get is-staked pet-data)) ERR_ALREADY_STAKED)
    
    ;; Calculate boost multiplier based on pet power
    (let (
      (power (get total-power stats))
      (multiplier (+ u1 (/ power u100)))
    )
      (map-set pets
        {pet-id: pet-id}
        (merge pet-data {
          is-staked: true,
          stake-start-block: stacks-block-height
        })
      )
      
      (map-set staking-rewards
        {pet-id: pet-id}
        {
          accumulated-rewards: u0,
          last-claim-block: stacks-block-height,
          boost-multiplier: multiplier
        }
      )
      
      (ok true)
    )
  )
)

(define-public (unstake-pet (pet-id uint))
  (let (
    (pet-data (unwrap! (map-get? pets {pet-id: pet-id}) ERR_NOT_FOUND))
    (rewards (unwrap! (calculate-staking-rewards pet-id) ERR_NOT_FOUND))
  )
    (asserts! (is-pet-owner pet-id tx-sender) ERR_UNAUTHORIZED)
    (asserts! (get is-staked pet-data) ERR_NOT_STAKED)
    
    ;; Pay out accumulated rewards
    (if (> rewards u0)
      (try! (as-contract (stx-transfer? rewards tx-sender (get owner pet-data))))
      true
    )
    
    ;; Calculate experience gained from staking
    (let (
      (blocks-staked (- stacks-block-height (get stake-start-block pet-data)))
      (xp-gained (/ blocks-staked u10))
    )
      (map-set pets
        {pet-id: pet-id}
        (merge pet-data {
          is-staked: false,
          stake-start-block: u0,
          experience: (+ (get experience pet-data) xp-gained)
        })
      )
      
      (ok rewards)
    )
  )
)

(define-public (claim-staking-rewards (pet-id uint))
  (let (
    (pet-data (unwrap! (map-get? pets {pet-id: pet-id}) ERR_NOT_FOUND))
    (reward-data (unwrap! (map-get? staking-rewards {pet-id: pet-id}) ERR_NOT_FOUND))
    (rewards (unwrap! (calculate-staking-rewards pet-id) ERR_NOT_FOUND))
  )
    (asserts! (is-pet-owner pet-id tx-sender) ERR_UNAUTHORIZED)
    (asserts! (get is-staked pet-data) ERR_NOT_STAKED)
    (asserts! (> rewards u0) ERR_INSUFFICIENT_BALANCE)
    
    ;; Transfer rewards
    (try! (as-contract (stx-transfer? rewards tx-sender (get owner pet-data))))
    
    ;; Update reward tracking
    (map-set staking-rewards
      {pet-id: pet-id}
      (merge reward-data {
        accumulated-rewards: u0,
        last-claim-block: stacks-block-height
      })
    )
    
    (ok rewards)
  )
)

;; ============================================
;; Public Functions - Pet Training & XP
;; ============================================

(define-public (train-pet (pet-id uint) (training-type (string-ascii 20)))
  (let (
    (pet-data (unwrap! (map-get? pets {pet-id: pet-id}) ERR_NOT_FOUND))
    (stats (unwrap! (map-get? pet-stats {pet-id: pet-id}) ERR_NOT_FOUND))
    (training-cost u100000) ;; 0.1 STX
    (xp-gain u10)
  )
    (asserts! (is-pet-owner pet-id tx-sender) ERR_UNAUTHORIZED)
    (asserts! (not (get is-staked pet-data)) ERR_ALREADY_STAKED)
    
    ;; Pay training cost
    (try! (stx-transfer? training-cost tx-sender (var-get protocol-treasury)))
    
    ;; Add experience
    (map-set pets
      {pet-id: pet-id}
      (merge pet-data {experience: (+ (get experience pet-data) xp-gain)})
    )
    
    ;; Improve specific stat based on training type
    (let (
      (updated-stats 
        (if (is-eq training-type "strength")
          (merge stats {strength: (+ (get strength stats) u1)})
        (if (is-eq training-type "intelligence")
          (merge stats {intelligence: (+ (get intelligence stats) u1)})
        (if (is-eq training-type "agility")
          (merge stats {agility: (+ (get agility stats) u1)})
        (if (is-eq training-type "vitality")
          (merge stats {vitality: (+ (get vitality stats) u1)})
        (if (is-eq training-type "charisma")
          (merge stats {charisma: (+ (get charisma stats) u1)})
          stats
        ))))))
    )
      (map-set pet-stats
        {pet-id: pet-id}
        (merge updated-stats {total-power: (calculate-total-power updated-stats)})
      )
      (ok xp-gain)
    )
  )
)

;; ============================================
;; Public Functions - Marketplace
;; ============================================

(define-public (list-pet-for-sale (pet-id uint) (price uint))
  (let (
    (pet-data (unwrap! (map-get? pets {pet-id: pet-id}) ERR_NOT_FOUND))
  )
    (asserts! (is-pet-owner pet-id tx-sender) ERR_UNAUTHORIZED)
    (asserts! (not (get is-staked pet-data)) ERR_ALREADY_STAKED)
    (asserts! (> price u0) ERR_INVALID_PARAMS)
    
    (map-set trait-market-listings
      {pet-id: pet-id}
      {
        price: price,
        seller: tx-sender,
        listed-block: stacks-block-height,
        is-active: true
      }
    )
    (ok true)
  )
)

(define-public (cancel-listing (pet-id uint))
  (let (
    (listing (unwrap! (map-get? trait-market-listings {pet-id: pet-id}) ERR_NOT_FOUND))
  )
    (asserts! (is-eq (get seller listing) tx-sender) ERR_UNAUTHORIZED)
    (asserts! (get is-active listing) ERR_INVALID_PARAMS)
    
    (map-set trait-market-listings
      {pet-id: pet-id}
      (merge listing {is-active: false})
    )
    (ok true)
  )
)

(define-public (buy-pet (pet-id uint))
  (let (
    (listing (unwrap! (map-get? trait-market-listings {pet-id: pet-id}) ERR_NOT_FOUND))
    (pet-data (unwrap! (map-get? pets {pet-id: pet-id}) ERR_NOT_FOUND))
    (price (get price listing))
    (seller (get seller listing))
    (marketplace-fee (/ (* price u2) u100)) ;; 2% fee
    (seller-amount (- price marketplace-fee))
  )
    (asserts! (get is-active listing) ERR_INVALID_PARAMS)
    (asserts! (not (is-eq tx-sender seller)) ERR_INVALID_PARAMS)
    
    ;; Transfer payment
    (try! (stx-transfer? seller-amount tx-sender seller))
    (try! (stx-transfer? marketplace-fee tx-sender (var-get protocol-treasury)))
    
    ;; Transfer ownership
    (map-set pets
      {pet-id: pet-id}
      (merge pet-data {owner: tx-sender})
    )
    
    ;; Update ownership tracking
    (map-set owner-pet-count 
      {owner: seller} 
      (- (get-owner-pet-count seller) u1))
    (map-set owner-pet-count 
      {owner: tx-sender} 
      (+ (get-owner-pet-count tx-sender) u1))
    
    ;; Deactivate listing
    (map-set trait-market-listings
      {pet-id: pet-id}
      (merge listing {is-active: false})
    )
    
    (ok true)
  )
)

;; ============================================
;; Public Functions - Breeding Offers
;; ============================================

(define-public (create-breeding-offer (pet-id uint) (stud-fee uint) (max-breedings uint))
  (let (
    (pet-data (unwrap! (map-get? pets {pet-id: pet-id}) ERR_NOT_FOUND))
  )
    (asserts! (is-pet-owner pet-id tx-sender) ERR_UNAUTHORIZED)
    (asserts! (can-breed pet-id) ERR_COOLDOWN_ACTIVE)
    (asserts! (> max-breedings u0) ERR_INVALID_PARAMS)
    
    (map-set breeding-offers
      {pet-id: pet-id}
      {
        stud-fee: stud-fee,
        available: true,
        max-breedings: max-breedings,
        completed-breedings: u0
      }
    )
    (ok true)
  )
)

(define-public (accept-breeding-offer (stud-id uint) (mate-id uint))
  (let (
    (offer (unwrap! (map-get? breeding-offers {pet-id: stud-id}) ERR_NOT_FOUND))
    (stud-data (unwrap! (map-get? pets {pet-id: stud-id}) ERR_NOT_FOUND))
    (mate-data (unwrap! (map-get? pets {pet-id: mate-id}) ERR_NOT_FOUND))
    (stud-owner (get owner stud-data))
    (mate-owner (get owner mate-data))
  )
    (asserts! (get available offer) ERR_INVALID_PARAMS)
    (asserts! (< (get completed-breedings offer) (get max-breedings offer)) ERR_INVALID_PARAMS)
    (asserts! (is-pet-owner mate-id tx-sender) ERR_UNAUTHORIZED)
    (asserts! (not (is-eq stud-owner mate-owner)) ERR_INVALID_PARAMS)
    (asserts! (can-breed stud-id) ERR_COOLDOWN_ACTIVE)
    (asserts! (can-breed mate-id) ERR_COOLDOWN_ACTIVE)
    
    ;; Pay stud fee to stud owner
    (try! (stx-transfer? (get stud-fee offer) tx-sender stud-owner))
    
    ;; Perform breeding
    (let (
      (parent1 (unwrap! (map-get? pets {pet-id: stud-id}) ERR_NOT_FOUND))
      (parent2 (unwrap! (map-get? pets {pet-id: mate-id}) ERR_NOT_FOUND))
      (genome1 (unwrap! (map-get? pet-genome {pet-id: stud-id}) ERR_NOT_FOUND))
      (genome2 (unwrap! (map-get? pet-genome {pet-id: mate-id}) ERR_NOT_FOUND))
      (stats1 (unwrap! (map-get? pet-stats {pet-id: stud-id}) ERR_NOT_FOUND))
      (stats2 (unwrap! (map-get? pet-stats {pet-id: mate-id}) ERR_NOT_FOUND))
      (offspring-id (var-get next-pet-id))
      (seed (generate-random-seed stud-id mate-id))
      (new-generation (+ u1 (if (> (get generation parent1) (get generation parent2))
                                (get generation parent1)
                                (get generation parent2))))
    )
      (asserts! (<= new-generation MAX_GENERATION) ERR_MAX_GENERATION)
      
      ;; Pay breeding fee
      (try! (stx-transfer? (get-breeding-cost new-generation) tx-sender (var-get protocol-treasury)))
      
      ;; Calculate offspring genome
      (let (
        (offspring-primary (calculate-offspring-trait (get primary-trait genome1) (get primary-trait genome2) seed))
        (offspring-secondary (calculate-offspring-trait (get secondary-trait genome1) (get secondary-trait genome2) (+ seed u17)))
        (offspring-tertiary (calculate-offspring-trait (get tertiary-trait genome1) (get tertiary-trait genome2) (+ seed u31)))
        (mutation-count (+ (get mutation-count genome1) (get mutation-count genome2) 
                          (if (< (mod seed u100) MUTATION_CHANCE) u1 u0)))
        (offspring-rarity (calculate-trait-rarity offspring-primary mutation-count))
      )
        ;; Create offspring
        (map-set pets
          {pet-id: offspring-id}
          {
            owner: mate-owner,
            generation: new-generation,
            parent1: (some stud-id),
            parent2: (some mate-id),
            birth-block: stacks-block-height,
            last-bred-block: u0,
            evolution-stage: u0,
            experience: u0,
            is-staked: false,
            stake-start-block: u0
          }
        )
        
        (map-set pet-genome
          {pet-id: offspring-id}
          {
            primary-trait: offspring-primary,
            secondary-trait: offspring-secondary,
            tertiary-trait: offspring-tertiary,
            mutation-count: mutation-count,
            trait-rarity: offspring-rarity
          }
        )
        
        ;; Calculate and set offspring stats
        (let (
          (offspring-stats (calculate-offspring-stats stats1 stats2 offspring-rarity seed))
        )
          (map-set pet-stats
            {pet-id: offspring-id}
            (merge offspring-stats {total-power: (calculate-total-power offspring-stats)})
          )
        )
        
        ;; Update lineage
        (map-set pet-lineage
          {pet-id: offspring-id}
          {
            lineage-score: (+ (default-to u0 (get lineage-score (map-get? pet-lineage {pet-id: stud-id})))
                             (default-to u0 (get lineage-score (map-get? pet-lineage {pet-id: mate-id})))
                             u1),
            generation-bonus: new-generation
          }
        )
        
        ;; Update parent cooldowns
        (map-set pets
          {pet-id: stud-id}
          (merge parent1 {last-bred-block: stacks-block-height})
        )
        (map-set pets
          {pet-id: mate-id}
          (merge parent2 {last-bred-block: stacks-block-height})
        )
        
        ;; Update ownership
        (map-set owner-pet-count 
          {owner: mate-owner} 
          (+ (get-owner-pet-count mate-owner) u1))
        
        ;; Record breeding history
        (map-set breeding-history
          {breeding-id: (var-get total-breedings)}
          {
            parent1: stud-id,
            parent2: mate-id,
            offspring: offspring-id,
            breeding-block: stacks-block-height
          }
        )
        
        ;; Update breeding offer
        (map-set breeding-offers
          {pet-id: stud-id}
          (merge offer {
            completed-breedings: (+ (get completed-breedings offer) u1),
            available: (< (+ (get completed-breedings offer) u1) (get max-breedings offer))
          })
        )
        
        ;; Update counters
        (var-set next-pet-id (+ offspring-id u1))
        (var-set total-pets-minted (+ (var-get total-pets-minted) u1))
        (var-set total-breedings (+ (var-get total-breedings) u1))
        
        (ok offspring-id)
      )
    )
  )
)

(define-public (cancel-breeding-offer (pet-id uint))
  (let (
    (offer (unwrap! (map-get? breeding-offers {pet-id: pet-id}) ERR_NOT_FOUND))
    (pet-data (unwrap! (map-get? pets {pet-id: pet-id}) ERR_NOT_FOUND))
  )
    (asserts! (is-pet-owner pet-id tx-sender) ERR_UNAUTHORIZED)
    
    (map-set breeding-offers
      {pet-id: pet-id}
      (merge offer {available: false})
    )
    (ok true)
  )
)

;; ============================================
;; Public Functions - Pet Transfer
;; ============================================

(define-public (transfer-pet (pet-id uint) (recipient principal))
  (let (
    (pet-data (unwrap! (map-get? pets {pet-id: pet-id}) ERR_NOT_FOUND))
  )
    (asserts! (is-pet-owner pet-id tx-sender) ERR_UNAUTHORIZED)
    (asserts! (not (is-eq tx-sender recipient)) ERR_INVALID_PARAMS)
    (asserts! (not (get is-staked pet-data)) ERR_ALREADY_STAKED)
    
    ;; Update pet owner
    (map-set pets
      {pet-id: pet-id}
      (merge pet-data {owner: recipient})
    )
    
    ;; Update ownership tracking
    (map-set owner-pet-count 
      {owner: tx-sender} 
      (- (get-owner-pet-count tx-sender) u1))
    (map-set owner-pet-count 
      {owner: recipient} 
      (+ (get-owner-pet-count recipient) u1))
    
    (ok true)
  )
)

;; ============================================
;; Admin Functions - Evolution Configuration
;; ============================================

(define-public (set-evolution-requirement 
  (stage uint) 
  (min-xp uint) 
  (min-gen uint) 
  (req-rarity uint) 
  (cost uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    
    (map-set evolution-requirements
      {stage: stage}
      {
        min-experience: min-xp,
        min-generation: min-gen,
        required-trait-rarity: req-rarity,
        evolution-cost: cost
      }
    )
    (ok true)
  )
)

(define-public (toggle-evolution (enabled bool))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (var-set evolution-enabled enabled)
    (ok true)
  )
)

;; ============================================
;; Admin Functions - Fee Management
;; ============================================

(define-public (set-breeding-fee (new-fee uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (asserts! (> new-fee u0) ERR_INVALID_PARAMS)
    (var-set breeding-fee new-fee)
    (ok true)
  )
)

(define-public (set-protocol-treasury (new-treasury principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (var-set protocol-treasury new-treasury)
    (ok true)
  )
)

(define-public (withdraw-treasury (amount uint) (recipient principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (as-contract (stx-transfer? amount tx-sender recipient))
  )
)

;; ============================================
;; Initialization - Set Default Evolution Requirements
;; ============================================

(map-set evolution-requirements {stage: u1}
  {min-experience: u100, min-generation: u0, required-trait-rarity: RARITY_COMMON, evolution-cost: u2000000})

(map-set evolution-requirements {stage: u2}
  {min-experience: u300, min-generation: u1, required-trait-rarity: RARITY_UNCOMMON, evolution-cost: u5000000})

(map-set evolution-requirements {stage: u3}
  {min-experience: u700, min-generation: u2, required-trait-rarity: RARITY_RARE, evolution-cost: u10000000})

(map-set evolution-requirements {stage: u4}
  {min-experience: u1500, min-generation: u3, required-trait-rarity: RARITY_EPIC, evolution-cost: u20000000})

(map-set evolution-requirements {stage: u5}
  {min-experience: u3000, min-generation: u5, required-trait-rarity: RARITY_LEGENDARY, evolution-cost: u50000000})