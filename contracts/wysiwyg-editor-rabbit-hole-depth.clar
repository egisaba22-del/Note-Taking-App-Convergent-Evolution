;; title: wysiwyg-editor-rabbit-hole-depth
;; version: 1.0.0
;; summary: Tracks ContentEditable complexity and developer sanity descent
;; description: Measures how deep into WYSIWYG editor hell developers descend
;;              before admitting defeat. Monitors recursion depth, DOM manipulation
;;              counts, cursor positioning attempts, and browser compatibility nightmares.

;; constants
;;
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-invalid-depth (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-invalid-score (err u104))

;; Maximum depth levels
(define-constant max-depth-level u100)
(define-constant sanity-threshold u50)
(define-constant danger-zone u75)

;; data vars
;;
(define-data-var total-developers uint u0)
(define-data-var total-depth-recordings uint u0)
(define-data-var global-sanity-score uint u100)
(define-data-var deepest-descent uint u0)

;; data maps
;;

;; Tracks individual developer's journey into ContentEditable hell
(define-map developer-depth-profile
    { developer: principal }
    {
        current-depth: uint,
        max-depth-reached: uint,
        dom-manipulation-count: uint,
        cursor-positioning-attempts: uint,
        browser-compatibility-issues: uint,
        sanity-level: uint,
        timestamp: uint
    }
)

;; Records specific depth level events
(define-map depth-level-events
    { developer: principal, event-id: uint }
    {
        depth-level: uint,
        event-type: (string-ascii 50),
        description: (string-ascii 200),
        timestamp: uint
    }
)

;; Tracks browser compatibility nightmares
(define-map browser-issues
    { developer: principal, browser: (string-ascii 20) }
    {
        issue-count: uint,
        last-issue: (string-ascii 200),
        severity: uint
    }
)

;; Global statistics per depth level
(define-map depth-statistics
    { depth-level: uint }
    {
        developer-count: uint,
        total-events: uint,
        average-sanity: uint
    }
)

;; public functions
;;

;; Initialize a developer profile
(define-public (register-developer)
    (let
        (
            (developer tx-sender)
        )
        (asserts! (is-none (map-get? developer-depth-profile { developer: developer })) err-already-exists)
        (map-set developer-depth-profile
            { developer: developer }
            {
                current-depth: u0,
                max-depth-reached: u0,
                dom-manipulation-count: u0,
                cursor-positioning-attempts: u0,
                browser-compatibility-issues: u0,
                sanity-level: u100,
                timestamp: stacks-block-height
            }
        )
        (var-set total-developers (+ (var-get total-developers) u1))
        (ok true)
    )
)

;; Record a new depth level
(define-public (record-depth-level (depth uint) (event-type (string-ascii 50)) (description (string-ascii 200)))
    (let
        (
            (developer tx-sender)
            (profile (unwrap! (map-get? developer-depth-profile { developer: developer }) err-not-found))
            (event-id (var-get total-depth-recordings))
        )
        (asserts! (<= depth max-depth-level) err-invalid-depth)
        
        ;; Update developer profile
        (map-set developer-depth-profile
            { developer: developer }
            (merge profile {
                current-depth: depth,
                max-depth-reached: (if (> depth (get max-depth-reached profile)) depth (get max-depth-reached profile)),
                timestamp: stacks-block-height
            })
        )
        
        ;; Record the event
        (map-set depth-level-events
            { developer: developer, event-id: event-id }
            {
                depth-level: depth,
                event-type: event-type,
                description: description,
                timestamp: stacks-block-height
            }
        )
        
        ;; Update global statistics
        (var-set total-depth-recordings (+ event-id u1))
        (if (> depth (var-get deepest-descent))
            (var-set deepest-descent depth)
            true
        )
        
        ;; Update depth statistics
        (update-depth-stats depth)
        
        (ok depth)
    )
)

;; Increment DOM manipulation counter
(define-public (record-dom-manipulation (count uint))
    (let
        (
            (developer tx-sender)
            (profile (unwrap! (map-get? developer-depth-profile { developer: developer }) err-not-found))
        )
        (map-set developer-depth-profile
            { developer: developer }
            (merge profile {
                dom-manipulation-count: (+ (get dom-manipulation-count profile) count),
                timestamp: stacks-block-height
            })
        )
        (ok true)
    )
)

;; Record cursor positioning attempt
(define-public (record-cursor-attempt)
    (let
        (
            (developer tx-sender)
            (profile (unwrap! (map-get? developer-depth-profile { developer: developer }) err-not-found))
            (new-attempts (+ (get cursor-positioning-attempts profile) u1))
        )
        (map-set developer-depth-profile
            { developer: developer }
            (merge profile {
                cursor-positioning-attempts: new-attempts,
                sanity-level: (calculate-sanity-loss new-attempts),
                timestamp: stacks-block-height
            })
        )
        (ok new-attempts)
    )
)

;; Report browser compatibility issue
(define-public (report-browser-issue (browser (string-ascii 20)) (issue (string-ascii 200)) (severity uint))
    (let
        (
            (developer tx-sender)
            (profile (unwrap! (map-get? developer-depth-profile { developer: developer }) err-not-found))
            (current-issues (default-to 
                { issue-count: u0, last-issue: "", severity: u0 }
                (map-get? browser-issues { developer: developer, browser: browser })
            ))
        )
        (asserts! (<= severity u10) err-invalid-score)
        
        ;; Update browser issues
        (map-set browser-issues
            { developer: developer, browser: browser }
            {
                issue-count: (+ (get issue-count current-issues) u1),
                last-issue: issue,
                severity: severity
            }
        )
        
        ;; Update profile
        (map-set developer-depth-profile
            { developer: developer }
            (merge profile {
                browser-compatibility-issues: (+ (get browser-compatibility-issues profile) u1),
                timestamp: stacks-block-height
            })
        )
        
        (ok true)
    )
)

;; Update sanity level manually (for when things get really bad)
(define-public (update-sanity-level (new-level uint))
    (let
        (
            (developer tx-sender)
            (profile (unwrap! (map-get? developer-depth-profile { developer: developer }) err-not-found))
        )
        (asserts! (<= new-level u100) err-invalid-score)
        (map-set developer-depth-profile
            { developer: developer }
            (merge profile {
                sanity-level: new-level,
                timestamp: stacks-block-height
            })
        )
        (ok new-level)
    )
)

;; read only functions
;;

;; Get developer profile
(define-read-only (get-developer-profile (developer principal))
    (map-get? developer-depth-profile { developer: developer })
)

;; Get specific depth event
(define-read-only (get-depth-event (developer principal) (event-id uint))
    (map-get? depth-level-events { developer: developer, event-id: event-id })
)

;; Get browser issues for developer
(define-read-only (get-browser-issues (developer principal) (browser (string-ascii 20)))
    (map-get? browser-issues { developer: developer, browser: browser })
)

;; Get global statistics
(define-read-only (get-global-stats)
    (ok {
        total-developers: (var-get total-developers),
        total-recordings: (var-get total-depth-recordings),
        global-sanity: (var-get global-sanity-score),
        deepest-descent: (var-get deepest-descent)
    })
)

;; Get depth statistics
(define-read-only (get-depth-stats (depth uint))
    (map-get? depth-statistics { depth-level: depth })
)

;; Check if developer is in danger zone
(define-read-only (is-in-danger-zone (developer principal))
    (match (map-get? developer-depth-profile { developer: developer })
        profile (ok (>= (get current-depth profile) danger-zone))
        (err err-not-found)
    )
)

;; Check sanity status
(define-read-only (check-sanity-status (developer principal))
    (match (map-get? developer-depth-profile { developer: developer })
        profile 
            (ok {
                sanity-level: (get sanity-level profile),
                status: (if (< (get sanity-level profile) u25)
                    "critical"
                    (if (< (get sanity-level profile) u50)
                        "warning"
                        "stable"
                    )
                )
            })
        (err err-not-found)
    )
)

;; private functions
;;

;; Calculate sanity loss based on attempts
(define-private (calculate-sanity-loss (attempts uint))
    (if (>= attempts u100)
        u0
        (- u100 (/ (* attempts u100) u100))
    )
)

;; Update depth statistics
(define-private (update-depth-stats (depth uint))
    (let
        (
            (current-stats (default-to
                { developer-count: u0, total-events: u0, average-sanity: u100 }
                (map-get? depth-statistics { depth-level: depth })
            ))
        )
        (map-set depth-statistics
            { depth-level: depth }
            {
                developer-count: (get developer-count current-stats),
                total-events: (+ (get total-events current-stats) u1),
                average-sanity: (get average-sanity current-stats)
            }
        )
        true
    )
)

