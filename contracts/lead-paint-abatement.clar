;; Lead Paint Abatement Certification Contract
;; Manages specialized licenses for lead paint removal

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u200))
(define-constant ERR-CERTIFICATION-EXISTS (err u201))
(define-constant ERR-CERTIFICATION-NOT-FOUND (err u202))
(define-constant ERR-INVALID-CERTIFICATION-TYPE (err u203))
(define-constant ERR-CERTIFICATION-EXPIRED (err u204))
(define-constant ERR-INSUFFICIENT-TRAINING (err u205))
(define-constant ERR-INVALID-RATING (err u206))

;; Data Variables
(define-data-var next-certification-id uint u1)
(define-data-var certification-fee uint u2000000) ;; 2 STX in microSTX
(define-data-var min-training-hours uint u40)

;; Data Maps
(define-map certifications
  { certification-id: uint }
  {
    contractor-principal: principal,
    certification-type: (string-ascii 30),
    issue-date: uint,
    expiration-date: uint,
    training-hours: uint,
    epa-number: (string-ascii 20),
    status: (string-ascii 20),
    safety-rating: uint,
    projects-completed: uint
  }
)

(define-map contractor-certifications
  { contractor-principal: principal }
  { certification-ids: (list 10 uint) }
)

(define-map training-records
  { certification-id: uint, training-id: uint }
  {
    training-date: uint,
    training-type: (string-ascii 50),
    hours-completed: uint,
    instructor: (string-ascii 100),
    certificate-number: (string-ascii 30)
  }
)

(define-map safety-incidents
  { certification-id: uint, incident-id: uint }
  {
    incident-date: uint,
    incident-type: (string-ascii 50),
    severity: (string-ascii 20),
    resolved: bool,
    penalty-applied: uint
  }
)

;; Private Functions
(define-private (is-valid-certification-type (cert-type (string-ascii 30)))
  (or
    (is-eq cert-type "epa-certified")
    (is-eq cert-type "state-licensed")
    (is-eq cert-type "supervisor")
    (is-eq cert-type "worker")
  )
)

(define-private (calculate-certification-expiration (issue-date uint) (cert-type (string-ascii 30)))
  (if (is-eq cert-type "epa-certified")
    (+ issue-date u94608000) ;; 3 years in seconds
    (+ issue-date u63072000) ;; 2 years in seconds
  )
)

(define-private (is-certification-active (certification-id uint))
  (match (map-get? certifications { certification-id: certification-id })
    cert-data
    (let ((current-time (unwrap-panic (get-block-info? time (- block-height u1)))))
      (and
        (is-eq (get status cert-data) "active")
        (> (get expiration-date cert-data) current-time)
      )
    )
    false
  )
)

;; Public Functions
(define-public (issue-certification
  (contractor-principal principal)
  (certification-type (string-ascii 30))
  (training-hours uint)
  (epa-number (string-ascii 20))
)
  (let
    (
      (certification-id (var-get next-certification-id))
      (current-time (unwrap-panic (get-block-info? time (- block-height u1))))
      (expiration-date (calculate-certification-expiration current-time certification-type))
    )
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (is-valid-certification-type certification-type) ERR-INVALID-CERTIFICATION-TYPE)
    (asserts! (>= training-hours (var-get min-training-hours)) ERR-INSUFFICIENT-TRAINING)

    ;; Store certification data
    (map-set certifications
      { certification-id: certification-id }
      {
        contractor-principal: contractor-principal,
        certification-type: certification-type,
        issue-date: current-time,
        expiration-date: expiration-date,
        training-hours: training-hours,
        epa-number: epa-number,
        status: "active",
        safety-rating: u100,
        projects-completed: u0
      }
    )

    ;; Update contractor certifications list
    (let ((existing-certs (default-to (list) (get certification-ids (map-get? contractor-certifications { contractor-principal: contractor-principal })))))
      (map-set contractor-certifications
        { contractor-principal: contractor-principal }
        { certification-ids: (unwrap-panic (as-max-len? (append existing-certs certification-id) u10)) }
      )
    )

    ;; Increment next certification ID
    (var-set next-certification-id (+ certification-id u1))

    (ok certification-id)
  )
)

(define-public (renew-certification (certification-id uint) (additional-training-hours uint))
  (let
    (
      (cert-data (unwrap! (map-get? certifications { certification-id: certification-id }) ERR-CERTIFICATION-NOT-FOUND))
      (current-time (unwrap-panic (get-block-info? time (- block-height u1))))
      (new-expiration (calculate-certification-expiration current-time (get certification-type cert-data)))
      (total-training (+ (get training-hours cert-data) additional-training-hours))
    )
    (asserts! (is-eq (get contractor-principal cert-data) tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (>= additional-training-hours u8) ERR-INSUFFICIENT-TRAINING) ;; Minimum 8 hours for renewal
    (asserts! (>= (stx-get-balance tx-sender) (var-get certification-fee)) ERR-INSUFFICIENT-TRAINING)

    ;; Transfer renewal fee
    (try! (stx-transfer? (var-get certification-fee) tx-sender CONTRACT-OWNER))

    ;; Update certification
    (map-set certifications
      { certification-id: certification-id }
      (merge cert-data {
        expiration-date: new-expiration,
        training-hours: total-training,
        status: "active"
      })
    )

    (ok true)
  )
)

(define-public (record-training
  (certification-id uint)
  (training-type (string-ascii 50))
  (hours-completed uint)
  (instructor (string-ascii 100))
  (certificate-number (string-ascii 30))
)
  (let
    (
      (cert-data (unwrap! (map-get? certifications { certification-id: certification-id }) ERR-CERTIFICATION-NOT-FOUND))
      (current-time (unwrap-panic (get-block-info? time (- block-height u1))))
      (training-id u1) ;; Simplified for this example
    )
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)

    ;; Record training
    (map-set training-records
      { certification-id: certification-id, training-id: training-id }
      {
        training-date: current-time,
        training-type: training-type,
        hours-completed: hours-completed,
        instructor: instructor,
        certificate-number: certificate-number
      }
    )

    ;; Update total training hours
    (map-set certifications
      { certification-id: certification-id }
      (merge cert-data { training-hours: (+ (get training-hours cert-data) hours-completed) })
    )

    (ok true)
  )
)

(define-public (report-safety-incident
  (certification-id uint)
  (incident-type (string-ascii 50))
  (severity (string-ascii 20))
)
  (let
    (
      (cert-data (unwrap! (map-get? certifications { certification-id: certification-id }) ERR-CERTIFICATION-NOT-FOUND))
      (current-time (unwrap-panic (get-block-info? time (- block-height u1))))
      (incident-id u1) ;; Simplified for this example
      (penalty (if (is-eq severity "high") u10 u5))
      (new-rating (if (> (get safety-rating cert-data) penalty) (- (get safety-rating cert-data) penalty) u0))
    )
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)

    ;; Record incident
    (map-set safety-incidents
      { certification-id: certification-id, incident-id: incident-id }
      {
        incident-date: current-time,
        incident-type: incident-type,
        severity: severity,
        resolved: false,
        penalty-applied: penalty
      }
    )

    ;; Update safety rating
    (map-set certifications
      { certification-id: certification-id }
      (merge cert-data { safety-rating: new-rating })
    )

    (ok true)
  )
)

(define-public (update-project-count (certification-id uint))
  (let
    (
      (cert-data (unwrap! (map-get? certifications { certification-id: certification-id }) ERR-CERTIFICATION-NOT-FOUND))
    )
    (asserts! (is-eq (get contractor-principal cert-data) tx-sender) ERR-NOT-AUTHORIZED)

    (map-set certifications
      { certification-id: certification-id }
      (merge cert-data { projects-completed: (+ (get projects-completed cert-data) u1) })
    )

    (ok true)
  )
)

;; Read-Only Functions
(define-read-only (get-certification-info (certification-id uint))
  (map-get? certifications { certification-id: certification-id })
)

(define-read-only (get-contractor-certifications (contractor-principal principal))
  (map-get? contractor-certifications { contractor-principal: contractor-principal })
)

(define-read-only (is-certification-valid (certification-id uint))
  (is-certification-active certification-id)
)

(define-read-only (get-training-record (certification-id uint) (training-id uint))
  (map-get? training-records { certification-id: certification-id, training-id: training-id })
)

(define-read-only (get-safety-incident (certification-id uint) (incident-id uint))
  (map-get? safety-incidents { certification-id: certification-id, incident-id: incident-id })
)

(define-read-only (get-certification-fee)
  (var-get certification-fee)
)

(define-read-only (get-min-training-hours)
  (var-get min-training-hours)
)
