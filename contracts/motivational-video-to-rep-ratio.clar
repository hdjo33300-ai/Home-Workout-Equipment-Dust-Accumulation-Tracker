;; Motivational Video to Rep Ratio Contract
;; Correlates hype consumption with actual reps performed

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-not-found (err u201))
(define-constant err-invalid-data (err u202))
(define-constant err-unauthorized (err u203))
(define-constant err-zero-reps (err u204))
(define-constant err-already-logged (err u205))

;; Video category constants
(define-constant category-cardio u1)
(define-constant category-strength u2)
(define-constant category-yoga u3)
(define-constant category-hiit u4)
(define-constant category-general u5)

;; Data Variables
(define-data-var total-videos-watched uint u0)
(define-data-var total-reps-performed uint u0)
(define-data-var total-workout-sessions uint u0)

;; Data Maps
(define-map video-logs
  { log-id: uint }
  {
    user: principal,
    video-title: (string-ascii 100),
    category: uint,
    duration: uint,
    watch-time: uint,
    has-workout: bool
  }
)

(define-map workout-logs
  { log-id: uint }
  {
    user: principal,
    video-log-id: uint,
    reps-performed: uint,
    sets-completed: uint,
    exercise-type: (string-ascii 50),
    workout-time: uint,
    intensity: uint
  }
)

(define-map user-video-stats
  { user: principal }
  {
    total-videos: uint,
    total-reps: uint,
    total-workouts: uint,
    videos-without-workout: uint,
    last-video-block: uint,
    last-workout-block: uint
  }
)

(define-map category-effectiveness
  { category: uint }
  {
    videos-watched: uint,
    workouts-completed: uint,
    total-reps: uint
  }
)

(define-map user-log-count
  { user: principal }
  { video-count: uint, workout-count: uint }
)

(define-map video-to-workout
  { video-log-id: uint }
  { workout-log-id: uint }
)

;; Private Functions

(define-private (increment-video-count)
  (begin
    (var-set total-videos-watched (+ (var-get total-videos-watched) u1))
    (var-get total-videos-watched)
  )
)

(define-private (increment-workout-count)
  (begin
    (var-set total-workout-sessions (+ (var-get total-workout-sessions) u1))
    (var-get total-workout-sessions)
  )
)

(define-private (update-category-stats (category uint) (reps uint) (has-workout bool))
  (let
    (
      (current (default-to
        { videos-watched: u0, workouts-completed: u0, total-reps: u0 }
        (map-get? category-effectiveness { category: category })
      ))
    )
    (map-set category-effectiveness
      { category: category }
      {
        videos-watched: (+ (get videos-watched current) u1),
        workouts-completed: (if has-workout (+ (get workouts-completed current) u1) (get workouts-completed current)),
        total-reps: (+ (get total-reps current) reps)
      }
    )
  )
)

(define-private (update-user-video-stats (user principal))
  (let
    (
      (current-stats (default-to
        {
          total-videos: u0,
          total-reps: u0,
          total-workouts: u0,
          videos-without-workout: u0,
          last-video-block: u0,
          last-workout-block: u0
        }
        (map-get? user-video-stats { user: user })
      ))
    )
    (map-set user-video-stats
      { user: user }
      {
        total-videos: (+ (get total-videos current-stats) u1),
        total-reps: (get total-reps current-stats),
        total-workouts: (get total-workouts current-stats),
        videos-without-workout: (+ (get videos-without-workout current-stats) u1),
        last-video-block: stacks-block-height,
        last-workout-block: (get last-workout-block current-stats)
      }
    )
  )
)

(define-private (calculate-ratio-helper (videos uint) (reps uint))
  (if (is-eq reps u0)
    u0
    (if (is-eq videos u0)
      u0
      (/ (* videos u1000) reps)
    )
  )
)

;; Public Functions

(define-public (watch-motivational-video (video-title (string-ascii 100)) (category uint) (duration uint))
  (let
    (
      (log-id (increment-video-count))
      (user-counts (default-to { video-count: u0, workout-count: u0 } (map-get? user-log-count { user: tx-sender })))
    )
    (asserts! (and (>= category category-cardio) (<= category category-general)) err-invalid-data)
    (asserts! (> duration u0) err-invalid-data)
    
    (map-set video-logs
      { log-id: log-id }
      {
        user: tx-sender,
        video-title: video-title,
        category: category,
        duration: duration,
        watch-time: stacks-block-height,
        has-workout: false
      }
    )
    
    (map-set user-log-count
      { user: tx-sender }
      { video-count: (+ (get video-count user-counts) u1), workout-count: (get workout-count user-counts) }
    )
    
    (update-user-video-stats tx-sender)
    (update-category-stats category u0 false)
    (ok log-id)
  )
)

(define-public (record-workout-reps (video-log-id uint) (reps uint) (sets uint) (exercise-type (string-ascii 50)) (intensity uint))
  (let
    (
      (video-log (unwrap! (map-get? video-logs { log-id: video-log-id }) err-not-found))
      (workout-id (increment-workout-count))
      (user-counts (unwrap! (map-get? user-log-count { user: tx-sender }) err-not-found))
      (user-stats (unwrap! (map-get? user-video-stats { user: tx-sender }) err-not-found))
    )
    (asserts! (is-eq (get user video-log) tx-sender) err-unauthorized)
    (asserts! (> reps u0) err-zero-reps)
    (asserts! (> sets u0) err-invalid-data)
    (asserts! (and (>= intensity u1) (<= intensity u10)) err-invalid-data)
    (asserts! (is-none (map-get? video-to-workout { video-log-id: video-log-id })) err-already-logged)
    
    (map-set workout-logs
      { log-id: workout-id }
      {
        user: tx-sender,
        video-log-id: video-log-id,
        reps-performed: reps,
        sets-completed: sets,
        exercise-type: exercise-type,
        workout-time: stacks-block-height,
        intensity: intensity
      }
    )
    
    (map-set video-to-workout
      { video-log-id: video-log-id }
      { workout-log-id: workout-id }
    )
    
    (map-set video-logs
      { log-id: video-log-id }
      (merge video-log { has-workout: true })
    )
    
    (map-set user-log-count
      { user: tx-sender }
      { video-count: (get video-count user-counts), workout-count: (+ (get workout-count user-counts) u1) }
    )
    
    (var-set total-reps-performed (+ (var-get total-reps-performed) reps))
    
    (map-set user-video-stats
      { user: tx-sender }
      {
        total-videos: (get total-videos user-stats),
        total-reps: (+ (get total-reps user-stats) reps),
        total-workouts: (+ (get total-workouts user-stats) u1),
        videos-without-workout: (- (get videos-without-workout user-stats) u1),
        last-video-block: (get last-video-block user-stats),
        last-workout-block: stacks-block-height
      }
    )
    
    (update-category-stats (get category video-log) reps true)
    (ok workout-id)
  )
)

;; Read-only Functions

(define-read-only (get-video-log (log-id uint))
  (ok (map-get? video-logs { log-id: log-id }))
)

(define-read-only (get-workout-log (log-id uint))
  (ok (map-get? workout-logs { log-id: log-id }))
)

(define-read-only (get-user-stats (user principal))
  (ok (map-get? user-video-stats { user: user }))
)

(define-read-only (get-user-ratio (user principal))
  (match (map-get? user-video-stats { user: user })
    stats (ok (calculate-ratio-helper (get total-videos stats) (get total-reps stats)))
    (ok u0)
  )
)

(define-read-only (get-global-ratio)
  (ok (calculate-ratio-helper (var-get total-videos-watched) (var-get total-reps-performed)))
)

(define-read-only (get-category-stats (category uint))
  (ok (map-get? category-effectiveness { category: category }))
)

(define-read-only (get-category-conversion-rate (category uint))
  (match (map-get? category-effectiveness { category: category })
    stats (ok (if (is-eq (get videos-watched stats) u0)
      u0
      (/ (* (get workouts-completed stats) u10000) (get videos-watched stats))
    ))
    (ok u0)
  )
)

(define-read-only (get-total-videos-watched)
  (ok (var-get total-videos-watched))
)

(define-read-only (get-total-reps-performed)
  (ok (var-get total-reps-performed))
)

(define-read-only (get-total-workout-sessions)
  (ok (var-get total-workout-sessions))
)

(define-read-only (get-user-log-counts (user principal))
  (ok (map-get? user-log-count { user: user }))
)

(define-read-only (get-workout-from-video (video-log-id uint))
  (match (map-get? video-to-workout { video-log-id: video-log-id })
    link (ok (map-get? workout-logs { log-id: (get workout-log-id link) }))
    (ok none)
  )
)

(define-read-only (get-procrastination-score (user principal))
  (match (map-get? user-video-stats { user: user })
    stats (ok (get videos-without-workout stats))
    (ok u0)
  )
)

