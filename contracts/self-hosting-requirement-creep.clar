;; title: self-hosting-requirement-creep
;; version: 1.0.0
;; summary: Tracks infrastructure complexity evolution from simple files to Kubernetes
;; description: Monitors the evolution from 'text files' to 'needs Kubernetes cluster
;;              with 5 microservices'. Tracks service dependencies, deployment complexity,
;;              and infrastructure requirement growth over time.

;; constants
;;
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-not-found (err u201))
(define-constant err-already-exists (err u202))
(define-constant err-invalid-complexity (err u203))
(define-constant err-invalid-service (err u204))
(define-constant err-max-services-reached (err u205))

;; Complexity thresholds
(define-constant complexity-simple u0)
(define-constant complexity-moderate u25)
(define-constant complexity-advanced u50)
(define-constant complexity-enterprise u75)
(define-constant complexity-overkill u100)
(define-constant max-services u50)

;; data vars
;;
(define-data-var total-projects uint u0)
(define-data-var total-services-tracked uint u0)
(define-data-var global-complexity-score uint u0)
(define-data-var most-complex-project principal contract-owner)

;; data maps
;;

;; Tracks project infrastructure evolution
(define-map project-infrastructure
    { project-owner: principal }
    {
        project-name: (string-ascii 50),
        current-complexity: uint,
        service-count: uint,
        microservice-count: uint,
        container-count: uint,
        requires-kubernetes: bool,
        requires-load-balancer: bool,
        requires-database-cluster: bool,
        started-as: (string-ascii 100),
        current-state: (string-ascii 100),
        timestamp: uint
    }
)

;; Individual service tracking
(define-map project-services
    { project-owner: principal, service-id: uint }
    {
        service-name: (string-ascii 50),
        service-type: (string-ascii 30),
        dependencies: uint,
        complexity-contribution: uint,
        timestamp: uint
    }
)

;; Infrastructure evolution timeline
(define-map infrastructure-timeline
    { project-owner: principal, milestone-id: uint }
    {
        milestone: (string-ascii 100),
        complexity-at-time: uint,
        service-count-at-time: uint,
        description: (string-ascii 200),
        timestamp: uint
    }
)

;; Deployment configuration tracking
(define-map deployment-configs
    { project-owner: principal }
    {
        config-files: uint,
        deployment-scripts: uint,
        environment-variables: uint,
        secrets-managed: uint,
        ci-cd-pipelines: uint
    }
)

;; Service dependency graph
(define-map service-dependencies
    { project-owner: principal, service-from: uint, service-to: uint }
    {
        dependency-type: (string-ascii 30),
        is-critical: bool
    }
)

;; Complexity milestones
(define-map complexity-milestones
    { milestone-level: uint }
    {
        projects-reached: uint,
        average-time-to-reach: uint,
        description: (string-ascii 100)
    }
)

;; public functions
;;

;; Initialize a new project tracking
(define-public (initialize-project (name (string-ascii 50)) (started-as (string-ascii 100)))
    (let
        (
            (owner tx-sender)
        )
        (asserts! (is-none (map-get? project-infrastructure { project-owner: owner })) err-already-exists)
        (map-set project-infrastructure
            { project-owner: owner }
            {
                project-name: name,
                current-complexity: complexity-simple,
                service-count: u1,
                microservice-count: u0,
                container-count: u0,
                requires-kubernetes: false,
                requires-load-balancer: false,
                requires-database-cluster: false,
                started-as: started-as,
                current-state: started-as,
                timestamp: stacks-block-height
            }
        )
        (map-set deployment-configs
            { project-owner: owner }
            {
                config-files: u0,
                deployment-scripts: u0,
                environment-variables: u0,
                secrets-managed: u0,
                ci-cd-pipelines: u0
            }
        )
        (var-set total-projects (+ (var-get total-projects) u1))
        (ok true)
    )
)

;; Add a new service to the project
(define-public (add-service (name (string-ascii 50)) (service-type (string-ascii 30)) (dependencies uint))
    (let
        (
            (owner tx-sender)
            (project (unwrap! (map-get? project-infrastructure { project-owner: owner }) err-not-found))
            (service-id (get service-count project))
        )
        (asserts! (< service-id max-services) err-max-services-reached)
        
        ;; Add service
        (map-set project-services
            { project-owner: owner, service-id: service-id }
            {
                service-name: name,
                service-type: service-type,
                dependencies: dependencies,
                complexity-contribution: (calculate-service-complexity dependencies),
                timestamp: stacks-block-height
            }
        )
        
        ;; Update project infrastructure
        (map-set project-infrastructure
            { project-owner: owner }
            (merge project {
                service-count: (+ service-id u1),
                current-complexity: (+ (get current-complexity project) (calculate-service-complexity dependencies)),
                timestamp: stacks-block-height
            })
        )
        
        (var-set total-services-tracked (+ (var-get total-services-tracked) u1))
        (ok service-id)
    )
)

;; Record infrastructure milestone
(define-public (record-milestone (milestone (string-ascii 100)) (description (string-ascii 200)))
    (let
        (
            (owner tx-sender)
            (project (unwrap! (map-get? project-infrastructure { project-owner: owner }) err-not-found))
            (milestone-id (get service-count project))
        )
        (map-set infrastructure-timeline
            { project-owner: owner, milestone-id: milestone-id }
            {
                milestone: milestone,
                complexity-at-time: (get current-complexity project),
                service-count-at-time: (get service-count project),
                description: description,
                timestamp: stacks-block-height
            }
        )
        (ok milestone-id)
    )
)

;; Enable Kubernetes requirement
(define-public (enable-kubernetes)
    (let
        (
            (owner tx-sender)
            (project (unwrap! (map-get? project-infrastructure { project-owner: owner }) err-not-found))
        )
        (map-set project-infrastructure
            { project-owner: owner }
            (merge project {
                requires-kubernetes: true,
                current-complexity: (+ (get current-complexity project) u20),
                timestamp: stacks-block-height
            })
        )
        (ok true)
    )
)

;; Enable load balancer
(define-public (enable-load-balancer)
    (let
        (
            (owner tx-sender)
            (project (unwrap! (map-get? project-infrastructure { project-owner: owner }) err-not-found))
        )
        (map-set project-infrastructure
            { project-owner: owner }
            (merge project {
                requires-load-balancer: true,
                current-complexity: (+ (get current-complexity project) u10),
                timestamp: stacks-block-height
            })
        )
        (ok true)
    )
)

;; Enable database cluster
(define-public (enable-database-cluster)
    (let
        (
            (owner tx-sender)
            (project (unwrap! (map-get? project-infrastructure { project-owner: owner }) err-not-found))
        )
        (map-set project-infrastructure
            { project-owner: owner }
            (merge project {
                requires-database-cluster: true,
                current-complexity: (+ (get current-complexity project) u15),
                timestamp: stacks-block-height
            })
        )
        (ok true)
    )
)

;; Update deployment configuration
(define-public (update-deployment-config (config-files uint) (scripts uint) (env-vars uint) (secrets uint) (pipelines uint))
    (let
        (
            (owner tx-sender)
            (project (unwrap! (map-get? project-infrastructure { project-owner: owner }) err-not-found))
        )
        (map-set deployment-configs
            { project-owner: owner }
            {
                config-files: config-files,
                deployment-scripts: scripts,
                environment-variables: env-vars,
                secrets-managed: secrets,
                ci-cd-pipelines: pipelines
            }
        )
        (ok true)
    )
)

;; Add microservice
(define-public (add-microservice)
    (let
        (
            (owner tx-sender)
            (project (unwrap! (map-get? project-infrastructure { project-owner: owner }) err-not-found))
        )
        (map-set project-infrastructure
            { project-owner: owner }
            (merge project {
                microservice-count: (+ (get microservice-count project) u1),
                current-complexity: (+ (get current-complexity project) u5),
                timestamp: stacks-block-height
            })
        )
        (ok (+ (get microservice-count project) u1))
    )
)

;; Add container
(define-public (add-container (count uint))
    (let
        (
            (owner tx-sender)
            (project (unwrap! (map-get? project-infrastructure { project-owner: owner }) err-not-found))
        )
        (map-set project-infrastructure
            { project-owner: owner }
            (merge project {
                container-count: (+ (get container-count project) count),
                current-complexity: (+ (get current-complexity project) (* count u2)),
                timestamp: stacks-block-height
            })
        )
        (ok (+ (get container-count project) count))
    )
)

;; Update current state description
(define-public (update-current-state (new-state (string-ascii 100)))
    (let
        (
            (owner tx-sender)
            (project (unwrap! (map-get? project-infrastructure { project-owner: owner }) err-not-found))
        )
        (map-set project-infrastructure
            { project-owner: owner }
            (merge project {
                current-state: new-state,
                timestamp: stacks-block-height
            })
        )
        (ok true)
    )
)

;; read only functions
;;

;; Get project infrastructure
(define-read-only (get-project-infrastructure (owner principal))
    (map-get? project-infrastructure { project-owner: owner })
)

;; Get service details
(define-read-only (get-service (owner principal) (service-id uint))
    (map-get? project-services { project-owner: owner, service-id: service-id })
)

;; Get milestone
(define-read-only (get-milestone (owner principal) (milestone-id uint))
    (map-get? infrastructure-timeline { project-owner: owner, milestone-id: milestone-id })
)

;; Get deployment config
(define-read-only (get-deployment-config (owner principal))
    (map-get? deployment-configs { project-owner: owner })
)

;; Get global statistics
(define-read-only (get-global-stats)
    (ok {
        total-projects: (var-get total-projects),
        total-services: (var-get total-services-tracked),
        global-complexity: (var-get global-complexity-score),
        most-complex: (var-get most-complex-project)
    })
)

;; Get complexity category
(define-read-only (get-complexity-category (owner principal))
    (match (map-get? project-infrastructure { project-owner: owner })
        project
            (ok {
                complexity: (get current-complexity project),
                category: (categorize-complexity (get current-complexity project))
            })
        (err err-not-found)
    )
)

;; Check if project needs intervention
(define-read-only (needs-intervention (owner principal))
    (match (map-get? project-infrastructure { project-owner: owner })
        project (ok (>= (get current-complexity project) complexity-overkill))
        (err err-not-found)
    )
)

;; Calculate total infrastructure cost estimate
(define-read-only (estimate-complexity-cost (owner principal))
    (match (map-get? project-infrastructure { project-owner: owner })
        project
            (ok (* (get current-complexity project) (get service-count project)))
        (err err-not-found)
    )
)

;; private functions
;;

;; Calculate service complexity contribution
(define-private (calculate-service-complexity (dependencies uint))
    (+ u5 (* dependencies u3))
)

;; Categorize complexity level
(define-private (categorize-complexity (complexity uint))
    (if (< complexity complexity-moderate)
        "simple"
        (if (< complexity complexity-advanced)
            "moderate"
            (if (< complexity complexity-enterprise)
                "advanced"
                (if (< complexity complexity-overkill)
                    "enterprise"
                    "overkill"
                )
            )
        )
    )
)

