
;; title: WaterScarcity
;; version: 1.0.0
;; summary: Synthetic assets smart contract providing water rights and desalination technology exposure
;; description: This contract allows users to mint, trade, and manage synthetic assets representing
;;              water rights and desalination technology investments. It provides exposure to water
;;              scarcity markets through tokenized assets backed by a reserve pool.

;; traits
;; (Note: SIP-010 trait not needed for this implementation)

;; token definitions
(define-fungible-token water-rights)
(define-fungible-token desalination-tech)

;; constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_OWNER_ONLY (err u100))
(define-constant ERR_NOT_TOKEN_OWNER (err u101))
(define-constant ERR_INSUFFICIENT_BALANCE (err u102))
(define-constant ERR_INSUFFICIENT_RESERVES (err u103))
(define-constant ERR_INVALID_AMOUNT (err u104))
(define-constant ERR_ASSET_NOT_FOUND (err u105))
(define-constant ERR_TRANSFER_FAILED (err u106))

;; Scaling factor for price calculations (6 decimals)
(define-constant SCALE_FACTOR u1000000)

;; data vars
(define-data-var water-rights-price uint u1000000) ;; 1.0 STX per token (scaled)
(define-data-var desalination-tech-price uint u2000000) ;; 2.0 STX per token (scaled)
(define-data-var total-reserves uint u0)
(define-data-var contract-enabled bool true)

;; data maps
(define-map asset-metadata
  { asset-type: (string-ascii 20) }
  {
    name: (string-ascii 50),
    symbol: (string-ascii 10),
    description: (string-ascii 200),
    total-supply: uint
  }
)

(define-map user-positions
  { user: principal, asset-type: (string-ascii 20) }
  { amount: uint, last-update-block: uint }
)

;; Initialize asset metadata
(map-set asset-metadata
  { asset-type: "water-rights" }
  {
    name: "Water Rights Token",
    symbol: "WATER",
    description: "Synthetic asset representing water rights exposure",
    total-supply: u0
  }
)

(map-set asset-metadata
  { asset-type: "desalination-tech" }
  {
    name: "Desalination Technology Token",
    symbol: "DESAL",
    description: "Synthetic asset representing desalination technology investments",
    total-supply: u0
  }
)

;; public functions

;; Mint water rights tokens
(define-public (mint-water-rights (amount uint))
  (let
    (
      (price (var-get water-rights-price))
      (cost (* amount price))
      (scaled-cost (/ cost SCALE_FACTOR))
    )
    (asserts! (var-get contract-enabled) (err u107))
    (asserts! (> amount u0) ERR_INVALID_AMOUNT)
    (asserts! (>= (stx-get-balance tx-sender) scaled-cost) ERR_INSUFFICIENT_BALANCE)

    ;; Transfer STX to contract as collateral
    (try! (stx-transfer? scaled-cost tx-sender (as-contract tx-sender)))

    ;; Mint tokens to user
    (try! (ft-mint? water-rights amount tx-sender))

    ;; Update reserves and user position
    (var-set total-reserves (+ (var-get total-reserves) scaled-cost))
    (update-user-position tx-sender "water-rights" amount true)

    ;; Update total supply in metadata
    (update-asset-supply "water-rights" amount true)

    (ok amount)
  )
)

;; Mint desalination technology tokens
(define-public (mint-desalination-tech (amount uint))
  (let
    (
      (price (var-get desalination-tech-price))
      (cost (* amount price))
      (scaled-cost (/ cost SCALE_FACTOR))
    )
    (asserts! (var-get contract-enabled) (err u107))
    (asserts! (> amount u0) ERR_INVALID_AMOUNT)
    (asserts! (>= (stx-get-balance tx-sender) scaled-cost) ERR_INSUFFICIENT_BALANCE)

    ;; Transfer STX to contract as collateral
    (try! (stx-transfer? scaled-cost tx-sender (as-contract tx-sender)))

    ;; Mint tokens to user
    (try! (ft-mint? desalination-tech amount tx-sender))

    ;; Update reserves and user position
    (var-set total-reserves (+ (var-get total-reserves) scaled-cost))
    (update-user-position tx-sender "desalination-tech" amount true)

    ;; Update total supply in metadata
    (update-asset-supply "desalination-tech" amount true)

    (ok amount)
  )
)

;; Burn water rights tokens and redeem STX
(define-public (redeem-water-rights (amount uint))
  (let
    (
      (price (var-get water-rights-price))
      (value (* amount price))
      (scaled-value (/ value SCALE_FACTOR))
      (user-balance (ft-get-balance water-rights tx-sender))
      (caller tx-sender)
    )
    (asserts! (var-get contract-enabled) (err u107))
    (asserts! (> amount u0) ERR_INVALID_AMOUNT)
    (asserts! (>= user-balance amount) ERR_INSUFFICIENT_BALANCE)
    (asserts! (>= (var-get total-reserves) scaled-value) ERR_INSUFFICIENT_RESERVES)

    ;; Burn tokens from user
    (try! (ft-burn? water-rights amount caller))

    ;; Transfer STX back to user
    (try! (as-contract (stx-transfer? scaled-value tx-sender caller)))

    ;; Update reserves and user position
    (var-set total-reserves (- (var-get total-reserves) scaled-value))
    (update-user-position caller "water-rights" amount false)

    ;; Update total supply in metadata
    (update-asset-supply "water-rights" amount false)

    (ok scaled-value)
  )
)

;; Burn desalination technology tokens and redeem STX
(define-public (redeem-desalination-tech (amount uint))
  (let
    (
      (price (var-get desalination-tech-price))
      (value (* amount price))
      (scaled-value (/ value SCALE_FACTOR))
      (user-balance (ft-get-balance desalination-tech tx-sender))
      (caller tx-sender)
    )
    (asserts! (var-get contract-enabled) (err u107))
    (asserts! (> amount u0) ERR_INVALID_AMOUNT)
    (asserts! (>= user-balance amount) ERR_INSUFFICIENT_BALANCE)
    (asserts! (>= (var-get total-reserves) scaled-value) ERR_INSUFFICIENT_RESERVES)

    ;; Burn tokens from user
    (try! (ft-burn? desalination-tech amount caller))

    ;; Transfer STX back to user
    (try! (as-contract (stx-transfer? scaled-value tx-sender caller)))

    ;; Update reserves and user position
    (var-set total-reserves (- (var-get total-reserves) scaled-value))
    (update-user-position caller "desalination-tech" amount false)

    ;; Update total supply in metadata
    (update-asset-supply "desalination-tech" amount false)

    (ok scaled-value)
  )
)

;; Transfer water rights tokens
(define-public (transfer-water-rights (amount uint) (sender principal) (recipient principal) (memo (optional (buff 34))))
  (begin
    (asserts! (is-eq tx-sender sender) ERR_NOT_TOKEN_OWNER)
    (ft-transfer? water-rights amount sender recipient)
  )
)

;; Transfer desalination technology tokens
(define-public (transfer-desalination-tech (amount uint) (sender principal) (recipient principal) (memo (optional (buff 34))))
  (begin
    (asserts! (is-eq tx-sender sender) ERR_NOT_TOKEN_OWNER)
    (ft-transfer? desalination-tech amount sender recipient)
  )
)

;; Admin functions (only contract owner)
(define-public (set-water-rights-price (new-price uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_OWNER_ONLY)
    (asserts! (> new-price u0) ERR_INVALID_AMOUNT)
    (var-set water-rights-price new-price)
    (ok true)
  )
)

(define-public (set-desalination-tech-price (new-price uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_OWNER_ONLY)
    (asserts! (> new-price u0) ERR_INVALID_AMOUNT)
    (var-set desalination-tech-price new-price)
    (ok true)
  )
)

(define-public (toggle-contract (enabled bool))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_OWNER_ONLY)
    (var-set contract-enabled enabled)
    (ok true)
  )
)

;; Emergency function to withdraw reserves (only owner)
(define-public (emergency-withdraw (amount uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_OWNER_ONLY)
    (asserts! (<= amount (var-get total-reserves)) ERR_INSUFFICIENT_RESERVES)
    (try! (as-contract (stx-transfer? amount tx-sender CONTRACT_OWNER)))
    (var-set total-reserves (- (var-get total-reserves) amount))
    (ok true)
  )
)

;; read only functions

;; Get token prices
(define-read-only (get-water-rights-price)
  (var-get water-rights-price)
)

(define-read-only (get-desalination-tech-price)
  (var-get desalination-tech-price)
)

;; Get token balances
(define-read-only (get-water-rights-balance (user principal))
  (ft-get-balance water-rights user)
)

(define-read-only (get-desalination-tech-balance (user principal))
  (ft-get-balance desalination-tech user)
)

;; Get total supplies
(define-read-only (get-water-rights-total-supply)
  (ft-get-supply water-rights)
)

(define-read-only (get-desalination-tech-total-supply)
  (ft-get-supply desalination-tech)
)

;; Get contract reserves
(define-read-only (get-total-reserves)
  (var-get total-reserves)
)

;; Get contract status
(define-read-only (get-contract-enabled)
  (var-get contract-enabled)
)

;; Get asset metadata
(define-read-only (get-asset-metadata (asset-type (string-ascii 20)))
  (map-get? asset-metadata { asset-type: asset-type })
)

;; Get user position
(define-read-only (get-user-position (user principal) (asset-type (string-ascii 20)))
  (map-get? user-positions { user: user, asset-type: asset-type })
)

;; Calculate mint cost
(define-read-only (calculate-mint-cost (asset-type (string-ascii 20)) (amount uint))
  (if (is-eq asset-type "water-rights")
    (/ (* amount (var-get water-rights-price)) SCALE_FACTOR)
    (if (is-eq asset-type "desalination-tech")
      (/ (* amount (var-get desalination-tech-price)) SCALE_FACTOR)
      u0
    )
  )
)

;; Calculate redeem value
(define-read-only (calculate-redeem-value (asset-type (string-ascii 20)) (amount uint))
  (if (is-eq asset-type "water-rights")
    (/ (* amount (var-get water-rights-price)) SCALE_FACTOR)
    (if (is-eq asset-type "desalination-tech")
      (/ (* amount (var-get desalination-tech-price)) SCALE_FACTOR)
      u0
    )
  )
)

;; private functions

;; Update user position tracking
(define-private (update-user-position (user principal) (asset-type (string-ascii 20)) (amount uint) (is-mint bool))
  (let
    (
      (current-position (default-to { amount: u0, last-update-block: u0 }
                        (map-get? user-positions { user: user, asset-type: asset-type })))
      (new-amount (if is-mint
                    (+ (get amount current-position) amount)
                    (- (get amount current-position) amount)))
    )
    (map-set user-positions
      { user: user, asset-type: asset-type }
      { amount: new-amount, last-update-block: block-height }
    )
    true
  )
)

;; Update asset total supply in metadata
(define-private (update-asset-supply (asset-type (string-ascii 20)) (amount uint) (is-mint bool))
  (let
    (
      (current-metadata (unwrap-panic (map-get? asset-metadata { asset-type: asset-type })))
      (new-supply (if is-mint
                    (+ (get total-supply current-metadata) amount)
                    (- (get total-supply current-metadata) amount)))
    )
    (map-set asset-metadata
      { asset-type: asset-type }
      (merge current-metadata { total-supply: new-supply })
    )
    true
  )
)
