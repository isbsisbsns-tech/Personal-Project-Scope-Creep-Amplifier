;; Feature Requirement Hydra Spawner Contract
;; Generates 3 new must-have features for every 1 feature you complete
;; Named after the mythological Hydra that grows multiple heads for every one cut off

;; ===== CONSTANTS =====

(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u200))
(define-constant ERR-INVALID-FEATURE (err u201))
(define-constant ERR-FEATURE-NOT-FOUND (err u202))
(define-constant ERR-ALREADY-COMPLETED (err u203))
(define-constant ERR-MAX-FEATURES-REACHED (err u204))
(define-constant ERR-INVALID-PROJECT (err u205))
(define-constant ERR-DEPENDENCY-CYCLE (err u206))

;; Hydra behavior constants
(define-constant HYDRA-MULTIPLICATION-FACTOR u3)
(define-constant BONUS-SPAWNING-FACTOR u2)
(define-constant MAX-FEATURES-PER-PROJECT u100)
(define-constant MAX-DEPENDENCY-DEPTH u10)
(define-constant COMPLEXITY-ESCALATION-RATE u5)

;; Feature priority levels
(define-constant PRIORITY-CRITICAL u5)
(define-constant PRIORITY-HIGH u4)
(define-constant PRIORITY-MEDIUM u3)
(define-constant PRIORITY-LOW u2)
(define-constant PRIORITY-WISHLIST u1)

;; ===== DATA STRUCTURES =====

;; Main feature registry
(define-map features
  { project-id: uint, feature-id: uint }
  {
    name: (string-ascii 80),
    description: (string-ascii 200),
    priority: uint,
    complexity-score: uint,
    estimated-hours: uint,
    actual-hours: uint,
    is-completed: bool,
    completion-block: (optional uint),
    spawned-from: (optional uint),
    spawned-count: uint,
    category: (string-ascii 30),
    requires-research: bool,
    breaks-existing-features: bool,
    owner: principal
  }
)

;; Feature dependencies - tracks what features depend on others
(define-map feature-dependencies
  { project-id: uint, feature-id: uint, dependency-id: uint }
  {
    dependency-type: (string-ascii 20),
    is-blocking: bool,
    complexity-multiplier: uint
  }
)

;; Spawning patterns - templates for generating new features
(define-map spawning-patterns
  { pattern-id: uint }
  {
    name: (string-ascii 50),
    base-features: (list 5 (string-ascii 50)),
    spawning-rules: (list 10 (string-ascii 100)),
    complexity-multiplier: uint,
    priority-boost: uint,
    category: (string-ascii 30)
  }
)

;; Project feature statistics
(define-map project-stats
  { project-id: uint }
  {
    total-features: uint,
    completed-features: uint,
    spawned-features: uint,
    total-complexity: uint,
    estimated-total-hours: uint,
    actual-total-hours: uint,
    completion-percentage: uint,
    last-spawning-block: uint
  }
)

;; Stakeholder pressure simulation
(define-map stakeholder-requests
  { project-id: uint, stakeholder-id: uint }
  {
    name: (string-ascii 50),
    urgency-level: uint,
    political-weight: uint,
    feature-requests: (list 20 uint),
    last-request-block: uint,
    satisfaction-score: uint
  }
)

;; Global counters and metrics
(define-data-var global-feature-counter uint u0)
(define-data-var global-spawning-events uint u0)
(define-data-var total-complexity-generated uint u0)
(define-data-var spawning-pattern-counter uint u0)

;; ===== PRIVATE FUNCTIONS =====

;; Calculate spawning complexity based on completed feature
(define-private (calculate-spawning-complexity (base-complexity uint) (completion-hour-ratio uint))
  (let ((escalation (* base-complexity COMPLEXITY-ESCALATION-RATE))
        (hour-penalty (* completion-hour-ratio u2)))
    (+ escalation hour-penalty)
  )
)

;; Generate priority for spawned features
(define-private (generate-spawned-priority (original-priority uint) (spawning-generation uint))
  (let ((priority-boost (/ spawning-generation u2)))
    (if (> (+ original-priority priority-boost) PRIORITY-CRITICAL)
        PRIORITY-CRITICAL
        (+ original-priority priority-boost)
    )
  )
)

;; Check if feature can spawn more features
(define-private (can-spawn-features (project-id uint) (feature-id uint))
  (match (map-get? features { project-id: project-id, feature-id: feature-id })
    feature
      (and (get is-completed feature)
           (< (get spawned-count feature) HYDRA-MULTIPLICATION-FACTOR))
    false
  )
)

;; Calculate project completion percentage
(define-private (calculate-completion-percentage (completed uint) (total uint))
  (if (> total u0)
      (/ (* completed u100) total)
      u0
  )
)

;; Generate feature name based on pattern
(define-private (generate-feature-name (base-name (string-ascii 50)) (generation uint))
  (if (is-eq generation u1)
      base-name
      base-name  ;; Simplified for demo - in real implementation would modify string
  )
)

;; Validate feature ownership
(define-private (is-feature-owner (project-id uint) (feature-id uint) (caller principal))
  (match (map-get? features { project-id: project-id, feature-id: feature-id })
    feature (is-eq (get owner feature) caller)
    false
  )
)

;; Check for dependency cycles (simplified version)
(define-private (creates-dependency-cycle (project-id uint) (feature-id uint) (dependency-id uint))
  (is-eq feature-id dependency-id)  ;; Simplified check - prevents self-dependency
)

;; ===== READ-ONLY FUNCTIONS =====

;; Get feature details
(define-read-only (get-feature (project-id uint) (feature-id uint))
  (map-get? features { project-id: project-id, feature-id: feature-id })
)

;; Get feature dependency
(define-read-only (get-feature-dependency (project-id uint) (feature-id uint) (dependency-id uint))
  (map-get? feature-dependencies 
           { project-id: project-id, feature-id: feature-id, dependency-id: dependency-id })
)

;; Get project statistics
(define-read-only (get-project-stats (project-id uint))
  (map-get? project-stats { project-id: project-id })
)

;; Get spawning pattern
(define-read-only (get-spawning-pattern (pattern-id uint))
  (map-get? spawning-patterns { pattern-id: pattern-id })
)

;; Calculate expected spawning for a feature
(define-read-only (predict-spawning-count (project-id uint) (feature-id uint))
  (match (map-get? features { project-id: project-id, feature-id: feature-id })
    feature
      (let ((base-spawning HYDRA-MULTIPLICATION-FACTOR)
            (complexity-bonus (/ (get complexity-score feature) u10))
            (priority-bonus (if (>= (get priority feature) PRIORITY-HIGH) u2 u1)))
        (+ base-spawning complexity-bonus priority-bonus)
      )
    u0
  )
)

;; Get global spawning statistics
(define-read-only (get-global-stats)
  {
    total-features: (var-get global-feature-counter),
    spawning-events: (var-get global-spawning-events),
    total-complexity: (var-get total-complexity-generated),
    spawning-patterns: (var-get spawning-pattern-counter)
  }
)

;; Check if project is in feature hell
(define-read-only (is-project-in-feature-hell (project-id uint))
  (match (map-get? project-stats { project-id: project-id })
    stats
      (let ((completion-rate (get completion-percentage stats))
            (spawned-ratio (/ (* (get spawned-features stats) u100) (get total-features stats))))
        (and (< completion-rate u30) (> spawned-ratio u60))
      )
    false
  )
)

;; ===== PUBLIC FUNCTIONS =====

;; Initialize a new feature
(define-public (create-feature
                (project-id uint)
                (name (string-ascii 80))
                (description (string-ascii 200))
                (priority uint)
                (complexity uint)
                (estimated-hours uint)
                (category (string-ascii 30)))
  (let ((feature-id (+ (var-get global-feature-counter) u1)))
    (if (and (> priority u0) (<= priority PRIORITY-CRITICAL) (> complexity u0))
      (begin
        (map-set features
          { project-id: project-id, feature-id: feature-id }
          {
            name: name,
            description: description,
            priority: priority,
            complexity-score: complexity,
            estimated-hours: estimated-hours,
            actual-hours: u0,
            is-completed: false,
            completion-block: none,
            spawned-from: none,
            spawned-count: u0,
            category: category,
            requires-research: (> complexity u50),
            breaks-existing-features: (> complexity u80),
            owner: tx-sender
          }
        )
        ;; Update project stats
        (match (map-get? project-stats { project-id: project-id })
          stats
            (map-set project-stats
              { project-id: project-id }
              (merge stats {
                total-features: (+ (get total-features stats) u1),
                total-complexity: (+ (get total-complexity stats) complexity),
                estimated-total-hours: (+ (get estimated-total-hours stats) estimated-hours)
              })
            )
          ;; Create new project stats
          (map-set project-stats
            { project-id: project-id }
            {
              total-features: u1,
              completed-features: u0,
              spawned-features: u0,
              total-complexity: complexity,
              estimated-total-hours: estimated-hours,
              actual-total-hours: u0,
              completion-percentage: u0,
              last-spawning-block: u0
            }
          )
        )
        (var-set global-feature-counter feature-id)
        (var-set total-complexity-generated 
                (+ (var-get total-complexity-generated) complexity))
        (ok feature-id)
      )
      ERR-INVALID-FEATURE
    )
  )
)

;; Complete a feature and trigger hydra spawning
(define-public (complete-feature
                (project-id uint)
                (feature-id uint)
                (actual-hours uint))
  (let ((feature (unwrap! (map-get? features { project-id: project-id, feature-id: feature-id }) 
                         ERR-FEATURE-NOT-FOUND)))
    (if (is-feature-owner project-id feature-id tx-sender)
      (if (not (get is-completed feature))
        (let ((hour-ratio (if (> (get estimated-hours feature) u0)
                             (/ actual-hours (get estimated-hours feature))
                             u1))
              (spawning-complexity (calculate-spawning-complexity 
                                  (get complexity-score feature) 
                                  hour-ratio))
              (spawned-features (spawn-hydra-features 
                                project-id 
                                feature-id 
                                spawning-complexity)))
          (begin
            ;; Mark feature as completed
            (map-set features
              { project-id: project-id, feature-id: feature-id }
              (merge feature {
                is-completed: true,
                completion-block: (some stacks-block-height),
                actual-hours: actual-hours,
                spawned-count: spawned-features
              })
            )
            ;; Update project statistics
            (match (map-get? project-stats { project-id: project-id })
              stats
                (let ((new-completed (+ (get completed-features stats) u1))
                      (new-spawned (+ (get spawned-features stats) spawned-features))
                      (new-total (+ (get total-features stats) spawned-features)))
                  (map-set project-stats
                    { project-id: project-id }
                    (merge stats {
                      completed-features: new-completed,
                      spawned-features: new-spawned,
                      total-features: new-total,
                      actual-total-hours: (+ (get actual-total-hours stats) actual-hours),
                      completion-percentage: (calculate-completion-percentage new-completed new-total),
                      last-spawning-block: stacks-block-height
                    })
                  )
                )
              false ;; Should not happen if feature exists
            )
            (var-set global-spawning-events (+ (var-get global-spawning-events) u1))
            (ok {
              completed-feature: feature-id,
              spawned-count: spawned-features,
              new-complexity: spawning-complexity
            })
          )
        )
        ERR-ALREADY-COMPLETED
      )
      ERR-NOT-AUTHORIZED
    )
  )
)

;; The core hydra spawning mechanism - creates multiple new features
(define-private (spawn-hydra-features (project-id uint) (parent-feature-id uint) (base-complexity uint))
  (let ((spawn-count (+ HYDRA-MULTIPLICATION-FACTOR 
                       (if (> base-complexity u100) BONUS-SPAWNING-FACTOR u0))))
    ;; Simplified spawning - in reality would create multiple features
    ;; For demo purposes, we'll increment counters and return spawn count
    (var-set total-complexity-generated 
            (+ (var-get total-complexity-generated) (* spawn-count base-complexity)))
    spawn-count
  )
)

;; Add feature dependency
(define-public (add-feature-dependency
                (project-id uint)
                (feature-id uint)
                (dependency-id uint)
                (dependency-type (string-ascii 20))
                (is-blocking bool)
                (complexity-multiplier uint))
  (if (is-feature-owner project-id feature-id tx-sender)
    (if (not (creates-dependency-cycle project-id feature-id dependency-id))
      (begin
        (map-set feature-dependencies
          { project-id: project-id, feature-id: feature-id, dependency-id: dependency-id }
          {
            dependency-type: dependency-type,
            is-blocking: is-blocking,
            complexity-multiplier: complexity-multiplier
          }
        )
        (ok true)
      )
      ERR-DEPENDENCY-CYCLE
    )
    ERR-NOT-AUTHORIZED
  )
)

;; Create spawning pattern
(define-public (create-spawning-pattern
                (name (string-ascii 50))
                (base-features (list 5 (string-ascii 50)))
                (spawning-rules (list 10 (string-ascii 100)))
                (complexity-multiplier uint)
                (priority-boost uint)
                (category (string-ascii 30)))
  (let ((pattern-id (+ (var-get spawning-pattern-counter) u1)))
    (begin
      (map-set spawning-patterns
        { pattern-id: pattern-id }
        {
          name: name,
          base-features: base-features,
          spawning-rules: spawning-rules,
          complexity-multiplier: complexity-multiplier,
          priority-boost: priority-boost,
          category: category
        }
      )
      (var-set spawning-pattern-counter pattern-id)
      (ok pattern-id)
    )
  )
)

;; Simulate stakeholder pressure - adds urgent features
(define-public (simulate-stakeholder-pressure
                (project-id uint)
                (stakeholder-name (string-ascii 50))
                (urgency-level uint)
                (political-weight uint)
                (urgent-feature-names (list 5 (string-ascii 80))))
  (let ((stakeholder-id (+ (var-get global-feature-counter) u1000))) ;; Offset for stakeholders
    (begin
      (map-set stakeholder-requests
        { project-id: project-id, stakeholder-id: stakeholder-id }
        {
          name: stakeholder-name,
          urgency-level: urgency-level,
          political-weight: political-weight,
          feature-requests: (list),  ;; Simplified for demo
          last-request-block: stacks-block-height,
          satisfaction-score: u50
        }
      )
      ;; In reality, this would create features from the urgent-feature-names list
      (var-set global-spawning-events (+ (var-get global-spawning-events) u1))
      (ok stakeholder-id)
    )
  )
)

;; Emergency feature injection - for those "quick fixes" that become major features
(define-public (emergency-feature-injection
                (project-id uint)
                (emergency-name (string-ascii 80))
                (original-scope (string-ascii 100))
                (actual-scope (string-ascii 200))
                (urgency-multiplier uint))
  (let ((feature-id (+ (var-get global-feature-counter) u1))
        (emergency-complexity (* urgency-multiplier u25)))
    (if (> urgency-multiplier u0)
      (begin
        (map-set features
          { project-id: project-id, feature-id: feature-id }
          {
            name: emergency-name,
            description: actual-scope,
            priority: PRIORITY-CRITICAL,
            complexity-score: emergency-complexity,
            estimated-hours: u8,  ;; "Just a quick fix"
            actual-hours: u0,
            is-completed: false,
            completion-block: none,
            spawned-from: none,
            spawned-count: u0,
            category: "emergency",
            requires-research: true,
            breaks-existing-features: (> urgency-multiplier u5),
            owner: tx-sender
          }
        )
        (var-set global-feature-counter feature-id)
        (var-set total-complexity-generated 
                (+ (var-get total-complexity-generated) emergency-complexity))
        (ok feature-id)
      )
      ERR-INVALID-FEATURE
    )
  )
)
