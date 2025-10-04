;; Simple Website to Framework Transformer Contract
;; Transforms basic HTML pages into distributed microservice architectures
;; with blockchain integration and exponential complexity amplification

;; ===== CONSTANTS =====

(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-INVALID-PROJECT (err u101))
(define-constant ERR-COMPLEXITY-OVERFLOW (err u102))
(define-constant ERR-INSUFFICIENT-FRAMEWORKS (err u103))
(define-constant ERR-ALREADY-TRANSFORMED (err u104))
(define-constant ERR-MICROSERVICE-LIMIT (err u105))

;; Maximum complexity levels
(define-constant MAX-COMPLEXITY-LEVEL u1000)
(define-constant MAX-MICROSERVICES u50)
(define-constant MAX-FRAMEWORKS u25)

;; Transformation multipliers
(define-constant BASIC-MULTIPLIER u3)
(define-constant ADVANCED-MULTIPLIER u7)
(define-constant ENTERPRISE-MULTIPLIER u15)

;; ===== DATA STRUCTURES =====

;; Project transformation state
(define-map projects
  { project-id: uint }
  {
    name: (string-ascii 100),
    original-complexity: uint,
    current-complexity: uint,
    microservice-count: uint,
    framework-count: uint,
    transformation-level: (string-ascii 20),
    is-transformed: bool,
    owner: principal,
    created-block: uint
  }
)

;; Microservice registry
(define-map microservices
  { project-id: uint, service-id: uint }
  {
    name: (string-ascii 50),
    type: (string-ascii 30),
    complexity-score: uint,
    dependencies: (list 10 uint),
    requires-kubernetes: bool,
    requires-database: bool,
    requires-message-queue: bool
  }
)

;; Framework suggestions
(define-map framework-suggestions
  { project-id: uint, framework-id: uint }
  {
    name: (string-ascii 50),
    category: (string-ascii 30),
    necessity-score: uint,
    learning-curve: uint,
    maintenance-overhead: uint,
    is-trendy: bool
  }
)

;; Infrastructure requirements
(define-map infrastructure-needs
  { project-id: uint }
  {
    requires-kubernetes: bool,
    requires-docker: bool,
    requires-ci-cd: bool,
    requires-monitoring: bool,
    requires-logging: bool,
    requires-load-balancer: bool,
    requires-cdn: bool,
    requires-caching: bool,
    database-count: uint,
    message-queue-count: uint
  }
)

;; Global counters
(define-data-var project-counter uint u0)
(define-data-var total-transformations uint u0)
(define-data-var total-complexity-added uint u0)

;; ===== PRIVATE FUNCTIONS =====

;; Calculate exponential complexity growth
(define-private (calculate-complexity-growth (base uint) (multiplier uint) (level uint))
  (let ((result (* base (* multiplier level))))
    (if (> result MAX-COMPLEXITY-LEVEL)
        MAX-COMPLEXITY-LEVEL
        result
    )
  )
)

;; Generate microservice suggestions based on simple features
(define-private (suggest-microservices (original-complexity uint))
  (let ((base-services (/ original-complexity u2)))
    (if (< base-services u5)
        u5  ;; Minimum microservices for "proper" architecture
        (if (> base-services MAX-MICROSERVICES)
            MAX-MICROSERVICES
            base-services
        )
    )
  )
)

;; Calculate framework necessity score
(define-private (calculate-framework-necessity (complexity uint) (trendy bool))
  (let ((base-score (/ complexity u10)))
    (if trendy
        (+ base-score u50)
        base-score
    )
  )
)

;; Determine transformation level based on complexity
(define-private (get-transformation-level (complexity uint))
  (if (< complexity u10)
      "basic"
      (if (< complexity u100)
          "advanced"
          "enterprise"
      )
  )
)

;; Validate project ownership
(define-private (is-project-owner (project-id uint) (caller principal))
  (match (map-get? projects { project-id: project-id })
    project (is-eq (get owner project) caller)
    false
  )
)

;; ===== READ-ONLY FUNCTIONS =====

;; Get project details
(define-read-only (get-project (project-id uint))
  (map-get? projects { project-id: project-id })
)

;; Get microservice details
(define-read-only (get-microservice (project-id uint) (service-id uint))
  (map-get? microservices { project-id: project-id, service-id: service-id })
)

;; Get framework suggestion
(define-read-only (get-framework-suggestion (project-id uint) (framework-id uint))
  (map-get? framework-suggestions { project-id: project-id, framework-id: framework-id })
)

;; Get infrastructure requirements
(define-read-only (get-infrastructure-needs (project-id uint))
  (map-get? infrastructure-needs { project-id: project-id })
)

;; Calculate total complexity for a project
(define-read-only (get-total-project-complexity (project-id uint))
  (match (map-get? projects { project-id: project-id })
    project (ok (get current-complexity project))
    ERR-INVALID-PROJECT
  )
)

;; Get transformation statistics
(define-read-only (get-transformation-stats)
  {
    total-projects: (var-get project-counter),
    total-transformations: (var-get total-transformations),
    total-complexity-added: (var-get total-complexity-added)
  }
)

;; Check if project needs more frameworks
(define-read-only (needs-more-frameworks (project-id uint))
  (match (map-get? projects { project-id: project-id })
    project (
      let ((current-frameworks (get framework-count project))
           (complexity (get current-complexity project)))
        (< current-frameworks (/ complexity u4))
    )
    false
  )
)

;; ===== PUBLIC FUNCTIONS =====

;; Initialize a new project transformation
(define-public (initialize-transformation 
                (name (string-ascii 100)) 
                (initial-complexity uint))
  (let ((project-id (+ (var-get project-counter) u1)))
    (if (> initial-complexity u0)
      (begin
        (map-set projects
          { project-id: project-id }
          {
            name: name,
            original-complexity: initial-complexity,
            current-complexity: initial-complexity,
            microservice-count: u0,
            framework-count: u0,
            transformation-level: (get-transformation-level initial-complexity),
            is-transformed: false,
            owner: tx-sender,
            created-block: stacks-block-height
          }
        )
        (var-set project-counter project-id)
        (ok project-id)
      )
      ERR-INVALID-PROJECT
    )
  )
)

;; Amplify scope - the main transformation function
(define-public (amplify-scope (project-id uint) (amplification-factor uint))
  (let ((project (unwrap! (map-get? projects { project-id: project-id }) ERR-INVALID-PROJECT)))
    (if (is-project-owner project-id tx-sender)
      (let ((current-complexity (get current-complexity project))
            (new-complexity (calculate-complexity-growth 
                           current-complexity 
                           amplification-factor 
                           BASIC-MULTIPLIER))
            (suggested-microservices (suggest-microservices new-complexity))
            (transformation-level (get-transformation-level new-complexity)))
        (if (not (get is-transformed project))
          (begin
            ;; Update project complexity
            (map-set projects
              { project-id: project-id }
              (merge project {
                current-complexity: new-complexity,
                transformation-level: transformation-level,
                is-transformed: true
              })
            )
            ;; Add infrastructure requirements
            (map-set infrastructure-needs
              { project-id: project-id }
              {
                requires-kubernetes: (> new-complexity u50),
                requires-docker: (> new-complexity u20),
                requires-ci-cd: (> new-complexity u30),
                requires-monitoring: (> new-complexity u40),
                requires-logging: (> new-complexity u25),
                requires-load-balancer: (> new-complexity u60),
                requires-cdn: (> new-complexity u70),
                requires-caching: (> new-complexity u35),
                database-count: (/ new-complexity u15),
                message-queue-count: (/ new-complexity u25)
              }
            )
            ;; Update global statistics
            (var-set total-transformations (+ (var-get total-transformations) u1))
            (var-set total-complexity-added 
                    (+ (var-get total-complexity-added) 
                       (- new-complexity current-complexity)))
            (ok {
              project-id: project-id,
              new-complexity: new-complexity,
              suggested-microservices: suggested-microservices,
              transformation-level: transformation-level
            })
          )
          ERR-ALREADY-TRANSFORMED
        )
      )
      ERR-NOT-AUTHORIZED
    )
  )
)

;; Add microservice to project
(define-public (add-microservice 
                (project-id uint) 
                (name (string-ascii 50))
                (service-type (string-ascii 30))
                (complexity uint))
  (let ((project (unwrap! (map-get? projects { project-id: project-id }) ERR-INVALID-PROJECT)))
    (if (is-project-owner project-id tx-sender)
      (let ((current-count (get microservice-count project))
            (service-id (+ current-count u1)))
        (if (< current-count MAX-MICROSERVICES)
          (begin
            (map-set microservices
              { project-id: project-id, service-id: service-id }
              {
                name: name,
                type: service-type,
                complexity-score: complexity,
                dependencies: (list),
                requires-kubernetes: (> complexity u20),
                requires-database: (> complexity u15),
                requires-message-queue: (> complexity u25)
              }
            )
            (map-set projects
              { project-id: project-id }
              (merge project { microservice-count: service-id })
            )
            (ok service-id)
          )
          ERR-MICROSERVICE-LIMIT
        )
      )
      ERR-NOT-AUTHORIZED
    )
  )
)

;; Suggest framework addition
(define-public (suggest-framework 
                (project-id uint)
                (framework-name (string-ascii 50))
                (category (string-ascii 30))
                (is-trendy bool))
  (let ((project (unwrap! (map-get? projects { project-id: project-id }) ERR-INVALID-PROJECT)))
    (if (is-project-owner project-id tx-sender)
      (let ((current-frameworks (get framework-count project))
            (framework-id (+ current-frameworks u1))
            (complexity (get current-complexity project))
            (necessity-score (calculate-framework-necessity complexity is-trendy)))
        (if (< current-frameworks MAX-FRAMEWORKS)
          (begin
            (map-set framework-suggestions
              { project-id: project-id, framework-id: framework-id }
              {
                name: framework-name,
                category: category,
                necessity-score: necessity-score,
                learning-curve: (if is-trendy u80 u40),
                maintenance-overhead: (+ necessity-score u20),
                is-trendy: is-trendy
              }
            )
            (map-set projects
              { project-id: project-id }
              (merge project { framework-count: framework-id })
            )
            (ok framework-id)
          )
          ERR-INSUFFICIENT-FRAMEWORKS
        )
      )
      ERR-NOT-AUTHORIZED
    )
  )
)

;; Enterprise-level transformation with maximum complexity
(define-public (enterprise-transformation (project-id uint))
  (let ((project (unwrap! (map-get? projects { project-id: project-id }) ERR-INVALID-PROJECT)))
    (if (is-project-owner project-id tx-sender)
      (let ((current-complexity (get current-complexity project))
            (enterprise-complexity (calculate-complexity-growth 
                                   current-complexity 
                                   ENTERPRISE-MULTIPLIER 
                                   u10)))
        (if (not (get is-transformed project))
          (begin
            (map-set projects
              { project-id: project-id }
              (merge project {
                current-complexity: enterprise-complexity,
                transformation-level: "enterprise",
                is-transformed: true,
                microservice-count: (suggest-microservices enterprise-complexity),
                framework-count: (/ enterprise-complexity u8)
              })
            )
            ;; Add comprehensive infrastructure
            (map-set infrastructure-needs
              { project-id: project-id }
              {
                requires-kubernetes: true,
                requires-docker: true,
                requires-ci-cd: true,
                requires-monitoring: true,
                requires-logging: true,
                requires-load-balancer: true,
                requires-cdn: true,
                requires-caching: true,
                database-count: u5,
                message-queue-count: u3
              }
            )
            (var-set total-transformations (+ (var-get total-transformations) u1))
            (var-set total-complexity-added 
                    (+ (var-get total-complexity-added) 
                       (- enterprise-complexity current-complexity)))
            (ok enterprise-complexity)
          )
          ERR-ALREADY-TRANSFORMED
        )
      )
      ERR-NOT-AUTHORIZED
    )
  )
)
