;; title: notification-induced-anxiety-score
;; version: 1.0.0
;; summary: Measures psychological damage from fitness tracker notifications
;; description: Tracks and calculates anxiety scores based on notification frequency,
;;              sitting time alerts, and user response patterns to fitness tracker prompts.

;; Error codes
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-INVALID-INPUT (err u101))
(define-constant ERR-USER-NOT-FOUND (err u102))
(define-constant ERR-NOTIFICATION-NOT-FOUND (err u103))
(define-constant ERR-ALREADY-EXISTS (err u104))
(define-constant ERR-OVERFLOW (err u105))

;; Anxiety level thresholds
(define-constant ANXIETY-LOW u25)
(define-constant ANXIETY-MEDIUM u50)
(define-constant ANXIETY-HIGH u75)
(define-constant ANXIETY-CRITICAL u90)

;; Scoring weights (out of 100)
(define-constant WEIGHT-SITTING-HOURS u40)
(define-constant WEIGHT-NOTIFICATION-FREQ u30)
(define-constant WEIGHT-RESPONSE-TIME u30)

;; Maximum allowed values
(define-constant MAX-SITTING-HOURS u24)
(define-constant MAX-NOTIFICATIONS-PER-DAY u200)
(define-constant MAX-RESPONSE-TIME u3600) ;; 1 hour in seconds

;; Data maps
(define-map users
  principal
  {
    total-notifications: uint,
    total-sitting-hours: uint,
    total-anxiety-score: uint,
    registration-block: uint,
    last-notification-block: uint,
    ignored-notifications: uint,
    acknowledged-notifications: uint
  }
)

(define-map notification-events
  { user: principal, notification-id: uint }
  {
    sitting-hours: uint,
    notification-timestamp: uint,
    response-timestamp: uint,
    anxiety-score: uint,
    notification-type: (string-ascii 50),
    was-acknowledged: bool
  }
)

(define-map daily-stats
  { user: principal, day: uint }
  {
    notification-count: uint,
    total-sitting-hours: uint,
    average-anxiety: uint,
    peak-anxiety: uint
  }
)

;; Data vars
(define-data-var total-users uint u0)
(define-data-var global-notification-count uint u0)

;; Private functions

;; Calculate anxiety score based on sitting hours, notification frequency, and response time
(define-private (calculate-anxiety-score (sitting-hours uint) (response-time uint) (daily-notification-count uint))
  (let
    (
      (sitting-score (/ (* sitting-hours WEIGHT-SITTING-HOURS) MAX-SITTING-HOURS))
      (freq-score (/ (* daily-notification-count WEIGHT-NOTIFICATION-FREQ) MAX-NOTIFICATIONS-PER-DAY))
      (response-score (/ (* response-time WEIGHT-RESPONSE-TIME) MAX-RESPONSE-TIME))
      (total-score (+ (+ sitting-score freq-score) response-score))
    )
    (if (> total-score u100)
      u100
      total-score
    )
  )
)

;; Get anxiety level description
(define-private (get-anxiety-level (score uint))
  (if (<= score ANXIETY-LOW)
    "low"
    (if (<= score ANXIETY-MEDIUM)
      "medium"
      (if (<= score ANXIETY-HIGH)
        "high"
        "critical"
      )
    )
  )
)

;; Validate input parameters
(define-private (is-valid-sitting-hours (hours uint))
  (<= hours MAX-SITTING-HOURS)
)

(define-private (is-valid-response-time (time uint))
  (<= time MAX-RESPONSE-TIME)
)

;; Public functions

;; Register a new user in the system
(define-public (register-user)
  (let
    (
      (caller tx-sender)
      (existing-user (map-get? users caller))
    )
    (asserts! (is-none existing-user) ERR-ALREADY-EXISTS)
    (map-set users caller {
      total-notifications: u0,
      total-sitting-hours: u0,
      total-anxiety-score: u0,
      registration-block: stacks-block-height,
      last-notification-block: stacks-block-height,
      ignored-notifications: u0,
      acknowledged-notifications: u0
    })
    (var-set total-users (+ (var-get total-users) u1))
    (ok true)
  )
)

;; Record a notification event with sitting hours and notification type
(define-public (record-notification (sitting-hours uint) (notification-type (string-ascii 50)))
  (let
    (
      (caller tx-sender)
      (user-data (unwrap! (map-get? users caller) ERR-USER-NOT-FOUND))
      (notification-id (get total-notifications user-data))
      (current-day (/ stacks-block-height u144)) ;; Approximately 144 blocks per day
      (daily-data (default-to 
        { notification-count: u0, total-sitting-hours: u0, average-anxiety: u0, peak-anxiety: u0 }
        (map-get? daily-stats { user: caller, day: current-day })
      ))
      (new-notification-count (+ (get notification-count daily-data) u1))
      (anxiety-score (calculate-anxiety-score sitting-hours u0 new-notification-count))
    )
    ;; Validate inputs
    (asserts! (is-valid-sitting-hours sitting-hours) ERR-INVALID-INPUT)
    (asserts! (> (len notification-type) u0) ERR-INVALID-INPUT)
    
    ;; Record notification event
    (map-set notification-events
      { user: caller, notification-id: notification-id }
      {
        sitting-hours: sitting-hours,
        notification-timestamp: stacks-block-height,
        response-timestamp: u0,
        anxiety-score: anxiety-score,
        notification-type: notification-type,
        was-acknowledged: false
      }
    )
    
    ;; Update user data
    (map-set users caller (merge user-data {
      total-notifications: (+ notification-id u1),
      total-sitting-hours: (+ (get total-sitting-hours user-data) sitting-hours),
      total-anxiety-score: (+ (get total-anxiety-score user-data) anxiety-score),
      last-notification-block: stacks-block-height
    }))
    
    ;; Update daily stats
    (map-set daily-stats
      { user: caller, day: current-day }
      {
        notification-count: new-notification-count,
        total-sitting-hours: (+ (get total-sitting-hours daily-data) sitting-hours),
        average-anxiety: (/ (+ (get total-anxiety-score user-data) anxiety-score) (+ notification-id u1)),
        peak-anxiety: (if (> anxiety-score (get peak-anxiety daily-data)) anxiety-score (get peak-anxiety daily-data))
      }
    )
    
    ;; Increment global counter
    (var-set global-notification-count (+ (var-get global-notification-count) u1))
    
    (ok { notification-id: notification-id, anxiety-score: anxiety-score })
  )
)

;; Acknowledge a notification (user responded to it)
(define-public (acknowledge-notification (notification-id uint) (response-time uint))
  (let
    (
      (caller tx-sender)
      (user-data (unwrap! (map-get? users caller) ERR-USER-NOT-FOUND))
      (notification-data (unwrap! (map-get? notification-events { user: caller, notification-id: notification-id }) ERR-NOTIFICATION-NOT-FOUND))
      (current-day (/ stacks-block-height u144))
      (daily-data (unwrap! (map-get? daily-stats { user: caller, day: current-day }) ERR-USER-NOT-FOUND))
    )
    ;; Validate
    (asserts! (is-valid-response-time response-time) ERR-INVALID-INPUT)
    (asserts! (not (get was-acknowledged notification-data)) ERR-ALREADY-EXISTS)
    
    ;; Recalculate anxiety with response time
    (let
      (
        (new-anxiety (calculate-anxiety-score 
          (get sitting-hours notification-data)
          response-time
          (get notification-count daily-data)
        ))
      )
      ;; Update notification
      (map-set notification-events
        { user: caller, notification-id: notification-id }
        (merge notification-data {
          response-timestamp: stacks-block-height,
          anxiety-score: new-anxiety,
          was-acknowledged: true
        })
      )
      
      ;; Update user acknowledgment count
      (map-set users caller (merge user-data {
        acknowledged-notifications: (+ (get acknowledged-notifications user-data) u1)
      }))
      
      (ok new-anxiety)
    )
  )
)

;; Ignore a notification (user didn't respond)
(define-public (ignore-notification (notification-id uint))
  (let
    (
      (caller tx-sender)
      (user-data (unwrap! (map-get? users caller) ERR-USER-NOT-FOUND))
    )
    ;; Update user ignored count
    (map-set users caller (merge user-data {
      ignored-notifications: (+ (get ignored-notifications user-data) u1)
    }))
    
    (ok true)
  )
)

;; Read-only functions

;; Get user profile
(define-read-only (get-user-profile (user principal))
  (ok (map-get? users user))
)

;; Get notification details
(define-read-only (get-notification (user principal) (notification-id uint))
  (ok (map-get? notification-events { user: user, notification-id: notification-id }))
)

;; Get daily statistics
(define-read-only (get-daily-stats (user principal) (day uint))
  (ok (map-get? daily-stats { user: user, day: day }))
)

;; Get current day number
(define-read-only (get-current-day)
  (ok (/ stacks-block-height u144))
)

;; Calculate average anxiety score for a user
(define-read-only (get-average-anxiety (user principal))
  (let
    (
      (user-data (unwrap! (map-get? users user) ERR-USER-NOT-FOUND))
      (total-notifications (get total-notifications user-data))
    )
    (if (> total-notifications u0)
      (ok (/ (get total-anxiety-score user-data) total-notifications))
      (ok u0)
    )
  )
)

;; Get acknowledgment rate (percentage of acknowledged vs total notifications)
(define-read-only (get-acknowledgment-rate (user principal))
  (let
    (
      (user-data (unwrap! (map-get? users user) ERR-USER-NOT-FOUND))
      (total (get total-notifications user-data))
      (acknowledged (get acknowledged-notifications user-data))
    )
    (if (> total u0)
      (ok (/ (* acknowledged u100) total))
      (ok u0)
    )
  )
)

;; Get total registered users
(define-read-only (get-total-users)
  (ok (var-get total-users))
)

;; Get global notification count
(define-read-only (get-global-notification-count)
  (ok (var-get global-notification-count))
)

;; Check if user is registered
(define-read-only (is-user-registered (user principal))
  (ok (is-some (map-get? users user)))
)

