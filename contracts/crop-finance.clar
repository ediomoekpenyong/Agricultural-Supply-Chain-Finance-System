;; Crop Finance Contract
;; Handles pre-season financing and harvest-based payments

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u300))
(define-constant ERR-CONTRACT-NOT-FOUND (err u301))
(define-constant ERR-INVALID-INPUT (err u302))
(define-constant ERR-CONTRACT-EXPIRED (err u303))
(define-constant ERR-INSUFFICIENT-FUNDS (err u304))
(define-constant ERR-ALREADY-FINANCED (err u305))

;; Data Variables
(define-data-var next-contract-id uint u1)
(define-data-var current-season uint u1)

;; Data Maps
(define-map crop-contracts
  { contract-id: uint }
  {
    farmer-id: uint,
    farmer: principal,
    buyer: principal,
    crop-type: (string-ascii 50),
    quantity: uint,
    price-per-unit: uint,
    total-value: uint,
    planting-date: uint,
    expected-harvest-date: uint,
    actual-harvest-date: uint,
    quality-requirements: (string-ascii 100),
    financing-amount: uint,
    financing-rate: uint,
    status: (string-ascii 20),
    created-date: uint,
    delivery-confirmed: bool,
    payment-released: bool
  }
)

(define-map pre-financing
  { contract-id: uint }
  {
    requested-amount: uint,
    approved-amount: uint,
    disbursed-amount: uint,
    interest-rate: uint,
    repayment-due: uint,
    status: (string-ascii 20),
    application-date: uint,
    approval-date: uint,
    disbursement-date: uint
  }
)

(define-map harvest-payments
  { contract-id: uint }
  {
    expected-amount: uint,
    actual-amount: uint,
    quality-bonus: uint,
    penalties: uint,
    net-payment: uint,
    payment-date: uint,
    farmer-share: uint,
    financing-repayment: uint
  }
)

(define-map seasonal-stats
  { farmer-id: uint, season: uint }
  {
    contracts-created: uint,
    total-financed: uint,
    total-delivered: uint,
    average-quality: uint,
    on-time-delivery-rate: uint
  }
)

;; Public Functions

;; Create a crop contract
(define-public (create-crop-contract
  (farmer-id uint)
  (buyer principal)
  (crop-type (string-ascii 50))
  (quantity uint)
  (price-per-unit uint)
  (expected-harvest-date uint)
  (quality-requirements (string-ascii 100))
)
  (let
    (
      (contract-id (var-get next-contract-id))
      (total-value (* quantity price-per-unit))
    )
    (asserts! (> quantity u0) ERR-INVALID-INPUT)
    (asserts! (> price-per-unit u0) ERR-INVALID-INPUT)
    (asserts! (> expected-harvest-date block-height) ERR-INVALID-INPUT)
    (asserts! (> (len crop-type) u0) ERR-INVALID-INPUT)

    (map-set crop-contracts
      { contract-id: contract-id }
      {
        farmer-id: farmer-id,
        farmer: tx-sender,
        buyer: buyer,
        crop-type: crop-type,
        quantity: quantity,
        price-per-unit: price-per-unit,
        total-value: total-value,
        planting-date: block-height,
        expected-harvest-date: expected-harvest-date,
        actual-harvest-date: u0,
        quality-requirements: quality-requirements,
        financing-amount: u0,
        financing-rate: u0,
        status: "created",
        created-date: block-height,
        delivery-confirmed: false,
        payment-released: false
      }
    )

    (var-set next-contract-id (+ contract-id u1))
    (ok contract-id)
  )
)

;; Apply for pre-season financing
(define-public (apply-for-financing (contract-id uint) (requested-amount uint))
  (let
    (
      (contract (unwrap! (map-get? crop-contracts { contract-id: contract-id }) ERR-CONTRACT-NOT-FOUND))
      (max-financing (/ (* (get total-value contract) u60) u100)) ;; 60% of contract value
    )
    (asserts! (is-eq tx-sender (get farmer contract)) ERR-NOT-AUTHORIZED)
    (asserts! (is-eq (get status contract) "created") ERR-ALREADY-FINANCED)
    (asserts! (> requested-amount u0) ERR-INVALID-INPUT)
    (asserts! (<= requested-amount max-financing) ERR-INVALID-INPUT)

    (map-set pre-financing
      { contract-id: contract-id }
      {
        requested-amount: requested-amount,
        approved-amount: u0,
        disbursed-amount: u0,
        interest-rate: u800, ;; 8% annual rate
        repayment-due: u0,
        status: "pending",
        application-date: block-height,
        approval-date: u0,
        disbursement-date: u0
      }
    )

    (map-set crop-contracts
      { contract-id: contract-id }
      (merge contract { status: "financing-requested" })
    )

    (ok true)
  )
)

;; Approve financing (admin only)
(define-public (approve-financing (contract-id uint) (approved-amount uint))
  (let
    (
      (contract (unwrap! (map-get? crop-contracts { contract-id: contract-id }) ERR-CONTRACT-NOT-FOUND))
      (financing (unwrap! (map-get? pre-financing { contract-id: contract-id }) ERR-CONTRACT-NOT-FOUND))
    )
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (is-eq (get status financing) "pending") ERR-ALREADY-FINANCED)
    (asserts! (<= approved-amount (get requested-amount financing)) ERR-INVALID-INPUT)

    (map-set pre-financing
      { contract-id: contract-id }
      (merge financing {
        approved-amount: approved-amount,
        status: "approved",
        approval-date: block-height
      })
    )

    (map-set crop-contracts
      { contract-id: contract-id }
      (merge contract {
        status: "financing-approved",
        financing-amount: approved-amount,
        financing-rate: (get interest-rate financing)
      })
    )

    (ok true)
  )
)

;; Disburse financing funds
(define-public (disburse-financing (contract-id uint))
  (let
    (
      (contract (unwrap! (map-get? crop-contracts { contract-id: contract-id }) ERR-CONTRACT-NOT-FOUND))
      (financing (unwrap! (map-get? pre-financing { contract-id: contract-id }) ERR-CONTRACT-NOT-FOUND))
    )
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (is-eq (get status financing) "approved") ERR-INVALID-INPUT)

    ;; Transfer funds to farmer
    (try! (stx-transfer? (get approved-amount financing) tx-sender (get farmer contract)))

    ;; Calculate repayment amount with interest
    (let
      (
        (months-to-harvest (/ (- (get expected-harvest-date contract) block-height) u4320))
        (interest-amount (/ (* (get approved-amount financing) (get interest-rate financing) months-to-harvest) (* u100 u12)))
        (total-repayment (+ (get approved-amount financing) interest-amount))
      )
      (map-set pre-financing
        { contract-id: contract-id }
        (merge financing {
          disbursed-amount: (get approved-amount financing),
          repayment-due: total-repayment,
          status: "disbursed",
          disbursement-date: block-height
        })
      )
    )

    (map-set crop-contracts
      { contract-id: contract-id }
      (merge contract { status: "financed" })
    )

    (ok true)
  )
)

;; Confirm crop delivery (buyer only)
(define-public (confirm-delivery (contract-id uint) (actual-quantity uint) (quality-score uint))
  (let
    (
      (contract (unwrap! (map-get? crop-contracts { contract-id: contract-id }) ERR-CONTRACT-NOT-FOUND))
    )
    (asserts! (is-eq tx-sender (get buyer contract)) ERR-NOT-AUTHORIZED)
    (asserts! (> actual-quantity u0) ERR-INVALID-INPUT)
    (asserts! (<= quality-score u100) ERR-INVALID-INPUT)

    ;; Calculate payment amounts
    (let
      (
        (base-payment (* actual-quantity (get price-per-unit contract)))
        (quality-bonus (if (>= quality-score u90) (/ (* base-payment u5) u100) u0))
        (quantity-penalty (if (< actual-quantity (get quantity contract))
          (/ (* base-payment u10) u100) u0))
        (net-payment (+ (- base-payment quantity-penalty) quality-bonus))
      )

      ;; Record harvest payment details
      (map-set harvest-payments
        { contract-id: contract-id }
        {
          expected-amount: (get total-value contract),
          actual-amount: base-payment,
          quality-bonus: quality-bonus,
          penalties: quantity-penalty,
          net-payment: net-payment,
          payment-date: block-height,
          farmer-share: u0,
          financing-repayment: u0
        }
      )

      ;; Update contract
      (map-set crop-contracts
        { contract-id: contract-id }
        (merge contract {
          actual-harvest-date: block-height,
          delivery-confirmed: true,
          status: "delivered"
        })
      )
    )

    (ok true)
  )
)

;; Process harvest payment
(define-public (process-payment (contract-id uint))
  (let
    (
      (contract (unwrap! (map-get? crop-contracts { contract-id: contract-id }) ERR-CONTRACT-NOT-FOUND))
      (payment (unwrap! (map-get? harvest-payments { contract-id: contract-id }) ERR-CONTRACT-NOT-FOUND))
      (financing (map-get? pre-financing { contract-id: contract-id }))
    )
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (get delivery-confirmed contract) ERR-INVALID-INPUT)
    (asserts! (not (get payment-released contract)) ERR-ALREADY-FINANCED)

    ;; Calculate farmer share after financing repayment
    (let
      (
        (financing-repayment (match financing
          f (get repayment-due f)
          u0
        ))
        (farmer-share (- (get net-payment payment) financing-repayment))
      )

      ;; Transfer payment to farmer
      (try! (stx-transfer? farmer-share tx-sender (get farmer contract)))

      ;; Update payment record
      (map-set harvest-payments
        { contract-id: contract-id }
        (merge payment {
          farmer-share: farmer-share,
          financing-repayment: financing-repayment
        })
      )

      ;; Update contract
      (map-set crop-contracts
        { contract-id: contract-id }
        (merge contract {
          payment-released: true,
          status: "completed"
        })
      )
    )

    (ok true)
  )
)

;; Update seasonal statistics
(define-public (update-seasonal-stats (farmer-id uint))
  (let
    (
      (season (var-get current-season))
      (existing-stats (default-to
        { contracts-created: u0, total-financed: u0, total-delivered: u0, average-quality: u0, on-time-delivery-rate: u0 }
        (map-get? seasonal-stats { farmer-id: farmer-id, season: season })
      ))
    )
    (map-set seasonal-stats
      { farmer-id: farmer-id, season: season }
      (merge existing-stats {
        contracts-created: (+ (get contracts-created existing-stats) u1)
      })
    )
    (ok true)
  )
)

;; Read-only Functions

;; Get crop contract
(define-read-only (get-crop-contract (contract-id uint))
  (map-get? crop-contracts { contract-id: contract-id })
)

;; Get financing details
(define-read-only (get-financing-details (contract-id uint))
  (map-get? pre-financing { contract-id: contract-id })
)

;; Get harvest payment details
(define-read-only (get-harvest-payment (contract-id uint))
  (map-get? harvest-payments { contract-id: contract-id })
)

;; Get seasonal statistics
(define-read-only (get-seasonal-stats (farmer-id uint) (season uint))
  (map-get? seasonal-stats { farmer-id: farmer-id, season: season })
)

;; Calculate maximum financing amount
(define-read-only (calculate-max-financing (contract-id uint))
  (match (map-get? crop-contracts { contract-id: contract-id })
    contract
    (ok (/ (* (get total-value contract) u60) u100))
    ERR-CONTRACT-NOT-FOUND
  )
)

;; Check contract status
(define-read-only (is-contract-active (contract-id uint))
  (match (map-get? crop-contracts { contract-id: contract-id })
    contract
    (and
      (< block-height (get expected-harvest-date contract))
      (not (get payment-released contract))
    )
    false
  )
)
