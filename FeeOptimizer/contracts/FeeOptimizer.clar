;; FeeOptimizer - Transaction Fee Optimization Smart Contract
;; A decentralized fee oracle and optimization service for the Stacks blockchain

;; Constants
(define-constant admin tx-sender)
(define-constant err-admin-only (err u200))
(define-constant err-invalid-fee (err u201))
(define-constant err-invalid-network-load (err u202))
(define-constant err-not-authorized (err u203))
(define-constant err-already-exists (err u204))
(define-constant err-does-not-exist (err u205))

;; Data Variables
(define-data-var minimum-fee uint u1000) ;; Minimum fee in microSTX
(define-data-var network-multiplier uint u150) ;; 1.5x multiplier (150%)
(define-data-var reporter-count uint u0)

;; Data Maps
(define-map fee-data
  { height: uint }
  {
    economy: uint,
    standard: uint,
    priority: uint,
    network-load: uint,
    recorded-at: uint
  }
)

(define-map reporters
  { reporter: principal }
  { is-active: bool, total-reports: uint }
)

(define-map account-settings
  { account: principal }
  {
    fee-limit: uint,
    auto-mode: bool,
    default-speed: (string-ascii 10)
  }
)

(define-map pending-transactions
  { transaction-id: (buff 32) }
  {
    owner: principal,
    recommended-fee: uint,
    speed: (string-ascii 10),
    created-at: uint,
    is-complete: bool
  }
)

;; Read-only functions

(define-read-only (get-latest-fees)
  (let ((height stacks-block-height))
    (default-to
      {
        economy: (var-get minimum-fee),
        standard: (* (var-get minimum-fee) u2),
        priority: (* (var-get minimum-fee) u3),
        network-load: u50,
        recorded-at: u0
      }
      (map-get? fee-data { height: height })
    )
  )
)

(define-read-only (get-recommended-fee (speed (string-ascii 10)))
  (let ((fees (get-latest-fees)))
    (if (is-eq speed "economy")
      (ok (get economy fees))
      (if (is-eq speed "standard")
        (ok (get standard fees))
        (if (is-eq speed "priority")
          (ok (get priority fees))
          (ok (get standard fees))
        )
      )
    )
  )
)

(define-read-only (get-account-settings (account principal))
  (default-to
    {
      fee-limit: u10000000,
      auto-mode: false,
      default-speed: "standard"
    }
    (map-get? account-settings { account: account })
  )
)

(define-read-only (calculate-cost (speed (string-ascii 10)) (units uint))
  (let ((fee (unwrap! (get-recommended-fee speed) (err u0))))
    (ok (* fee units))
  )
)

(define-read-only (get-network-load)
  (ok (get network-load (get-latest-fees)))
)

(define-read-only (check-reporter (address principal))
  (match (map-get? reporters { reporter: address })
    reporter-info (ok (get is-active reporter-info))
    (ok false)
  )
)

;; Public functions

(define-public (join-as-reporter)
  (let ((existing (map-get? reporters { reporter: tx-sender })))
    (asserts! (is-none existing) err-already-exists)
    (map-set reporters
      { reporter: tx-sender }
      { is-active: true, total-reports: u0 }
    )
    (var-set reporter-count (+ (var-get reporter-count) u1))
    (ok true)
  )
)

(define-public (report-fees 
    (economy-fee uint) 
    (standard-fee uint) 
    (priority-fee uint) 
    (load uint))
  (let ((reporter-info (unwrap! (map-get? reporters { reporter: tx-sender }) err-not-authorized)))
    (asserts! (get is-active reporter-info) err-not-authorized)
    (asserts! (and (> economy-fee u0) (> standard-fee economy-fee) (> priority-fee standard-fee)) err-invalid-fee)
    (asserts! (<= load u100) err-invalid-network-load)
    
    (map-set fee-data
      { height: stacks-block-height }
      {
        economy: economy-fee,
        standard: standard-fee,
        priority: priority-fee,
        network-load: load,
        recorded-at: stacks-block-height
      }
    )
    
    (map-set reporters
      { reporter: tx-sender }
      { 
        is-active: true, 
        total-reports: (+ (get total-reports reporter-info) u1)
      }
    )
    (ok true)
  )
)

(define-public (configure-account 
    (limit uint) 
    (auto bool) 
    (speed (string-ascii 10)))
  (begin
    (map-set account-settings
      { account: tx-sender }
      {
        fee-limit: limit,
        auto-mode: auto,
        default-speed: speed
      }
    )
    (ok true)
  )
)

(define-public (add-to-queue 
    (transaction-id (buff 32)) 
    (speed (string-ascii 10)))
  (let ((recommended (unwrap! (get-recommended-fee speed) err-invalid-fee)))
    (map-set pending-transactions
      { transaction-id: transaction-id }
      {
        owner: tx-sender,
        recommended-fee: recommended,
        speed: speed,
        created-at: stacks-block-height,
        is-complete: false
      }
    )
    (ok recommended)
  )
)

(define-public (complete-transaction (transaction-id (buff 32)))
  (let ((tx-info (unwrap! (map-get? pending-transactions { transaction-id: transaction-id }) err-does-not-exist)))
    (asserts! (is-eq (get owner tx-info) tx-sender) err-not-authorized)
    (map-set pending-transactions
      { transaction-id: transaction-id }
      (merge tx-info { is-complete: true })
    )
    (ok true)
  )
)

;; Admin functions

(define-public (set-minimum-fee (new-minimum uint))
  (begin
    (asserts! (is-eq tx-sender admin) err-admin-only)
    (asserts! (> new-minimum u0) err-invalid-fee)
    (var-set minimum-fee new-minimum)
    (ok true)
  )
)

(define-public (set-network-multiplier (new-multiplier uint))
  (begin
    (asserts! (is-eq tx-sender admin) err-admin-only)
    (asserts! (> new-multiplier u100) err-invalid-fee)
    (var-set network-multiplier new-multiplier)
    (ok true)
  )
)

(define-public (disable-reporter (reporter principal))
  (begin
    (asserts! (is-eq tx-sender admin) err-admin-only)
    (let ((reporter-info (unwrap! (map-get? reporters { reporter: reporter }) err-does-not-exist)))
      (map-set reporters
        { reporter: reporter }
        (merge reporter-info { is-active: false })
      )
      (ok true)
    )
  )
)