;; Insurance and Liability Contract
;; Manages insurance policies, liability coverage, claims processing, and risk assessment

;; Error codes
(define-constant ERR-NOT-AUTHORIZED (err u400))
(define-constant ERR-NOT-FOUND (err u401))
(define-constant ERR-INVALID-INPUT (err u402))
(define-constant ERR-ALREADY-EXISTS (err u403))
(define-constant ERR-OPERATION-FAILED (err u404))
(define-constant ERR-INSUFFICIENT-COVERAGE (err u405))
(define-constant ERR-POLICY-EXPIRED (err u406))

;; Contract owner
(define-data-var contract-owner principal tx-sender)

;; Counters for unique IDs
(define-data-var policy-counter uint u0)
(define-data-var claim-counter uint u0)
(define-data-var assessment-counter uint u0)
(define-data-var coverage-counter uint u0)

;; Insurance policies
(define-map insurance-policies
  { policy-id: uint }
  {
    policy-holder: principal,
    policy-number: (string-ascii 50),
    insurance-provider: (string-ascii 100),
    policy-type: (string-ascii 50),
    coverage-amount: uint,
    deductible: uint,
    premium-amount: uint,
    premium-frequency: (string-ascii 20),
    effective-date: uint,
    expiry-date: uint,
    status: (string-ascii 20),
    covered-activities: (list 10 (string-ascii 50)),
    exclusions: (list 5 (string-ascii 100)),
    beneficiaries: (list 3 principal),
    auto-renewal: bool,
    created-at: uint,
    updated-at: uint
  }
)

;; Liability coverage records
(define-map liability-coverage
  { coverage-id: uint }
  {
    policy-id: uint,
    coverage-type: (string-ascii 50),
    coverage-description: (string-utf8 300),
    coverage-limit: uint,
    per-incident-limit: uint,
    aggregate-limit: uint,
    covered-personnel: (list 20 principal),
    covered-locations: (list 10 (string-ascii 100)),
    covered-services: (list 15 (string-ascii 50)),
    risk-factors: (list 8 (string-ascii 50)),
    premium-adjustment: uint,
    active: bool,
    created-at: uint,
    updated-at: uint
  }
)

;; Insurance claims
(define-map insurance-claims
  { claim-id: uint }
  {
    policy-id: uint,
    claimant: principal,
    claim-type: (string-ascii 50),
    incident-date: uint,
    reported-date: uint,
    claim-amount: uint,
    description: (string-utf8 1000),
    location: (string-ascii 200),
    involved-personnel: (list 5 principal),
    witnesses: (list 3 principal),
    police-report-number: (optional (string-ascii 50)),
    medical-reports: bool,
    property-damage: bool,
    injury-details: (optional (string-utf8 500)),
    status: (string-ascii 20),
    adjuster-assigned: (optional principal),
    settlement-amount: (optional uint),
    settlement-date: (optional uint),
    created-at: uint,
    updated-at: uint
  }
)

;; Risk assessments
(define-map risk-assessments
  { assessment-id: uint }
  {
    assessor: principal,
    assessment-type: (string-ascii 50),
    subject-type: (string-ascii 30),
    subject-id: principal,
    risk-category: (string-ascii 50),
    risk-level: uint,
    probability-score: uint,
    impact-score: uint,
    risk-factors: (list 10 (string-ascii 100)),
    mitigation-measures: (list 8 (string-ascii 150)),
    recommended-coverage: uint,
    premium-impact: uint,
    assessment-date: uint,
    review-date: uint,
    approved: bool,
    approved-by: (optional principal),
    notes: (string-utf8 500)
  }
)

;; Premium calculations
(define-map premium-calculations
  { policy-id: uint, calculation-date: uint }
  {
    base-premium: uint,
    risk-adjustments: uint,
    coverage-adjustments: uint,
    claims-history-adjustment: uint,
    loyalty-discount: uint,
    final-premium: uint,
    calculation-factors: (string-utf8 400),
    valid-until: uint,
    calculated-by: principal
  }
)

;; Claims history tracking
(define-map claims-history
  { policy-holder: principal, year: uint }
  {
    total-claims: uint,
    total-claim-amount: uint,
    settled-claims: uint,
    settled-amount: uint,
    pending-claims: uint,
    pending-amount: uint,
    denied-claims: uint,
    claims-ratio: uint,
    risk-score-impact: uint
  }
)

;; Authorization check
(define-private (is-authorized (caller principal))
  (or
    (is-eq caller (var-get contract-owner))
    ;; Add additional authorization logic here
    true
  )
)

;; Input validation functions
(define-private (is-valid-risk-level (level uint))
  (and (>= level u1) (<= level u10))
)

(define-private (is-valid-percentage (percentage uint))
  (and (>= percentage u0) (<= percentage u100))
)

(define-private (is-policy-active (policy-id uint))
  (match (map-get? insurance-policies { policy-id: policy-id })
    policy-data
      (and
        (is-eq (get status policy-data) "active")
        (> (get expiry-date policy-data) block-height)
      )
    false
  )
)

;; Register insurance policy
(define-public (register-policy
  (policy-holder principal)
  (policy-number (string-ascii 50))
  (insurance-provider (string-ascii 100))
  (policy-type (string-ascii 50))
  (coverage-amount uint)
  (deductible uint)
  (premium-amount uint)
  (premium-frequency (string-ascii 20))
  (expiry-date uint)
  (covered-activities (list 10 (string-ascii 50)))
  (beneficiaries (list 3 principal))
)
  (let
    (
      (policy-id (+ (var-get policy-counter) u1))
    )
    (asserts! (is-authorized tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (> (len policy-number) u0) ERR-INVALID-INPUT)
    (asserts! (> (len insurance-provider) u0) ERR-INVALID-INPUT)
    (asserts! (> coverage-amount u0) ERR-INVALID-INPUT)
    (asserts! (> expiry-date block-height) ERR-INVALID-INPUT)

    (map-set insurance-policies
      { policy-id: policy-id }
      {
        policy-holder: policy-holder,
        policy-number: policy-number,
        insurance-provider: insurance-provider,
        policy-type: policy-type,
        coverage-amount: coverage-amount,
        deductible: deductible,
        premium-amount: premium-amount,
        premium-frequency: premium-frequency,
        effective-date: block-height,
        expiry-date: expiry-date,
        status: "active",
        covered-activities: covered-activities,
        exclusions: (list),
        beneficiaries: beneficiaries,
        auto-renewal: false,
        created-at: block-height,
        updated-at: block-height
      }
    )

    (var-set policy-counter policy-id)
    (ok policy-id)
  )
)

;; Add liability coverage
(define-public (add-liability-coverage
  (policy-id uint)
  (coverage-type (string-ascii 50))
  (coverage-description (string-utf8 300))
  (coverage-limit uint)
  (per-incident-limit uint)
  (aggregate-limit uint)
  (covered-personnel (list 20 principal))
  (covered-services (list 15 (string-ascii 50)))
  (risk-factors (list 8 (string-ascii 50)))
)
  (let
    (
      (coverage-id (+ (var-get coverage-counter) u1))
    )
    (asserts! (is-authorized tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (is-policy-active policy-id) ERR-POLICY-EXPIRED)
    (asserts! (> (len coverage-type) u0) ERR-INVALID-INPUT)
    (asserts! (> coverage-limit u0) ERR-INVALID-INPUT)
    (asserts! (<= per-incident-limit aggregate-limit) ERR-INVALID-INPUT)

    (map-set liability-coverage
      { coverage-id: coverage-id }
      {
        policy-id: policy-id,
        coverage-type: coverage-type,
        coverage-description: coverage-description,
        coverage-limit: coverage-limit,
        per-incident-limit: per-incident-limit,
        aggregate-limit: aggregate-limit,
        covered-personnel: covered-personnel,
        covered-locations: (list),
        covered-services: covered-services,
        risk-factors: risk-factors,
        premium-adjustment: u0,
        active: true,
        created-at: block-height,
        updated-at: block-height
      }
    )

    (var-set coverage-counter coverage-id)
    (ok coverage-id)
  )
)

;; File insurance claim
(define-public (file-claim
  (policy-id uint)
  (claim-type (string-ascii 50))
  (incident-date uint)
  (claim-amount uint)
  (description (string-utf8 1000))
  (location (string-ascii 200))
  (involved-personnel (list 5 principal))
  (witnesses (list 3 principal))
  (police-report-number (optional (string-ascii 50)))
  (medical-reports bool)
  (property-damage bool)
  (injury-details (optional (string-utf8 500)))
)
  (let
    (
      (claim-id (+ (var-get claim-counter) u1))
      (policy-data (unwrap! (map-get? insurance-policies { policy-id: policy-id }) ERR-NOT-FOUND))
    )
    (asserts! (is-authorized tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (is-policy-active policy-id) ERR-POLICY-EXPIRED)
    (asserts! (> (len claim-type) u0) ERR-INVALID-INPUT)
    (asserts! (> claim-amount u0) ERR-INVALID-INPUT)
    (asserts! (<= claim-amount (get coverage-amount policy-data)) ERR-INSUFFICIENT-COVERAGE)
    (asserts! (<= incident-date block-height) ERR-INVALID-INPUT)

    (map-set insurance-claims
      { claim-id: claim-id }
      {
        policy-id: policy-id,
        claimant: tx-sender,
        claim-type: claim-type,
        incident-date: incident-date,
        reported-date: block-height,
        claim-amount: claim-amount,
        description: description,
        location: location,
        involved-personnel: involved-personnel,
        witnesses: witnesses,
        police-report-number: police-report-number,
        medical-reports: medical-reports,
        property-damage: property-damage,
        injury-details: injury-details,
        status: "filed",
        adjuster-assigned: none,
        settlement-amount: none,
        settlement-date: none,
        created-at: block-height,
        updated-at: block-height
      }
    )

    (var-set claim-counter claim-id)
    (ok claim-id)
  )
)

;; Conduct risk assessment
(define-public (conduct-risk-assessment
  (assessment-type (string-ascii 50))
  (subject-type (string-ascii 30))
  (subject-id principal)
  (risk-category (string-ascii 50))
  (probability-score uint)
  (impact-score uint)
  (risk-factors (list 10 (string-ascii 100)))
  (mitigation-measures (list 8 (string-ascii 150)))
  (recommended-coverage uint)
  (notes (string-utf8 500))
)
  (let
    (
      (assessment-id (+ (var-get assessment-counter) u1))
      (risk-level (* probability-score impact-score))
      (premium-impact (/ (* risk-level recommended-coverage) u1000))
    )
    (asserts! (is-authorized tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (> (len assessment-type) u0) ERR-INVALID-INPUT)
    (asserts! (is-valid-risk-level probability-score) ERR-INVALID-INPUT)
    (asserts! (is-valid-risk-level impact-score) ERR-INVALID-INPUT)
    (asserts! (> recommended-coverage u0) ERR-INVALID-INPUT)

    (map-set risk-assessments
      { assessment-id: assessment-id }
      {
        assessor: tx-sender,
        assessment-type: assessment-type,
        subject-type: subject-type,
        subject-id: subject-id,
        risk-category: risk-category,
        risk-level: risk-level,
        probability-score: probability-score,
        impact-score: impact-score,
        risk-factors: risk-factors,
        mitigation-measures: mitigation-measures,
        recommended-coverage: recommended-coverage,
        premium-impact: premium-impact,
        assessment-date: block-height,
        review-date: (+ block-height u8760),
        approved: false,
        approved-by: none,
        notes: notes
      }
    )

    (var-set assessment-counter assessment-id)
    (ok assessment-id)
  )
)

;; Update claim status
(define-public (update-claim-status
  (claim-id uint)
  (new-status (string-ascii 20))
  (adjuster-assigned (optional principal))
  (settlement-amount (optional uint))
)
  (let
    (
      (current-claim (unwrap! (map-get? insurance-claims { claim-id: claim-id }) ERR-NOT-FOUND))
      (settlement-date (if (is-eq new-status "settled") (some block-height) none))
    )
    (asserts! (is-authorized tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (> (len new-status) u0) ERR-INVALID-INPUT)

    (map-set insurance-claims
      { claim-id: claim-id }
      (merge current-claim {
        status: new-status,
        adjuster-assigned: adjuster-assigned,
        settlement-amount: settlement-amount,
        settlement-date: settlement-date,
        updated-at: block-height
      })
    )
    (ok true)
  )
)

;; Calculate premium
(define-public (calculate-premium
  (policy-id uint)
  (base-premium uint)
  (risk-adjustments uint)
  (coverage-adjustments uint)
  (claims-history-adjustment uint)
  (loyalty-discount uint)
  (calculation-factors (string-utf8 400))
)
  (let
    (
      (final-premium (- (+ base-premium risk-adjustments coverage-adjustments claims-history-adjustment) loyalty-discount))
    )
    (asserts! (is-authorized tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (is-some (map-get? insurance-policies { policy-id: policy-id })) ERR-NOT-FOUND)
    (asserts! (> base-premium u0) ERR-INVALID-INPUT)

    (map-set premium-calculations
      { policy-id: policy-id, calculation-date: block-height }
      {
        base-premium: base-premium,
        risk-adjustments: risk-adjustments,
        coverage-adjustments: coverage-adjustments,
        claims-history-adjustment: claims-history-adjustment,
        loyalty-discount: loyalty-discount,
        final-premium: final-premium,
        calculation-factors: calculation-factors,
        valid-until: (+ block-height u2160),
        calculated-by: tx-sender
      }
    )

    (ok final-premium)
  )
)

;; Update claims history
(define-public (update-claims-history
  (policy-holder principal)
  (year uint)
  (total-claims uint)
  (total-claim-amount uint)
  (settled-claims uint)
  (settled-amount uint)
)
  (let
    (
      (pending-claims (- total-claims settled-claims))
      (pending-amount (- total-claim-amount settled-amount))
      (claims-ratio (if (> total-claims u0) (/ (* settled-amount u100) total-claim-amount) u0))
    )
    (asserts! (is-authorized tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (>= total-claims settled-claims) ERR-INVALID-INPUT)
    (asserts! (>= total-claim-amount settled-amount) ERR-INVALID-INPUT)

    (map-set claims-history
      { policy-holder: policy-holder, year: year }
      {
        total-claims: total-claims,
        total-claim-amount: total-claim-amount,
        settled-claims: settled-claims,
        settled-amount: settled-amount,
        pending-claims: pending-claims,
        pending-amount: pending-amount,
        denied-claims: u0,
        claims-ratio: claims-ratio,
        risk-score-impact: (/ claims-ratio u10)
      }
    )
    (ok true)
  )
)

;; Read-only functions

;; Get policy details
(define-read-only (get-policy-details (policy-id uint))
  (map-get? insurance-policies { policy-id: policy-id })
)

;; Get liability coverage
(define-read-only (get-liability-coverage (coverage-id uint))
  (map-get? liability-coverage { coverage-id: coverage-id })
)

;; Get claim details
(define-read-only (get-claim-details (claim-id uint))
  (map-get? insurance-claims { claim-id: claim-id })
)

;; Get risk assessment
(define-read-only (get-risk-assessment (assessment-id uint))
  (map-get? risk-assessments { assessment-id: assessment-id })
)

;; Get premium calculation
(define-read-only (get-premium-calculation (policy-id uint) (calculation-date uint))
  (map-get? premium-calculations { policy-id: policy-id, calculation-date: calculation-date })
)

;; Get claims history
(define-read-only (get-claims-history (policy-holder principal) (year uint))
  (map-get? claims-history { policy-holder: policy-holder, year: year })
)

;; Check coverage validity
(define-read-only (is-coverage-valid (policy-id uint) (coverage-amount uint))
  (match (map-get? insurance-policies { policy-id: policy-id })
    policy-data
      (and
        (is-policy-active policy-id)
        (<= coverage-amount (get coverage-amount policy-data))
      )
    false
  )
)

;; Get policy status
(define-read-only (get-policy-status (policy-id uint))
  (match (map-get? insurance-policies { policy-id: policy-id })
    policy-data (some (get status policy-data))
    none
  )
)

;; Check if policy covers activity
(define-read-only (is-activity-covered (policy-id uint) (activity (string-ascii 50)))
  (match (map-get? insurance-policies { policy-id: policy-id })
    policy-data
      (is-some (index-of (get covered-activities policy-data) activity))
    false
  )
)

;; Administrative functions

;; Update contract owner
(define-public (update-contract-owner (new-owner principal))
  (begin
    (asserts! (is-eq tx-sender (var-get contract-owner)) ERR-NOT-AUTHORIZED)
    (var-set contract-owner new-owner)
    (ok true)
  )
)

;; Get contract owner
(define-read-only (get-contract-owner)
  (var-get contract-owner)
)

;; Get policy counter
(define-read-only (get-policy-counter)
  (var-get policy-counter)
)

;; Get claim counter
(define-read-only (get-claim-counter)
  (var-get claim-counter)
)
