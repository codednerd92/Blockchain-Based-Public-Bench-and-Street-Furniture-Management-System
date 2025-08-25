;; Accessibility Compliance Contract
;; Ensures street furniture placement doesn't block sidewalks or accessibility routes

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u400))
(define-constant ERR-COMPLIANCE-NOT-FOUND (err u401))
(define-constant ERR-INVALID-CLEARANCE (err u402))
(define-constant ERR-VIOLATION-EXISTS (err u403))
(define-constant ERR-INVALID-AUDIT-TYPE (err u404))

;; Data Variables
(define-data-var next-compliance-id uint u1)
(define-data-var total-audits uint u0)
(define-data-var total-violations uint u0)

;; Data Maps
(define-map accessibility-audits
  uint
  {
    furniture-id: uint,
    auditor: principal,
    audit-date: uint,
    audit-type: (string-ascii 20),
    compliance-status: (string-ascii 20),
    sidewalk-clearance: uint,
    ada-compliant: bool,
    notes: (string-ascii 200),
    next-audit-due: uint,
    corrective-actions: (string-ascii 200)
  }
)

(define-map accessibility-violations
  uint
  {
    furniture-id: uint,
    violation-type: (string-ascii 30),
    severity: uint,
    description: (string-ascii 200),
    reported-date: uint,
    status: (string-ascii 20),
    correction-deadline: uint,
    corrected-date: uint,
    reporter: principal
  }
)

(define-map authorized-auditors
  principal
  bool
)

(define-map compliance-standards
  (string-ascii 20)
  {
    min-clearance: uint,
    max-height: uint,
    required-features: (string-ascii 100)
  }
)

(define-map furniture-compliance-history
  uint
  (list 10 uint)
)

(define-map accessibility-routes
  uint
  {
    start-location: {x: uint, y: uint},
    end-location: {x: uint, y: uint},
    route-type: (string-ascii 20),
    min-width: uint,
    protected: bool
  }
)

;; Authorization Functions
(define-public (add-auditor (auditor principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (ok (map-set authorized-auditors auditor true))
  )
)

(define-public (remove-auditor (auditor principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (ok (map-delete authorized-auditors auditor))
  )
)

;; Compliance Standards Functions
(define-public (set-compliance-standard
  (furniture-type (string-ascii 20))
  (min-clearance uint)
  (max-height uint)
  (required-features (string-ascii 100)))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (> min-clearance u0) ERR-INVALID-CLEARANCE)
    (map-set compliance-standards furniture-type
      {
        min-clearance: min-clearance,
        max-height: max-height,
        required-features: required-features
      }
    )
    (ok true)
  )
)

;; Accessibility Route Functions
(define-public (define-accessibility-route
  (start-location {x: uint, y: uint})
  (end-location {x: uint, y: uint})
  (route-type (string-ascii 20))
  (min-width uint))
  (let
    ((route-id (var-get next-compliance-id)))
    (begin
      (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
      (asserts! (> min-width u0) ERR-INVALID-CLEARANCE)
      (map-set accessibility-routes route-id
        {
          start-location: start-location,
          end-location: end-location,
          route-type: route-type,
          min-width: min-width,
          protected: true
        }
      )
      (var-set next-compliance-id (+ route-id u1))
      (ok route-id)
    )
  )
)

;; Audit Functions
(define-public (conduct-accessibility-audit
  (furniture-id uint)
  (audit-type (string-ascii 20))
  (sidewalk-clearance uint)
  (ada-compliant bool)
  (notes (string-ascii 200)))
  (let
    ((audit-id (var-get next-compliance-id)))
    (begin
      (asserts! (default-to false (map-get? authorized-auditors tx-sender)) ERR-NOT-AUTHORIZED)
      (map-set accessibility-audits audit-id
        {
          furniture-id: furniture-id,
          auditor: tx-sender,
          audit-date: block-height,
          audit-type: audit-type,
          compliance-status: (if ada-compliant "compliant" "non-compliant"),
          sidewalk-clearance: sidewalk-clearance,
          ada-compliant: ada-compliant,
          notes: notes,
          next-audit-due: (+ block-height u8760),
          corrective-actions: ""
        }
      )
      (let
        ((current-history (default-to (list) (map-get? furniture-compliance-history furniture-id))))
        (map-set furniture-compliance-history furniture-id
          (unwrap! (as-max-len? (append current-history audit-id) u10) ERR-INVALID-AUDIT-TYPE)
        )
      )
      (var-set next-compliance-id (+ audit-id u1))
      (var-set total-audits (+ (var-get total-audits) u1))
      (ok audit-id)
    )
  )
)

(define-public (update-audit-corrective-actions
  (audit-id uint)
  (corrective-actions (string-ascii 200)))
  (begin
    (asserts! (default-to false (map-get? authorized-auditors tx-sender)) ERR-NOT-AUTHORIZED)
    (match (map-get? accessibility-audits audit-id)
      audit-data
      (begin
        (map-set accessibility-audits audit-id
          (merge audit-data {corrective-actions: corrective-actions})
        )
        (ok true)
      )
      ERR-COMPLIANCE-NOT-FOUND
    )
  )
)

;; Violation Functions
(define-public (report-accessibility-violation
  (furniture-id uint)
  (violation-type (string-ascii 30))
  (severity uint)
  (description (string-ascii 200)))
  (let
    ((violation-id (var-get next-compliance-id)))
    (begin
      (asserts! (> severity u0) ERR-INVALID-CLEARANCE)
      (asserts! (< severity u6) ERR-INVALID-CLEARANCE)
      (map-set accessibility-violations violation-id
        {
          furniture-id: furniture-id,
          violation-type: violation-type,
          severity: severity,
          description: description,
          reported-date: block-height,
          status: "reported",
          correction-deadline: (+ block-height (* severity u720)),
          corrected-date: u0,
          reporter: tx-sender
        }
      )
      (var-set next-compliance-id (+ violation-id u1))
      (var-set total-violations (+ (var-get total-violations) u1))
      (ok violation-id)
    )
  )
)

(define-public (resolve-accessibility-violation
  (violation-id uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (match (map-get? accessibility-violations violation-id)
      violation-data
      (begin
        (map-set accessibility-violations violation-id
          (merge violation-data
            {
              status: "resolved",
              corrected-date: block-height
            }
          )
        )
        (ok true)
      )
      ERR-COMPLIANCE-NOT-FOUND
    )
  )
)

;; Pre-installation Compliance Check
(define-public (check-pre-installation-compliance
  (furniture-type (string-ascii 20))
  (location {x: uint, y: uint})
  (dimensions {width: uint, height: uint, depth: uint}))
  (let
    ((compliance-id (var-get next-compliance-id)))
    (begin
      (match (map-get? compliance-standards furniture-type)
        standards
        (let
          ((clearance-check (>= (get width dimensions) (get min-clearance standards)))
           (height-check (<= (get height dimensions) (get max-height standards))))
          (map-set accessibility-audits compliance-id
            {
              furniture-id: u0,
              auditor: tx-sender,
              audit-date: block-height,
              audit-type: "pre-installation",
              compliance-status: (if (and clearance-check height-check) "approved" "rejected"),
              sidewalk-clearance: (get width dimensions),
              ada-compliant: (and clearance-check height-check),
              notes: "Pre-installation compliance check",
              next-audit-due: u0,
              corrective-actions: ""
            }
          )
          (var-set next-compliance-id (+ compliance-id u1))
          (ok (and clearance-check height-check))
        )
        (ok false)
      )
    )
  )
)

;; Emergency Compliance Functions
(define-public (report-emergency-accessibility-issue
  (furniture-id uint)
  (description (string-ascii 200)))
  (let
    ((violation-id (var-get next-compliance-id)))
    (begin
      (map-set accessibility-violations violation-id
        {
          furniture-id: furniture-id,
          violation-type: "emergency-blockage",
          severity: u5,
          description: description,
          reported-date: block-height,
          status: "emergency",
          correction-deadline: (+ block-height u24),
          corrected-date: u0,
          reporter: tx-sender
        }
      )
      (var-set next-compliance-id (+ violation-id u1))
      (var-set total-violations (+ (var-get total-violations) u1))
      (ok violation-id)
    )
  )
)

;; Read-only Functions
(define-read-only (get-accessibility-audit (audit-id uint))
  (map-get? accessibility-audits audit-id)
)

(define-read-only (get-accessibility-violation (violation-id uint))
  (map-get? accessibility-violations violation-id)
)

(define-read-only (get-compliance-standard (furniture-type (string-ascii 20)))
  (map-get? compliance-standards furniture-type)
)

(define-read-only (get-accessibility-route (route-id uint))
  (map-get? accessibility-routes route-id)
)

(define-read-only (get-furniture-compliance-history (furniture-id uint))
  (map-get? furniture-compliance-history furniture-id)
)

(define-read-only (is-authorized-auditor (auditor principal))
  (default-to false (map-get? authorized-auditors auditor))
)

(define-read-only (get-total-audits)
  (var-get total-audits)
)

(define-read-only (get-total-violations)
  (var-get total-violations)
)

(define-read-only (get-next-compliance-id)
  (var-get next-compliance-id)
)
