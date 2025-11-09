;; Yoga Mat Unrolling Frequency Contract
;; Counts unrolls that end in phone browsing vs actual workouts

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-invalid-session (err u103))
(define-constant err-unauthorized (err u104))
(define-constant err-invalid-duration (err u105))

;; Session outcome types
(define-constant outcome-phone-browsing u0)
(define-constant outcome-actual-workout u1)
(define-constant outcome-pending u2)

;; Data Variables
(define-data-var total-unrolls uint u0)
(define-data-var total-successful-workouts uint u0)
(define-data-var total-phone-browsing uint u0)

;; Data Maps
(define-map unroll-sessions
  { session-id: uint }
  {
    user: principal,
    unroll-time: uint,
    outcome: uint,
    duration: uint,
    session-type: (string-ascii 50)
  }
)

(define-map user-statistics
  { user: principal }
  {
    total-unrolls: uint,
    successful-workouts: uint,
    phone-browsing-sessions: uint,
    total-workout-duration: uint,
    last-unroll-block: uint,
    streak-count: uint
  }
)

(define-map session-index
  { user: principal, index: uint }
  { session-id: uint }
)

(define-map user-session-count
  { user: principal }
  { count: uint }
)

;; Private Functions

(define-private (increment-total-unrolls)
  (begin
    (var-set total-unrolls (+ (var-get total-unrolls) u1))
    (var-get total-unrolls)
  )
)

(define-private (update-user-stats-on-unroll (user principal))
  (let
    (
      (current-stats (default-to
        {
          total-unrolls: u0,
          successful-workouts: u0,
          phone-browsing-sessions: u0,
          total-workout-duration: u0,
          last-unroll-block: u0,
          streak-count: u0
        }
        (map-get? user-statistics { user: user })
      ))
    )
    (map-set user-statistics
      { user: user }
      {
        total-unrolls: (+ (get total-unrolls current-stats) u1),
        successful-workouts: (get successful-workouts current-stats),
        phone-browsing-sessions: (get phone-browsing-sessions current-stats),
        total-workout-duration: (get total-workout-duration current-stats),
        last-unroll-block: stacks-block-height,
        streak-count: (if (< (- stacks-block-height (get last-unroll-block current-stats)) u144)
          (+ (get streak-count current-stats) u1)
          u1
        )
      }
    )
  )
)

(define-private (calculate-success-rate-helper (total uint) (successful uint))
  (if (is-eq total u0)
    u0
    (/ (* successful u10000) total)
  )
)

;; Public Functions

(define-public (record-unroll (session-type (string-ascii 50)))
  (let
    (
      (session-id (increment-total-unrolls))
      (user-count (default-to { count: u0 } (map-get? user-session-count { user: tx-sender })))
    )
    (map-set unroll-sessions
      { session-id: session-id }
      {
        user: tx-sender,
        unroll-time: stacks-block-height,
        outcome: outcome-pending,
        duration: u0,
        session-type: session-type
      }
    )
    (map-set session-index
      { user: tx-sender, index: (get count user-count) }
      { session-id: session-id }
    )
    (map-set user-session-count
      { user: tx-sender }
      { count: (+ (get count user-count) u1) }
    )
    (update-user-stats-on-unroll tx-sender)
    (ok session-id)
  )
)

(define-public (record-session-outcome (session-id uint) (outcome uint) (duration uint))
  (let
    (
      (session (unwrap! (map-get? unroll-sessions { session-id: session-id }) err-not-found))
    )
    (asserts! (is-eq (get user session) tx-sender) err-unauthorized)
    (asserts! (is-eq (get outcome session) outcome-pending) err-invalid-session)
    (asserts! (> duration u0) err-invalid-duration)
    (asserts! (or (is-eq outcome outcome-phone-browsing) (is-eq outcome outcome-actual-workout)) err-invalid-session)
    
    (map-set unroll-sessions
      { session-id: session-id }
      (merge session { outcome: outcome, duration: duration })
    )
    
    (let
      (
        (current-stats (unwrap! (map-get? user-statistics { user: tx-sender }) err-not-found))
      )
      (if (is-eq outcome outcome-actual-workout)
        (begin
          (var-set total-successful-workouts (+ (var-get total-successful-workouts) u1))
          (map-set user-statistics
            { user: tx-sender }
            {
              total-unrolls: (get total-unrolls current-stats),
              successful-workouts: (+ (get successful-workouts current-stats) u1),
              phone-browsing-sessions: (get phone-browsing-sessions current-stats),
              total-workout-duration: (+ (get total-workout-duration current-stats) duration),
              last-unroll-block: (get last-unroll-block current-stats),
              streak-count: (get streak-count current-stats)
            }
          )
        )
        (begin
          (var-set total-phone-browsing (+ (var-get total-phone-browsing) u1))
          (map-set user-statistics
            { user: tx-sender }
            {
              total-unrolls: (get total-unrolls current-stats),
              successful-workouts: (get successful-workouts current-stats),
              phone-browsing-sessions: (+ (get phone-browsing-sessions current-stats) u1),
              total-workout-duration: (get total-workout-duration current-stats),
              last-unroll-block: (get last-unroll-block current-stats),
              streak-count: u0
            }
          )
        )
      )
    )
    (ok true)
  )
)

;; Read-only Functions

(define-read-only (get-session-details (session-id uint))
  (ok (map-get? unroll-sessions { session-id: session-id }))
)

(define-read-only (get-user-stats (user principal))
  (ok (map-get? user-statistics { user: user }))
)

(define-read-only (get-user-session-by-index (user principal) (index uint))
  (match (map-get? session-index { user: user, index: index })
    session-ref (ok (map-get? unroll-sessions { session-id: (get session-id session-ref) }))
    (ok none)
  )
)

(define-read-only (get-total-unrolls)
  (ok (var-get total-unrolls))
)

(define-read-only (get-total-successful-workouts)
  (ok (var-get total-successful-workouts))
)

(define-read-only (get-total-phone-browsing)
  (ok (var-get total-phone-browsing))
)

(define-read-only (get-user-success-rate (user principal))
  (match (map-get? user-statistics { user: user })
    stats (ok (calculate-success-rate-helper 
      (get total-unrolls stats)
      (get successful-workouts stats)
    ))
    (ok u0)
  )
)

(define-read-only (get-global-success-rate)
  (let
    (
      (total (var-get total-unrolls))
      (successful (var-get total-successful-workouts))
    )
    (ok (calculate-success-rate-helper total successful))
  )
)

(define-read-only (get-user-session-count (user principal))
  (ok (default-to { count: u0 } (map-get? user-session-count { user: user })))
)

(define-read-only (get-user-streak (user principal))
  (match (map-get? user-statistics { user: user })
    stats (ok (get streak-count stats))
    (ok u0)
  )
)

