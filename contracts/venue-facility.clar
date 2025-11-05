;; Concert Venue Facility Platform
;; Manages venue acoustics design, sight line optimization, and operational planning

(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))

(define-map venues
  { venue-id: uint }
  {
    consultant: principal,
    name: (string-ascii 100),
    capacity: uint,
    acoustics-rating: uint,
    sight-line-score: uint,
    tech-integration-level: uint,
    operational-status: (string-ascii 20),
    created-at: uint
  }
)

(define-map venue-assessments
  { venue-id: uint, assessment-id: uint }
  {
    assessor: principal,
    acoustics-notes: (string-ascii 200),
    sight-line-notes: (string-ascii 200),
    recommendations: (string-ascii 300),
    assessed-at: uint
  }
)

(define-data-var venue-nonce uint u0)
(define-data-var assessment-nonce uint u0)

(define-public (register-venue (name (string-ascii 100)) (capacity uint) (acoustics-rating uint) (sight-line-score uint) (tech-integration-level uint))
  (let
    (
      (venue-id (var-get venue-nonce))
    )
    (asserts! (<= acoustics-rating u100) (err u104))
    (asserts! (<= sight-line-score u100) (err u105))
    (asserts! (<= tech-integration-level u10) (err u106))
    (map-set venues
      { venue-id: venue-id }
      {
        consultant: tx-sender,
        name: name,
        capacity: capacity,
        acoustics-rating: acoustics-rating,
        sight-line-score: sight-line-score,
        tech-integration-level: tech-integration-level,
        operational-status: "planning",
        created-at: stacks-block-height
      }
    )
    (var-set venue-nonce (+ venue-id u1))
    (ok venue-id)
  )
)

(define-public (submit-assessment (venue-id uint) (acoustics-notes (string-ascii 200)) (sight-line-notes (string-ascii 200)) (recommendations (string-ascii 300)))
  (let
    (
      (assessment-id (var-get assessment-nonce))
      (venue (unwrap! (map-get? venues { venue-id: venue-id }) err-not-found))
    )
    (map-set venue-assessments
      { venue-id: venue-id, assessment-id: assessment-id }
      {
        assessor: tx-sender,
        acoustics-notes: acoustics-notes,
        sight-line-notes: sight-line-notes,
        recommendations: recommendations,
        assessed-at: stacks-block-height
      }
    )
    (var-set assessment-nonce (+ assessment-id u1))
    (ok assessment-id)
  )
)

(define-public (update-operational-status (venue-id uint) (new-status (string-ascii 20)))
  (let
    (
      (venue (unwrap! (map-get? venues { venue-id: venue-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender (get consultant venue)) err-unauthorized)
    (map-set venues
      { venue-id: venue-id }
      (merge venue { operational-status: new-status })
    )
    (ok true)
  )
)

(define-read-only (get-venue (venue-id uint))
  (ok (map-get? venues { venue-id: venue-id }))
)

(define-read-only (get-assessment (venue-id uint) (assessment-id uint))
  (ok (map-get? venue-assessments { venue-id: venue-id, assessment-id: assessment-id }))
)

(define-read-only (get-venue-count)
  (ok (var-get venue-nonce))
)
