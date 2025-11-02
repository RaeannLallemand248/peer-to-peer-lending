;; loan-coordinator.clar
;; Manages loan terms, tracks repayments, calculates interest, and handles defaults

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-funded (err u103))
(define-constant err-insufficient-funds (err u104))
(define-constant err-loan-not-active (err u105))
(define-constant err-invalid-amount (err u106))
(define-constant err-loan-defaulted (err u107))
(define-constant err-invalid-terms (err u108))
(define-constant err-overpayment (err u109))

;; Loan status constants
(define-constant status-pending u0)
(define-constant status-active u1)
(define-constant status-repaid u2)
(define-constant status-defaulted u3)

;; Data Variables
(define-data-var loan-nonce uint u0)
(define-data-var platform-fee-rate uint u250) ;; 2.5% in basis points

;; Data Maps
(define-map loans
  uint
  {
    borrower: principal,
    lender: (optional principal),
    principal-amount: uint,
    interest-rate: uint,
    duration-blocks: uint,
    repayment-amount: uint,
    amount-repaid: uint,
    collateral-amount: uint,
    start-block: uint,
    end-block: uint,
    status: uint,
    risk-score: uint
  }
)

(define-map borrower-stats
  principal
  {
    total-borrowed: uint,
    total-repaid: uint,
    active-loans: uint,
    completed-loans: uint,
    defaulted-loans: uint,
    credit-score: uint
  }
)

(define-map lender-stats
  principal
  {
    total-lent: uint,
    total-earned: uint,
    active-loans: uint,
    completed-loans: uint
  }
)

;; Read-only functions
(define-read-only (get-loan (loan-id uint))
  (map-get? loans loan-id)
)

(define-read-only (get-borrower-stats (borrower principal))
  (default-to
    {
      total-borrowed: u0,
      total-repaid: u0,
      active-loans: u0,
      completed-loans: u0,
      defaulted-loans: u0,
      credit-score: u500
    }
    (map-get? borrower-stats borrower)
  )
)

(define-read-only (get-lender-stats (lender principal))
  (default-to
    {
      total-lent: u0,
      total-earned: u0,
      active-loans: u0,
      completed-loans: u0
    }
    (map-get? lender-stats lender)
  )
)

(define-read-only (calculate-interest (principal-amount uint) (interest-rate uint) (duration-blocks uint))
  (let
    (
      (interest (/ (* (* principal-amount interest-rate) duration-blocks) u1000000))
    )
    (+ principal-amount interest)
  )
)

(define-read-only (calculate-risk-score (borrower principal) (amount uint))
  (let
    (
      (stats (get-borrower-stats borrower))
      (base-score (get credit-score stats))
      (default-penalty (* (get defaulted-loans stats) u100))
      (completion-bonus (* (get completed-loans stats) u10))
    )
    (if (> default-penalty base-score)
      u0
      (+ (- base-score default-penalty) completion-bonus)
    )
  )
)

(define-read-only (is-loan-overdue (loan-id uint))
  (match (map-get? loans loan-id)
    loan
    (and
      (is-eq (get status loan) status-active)
      (> stacks-block-height (get end-block loan))
    )
    false
  )
)

(define-read-only (get-platform-fee (amount uint))
  (/ (* amount (var-get platform-fee-rate)) u10000)
)

;; Public functions
(define-public (create-loan-request
    (principal-amount uint)
    (interest-rate uint)
    (duration-blocks uint)
    (collateral-amount uint)
  )
  (let
    (
      (loan-id (var-get loan-nonce))
      (repayment-amount (calculate-interest principal-amount interest-rate duration-blocks))
      (risk-score (calculate-risk-score tx-sender principal-amount))
    )
    (asserts! (> principal-amount u0) err-invalid-amount)
    (asserts! (> duration-blocks u0) err-invalid-terms)
    (asserts! (<= interest-rate u10000) err-invalid-terms)
    
    (if (> collateral-amount u0)
      (try! (stx-transfer? collateral-amount tx-sender (as-contract tx-sender)))
      true
    )
    
    (map-set loans loan-id
      {
        borrower: tx-sender,
        lender: none,
        principal-amount: principal-amount,
        interest-rate: interest-rate,
        duration-blocks: duration-blocks,
        repayment-amount: repayment-amount,
        amount-repaid: u0,
        collateral-amount: collateral-amount,
        start-block: u0,
        end-block: u0,
        status: status-pending,
        risk-score: risk-score
      }
    )
    
    (var-set loan-nonce (+ loan-id u1))
    (ok loan-id)
  )
)

(define-public (fund-loan (loan-id uint))
  (let
    (
      (loan (unwrap! (map-get? loans loan-id) err-not-found))
      (principal-amount (get principal-amount loan))
      (platform-fee (get-platform-fee principal-amount))
      (net-amount (- principal-amount platform-fee))
    )
    (asserts! (is-eq (get status loan) status-pending) err-already-funded)
    (asserts! (is-none (get lender loan)) err-already-funded)
    
    (try! (stx-transfer? principal-amount tx-sender (as-contract tx-sender)))
    (try! (as-contract (stx-transfer? net-amount tx-sender (get borrower loan))))
    
    (map-set loans loan-id
      (merge loan {
        lender: (some tx-sender),
        start-block: stacks-block-height,
        end-block: (+ stacks-block-height (get duration-blocks loan)),
        status: status-active
      })
    )
    
    (update-borrower-stats (get borrower loan) principal-amount true)
    (update-lender-stats tx-sender principal-amount true)
    
    (ok true)
  )
)

(define-public (make-repayment (loan-id uint) (amount uint))
  (let
    (
      (loan (unwrap! (map-get? loans loan-id) err-not-found))
      (remaining (- (get repayment-amount loan) (get amount-repaid loan)))
    )
    (asserts! (is-eq (get borrower loan) tx-sender) err-unauthorized)
    (asserts! (is-eq (get status loan) status-active) err-loan-not-active)
    (asserts! (<= amount remaining) err-overpayment)
    (asserts! (> amount u0) err-invalid-amount)
    
    (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
    
    (let
      (
        (new-amount-repaid (+ (get amount-repaid loan) amount))
        (is-fully-repaid (>= new-amount-repaid (get repayment-amount loan)))
      )
      (if is-fully-repaid
        (begin
          (try! (as-contract (stx-transfer? (get repayment-amount loan) tx-sender (unwrap-panic (get lender loan)))))
          
          (if (> (get collateral-amount loan) u0)
            (try! (as-contract (stx-transfer? (get collateral-amount loan) tx-sender (get borrower loan))))
            true
          )
          
          (map-set loans loan-id
            (merge loan {
              amount-repaid: new-amount-repaid,
              status: status-repaid
            })
          )
          
          (update-borrower-stats (get borrower loan) (get repayment-amount loan) false)
          (update-lender-stats (unwrap-panic (get lender loan)) (get repayment-amount loan) false)
        )
        (begin
          (map-set loans loan-id
            (merge loan {
              amount-repaid: new-amount-repaid
            })
          )
        )
      )
      
      (ok is-fully-repaid)
    )
  )
)

(define-public (handle-default (loan-id uint))
  (let
    (
      (loan (unwrap! (map-get? loans loan-id) err-not-found))
    )
    (asserts! (is-eq (get status loan) status-active) err-loan-not-active)
    (asserts! (> stacks-block-height (get end-block loan)) err-unauthorized)
    (asserts! (is-some (get lender loan)) err-not-found)
    
    (if (> (get collateral-amount loan) u0)
      (try! (as-contract (stx-transfer? (get collateral-amount loan) tx-sender (unwrap-panic (get lender loan)))))
      true
    )
    
    (map-set loans loan-id
      (merge loan {
        status: status-defaulted
      })
    )
    
    (update-borrower-default (get borrower loan))
    (update-lender-stats-on-default (unwrap-panic (get lender loan)))
    
    (ok true)
  )
)

(define-public (set-platform-fee (new-fee uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (<= new-fee u1000) err-invalid-terms)
    (var-set platform-fee-rate new-fee)
    (ok true)
  )
)

;; Private functions
(define-private (update-borrower-stats (borrower principal) (amount uint) (is-new bool))
  (let
    (
      (stats (get-borrower-stats borrower))
    )
    (map-set borrower-stats borrower
      (if is-new
        {
          total-borrowed: (+ (get total-borrowed stats) amount),
          total-repaid: (get total-repaid stats),
          active-loans: (+ (get active-loans stats) u1),
          completed-loans: (get completed-loans stats),
          defaulted-loans: (get defaulted-loans stats),
          credit-score: (get credit-score stats)
        }
        {
          total-borrowed: (get total-borrowed stats),
          total-repaid: (+ (get total-repaid stats) amount),
          active-loans: (- (get active-loans stats) u1),
          completed-loans: (+ (get completed-loans stats) u1),
          defaulted-loans: (get defaulted-loans stats),
          credit-score: (+ (get credit-score stats) u50)
        }
      )
    )
  )
)

(define-private (update-lender-stats (lender principal) (amount uint) (is-new bool))
  (let
    (
      (stats (get-lender-stats lender))
    )
    (map-set lender-stats lender
      (if is-new
        {
          total-lent: (+ (get total-lent stats) amount),
          total-earned: (get total-earned stats),
          active-loans: (+ (get active-loans stats) u1),
          completed-loans: (get completed-loans stats)
        }
        {
          total-lent: (get total-lent stats),
          total-earned: (+ (get total-earned stats) (- amount (get total-lent stats))),
          active-loans: (- (get active-loans stats) u1),
          completed-loans: (+ (get completed-loans stats) u1)
        }
      )
    )
  )
)

(define-private (update-borrower-default (borrower principal))
  (let
    (
      (stats (get-borrower-stats borrower))
    )
    (map-set borrower-stats borrower
      {
        total-borrowed: (get total-borrowed stats),
        total-repaid: (get total-repaid stats),
        active-loans: (- (get active-loans stats) u1),
        completed-loans: (get completed-loans stats),
        defaulted-loans: (+ (get defaulted-loans stats) u1),
        credit-score: (if (> (get credit-score stats) u200) (- (get credit-score stats) u200) u0)
      }
    )
  )
)

(define-private (update-lender-stats-on-default (lender principal))
  (let
    (
      (stats (get-lender-stats lender))
    )
    (map-set lender-stats lender
      {
        total-lent: (get total-lent stats),
        total-earned: (get total-earned stats),
        active-loans: (- (get active-loans stats) u1),
        completed-loans: (get completed-loans stats)
      }
    )
  )
)


