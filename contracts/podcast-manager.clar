(define-map podcasts
  { podcast-id: uint }
  {
    podcast-name: (string-ascii 100),
    creator: principal,
    niche: (string-ascii 50),
    launch-date: uint,
    status: (string-ascii 20)
  }
)

(define-map show-development
  { dev-id: uint }
  {
    podcast-id: uint,
    format-type: (string-ascii 50),
    episode-length: uint,
    release-schedule: (string-ascii 50),
    quality-rating: uint
  }
)

(define-map guest-bookings
  { booking-id: uint }
  {
    podcast-id: uint,
    guest-name: (string-ascii 100),
    expertise-area: (string-ascii 100),
    booking-date: uint,
    episode-number: uint,
    status: (string-ascii 20)
  }
)

(define-map production-coordination
  { production-id: uint }
  {
    podcast-id: uint,
    task-type: (string-ascii 50),
    assigned-date: uint,
    completion-status: (string-ascii 20),
    quality-score: uint
  }
)

(define-map audience-metrics
  { metric-id: uint }
  {
    podcast-id: uint,
    metric-date: uint,
    subscriber-count: uint,
    monthly-downloads: uint,
    engagement-rate: uint,
    growth-percent: uint
  }
)

(define-data-var podcast-counter uint u0)
(define-data-var dev-counter uint u0)
(define-data-var booking-counter uint u0)
(define-data-var production-counter uint u0)
(define-data-var metric-counter uint u0)

(define-public (create-podcast (name (string-ascii 100)) (niche (string-ascii 50)))
  (let ((podcast-id (+ (var-get podcast-counter) u1)))
    (map-insert podcasts
      { podcast-id: podcast-id }
      {
        podcast-name: name,
        creator: tx-sender,
        niche: niche,
        launch-date: u0,
        status: "in-development"
      }
    )
    (var-set podcast-counter podcast-id)
    (ok podcast-id)
  )
)

(define-public (plan-show-development (podcast-id uint) (format (string-ascii 50)) (episode-len uint) (schedule (string-ascii 50)))
  (let ((dev-id (+ (var-get dev-counter) u1)))
    (match (map-get? podcasts { podcast-id: podcast-id })
      podcast (begin
        (map-insert show-development
          { dev-id: dev-id }
          {
            podcast-id: podcast-id,
            format-type: format,
            episode-length: episode-len,
            release-schedule: schedule,
            quality-rating: u0
          }
        )
        (var-set dev-counter dev-id)
        (ok dev-id)
      )
      (err ERR_PODCAST_NOT_FOUND)
    )
  )
)

(define-public (book-guest (podcast-id uint) (guest-name (string-ascii 100)) (expertise (string-ascii 100)) (episode uint))
  (let ((booking-id (+ (var-get booking-counter) u1)))
    (match (map-get? podcasts { podcast-id: podcast-id })
      podcast (begin
        (map-insert guest-bookings
          { booking-id: booking-id }
          {
            podcast-id: podcast-id,
            guest-name: guest-name,
            expertise-area: expertise,
            booking-date: u0,
            episode-number: episode,
            status: "confirmed"
          }
        )
        (var-set booking-counter booking-id)
        (ok booking-id)
      )
      (err ERR_PODCAST_NOT_FOUND)
    )
  )
)

(define-public (create-production-task (podcast-id uint) (task-type (string-ascii 50)))
  (let ((production-id (+ (var-get production-counter) u1)))
    (match (map-get? podcasts { podcast-id: podcast-id })
      podcast (begin
        (map-insert production-coordination
          { production-id: production-id }
          {
            podcast-id: podcast-id,
            task-type: task-type,
            assigned-date: u0,
            completion-status: "pending",
            quality-score: u0
          }
        )
        (var-set production-counter production-id)
        (ok production-id)
      )
      (err ERR_PODCAST_NOT_FOUND)
    )
  )
)

(define-public (update-production-status (production-id uint) (status (string-ascii 20)) (quality uint))
  (if (<= quality u100)
    (match (map-get? production-coordination { production-id: production-id })
      production (begin
        (map-set production-coordination
          { production-id: production-id }
          (merge production { completion-status: status, quality-score: quality })
        )
        (ok true)
      )
      (err ERR_PRODUCTION_NOT_FOUND)
    )
    (err ERR_INVALID_QUALITY_SCORE)
  )
)

(define-public (record-audience-metrics (podcast-id uint) (subscribers uint) (downloads uint) (engagement uint) (growth uint))
  (let ((metric-id (+ (var-get metric-counter) u1)))
    (if (and (<= engagement u100) (<= growth u100))
      (match (map-get? podcasts { podcast-id: podcast-id })
        podcast (begin
          (map-insert audience-metrics
            { metric-id: metric-id }
            {
              podcast-id: podcast-id,
              metric-date: u0,
              subscriber-count: subscribers,
              monthly-downloads: downloads,
              engagement-rate: engagement,
              growth-percent: growth
            }
          )
          (var-set metric-counter metric-id)
          (ok metric-id)
        )
        (err ERR_PODCAST_NOT_FOUND)
      )
      (err ERR_INVALID_METRICS)
    )
  )
)

(define-public (launch-podcast (podcast-id uint))
  (match (map-get? podcasts { podcast-id: podcast-id })
    podcast (begin
      (map-set podcasts
        { podcast-id: podcast-id }
        (merge podcast { status: "live" })
      )
      (ok true)
    )
    (err ERR_PODCAST_NOT_FOUND)
  )
)

(define-read-only (get-podcast (podcast-id uint))
  (map-get? podcasts { podcast-id: podcast-id })
)

(define-read-only (get-development (dev-id uint))
  (map-get? show-development { dev-id: dev-id })
)

(define-read-only (get-booking (booking-id uint))
  (map-get? guest-bookings { booking-id: booking-id })
)

(define-read-only (get-production (production-id uint))
  (map-get? production-coordination { production-id: production-id })
)

(define-read-only (get-metrics (metric-id uint))
  (map-get? audience-metrics { metric-id: metric-id })
)

(define-constant ERR_PODCAST_NOT_FOUND (err u1))
(define-constant ERR_PRODUCTION_NOT_FOUND (err u2))
(define-constant ERR_INVALID_QUALITY_SCORE (err u3))
(define-constant ERR_INVALID_METRICS (err u4))
