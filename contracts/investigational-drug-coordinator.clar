;; Investigational Drug Coordinator System
;; Manages research medications, coordinates dispensing, and maintains accountability

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-insufficient-inventory (err u104))
(define-constant err-expired (err u105))
(define-constant err-protocol-not-active (err u106))
(define-constant err-invalid-quantity (err u107))
(define-constant err-invalid-input (err u108))

;; Data Variables
(define-data-var drug-counter uint u0)
(define-data-var protocol-counter uint u0)
(define-data-var dispensing-counter uint u0)
(define-data-var return-counter uint u0)

;; Data Maps
(define-map investigational-drugs
  { drug-id: uint }
  {
    drug-name: (string-ascii 100),
    lot-number: (string-ascii 50),
    protocol-id: uint,
    quantity-received: uint,
    quantity-remaining: uint,
    expiration-block: uint,
    storage-temp-min: int,
    storage-temp-max: int,
    received-by: principal,
    received-at: uint,
    is-active: bool
  }
)

(define-map research-protocols
  { protocol-id: uint }
  {
    protocol-number: (string-ascii 50),
    principal-investigator: principal,
    irb-approval-number: (string-ascii 50),
    sponsor-name: (string-ascii 100),
    enrollment-cap: uint,
    current-enrollment: uint,
    is-active: bool,
    start-block: uint,
    end-block: uint,
    created-at: uint
  }
)

(define-map dispensing-records
  { dispensing-id: uint }
  {
    drug-id: uint,
    protocol-id: uint,
    subject-identifier: (string-ascii 50),
    visit-number: uint,
    quantity-dispensed: uint,
    dispensed-by: principal,
    dispensed-at: uint,
    is-returned: bool,
    notes: (string-ascii 200)
  }
)

(define-map return-records
  { return-id: uint }
  {
    dispensing-id: uint,
    drug-id: uint,
    quantity-returned: uint,
    return-reason: (string-ascii 200),
    returned-by: principal,
    returned-at: uint,
    disposition: (string-ascii 50)
  }
)

(define-map pharmacists
  { pharmacist: principal }
  { authorized: bool, name: (string-ascii 50) }
)

(define-map coordinators
  { coordinator: principal }
  { authorized: bool, protocol-id: uint }
)

(define-map temperature-logs
  { log-id: uint }
  {
    drug-id: uint,
    temperature: int,
    recorded-by: principal,
    recorded-at: uint,
    within-range: bool
  }
)

(define-data-var temp-log-counter uint u0)

;; Authorization Functions
(define-private (is-contract-owner)
  (is-eq tx-sender contract-owner)
)

(define-private (is-pharmacist)
  (or 
    (is-contract-owner)
    (default-to false (get authorized (map-get? pharmacists { pharmacist: tx-sender })))
  )
)

(define-private (is-coordinator (protocol-id uint))
  (or 
    (is-contract-owner)
    (is-pharmacist)
    (match (map-get? coordinators { coordinator: tx-sender })
      coord (and (get authorized coord) (is-eq (get protocol-id coord) protocol-id))
      false
    )
  )
)

(define-public (add-pharmacist (pharmacist principal) (name (string-ascii 50)))
  (begin
    (asserts! (is-contract-owner) err-owner-only)
    (ok (map-set pharmacists { pharmacist: pharmacist } { authorized: true, name: name }))
  )
)

(define-public (add-coordinator (coordinator principal) (protocol-id uint))
  (begin
    (asserts! (is-contract-owner) err-owner-only)
    (ok (map-set coordinators { coordinator: coordinator } { authorized: true, protocol-id: protocol-id }))
  )
)

;; Protocol Management
(define-public (register-protocol 
    (protocol-number (string-ascii 50))
    (pi principal)
    (irb-approval (string-ascii 50))
    (sponsor (string-ascii 100))
    (enrollment-cap uint)
    (duration-blocks uint)
  )
  (let
    (
      (new-protocol-id (+ (var-get protocol-counter) u1))
      (current-block block-height)
    )
    (asserts! (is-contract-owner) err-owner-only)
    (asserts! (> enrollment-cap u0) err-invalid-input)
    
    (map-set research-protocols
      { protocol-id: new-protocol-id }
      {
        protocol-number: protocol-number,
        principal-investigator: pi,
        irb-approval-number: irb-approval,
        sponsor-name: sponsor,
        enrollment-cap: enrollment-cap,
        current-enrollment: u0,
        is-active: true,
        start-block: current-block,
        end-block: (+ current-block duration-blocks),
        created-at: current-block
      }
    )
    
    (var-set protocol-counter new-protocol-id)
    (ok new-protocol-id)
  )
)

(define-public (update-protocol-status (protocol-id uint) (is-active bool))
  (let
    (
      (protocol (unwrap! (map-get? research-protocols { protocol-id: protocol-id }) err-not-found))
    )
    (asserts! (is-contract-owner) err-owner-only)
    
    (ok (map-set research-protocols
      { protocol-id: protocol-id }
      (merge protocol { is-active: is-active })
    ))
  )
)

;; Drug Inventory Management
(define-public (receive-investigational-drug
    (drug-name (string-ascii 100))
    (lot-number (string-ascii 50))
    (protocol-id uint)
    (quantity uint)
    (expiration-blocks uint)
    (temp-min int)
    (temp-max int)
  )
  (let
    (
      (new-drug-id (+ (var-get drug-counter) u1))
      (current-block block-height)
      (protocol (unwrap! (map-get? research-protocols { protocol-id: protocol-id }) err-not-found))
    )
    (asserts! (is-pharmacist) err-unauthorized)
    (asserts! (get is-active protocol) err-protocol-not-active)
    (asserts! (> quantity u0) err-invalid-quantity)
    
    (map-set investigational-drugs
      { drug-id: new-drug-id }
      {
        drug-name: drug-name,
        lot-number: lot-number,
        protocol-id: protocol-id,
        quantity-received: quantity,
        quantity-remaining: quantity,
        expiration-block: (+ current-block expiration-blocks),
        storage-temp-min: temp-min,
        storage-temp-max: temp-max,
        received-by: tx-sender,
        received-at: current-block,
        is-active: true
      }
    )
    
    (var-set drug-counter new-drug-id)
    (ok new-drug-id)
  )
)

(define-public (update-drug-inventory (drug-id uint) (quantity-adjustment int))
  (let
    (
      (drug (unwrap! (map-get? investigational-drugs { drug-id: drug-id }) err-not-found))
      (current-qty (get quantity-remaining drug))
      (new-qty (if (>= quantity-adjustment 0)
                   (+ current-qty (to-uint quantity-adjustment))
                   (if (>= current-qty (to-uint (* -1 quantity-adjustment)))
                       (- current-qty (to-uint (* -1 quantity-adjustment)))
                       u0)))
    )
    (asserts! (is-pharmacist) err-unauthorized)
    
    (ok (map-set investigational-drugs
      { drug-id: drug-id }
      (merge drug { quantity-remaining: new-qty })
    ))
  )
)

;; Dispensing Functions
(define-public (dispense-drug
    (drug-id uint)
    (subject-id (string-ascii 50))
    (visit-number uint)
    (quantity uint)
    (notes (string-ascii 200))
  )
  (let
    (
      (drug (unwrap! (map-get? investigational-drugs { drug-id: drug-id }) err-not-found))
      (protocol (unwrap! (map-get? research-protocols { protocol-id: (get protocol-id drug) }) err-not-found))
      (new-dispensing-id (+ (var-get dispensing-counter) u1))
      (current-block block-height)
    )
    (asserts! (is-coordinator (get protocol-id drug)) err-unauthorized)
    (asserts! (get is-active protocol) err-protocol-not-active)
    (asserts! (get is-active drug) err-protocol-not-active)
    (asserts! (<= current-block (get expiration-block drug)) err-expired)
    (asserts! (>= (get quantity-remaining drug) quantity) err-insufficient-inventory)
    (asserts! (> quantity u0) err-invalid-quantity)
    
    ;; Record dispensing
    (map-set dispensing-records
      { dispensing-id: new-dispensing-id }
      {
        drug-id: drug-id,
        protocol-id: (get protocol-id drug),
        subject-identifier: subject-id,
        visit-number: visit-number,
        quantity-dispensed: quantity,
        dispensed-by: tx-sender,
        dispensed-at: current-block,
        is-returned: false,
        notes: notes
      }
    )
    
    ;; Update inventory
    (map-set investigational-drugs
      { drug-id: drug-id }
      (merge drug { quantity-remaining: (- (get quantity-remaining drug) quantity) })
    )
    
    (var-set dispensing-counter new-dispensing-id)
    (ok new-dispensing-id)
  )
)

;; Return Processing
(define-public (process-drug-return
    (dispensing-id uint)
    (quantity-returned uint)
    (reason (string-ascii 200))
    (disposition (string-ascii 50))
  )
  (let
    (
      (dispensing (unwrap! (map-get? dispensing-records { dispensing-id: dispensing-id }) err-not-found))
      (drug (unwrap! (map-get? investigational-drugs { drug-id: (get drug-id dispensing) }) err-not-found))
      (new-return-id (+ (var-get return-counter) u1))
      (current-block block-height)
    )
    (asserts! (is-pharmacist) err-unauthorized)
    (asserts! (<= quantity-returned (get quantity-dispensed dispensing)) err-invalid-quantity)
    
    ;; Record return
    (map-set return-records
      { return-id: new-return-id }
      {
        dispensing-id: dispensing-id,
        drug-id: (get drug-id dispensing),
        quantity-returned: quantity-returned,
        return-reason: reason,
        returned-by: tx-sender,
        returned-at: current-block,
        disposition: disposition
      }
    )
    
    ;; Update dispensing record
    (map-set dispensing-records
      { dispensing-id: dispensing-id }
      (merge dispensing { is-returned: true })
    )
    
    ;; Update inventory if returned to stock
    (if (is-eq disposition "returned-to-stock")
      (map-set investigational-drugs
        { drug-id: (get drug-id dispensing) }
        (merge drug { quantity-remaining: (+ (get quantity-remaining drug) quantity-returned) })
      )
      true
    )
    
    (var-set return-counter new-return-id)
    (ok new-return-id)
  )
)

;; Temperature Monitoring
(define-public (log-temperature (drug-id uint) (temperature int))
  (let
    (
      (drug (unwrap! (map-get? investigational-drugs { drug-id: drug-id }) err-not-found))
      (new-log-id (+ (var-get temp-log-counter) u1))
      (in-range (and (>= temperature (get storage-temp-min drug)) 
                     (<= temperature (get storage-temp-max drug))))
    )
    (asserts! (is-pharmacist) err-unauthorized)
    
    (map-set temperature-logs
      { log-id: new-log-id }
      {
        drug-id: drug-id,
        temperature: temperature,
        recorded-by: tx-sender,
        recorded-at: block-height,
        within-range: in-range
      }
    )
    
    (var-set temp-log-counter new-log-id)
    (ok in-range)
  )
)

;; Read-only Functions
(define-read-only (get-drug-info (drug-id uint))
  (ok (map-get? investigational-drugs { drug-id: drug-id }))
)

(define-read-only (get-protocol-info (protocol-id uint))
  (ok (map-get? research-protocols { protocol-id: protocol-id }))
)

(define-read-only (get-dispensing-record (dispensing-id uint))
  (ok (map-get? dispensing-records { dispensing-id: dispensing-id }))
)

(define-read-only (get-return-record (return-id uint))
  (ok (map-get? return-records { return-id: return-id }))
)

(define-read-only (get-temperature-log (log-id uint))
  (ok (map-get? temperature-logs { log-id: log-id }))
)

(define-read-only (get-drug-count)
  (ok (var-get drug-counter))
)

(define-read-only (get-protocol-count)
  (ok (var-get protocol-counter))
)

(define-read-only (get-dispensing-count)
  (ok (var-get dispensing-counter))
)

(define-read-only (check-drug-expiration (drug-id uint))
  (let
    (
      (drug (unwrap! (map-get? investigational-drugs { drug-id: drug-id }) err-not-found))
    )
    (ok {
      is-expired: (> block-height (get expiration-block drug)),
      blocks-remaining: (if (> (get expiration-block drug) block-height)
                           (- (get expiration-block drug) block-height)
                           u0)
    })
  )
)

(define-read-only (get-protocol-enrollment-status (protocol-id uint))
  (let
    (
      (protocol (unwrap! (map-get? research-protocols { protocol-id: protocol-id }) err-not-found))
    )
    (ok {
      current: (get current-enrollment protocol),
      capacity: (get enrollment-cap protocol),
      available: (- (get enrollment-cap protocol) (get current-enrollment protocol)),
      is-full: (>= (get current-enrollment protocol) (get enrollment-cap protocol))
    })
  )
)


;; title: investigational-drug-coordinator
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

