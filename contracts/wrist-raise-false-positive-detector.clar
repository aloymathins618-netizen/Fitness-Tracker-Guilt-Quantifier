;; title: wrist-raise-false-positive-detector
;; version: 1.0.0
;; summary: Tracks accidental step credits earned while eating chips on couch
;; description: Monitors wrist movements and detects false positive step counts from
;;              non-exercise activities like eating, gesturing, or other sedentary behaviors.

;; Error codes
(define-constant ERR-NOT-AUTHORIZED (err u200))
(define-constant ERR-INVALID-INPUT (err u201))
(define-constant ERR-USER-NOT-FOUND (err u202))
(define-constant ERR-ACTIVITY-NOT-FOUND (err u203))
(define-constant ERR-ALREADY-EXISTS (err u204))
(define-constant ERR-DIVISION-BY-ZERO (err u205))

;; Activity types
(define-constant ACTIVITY-WALKING u1)
(define-constant ACTIVITY-RUNNING u2)
(define-constant ACTIVITY-EATING u3)
(define-constant ACTIVITY-TYPING u4)
(define-constant ACTIVITY-GESTURING u5)
(define-constant ACTIVITY-GAMING u6)
(define-constant ACTIVITY-OTHER-SEDENTARY u7)

;; Thresholds and constants
(define-constant MIN-STEPS u0)
(define-constant MAX-STEPS u100000)
(define-constant MAX-WRIST-RAISES u10000)
(define-constant GUILT-RATIO-THRESHOLD u50) ;; 50% false positives = high guilt
(define-constant ACCURACY-EXCELLENT u90)
(define-constant ACCURACY-GOOD u75)
(define-constant ACCURACY-FAIR u50)

;; Data maps
(define-map user-profiles
  principal
  {
    total-recorded-steps: uint,
    total-legitimate-steps: uint,
    total-false-positive-steps: uint,
    total-activities: uint,
    registration-height: uint,
    device-model: (string-ascii 50),
    last-activity-height: uint
  }
)

(define-map activity-records
  { user: principal, activity-id: uint }
  {
    activity-type: uint,
    recorded-steps: uint,
    actual-steps: uint,
    wrist-raises: uint,
    duration-minutes: uint,
    timestamp: uint,
    is-sedentary: bool,
    false-positive-count: uint
  }
)

(define-map activity-type-stats
  { user: principal, activity-type: uint }
  {
    total-occurrences: uint,
    total-false-positives: uint,
    average-accuracy: uint
  }
)

(define-map device-accuracy
  (string-ascii 50)
  {
    total-users: uint,
    total-steps-recorded: uint,
    total-false-positives: uint,
    average-accuracy: uint
  }
)

;; Data vars
(define-data-var total-registered-users uint u0)
(define-data-var total-activities-tracked uint u0)
(define-data-var global-false-positive-rate uint u0)

;; Private functions

;; Calculate false positive count
(define-private (calculate-false-positives (recorded-steps uint) (actual-steps uint))
  (if (>= recorded-steps actual-steps)
    (- recorded-steps actual-steps)
    u0
  )
)

;; Calculate accuracy percentage
(define-private (calculate-accuracy (recorded-steps uint) (actual-steps uint))
  (if (is-eq recorded-steps u0)
    u100
    (let
      (
        (accuracy-ratio (if (> recorded-steps actual-steps)
          (/ (* actual-steps u100) recorded-steps)
          u100
        ))
      )
      accuracy-ratio
    )
  )
)

;; Calculate guilt ratio (percentage of false positives)
(define-private (calculate-guilt-ratio (total-steps uint) (false-positive-steps uint))
  (if (is-eq total-steps u0)
    u0
    (/ (* false-positive-steps u100) total-steps)
  )
)

;; Determine if activity is sedentary based on type
(define-private (is-sedentary-activity (activity-type uint))
  (or
    (is-eq activity-type ACTIVITY-EATING)
    (or
      (is-eq activity-type ACTIVITY-TYPING)
      (or
        (is-eq activity-type ACTIVITY-GESTURING)
        (or
          (is-eq activity-type ACTIVITY-GAMING)
          (is-eq activity-type ACTIVITY-OTHER-SEDENTARY)
        )
      )
    )
  )
)

;; Get accuracy rating description
(define-private (get-accuracy-rating (accuracy uint))
  (if (>= accuracy ACCURACY-EXCELLENT)
    "excellent"
    (if (>= accuracy ACCURACY-GOOD)
      "good"
      (if (>= accuracy ACCURACY-FAIR)
        "fair"
        "poor"
      )
    )
  )
)

;; Validate step counts
(define-private (is-valid-step-count (steps uint))
  (and (>= steps MIN-STEPS) (<= steps MAX-STEPS))
)

(define-private (is-valid-wrist-raises (raises uint))
  (<= raises MAX-WRIST-RAISES)
)

;; Public functions

;; Register user with device information
(define-public (register-user (device-model (string-ascii 50)))
  (let
    (
      (caller tx-sender)
      (existing-user (map-get? user-profiles caller))
    )
    (asserts! (is-none existing-user) ERR-ALREADY-EXISTS)
    (asserts! (> (len device-model) u0) ERR-INVALID-INPUT)
    
    ;; Create user profile
    (map-set user-profiles caller {
      total-recorded-steps: u0,
      total-legitimate-steps: u0,
      total-false-positive-steps: u0,
      total-activities: u0,
      registration-height: stacks-block-height,
      device-model: device-model,
      last-activity-height: stacks-block-height
    })
    
    ;; Update device stats
    (let
      (
        (device-stats (default-to
          { total-users: u0, total-steps-recorded: u0, total-false-positives: u0, average-accuracy: u100 }
          (map-get? device-accuracy device-model)
        ))
      )
      (map-set device-accuracy device-model (merge device-stats {
        total-users: (+ (get total-users device-stats) u1)
      }))
    )
    
    (var-set total-registered-users (+ (var-get total-registered-users) u1))
    (ok true)
  )
)

;; Record an activity with step counts and wrist movements
(define-public (record-activity 
    (activity-type uint) 
    (recorded-steps uint) 
    (actual-steps uint)
    (wrist-raises uint)
    (duration-minutes uint)
  )
  (let
    (
      (caller tx-sender)
      (user-profile (unwrap! (map-get? user-profiles caller) ERR-USER-NOT-FOUND))
      (activity-id (get total-activities user-profile))
      (false-positives (calculate-false-positives recorded-steps actual-steps))
      (is-sedentary (is-sedentary-activity activity-type))
    )
    ;; Validate inputs
    (asserts! (and (> activity-type u0) (<= activity-type u7)) ERR-INVALID-INPUT)
    (asserts! (is-valid-step-count recorded-steps) ERR-INVALID-INPUT)
    (asserts! (is-valid-step-count actual-steps) ERR-INVALID-INPUT)
    (asserts! (is-valid-wrist-raises wrist-raises) ERR-INVALID-INPUT)
    (asserts! (> duration-minutes u0) ERR-INVALID-INPUT)
    
    ;; Record activity
    (map-set activity-records
      { user: caller, activity-id: activity-id }
      {
        activity-type: activity-type,
        recorded-steps: recorded-steps,
        actual-steps: actual-steps,
        wrist-raises: wrist-raises,
        duration-minutes: duration-minutes,
        timestamp: stacks-block-height,
        is-sedentary: is-sedentary,
        false-positive-count: false-positives
      }
    )
    
    ;; Update user profile
    (map-set user-profiles caller (merge user-profile {
      total-recorded-steps: (+ (get total-recorded-steps user-profile) recorded-steps),
      total-legitimate-steps: (+ (get total-legitimate-steps user-profile) actual-steps),
      total-false-positive-steps: (+ (get total-false-positive-steps user-profile) false-positives),
      total-activities: (+ activity-id u1),
      last-activity-height: stacks-block-height
    }))
    
    ;; Update activity type statistics
    (let
      (
        (type-stats (default-to
          { total-occurrences: u0, total-false-positives: u0, average-accuracy: u100 }
          (map-get? activity-type-stats { user: caller, activity-type: activity-type })
        ))
        (new-occurrences (+ (get total-occurrences type-stats) u1))
        (new-false-positives (+ (get total-false-positives type-stats) false-positives))
      )
      (map-set activity-type-stats
        { user: caller, activity-type: activity-type }
        {
          total-occurrences: new-occurrences,
          total-false-positives: new-false-positives,
          average-accuracy: (calculate-accuracy 
            (+ (get total-recorded-steps user-profile) recorded-steps)
            (+ (get total-legitimate-steps user-profile) actual-steps)
          )
        }
      )
    )
    
    ;; Update device accuracy stats
    (let
      (
        (device-model (get device-model user-profile))
        (device-stats (unwrap! (map-get? device-accuracy device-model) ERR-USER-NOT-FOUND))
      )
      (map-set device-accuracy device-model (merge device-stats {
        total-steps-recorded: (+ (get total-steps-recorded device-stats) recorded-steps),
        total-false-positives: (+ (get total-false-positives device-stats) false-positives)
      }))
    )
    
    (var-set total-activities-tracked (+ (var-get total-activities-tracked) u1))
    
    (ok { activity-id: activity-id, false-positives: false-positives })
  )
)

;; Update device accuracy rating
(define-public (update-device-accuracy (device-model (string-ascii 50)))
  (let
    (
      (device-stats (unwrap! (map-get? device-accuracy device-model) ERR-USER-NOT-FOUND))
      (total-recorded (get total-steps-recorded device-stats))
      (total-false (get total-false-positives device-stats))
    )
    (asserts! (> total-recorded u0) ERR-DIVISION-BY-ZERO)
    
    (let
      (
        (actual-steps (- total-recorded total-false))
        (new-accuracy (calculate-accuracy total-recorded actual-steps))
      )
      (map-set device-accuracy device-model (merge device-stats {
        average-accuracy: new-accuracy
      }))
      (ok new-accuracy)
    )
  )
)

;; Read-only functions

;; Get user profile
(define-read-only (get-user-profile (user principal))
  (ok (map-get? user-profiles user))
)

;; Get activity record
(define-read-only (get-activity-record (user principal) (activity-id uint))
  (ok (map-get? activity-records { user: user, activity-id: activity-id }))
)

;; Get activity type statistics
(define-read-only (get-activity-type-stats (user principal) (activity-type uint))
  (ok (map-get? activity-type-stats { user: user, activity-type: activity-type }))
)

;; Get device accuracy information
(define-read-only (get-device-accuracy (device-model (string-ascii 50)))
  (ok (map-get? device-accuracy device-model))
)

;; Calculate user's guilt ratio
(define-read-only (get-user-guilt-ratio (user principal))
  (let
    (
      (profile (unwrap! (map-get? user-profiles user) ERR-USER-NOT-FOUND))
      (total-steps (get total-recorded-steps profile))
      (false-steps (get total-false-positive-steps profile))
    )
    (ok (calculate-guilt-ratio total-steps false-steps))
  )
)

;; Calculate user's device accuracy
(define-read-only (get-user-accuracy (user principal))
  (let
    (
      (profile (unwrap! (map-get? user-profiles user) ERR-USER-NOT-FOUND))
      (recorded (get total-recorded-steps profile))
      (legitimate (get total-legitimate-steps profile))
    )
    (ok (calculate-accuracy recorded legitimate))
  )
)

;; Get sedentary activity false positive rate
(define-read-only (get-sedentary-false-positive-rate (user principal))
  (let
    (
      (profile (unwrap! (map-get? user-profiles user) ERR-USER-NOT-FOUND))
      (eating-stats (default-to { total-occurrences: u0, total-false-positives: u0, average-accuracy: u0 }
        (map-get? activity-type-stats { user: user, activity-type: ACTIVITY-EATING })))
      (typing-stats (default-to { total-occurrences: u0, total-false-positives: u0, average-accuracy: u0 }
        (map-get? activity-type-stats { user: user, activity-type: ACTIVITY-TYPING })))
      (total-sedentary-false-positives (+ 
        (get total-false-positives eating-stats)
        (get total-false-positives typing-stats)
      ))
      (total-false-positives (get total-false-positive-steps profile))
    )
    (if (> total-false-positives u0)
      (ok (/ (* total-sedentary-false-positives u100) total-false-positives))
      (ok u0)
    )
  )
)

;; Get total registered users
(define-read-only (get-total-users)
  (ok (var-get total-registered-users))
)

;; Get total activities tracked
(define-read-only (get-total-activities)
  (ok (var-get total-activities-tracked))
)

;; Check if user is registered
(define-read-only (is-user-registered (user principal))
  (ok (is-some (map-get? user-profiles user)))
)

;; Get activity type name (helper for frontend)
(define-read-only (get-activity-type-name (activity-type uint))
  (ok
    (if (is-eq activity-type ACTIVITY-WALKING)
      "Walking"
      (if (is-eq activity-type ACTIVITY-RUNNING)
        "Running"
        (if (is-eq activity-type ACTIVITY-EATING)
          "Eating"
          (if (is-eq activity-type ACTIVITY-TYPING)
            "Typing"
            (if (is-eq activity-type ACTIVITY-GESTURING)
              "Gesturing"
              (if (is-eq activity-type ACTIVITY-GAMING)
                "Gaming"
                "Other Sedentary"
              )
            )
          )
        )
      )
    )
  )
)

