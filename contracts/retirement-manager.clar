;; Retirement Manager Contract
;; Manages the retirement and burndown of carbon credits

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-not-found (err u201))
(define-constant err-insufficient-balance (err u202))
(define-constant err-invalid-amount (err u203))
(define-constant err-already-retired (err u204))
(define-constant err-not-authorized (err u205))
(define-constant err-invalid-reason (err u206))

;; Data Variables
(define-data-var retirement-nonce uint u0)
(define-data-var certificate-nonce uint u0)
(define-data-var total-retired-credits uint u0)

;; Data Maps
;; Retirement Records
(define-map retirements
  { retirement-id: uint }
  {
    owner: principal,
    project-id: uint,
    amount: uint,
    reason: (string-utf8 200),
    beneficiary: (string-utf8 100),
    retired-at: uint,
    certificate-id: uint
  }
)

;; Retirement Certificates
(define-map certificates
  { certificate-id: uint }
  {
    retirement-id: uint,
    holder: principal,
    amount: uint,
    project-name: (string-ascii 100),
    issued-at: uint,
    verification-hash: (buff 32)
  }
)

;; User Retirement Totals
(define-map user-retirement-totals
  { user: principal }
  { total-retired: uint, retirement-count: uint }
)

;; Project Retirement Totals
(define-map project-retirement-totals
  { project-id: uint }
  { total-retired: uint, retirement-count: uint }
)

;; User Balances (tracks available credits for retirement)
(define-map user-credit-balances
  { user: principal, project-id: uint }
  { balance: uint }
)

;; Retirement Approvers
(define-map approved-retirees
  { user: principal }
  { approved: bool, organization: (string-utf8 100) }
)

;; Annual Retirement Stats
(define-map annual-retirements
  { year: uint }
  { total-amount: uint, retirement-count: uint }
)

;; Read-only functions
(define-read-only (get-retirement (retirement-id uint))
  (map-get? retirements { retirement-id: retirement-id })
)

(define-read-only (get-certificate (certificate-id uint))
  (map-get? certificates { certificate-id: certificate-id })
)

(define-read-only (get-user-retirement-total (user principal))
  (default-to 
    { total-retired: u0, retirement-count: u0 }
    (map-get? user-retirement-totals { user: user })
  )
)

(define-read-only (get-project-retirement-total (project-id uint))
  (default-to 
    { total-retired: u0, retirement-count: u0 }
    (map-get? project-retirement-totals { project-id: project-id })
  )
)

(define-read-only (get-user-credit-balance (user principal) (project-id uint))
  (default-to 
    { balance: u0 }
    (map-get? user-credit-balances { user: user, project-id: project-id })
  )
)

(define-read-only (get-total-retired-credits)
  (var-get total-retired-credits)
)

(define-read-only (get-retirement-count)
  (var-get retirement-nonce)
)

(define-read-only (is-approved-retiree (user principal))
  (default-to 
    false
    (get approved (map-get? approved-retirees { user: user }))
  )
)

(define-read-only (get-annual-retirement-stats (year uint))
  (default-to 
    { total-amount: u0, retirement-count: u0 }
    (map-get? annual-retirements { year: year })
  )
)

;; Public functions
;; Add credits to user balance (simulating transfer from registry)
(define-public (add-credits (user principal) (project-id uint) (amount uint))
  (let
    (
      (current-balance (get balance (get-user-credit-balance user project-id)))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (> amount u0) err-invalid-amount)
    
    (map-set user-credit-balances
      { user: user, project-id: project-id }
      { balance: (+ current-balance amount) }
    )
    (ok true)
  )
)

;; Approve a user/organization for retirement
(define-public (approve-retiree (user principal) (organization (string-utf8 100)))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set approved-retirees
      { user: user }
      { approved: true, organization: organization }
    )
    (ok true)
  )
)

;; Retire carbon credits
(define-public (retire-credits
    (project-id uint)
    (amount uint)
    (reason (string-utf8 200))
    (beneficiary (string-utf8 100))
    (project-name (string-ascii 100))
  )
  (let
    (
      (user-balance (get balance (get-user-credit-balance tx-sender project-id)))
      (retirement-id (+ (var-get retirement-nonce) u1))
      (certificate-id (+ (var-get certificate-nonce) u1))
      (user-totals (get-user-retirement-total tx-sender))
      (project-totals (get-project-retirement-total project-id))
      (current-year (/ stacks-block-height u52560))
      (annual-stats (get-annual-retirement-stats current-year))
      (verification-hash (sha256 (concat (concat (unwrap-panic (to-consensus-buff? retirement-id)) (unwrap-panic (to-consensus-buff? amount))) (unwrap-panic (to-consensus-buff? stacks-block-height)))))
    )
    (asserts! (> amount u0) err-invalid-amount)
    (asserts! (>= user-balance amount) err-insufficient-balance)
    (asserts! (> (len reason) u0) err-invalid-reason)
    
    ;; Deduct from user balance
    (map-set user-credit-balances
      { user: tx-sender, project-id: project-id }
      { balance: (- user-balance amount) }
    )
    
    ;; Create retirement record
    (map-set retirements
      { retirement-id: retirement-id }
      {
        owner: tx-sender,
        project-id: project-id,
        amount: amount,
        reason: reason,
        beneficiary: beneficiary,
        retired-at: stacks-block-height,
        certificate-id: certificate-id
      }
    )
    
    ;; Create retirement certificate
    (map-set certificates
      { certificate-id: certificate-id }
      {
        retirement-id: retirement-id,
        holder: tx-sender,
        amount: amount,
        project-name: project-name,
        issued-at: stacks-block-height,
        verification-hash: verification-hash
      }
    )
    
    ;; Update user totals
    (map-set user-retirement-totals
      { user: tx-sender }
      {
        total-retired: (+ (get total-retired user-totals) amount),
        retirement-count: (+ (get retirement-count user-totals) u1)
      }
    )
    
    ;; Update project totals
    (map-set project-retirement-totals
      { project-id: project-id }
      {
        total-retired: (+ (get total-retired project-totals) amount),
        retirement-count: (+ (get retirement-count project-totals) u1)
      }
    )
    
    ;; Update annual stats
    (map-set annual-retirements
      { year: current-year }
      {
        total-amount: (+ (get total-amount annual-stats) amount),
        retirement-count: (+ (get retirement-count annual-stats) u1)
      }
    )
    
    ;; Update global total
    (var-set total-retired-credits (+ (var-get total-retired-credits) amount))
    (var-set retirement-nonce retirement-id)
    (var-set certificate-nonce certificate-id)
    
    (ok { retirement-id: retirement-id, certificate-id: certificate-id })
  )
)

;; Batch retire credits from multiple projects
(define-public (batch-retire-credits
    (project-id-1 uint)
    (amount-1 uint)
    (project-id-2 uint)
    (amount-2 uint)
    (reason (string-utf8 200))
    (beneficiary (string-utf8 100))
  )
  (let
    (
      (balance-1 (get balance (get-user-credit-balance tx-sender project-id-1)))
      (balance-2 (get balance (get-user-credit-balance tx-sender project-id-2)))
    )
    (asserts! (>= balance-1 amount-1) err-insufficient-balance)
    (asserts! (>= balance-2 amount-2) err-insufficient-balance)
    
    ;; Process first retirement
    (try! (retire-credits project-id-1 amount-1 reason beneficiary "Project-1"))
    
    ;; Process second retirement
    (try! (retire-credits project-id-2 amount-2 reason beneficiary "Project-2"))
    
    (ok true)
  )
)

;; Revoke retiree approval
(define-public (revoke-retiree (user principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set approved-retirees
      { user: user }
      { approved: false, organization: u"" }
    )
    (ok true)
  )
)

;; Get retirement certificate details
(define-public (verify-certificate (certificate-id uint))
  (let
    (
      (cert (unwrap! (map-get? certificates { certificate-id: certificate-id }) err-not-found))
    )
    (ok cert)
  )
)

;; Calculate environmental impact
(define-read-only (calculate-impact (amount uint))
  ;; Rough conversion: 1 credit = 1 ton CO2
  ;; Returns impact in kg CO2
  (* amount u1000)
)

;; Get user's total environmental impact
(define-read-only (get-user-impact (user principal))
  (let
    (
      (totals (get-user-retirement-total user))
    )
    (calculate-impact (get total-retired totals))
  )
)

