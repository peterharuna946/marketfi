;; MarketFi - Community Market Rewards System
;; A decentralized loyalty rewards platform for merchants and customers

;; ============================================================================
;; CONSTANTS AND ERROR CODES
;; ============================================================================

(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-insufficient-balance (err u103))
(define-constant err-invalid-amount (err u104))
(define-constant err-unauthorized (err u105))
(define-constant err-merchant-inactive (err u106))
(define-constant err-invalid-merchant (err u107))
(define-constant err-transfer-failed (err u108))
(define-constant err-invalid-recipient (err u109))
(define-constant err-self-transfer (err u110))

;; Token configuration constants
(define-constant token-name "MarketFi Loyalty Token")
(define-constant token-symbol "MFLT")
(define-constant token-decimals u6)
(define-constant max-supply u1000000000000) ;; 1 million tokens with 6 decimals

;; Default reward rates (in micro-tokens per STX spent)
(define-constant default-reward-rate u10000) ;; 1% reward rate
(define-constant min-purchase-amount u1000) ;; Minimum purchase for rewards
(define-constant max-daily-rewards u100000000) ;; Daily reward limit per user

;; ============================================================================
;; DATA VARIABLES
;; ============================================================================

(define-data-var total-supply uint u0)
(define-data-var contract-paused bool false)
(define-data-var base-reward-rate uint default-reward-rate)
(define-data-var total-users uint u0)
(define-data-var total-merchants uint u0)
(define-data-var total-transactions uint u0)

;; ============================================================================
;; DATA MAPS
;; ============================================================================

;; User profiles and balances
(define-map user-balances principal uint)
(define-map user-profiles 
  principal 
  {
    name: (string-ascii 50),
    email: (string-ascii 100),
    joined-at: uint,
    total-earned: uint,
    total-spent: uint,
    transaction-count: uint,
    is-active: bool
  })

;; Merchant information and settings  
(define-map merchant-profiles
  principal
  {
    name: (string-ascii 100),
    description: (string-ascii 500),
    category: (string-ascii 50),
    reward-rate: uint,
    total-rewards-given: uint,
    customer-count: uint,
    is-active: bool,
    joined-at: uint
  })

;; Daily rewards tracking to prevent abuse
(define-map daily-rewards
  {user: principal, date: uint}
  uint)

;; Transaction history for audit trail
(define-map transactions
  uint
  {
    user: principal,
    merchant: (optional principal),
    amount: uint,
    transaction-type: (string-ascii 30),
    timestamp: uint,
    block-height: uint
  })

;; Merchant authorization for earning tokens
(define-map merchant-authorizations
  {merchant: principal, user: principal}
  {authorized: bool, last-purchase: uint})

;; ============================================================================
;; PRIVATE HELPER FUNCTIONS
;; ============================================================================

(define-private (is-contract-owner)
  (is-eq tx-sender contract-owner))

(define-private (get-current-day)
  (/ stacks-block-height u144)) ;; Approximate blocks per day

(define-private (add-transaction (user principal) (merchant (optional principal)) (amount uint) (tx-type (string-ascii 30)))
  (let ((tx-id (+ (var-get total-transactions) u1)))
    (map-set transactions tx-id {
      user: user,
      merchant: merchant,
      amount: amount,
      transaction-type: tx-type,
      timestamp: stacks-block-height,
      block-height: stacks-block-height
    })
    (var-set total-transactions tx-id)
    tx-id))

(define-private (update-user-stats (user principal) (earned uint) (spent uint))
  (match (map-get? user-profiles user)
    current-profile
      (map-set user-profiles user (merge current-profile {
        total-earned: (+ (get total-earned current-profile) earned),
        total-spent: (+ (get total-spent current-profile) spent),
        transaction-count: (+ (get transaction-count current-profile) u1)
      }))
    false))

;; ============================================================================
;; READ-ONLY FUNCTIONS
;; ============================================================================

(define-read-only (get-token-info)
  {
    name: token-name,
    symbol: token-symbol,
    decimals: token-decimals,
    total-supply: (var-get total-supply),
    max-supply: max-supply
  })

(define-read-only (get-balance (user principal))
  (default-to u0 (map-get? user-balances user)))

(define-read-only (get-user-profile (user principal))
  (map-get? user-profiles user))

(define-read-only (get-merchant-profile (merchant principal))
  (map-get? merchant-profiles merchant))

(define-read-only (is-registered-user (user principal))
  (is-some (map-get? user-profiles user)))

(define-read-only (is-registered-merchant (merchant principal))
  (is-some (map-get? merchant-profiles merchant)))

(define-read-only (is-active-merchant (merchant principal))
  (match (map-get? merchant-profiles merchant)
    profile (get is-active profile)
    false))

(define-read-only (get-daily-rewards (user principal) (date uint))
  (default-to u0 (map-get? daily-rewards {user: user, date: date})))

(define-read-only (get-transaction (tx-id uint))
  (map-get? transactions tx-id))

(define-read-only (get-system-stats)
  {
    total-supply: (var-get total-supply),
    total-users: (var-get total-users),
    total-merchants: (var-get total-merchants),
    total-transactions: (var-get total-transactions),
    base-reward-rate: (var-get base-reward-rate),
    contract-paused: (var-get contract-paused)
  })

;; ============================================================================
;; PUBLIC FUNCTIONS - USER MANAGEMENT
;; ============================================================================

(define-public (register-user (name (string-ascii 50)) (email (string-ascii 100)))
  (begin
    (asserts! (not (var-get contract-paused)) (err u999))
    (asserts! (not (is-registered-user tx-sender)) err-already-exists)
    (asserts! (> (len name) u0) err-invalid-amount)
    
    (map-set user-profiles tx-sender {
      name: name,
      email: email,
      joined-at: stacks-block-height,
      total-earned: u0,
      total-spent: u0,
      transaction-count: u0,
      is-active: true
    })
    
    (map-set user-balances tx-sender u0)
    (var-set total-users (+ (var-get total-users) u1))
    
    (add-transaction tx-sender none u0 "registration")
    (ok true)))

(define-public (register-merchant 
  (name (string-ascii 100)) 
  (description (string-ascii 500)) 
  (category (string-ascii 50)))
  (begin
    (asserts! (not (var-get contract-paused)) (err u999))
    (asserts! (not (is-registered-merchant tx-sender)) err-already-exists)
    (asserts! (> (len name) u0) err-invalid-amount)
    
    (map-set merchant-profiles tx-sender {
      name: name,
      description: description,
      category: category,
      reward-rate: (var-get base-reward-rate),
      total-rewards-given: u0,
      customer-count: u0,
      is-active: true,
      joined-at: stacks-block-height
    })
    
    (var-set total-merchants (+ (var-get total-merchants) u1))
    (add-transaction tx-sender none u0 "merchant-reg")
    (ok true)))

;; ============================================================================
;; PUBLIC FUNCTIONS - TOKEN OPERATIONS
;; ============================================================================

(define-public (earn-tokens (user principal) (amount uint) (purchase-amount uint))
  (let (
    (current-balance (get-balance user))
    (current-day (get-current-day))
    (daily-earned (get-daily-rewards user current-day))
    (merchant-profile (unwrap! (map-get? merchant-profiles tx-sender) err-invalid-merchant))
  )
    (asserts! (not (var-get contract-paused)) (err u999))
    (asserts! (get is-active merchant-profile) err-merchant-inactive)
    (asserts! (is-registered-user user) err-not-found)
    (asserts! (> amount u0) err-invalid-amount)
    (asserts! (>= purchase-amount min-purchase-amount) err-invalid-amount)
    (asserts! (<= (+ daily-earned amount) max-daily-rewards) err-invalid-amount)
    (asserts! (<= (+ (var-get total-supply) amount) max-supply) err-invalid-amount)
    
    ;; Update balances
    (map-set user-balances user (+ current-balance amount))
    (var-set total-supply (+ (var-get total-supply) amount))
    
    ;; Update daily rewards tracking
    (map-set daily-rewards {user: user, date: current-day} (+ daily-earned amount))
    
    ;; Update merchant stats
    (map-set merchant-profiles tx-sender (merge merchant-profile {
      total-rewards-given: (+ (get total-rewards-given merchant-profile) amount)
    }))
    
    ;; Update user stats and record transaction
    (update-user-stats user amount u0)
    (add-transaction user (some tx-sender) amount "earn")
    
    (ok amount)))

(define-public (redeem-tokens (amount uint) (recipient principal))
  (let ((current-balance (get-balance tx-sender)))
    (asserts! (not (var-get contract-paused)) (err u999))
    (asserts! (is-registered-user tx-sender) err-not-found)
    (asserts! (> amount u0) err-invalid-amount)
    (asserts! (>= current-balance amount) err-insufficient-balance)
    (asserts! (not (is-eq tx-sender recipient)) err-self-transfer)
    
    ;; Update balances
    (map-set user-balances tx-sender (- current-balance amount))
    (var-set total-supply (- (var-get total-supply) amount))
    
    ;; Update user stats and record transaction
    (update-user-stats tx-sender u0 amount)
    (add-transaction tx-sender none amount "redeem")
    
    (ok amount)))

(define-public (transfer-tokens (recipient principal) (amount uint))
  (let (
    (sender-balance (get-balance tx-sender))
    (recipient-balance (get-balance recipient))
  )
    (asserts! (not (var-get contract-paused)) (err u999))
    (asserts! (is-registered-user tx-sender) err-not-found)
    (asserts! (is-registered-user recipient) err-invalid-recipient)
    (asserts! (not (is-eq tx-sender recipient)) err-self-transfer)
    (asserts! (> amount u0) err-invalid-amount)
    (asserts! (>= sender-balance amount) err-insufficient-balance)
    
    ;; Update balances
    (map-set user-balances tx-sender (- sender-balance amount))
    (map-set user-balances recipient (+ recipient-balance amount))
    
    ;; Record transactions for both parties
    (add-transaction tx-sender none amount "transfer-out")
    (add-transaction recipient none amount "transfer-in")
    
    (ok amount)))

;; ============================================================================
;; ADMIN FUNCTIONS
;; ============================================================================

(define-public (set-merchant-reward-rate (merchant principal) (rate uint))
  (let ((merchant-profile (unwrap! (map-get? merchant-profiles merchant) err-not-found)))
    (asserts! (is-contract-owner) err-owner-only)
    (asserts! (> rate u0) err-invalid-amount)
    
    (map-set merchant-profiles merchant (merge merchant-profile {reward-rate: rate}))
    (ok rate)))

(define-public (toggle-merchant-status (merchant principal))
  (let ((merchant-profile (unwrap! (map-get? merchant-profiles merchant) err-not-found)))
    (asserts! (is-contract-owner) err-owner-only)
    
    (map-set merchant-profiles merchant (merge merchant-profile {
      is-active: (not (get is-active merchant-profile))
    }))
    (ok (not (get is-active merchant-profile)))))

(define-public (set-base-reward-rate (rate uint))
  (begin
    (asserts! (is-contract-owner) err-owner-only)
    (asserts! (> rate u0) err-invalid-amount)
    (var-set base-reward-rate rate)
    (ok rate)))

(define-public (toggle-contract-pause)
  (begin
    (asserts! (is-contract-owner) err-owner-only)
    (var-set contract-paused (not (var-get contract-paused)))
    (ok (var-get contract-paused))))

(define-public (emergency-mint (recipient principal) (amount uint))
  (let ((recipient-balance (get-balance recipient)))
    (asserts! (is-contract-owner) err-owner-only)
    (asserts! (is-registered-user recipient) err-invalid-recipient)
    (asserts! (> amount u0) err-invalid-amount)
    (asserts! (<= (+ (var-get total-supply) amount) max-supply) err-invalid-amount)
    
    (map-set user-balances recipient (+ recipient-balance amount))
    (var-set total-supply (+ (var-get total-supply) amount))
    (add-transaction recipient none amount "emergency-mint")
    
    (ok amount)))

