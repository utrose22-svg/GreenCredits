;; Offset Registry Contract
;; Records and tracks carbon credits from verified environmental projects

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-insufficient-balance (err u103))
(define-constant err-invalid-amount (err u104))
(define-constant err-not-authorized (err u105))
(define-constant err-project-not-verified (err u106))
(define-constant err-project-inactive (err u107))

;; Data Variables
(define-data-var project-nonce uint u0)
(define-data-var credit-nonce uint u0)

;; Data Maps
;; Environmental Projects
(define-map projects
  { project-id: uint }
  {
    name: (string-ascii 100),
    description: (string-utf8 500),
    verifier: principal,
    location: (string-ascii 100),
    project-type: (string-ascii 50),
    total-credits-issued: uint,
    verified: bool,
    active: bool,
    created-at: uint
  }
)

;; Carbon Credits
(define-map credits
  { credit-id: uint }
  {
    project-id: uint,
    owner: principal,
    amount: uint,
    vintage-year: uint,
    issued-at: uint,
    metadata: (string-utf8 200)
  }
)

;; User Balances per Project
(define-map user-balances
  { owner: principal, project-id: uint }
  { balance: uint }
)

;; Project Verifiers
(define-map authorized-verifiers
  { verifier: principal }
  { authorized: bool, name: (string-ascii 100) }
)

;; Transfer History
(define-map transfer-history
  { transfer-id: uint }
  {
    from: principal,
    to: principal,
    credit-id: uint,
    amount: uint,
    timestamp: uint
  }
)

(define-data-var transfer-nonce uint u0)

;; Read-only functions
(define-read-only (get-project (project-id uint))
  (map-get? projects { project-id: project-id })
)

(define-read-only (get-credit (credit-id uint))
  (map-get? credits { credit-id: credit-id })
)

(define-read-only (get-user-balance (owner principal) (project-id uint))
  (default-to 
    { balance: u0 }
    (map-get? user-balances { owner: owner, project-id: project-id })
  )
)

(define-read-only (get-project-count)
  (var-get project-nonce)
)

(define-read-only (get-credit-count)
  (var-get credit-nonce)
)

(define-read-only (is-verifier-authorized (verifier principal))
  (default-to 
    false
    (get authorized (map-get? authorized-verifiers { verifier: verifier }))
  )
)

(define-read-only (get-transfer (transfer-id uint))
  (map-get? transfer-history { transfer-id: transfer-id })
)

;; Public functions
;; Register a new environmental project
(define-public (register-project 
    (name (string-ascii 100))
    (description (string-utf8 500))
    (verifier principal)
    (location (string-ascii 100))
    (project-type (string-ascii 50))
  )
  (let
    (
      (project-id (+ (var-get project-nonce) u1))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (is-verifier-authorized verifier) err-not-authorized)
    
    (map-set projects
      { project-id: project-id }
      {
        name: name,
        description: description,
        verifier: verifier,
        location: location,
        project-type: project-type,
        total-credits-issued: u0,
        verified: false,
        active: true,
        created-at: stacks-block-height
      }
    )
    (var-set project-nonce project-id)
    (ok project-id)
  )
)

;; Authorize a verifier
(define-public (authorize-verifier (verifier principal) (name (string-ascii 100)))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set authorized-verifiers
      { verifier: verifier }
      { authorized: true, name: name }
    )
    (ok true)
  )
)

;; Verify a project
(define-public (verify-project (project-id uint))
  (let
    (
      (project (unwrap! (map-get? projects { project-id: project-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender (get verifier project)) err-not-authorized)
    (map-set projects
      { project-id: project-id }
      (merge project { verified: true })
    )
    (ok true)
  )
)

;; Issue carbon credits from a verified project
(define-public (issue-credits
    (project-id uint)
    (recipient principal)
    (amount uint)
    (vintage-year uint)
    (metadata (string-utf8 200))
  )
  (let
    (
      (project (unwrap! (map-get? projects { project-id: project-id }) err-not-found))
      (credit-id (+ (var-get credit-nonce) u1))
      (current-balance (get balance (get-user-balance recipient project-id)))
    )
    (asserts! (> amount u0) err-invalid-amount)
    (asserts! (get verified project) err-project-not-verified)
    (asserts! (get active project) err-project-inactive)
    (asserts! (is-eq tx-sender (get verifier project)) err-not-authorized)
    
    ;; Create credit record
    (map-set credits
      { credit-id: credit-id }
      {
        project-id: project-id,
        owner: recipient,
        amount: amount,
        vintage-year: vintage-year,
        issued-at: stacks-block-height,
        metadata: metadata
      }
    )
    
    ;; Update user balance
    (map-set user-balances
      { owner: recipient, project-id: project-id }
      { balance: (+ current-balance amount) }
    )
    
    ;; Update project total
    (map-set projects
      { project-id: project-id }
      (merge project { total-credits-issued: (+ (get total-credits-issued project) amount) })
    )
    
    (var-set credit-nonce credit-id)
    (ok credit-id)
  )
)

;; Transfer credits between users
(define-public (transfer-credits
    (project-id uint)
    (recipient principal)
    (amount uint)
  )
  (let
    (
      (sender-balance (get balance (get-user-balance tx-sender project-id)))
      (recipient-balance (get balance (get-user-balance recipient project-id)))
      (transfer-id (+ (var-get transfer-nonce) u1))
    )
    (asserts! (> amount u0) err-invalid-amount)
    (asserts! (>= sender-balance amount) err-insufficient-balance)
    
    ;; Update sender balance
    (map-set user-balances
      { owner: tx-sender, project-id: project-id }
      { balance: (- sender-balance amount) }
    )
    
    ;; Update recipient balance
    (map-set user-balances
      { owner: recipient, project-id: project-id }
      { balance: (+ recipient-balance amount) }
    )
    
    ;; Record transfer
    (map-set transfer-history
      { transfer-id: transfer-id }
      {
        from: tx-sender,
        to: recipient,
        credit-id: project-id,
        amount: amount,
        timestamp: stacks-block-height
      }
    )
    
    (var-set transfer-nonce transfer-id)
    (ok transfer-id)
  )
)

;; Deactivate a project
(define-public (deactivate-project (project-id uint))
  (let
    (
      (project (unwrap! (map-get? projects { project-id: project-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set projects
      { project-id: project-id }
      (merge project { active: false })
    )
    (ok true)
  )
)

;; Revoke verifier authorization
(define-public (revoke-verifier (verifier principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set authorized-verifiers
      { verifier: verifier }
      { authorized: false, name: "" }
    )
    (ok true)
  )
)

