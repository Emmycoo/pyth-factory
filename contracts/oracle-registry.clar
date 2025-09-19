;; pyth-factory
;; 
;; This contract serves as the central oracle registry for the Pyth Factory,
;; managing data provider registration, data type configurations, and access
;; control for decentralized oracle services.
;;
;; The contract enables secure, auditable, and permissioned data provider
;; interactions with blockchain-based systems.

;; Error codes
(define-constant err-unauthorized u1)
(define-constant err-provider-already-exists u2)
(define-constant err-provider-not-found u3)
(define-constant err-data-type-already-registered u4)
(define-constant err-data-type-not-found u5)
(define-constant err-invalid-configuration u6)

;; Supported Data Types
(define-constant data-type-price "price")
(define-constant data-type-volatility "volatility")
(define-constant data-type-liquidity "liquidity")
(define-constant data-type-volume "volume")
(define-constant data-type-derivative "derivative")

;; Data maps for provider management
(define-map data-providers 
  { provider: principal } 
  { registered: bool, registration-time: uint, provider-type: (string-ascii 64) }
)

;; Tracks registered data types for each provider
(define-map provider-data-types
  { provider: principal, data-type: (string-ascii 64) }
  { registered: bool, configuration-hash: (string-ascii 128) }
)

;; Access control and audit tracking
(define-map provider-access-log
  { log-id: uint }
  { 
    provider: principal, 
    action: (string-ascii 64), 
    timestamp: uint 
  }
)

;; Incremental counter for access log entries
(define-data-var access-log-counter uint u0)

;; Private utility functions

;; Validates if a data type is supported
(define-private (is-valid-data-type (data-type (string-ascii 64)))
  (or
    (is-eq data-type data-type-price)
    (is-eq data-type data-type-volatility)
    (is-eq data-type data-type-liquidity)
    (is-eq data-type data-type-volume)
    (is-eq data-type data-type-derivative)
  )
)

;; Checks if provider exists
(define-private (is-provider-registered (provider principal))
  (default-to false (get registered (map-get? data-providers { provider: provider })))
)

;; Generates the next access log ID
(define-private (next-access-log-id)
  (let ((current (var-get access-log-counter)))
    (var-set access-log-counter (+ current u1))
    current
  )
)

;; Logs provider actions
(define-private (log-provider-action (provider principal) (action (string-ascii 64)))
  (let ((log-id (next-access-log-id)))
    (map-set provider-access-log
      { log-id: log-id }
      {
        provider: provider,
        action: action,
        timestamp: block-height
      }
    )
    (ok log-id)
  )
)

;; Read-only functions for querying provider status

(define-read-only (check-provider-registration (provider principal))
  (ok (is-provider-registered provider))
)

(define-read-only (get-provider-details (provider principal))
  (ok (map-get? data-providers { provider: provider }))
)

(define-read-only (check-provider-data-type (provider principal) (data-type (string-ascii 64)))
  (ok 
    (default-to false 
      (get registered (map-get? provider-data-types { provider: provider, data-type: data-type }))
    )
  )
)

;; Public functions for provider management

(define-public (register-provider (provider-type (string-ascii 64)))
  (let ((sender tx-sender))
    (asserts! (not (is-provider-registered sender)) (err err-provider-already-exists))
    
    (map-set data-providers
      { provider: sender }
      { 
        registered: true, 
        registration-time: block-height, 
        provider-type: provider-type 
      }
    )
    
    (log-provider-action sender "register")
    (ok true)
  )
)

(define-public (register-data-type 
  (data-type (string-ascii 64)) 
  (configuration-hash (string-ascii 128))
)
  (let ((sender tx-sender))
    (asserts! (is-provider-registered sender) (err err-provider-not-found))
    (asserts! (is-valid-data-type data-type) (err err-invalid-configuration))
    (asserts! 
      (is-none (map-get? provider-data-types { provider: sender, data-type: data-type })) 
      (err err-data-type-already-registered)
    )
    
    (map-set provider-data-types
      { provider: sender, data-type: data-type }
      { 
        registered: true, 
        configuration-hash: configuration-hash 
      }
    )
    
    (log-provider-action sender (concat "register-type:" data-type))
    (ok true)
  )
)

(define-public (update-data-type-configuration 
  (data-type (string-ascii 64)) 
  (new-configuration-hash (string-ascii 128))
)
  (let ((sender tx-sender))
    (asserts! (is-provider-registered sender) (err err-provider-not-found))
    (asserts! (is-valid-data-type data-type) (err err-invalid-configuration))
    
    (map-set provider-data-types
      { provider: sender, data-type: data-type }
      { 
        registered: true, 
        configuration-hash: new-configuration-hash 
      }
    )
    
    (log-provider-action sender (concat "update-type:" data-type))
    (ok true)
  )
)

(define-public (remove-data-type (data-type (string-ascii 64)))
  (let ((sender tx-sender))
    (asserts! (is-provider-registered sender) (err err-provider-not-found))
    (asserts! (is-valid-data-type data-type) (err err-invalid-configuration))
    
    (map-set provider-data-types
      { provider: sender, data-type: data-type }
      { 
        registered: false, 
        configuration-hash: "" 
      }
    )
    
    (log-provider-action sender (concat "remove-type:" data-type))
    (ok true)
  )
)