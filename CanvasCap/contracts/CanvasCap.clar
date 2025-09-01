;; CanvasCap Smart Contract
;; Theme: Art collectors investing in gallery exhibitions
;; Where Art Meets Capital

;; Define constants
(define-constant ERR-NOT-GALLERY-OWNER (err u100))
(define-constant ERR-EXHIBITION-FUNDED (err u101))
(define-constant ERR-INSUFFICIENT-CAPITAL (err u102))
(define-constant ERR-EXHIBITION-INACTIVE (err u103))
(define-constant ERR-EXHIBITION-NOT-MATURE (err u104))

;; Define data maps
(define-map canvascap-exhibitions 
  { exhibition-id: uint }
  {
    gallery-owner: principal,
    art-investor: (optional principal),
    investment-amount: uint,
    return-percentage: uint,
    exhibition-duration: uint,
    opening-block: (optional uint),
    exhibition-status: (string-ascii 20)
  }
)

(define-map canvascap-portfolios principal uint)

;; Define functions
(define-public (propose-exhibition (investment-amount uint) (return-percentage uint) (exhibition-duration uint))
  (let ((exhibition-id (+ (var-get canvascap-exhibition-counter) u1)))
    (map-set canvascap-exhibitions 
      { exhibition-id: exhibition-id }
      {
        gallery-owner: tx-sender,
        art-investor: none,
        investment-amount: investment-amount,
        return-percentage: return-percentage,
        exhibition-duration: exhibition-duration,
        opening-block: none,
        exhibition-status: "SEEKING_INVESTOR"
      }
    )
    (var-set canvascap-exhibition-counter exhibition-id)
    (ok exhibition-id)
  )
)

(define-public (invest-in-exhibition (exhibition-id uint))
  (let (
    (exhibition (unwrap! (map-get? canvascap-exhibitions { exhibition-id: exhibition-id }) ERR-EXHIBITION-INACTIVE))
    (investor-capital (default-to u0 (map-get? canvascap-portfolios tx-sender)))
  )
    (asserts! (is-none (get art-investor exhibition)) ERR-EXHIBITION-FUNDED)
    (asserts! (>= investor-capital (get investment-amount exhibition)) ERR-INSUFFICIENT-CAPITAL)
    
    (map-set canvascap-exhibitions { exhibition-id: exhibition-id }
      (merge exhibition { 
        art-investor: (some tx-sender),
        opening-block: (some stacks-block-height),
        exhibition-status: "RUNNING"
      })
    )
    (map-set canvascap-portfolios tx-sender (- investor-capital (get investment-amount exhibition)))
    (map-set canvascap-portfolios (get gallery-owner exhibition) (+ (default-to u0 (map-get? canvascap-portfolios (get gallery-owner exhibition))) (get investment-amount exhibition)))
    (ok true)
  )
)

(define-public (collect-returns (exhibition-id uint))
  (let (
    (exhibition (unwrap! (map-get? canvascap-exhibitions { exhibition-id: exhibition-id }) ERR-EXHIBITION-INACTIVE))
    (gallery-capital (default-to u0 (map-get? canvascap-portfolios tx-sender)))
    (total-return (+ (get investment-amount exhibition) (/ (* (get investment-amount exhibition) (get return-percentage exhibition)) u100)))
  )
    (asserts! (is-eq (get gallery-owner exhibition) tx-sender) ERR-NOT-GALLERY-OWNER)
    (asserts! (is-eq (get exhibition-status exhibition) "RUNNING") ERR-EXHIBITION-INACTIVE)
    (asserts! (>= (- stacks-block-height (unwrap! (get opening-block exhibition) ERR-EXHIBITION-INACTIVE)) (get exhibition-duration exhibition)) ERR-EXHIBITION-NOT-MATURE)
    (asserts! (>= gallery-capital total-return) ERR-INSUFFICIENT-CAPITAL)
    
    (map-set canvascap-portfolios tx-sender (- gallery-capital total-return))
    (map-set canvascap-portfolios (unwrap! (get art-investor exhibition) ERR-EXHIBITION-INACTIVE) (+ (default-to u0 (map-get? canvascap-portfolios (unwrap! (get art-investor exhibition) ERR-EXHIBITION-INACTIVE))) total-return))
    (map-set canvascap-exhibitions { exhibition-id: exhibition-id } (merge exhibition { exhibition-status: "COMPLETED" }))
    (ok true)
  )
)

;; Read-only functions
(define-read-only (get-exhibition (exhibition-id uint))
  (map-get? canvascap-exhibitions { exhibition-id: exhibition-id })
)

(define-read-only (get-portfolio-balance (collector principal))
  (default-to u0 (map-get? canvascap-portfolios collector))
)

(define-read-only (get-canvascap-stats)
  {
    total-exhibitions: (var-get canvascap-exhibition-counter),
    contract-name: "CanvasCap - Where Art Meets Capital"
  }
)

;; Initialize CanvasCap exhibition counter
(define-data-var canvascap-exhibition-counter uint u0)