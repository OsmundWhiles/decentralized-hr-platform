;; Employment Registry Contract
;; Maintains verified employment records, job titles, employment duration, and reference verification

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-invalid-input (err u103))
(define-constant err-already-exists (err u104))
(define-constant err-employment-ended (err u105))
(define-constant err-invalid-date (err u106))

;; Data Variables
(define-data-var employment-id-nonce uint u0)
(define-data-var payroll-id-nonce uint u0)

;; Data Maps
(define-map employment-records
  uint
  {
    employee: principal,
    employer: principal,
    job-title: (string-ascii 100),
    responsibilities: (string-ascii 500),
    start-date: uint,
    end-date: (optional uint),
    employment-status: (string-ascii 20), ;; active, terminated, resigned
    verified: bool,
    salary: uint,
    created-at: uint,
    updated-at: uint
  }
)

(define-map employment-history
  { employee: principal, index: uint }
  { employment-id: uint }
)

(define-map employee-employment-count
  principal
  { count: uint }
)

(define-map payroll-records
  uint
  {
    employment-id: uint,
    employee: principal,
    employer: principal,
    amount: uint,
    payment-date: uint,
    payment-period: (string-ascii 50),
    payment-type: (string-ascii 20), ;; salary, bonus, commission
    processed: bool,
    notes: (string-ascii 200)
  }
)

(define-map reference-requests
  { employment-id: uint, requester: principal }
  {
    approved: bool,
    requested-at: uint,
    responded-at: (optional uint),
    employee-consent: bool
  }
)

(define-map employer-stats
  principal
  {
    total-employees: uint,
    active-employees: uint,
    total-payroll-processed: uint
  }
)

(define-map employee-stats
  principal
  {
    total-employments: uint,
    total-earnings: uint,
    verification-count: uint
  }
)

;; Read-only functions
(define-read-only (get-employment-record (employment-id uint))
  (map-get? employment-records employment-id)
)

(define-read-only (get-payroll-record (payroll-id uint))
  (map-get? payroll-records payroll-id)
)

(define-read-only (get-employee-employment-count (employee principal))
  (default-to { count: u0 } (map-get? employee-employment-count employee))
)

(define-read-only (get-employment-by-index (employee principal) (index uint))
  (match (map-get? employment-history { employee: employee, index: index })
    history (map-get? employment-records (get employment-id history))
    none
  )
)

(define-read-only (get-employer-stats (employer principal))
  (default-to
    { total-employees: u0, active-employees: u0, total-payroll-processed: u0 }
    (map-get? employer-stats employer)
  )
)

(define-read-only (get-employee-stats (employee principal))
  (default-to
    { total-employments: u0, total-earnings: u0, verification-count: u0 }
    (map-get? employee-stats employee)
  )
)

(define-read-only (get-reference-request (employment-id uint) (requester principal))
  (map-get? reference-requests { employment-id: employment-id, requester: requester })
)

(define-read-only (is-employment-active (employment-id uint))
  (match (map-get? employment-records employment-id)
    employment
      (ok (is-eq (get employment-status employment) "active"))
    (err err-not-found)
  )
)

;; Public functions
(define-public (register-employment (employee principal) (job-title (string-ascii 100)) (responsibilities (string-ascii 500)) (start-date uint) (salary uint))
  (let
    (
      (new-id (+ (var-get employment-id-nonce) u1))
      (employer tx-sender)
      (employee-count (get count (get-employee-employment-count employee)))
    )
    (asserts! (> (len job-title) u0) err-invalid-input)
    (asserts! (> start-date u0) err-invalid-date)
    
    (map-set employment-records new-id
      {
        employee: employee,
        employer: employer,
        job-title: job-title,
        responsibilities: responsibilities,
        start-date: start-date,
        end-date: none,
        employment-status: "active",
        verified: true,
        salary: salary,
        created-at: stacks-block-height,
        updated-at: stacks-block-height
      }
    )
    
    (map-set employment-history { employee: employee, index: employee-count }
      { employment-id: new-id }
    )
    
    (map-set employee-employment-count employee
      { count: (+ employee-count u1) }
    )
    
    (match (map-get? employer-stats employer)
      stats
        (map-set employer-stats employer
          {
            total-employees: (+ (get total-employees stats) u1),
            active-employees: (+ (get active-employees stats) u1),
            total-payroll-processed: (get total-payroll-processed stats)
          }
        )
      (map-set employer-stats employer
        { total-employees: u1, active-employees: u1, total-payroll-processed: u0 }
      )
    )
    
    (match (map-get? employee-stats employee)
      stats
        (map-set employee-stats employee
          (merge stats { total-employments: (+ (get total-employments stats) u1) })
        )
      (map-set employee-stats employee
        { total-employments: u1, total-earnings: u0, verification-count: u0 }
      )
    )
    
    (var-set employment-id-nonce new-id)
    (ok new-id)
  )
)

(define-public (update-job-details (employment-id uint) (new-title (string-ascii 100)) (new-responsibilities (string-ascii 500)))
  (let
    (
      (employment (unwrap! (map-get? employment-records employment-id) err-not-found))
    )
    (asserts! (is-eq tx-sender (get employer employment)) err-unauthorized)
    (asserts! (is-eq (get employment-status employment) "active") err-employment-ended)
    (asserts! (> (len new-title) u0) err-invalid-input)
    
    (map-set employment-records employment-id
      (merge employment {
        job-title: new-title,
        responsibilities: new-responsibilities,
        updated-at: stacks-block-height
      })
    )
    
    (ok true)
  )
)

(define-public (end-employment (employment-id uint) (end-date uint) (status (string-ascii 20)))
  (let
    (
      (employment (unwrap! (map-get? employment-records employment-id) err-not-found))
    )
    (asserts! (is-eq tx-sender (get employer employment)) err-unauthorized)
    (asserts! (is-eq (get employment-status employment) "active") err-employment-ended)
    (asserts! (>= end-date (get start-date employment)) err-invalid-date)
    
    (map-set employment-records employment-id
      (merge employment {
        end-date: (some end-date),
        employment-status: status,
        updated-at: stacks-block-height
      })
    )
    
    (match (map-get? employer-stats (get employer employment))
      stats
        (map-set employer-stats (get employer employment)
          (merge stats { active-employees: (- (get active-employees stats) u1) })
        )
      true
    )
    
    (ok true)
  )
)

(define-public (process-payroll (employment-id uint) (amount uint) (payment-period (string-ascii 50)) (payment-type (string-ascii 20)) (notes (string-ascii 200)))
  (let
    (
      (employment (unwrap! (map-get? employment-records employment-id) err-not-found))
      (payroll-id (+ (var-get payroll-id-nonce) u1))
    )
    (asserts! (is-eq tx-sender (get employer employment)) err-unauthorized)
    (asserts! (is-eq (get employment-status employment) "active") err-employment-ended)
    (asserts! (> amount u0) err-invalid-input)
    
    (try! (stx-transfer? amount tx-sender (get employee employment)))
    
    (map-set payroll-records payroll-id
      {
        employment-id: employment-id,
        employee: (get employee employment),
        employer: tx-sender,
        amount: amount,
        payment-date: stacks-block-height,
        payment-period: payment-period,
        payment-type: payment-type,
        processed: true,
        notes: notes
      }
    )
    
    (match (map-get? employer-stats tx-sender)
      stats
        (map-set employer-stats tx-sender
          (merge stats { total-payroll-processed: (+ (get total-payroll-processed stats) amount) })
        )
      true
    )
    
    (match (map-get? employee-stats (get employee employment))
      stats
        (map-set employee-stats (get employee employment)
          (merge stats { total-earnings: (+ (get total-earnings stats) amount) })
        )
      true
    )
    
    (var-set payroll-id-nonce payroll-id)
    (ok payroll-id)
  )
)

(define-public (request-reference (employment-id uint))
  (let
    (
      (employment (unwrap! (map-get? employment-records employment-id) err-not-found))
    )
    (asserts! (not (is-eq tx-sender (get employee employment))) err-invalid-input)
    (asserts! (not (is-eq tx-sender (get employer employment))) err-invalid-input)
    
    (map-set reference-requests { employment-id: employment-id, requester: tx-sender }
      {
        approved: false,
        requested-at: stacks-block-height,
        responded-at: none,
        employee-consent: false
      }
    )
    
    (ok true)
  )
)

(define-public (approve-reference (employment-id uint) (requester principal))
  (let
    (
      (employment (unwrap! (map-get? employment-records employment-id) err-not-found))
      (request (unwrap! (map-get? reference-requests { employment-id: employment-id, requester: requester }) err-not-found))
    )
    (asserts! (is-eq tx-sender (get employee employment)) err-unauthorized)
    
    (map-set reference-requests { employment-id: employment-id, requester: requester }
      (merge request {
        approved: true,
        employee-consent: true,
        responded-at: (some stacks-block-height)
      })
    )
    
    (match (map-get? employee-stats tx-sender)
      stats
        (map-set employee-stats tx-sender
          (merge stats { verification-count: (+ (get verification-count stats) u1) })
        )
      true
    )
    
    (ok true)
  )
)

(define-public (update-salary (employment-id uint) (new-salary uint))
  (let
    (
      (employment (unwrap! (map-get? employment-records employment-id) err-not-found))
    )
    (asserts! (is-eq tx-sender (get employer employment)) err-unauthorized)
    (asserts! (is-eq (get employment-status employment) "active") err-employment-ended)
    (asserts! (> new-salary u0) err-invalid-input)
    
    (map-set employment-records employment-id
      (merge employment {
        salary: new-salary,
        updated-at: stacks-block-height
      })
    )
    
    (ok true)
  )
)

;; title: employment-registry
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;

