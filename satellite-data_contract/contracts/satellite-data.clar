;; title: satellite-data
;; version: 1.0.0
;; summary: IP registry for satellite imagery and geospatial data
;; description: A smart contract for registering, managing, and licensing intellectual property
;;              rights for satellite imagery and geospatial data on the Stacks blockchain

;; traits
;;

;; token definitions
;;

;; constants
;;
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-invalid-data (err u104))
(define-constant err-transfer-failed (err u105))
(define-constant err-license-expired (err u106))

;; data vars
;;
(define-data-var registry-counter uint u0)

;; data maps
;;

;; Registry entry for each satellite data IP
(define-map satellite-ip-registry
    { registry-id: uint }
    {
        owner: principal,
        data-hash: (buff 32),
        metadata-uri: (string-ascii 256),
        data-type: (string-ascii 64),
        capture-date: uint,
        coordinates: (string-ascii 128),
        resolution: (string-ascii 32),
        registered-at: uint,
        is-active: bool
    }
)

;; Map from data-hash to registry-id for quick lookups
(define-map hash-to-id
    { data-hash: (buff 32) }
    { registry-id: uint }
)

;; License grants for registered IPs
(define-map ip-licenses
    { registry-id: uint, licensee: principal }
    {
        license-type: (string-ascii 32),
        granted-at: uint,
        expires-at: uint,
        is-active: bool
    }
)

;; Transfer history
(define-map transfer-history
    { registry-id: uint, transfer-index: uint }
    {
        from: principal,
        to: principal,
        transferred-at: uint
    }
)

;; Transfer counter per registry-id
(define-map transfer-counter
    { registry-id: uint }
    { count: uint }
)

;; public functions
;;

;; Register new satellite data IP
(define-public (register-ip
    (data-hash (buff 32))
    (metadata-uri (string-ascii 256))
    (data-type (string-ascii 64))
    (capture-date uint)
    (coordinates (string-ascii 128))
    (resolution (string-ascii 32)))
    (let
        (
            (new-id (+ (var-get registry-counter) u1))
        )
        ;; Check if data-hash already exists
        (asserts! (is-none (map-get? hash-to-id { data-hash: data-hash })) err-already-exists)

        ;; Register the IP
        (map-set satellite-ip-registry
            { registry-id: new-id }
            {
                owner: tx-sender,
                data-hash: data-hash,
                metadata-uri: metadata-uri,
                data-type: data-type,
                capture-date: capture-date,
                coordinates: coordinates,
                resolution: resolution,
                registered-at: block-height,
                is-active: true
            }
        )

        ;; Map hash to id
        (map-set hash-to-id
            { data-hash: data-hash }
            { registry-id: new-id }
        )

        ;; Initialize transfer counter
        (map-set transfer-counter
            { registry-id: new-id }
            { count: u0 }
        )

        ;; Update counter
        (var-set registry-counter new-id)

        (ok new-id)
    )
)

;; Transfer IP ownership
(define-public (transfer-ip (registry-id uint) (new-owner principal))
    (let
        (
            (ip-data (unwrap! (map-get? satellite-ip-registry { registry-id: registry-id }) err-not-found))
            (current-owner (get owner ip-data))
            (transfer-count-data (unwrap! (map-get? transfer-counter { registry-id: registry-id }) err-not-found))
            (new-transfer-count (+ (get count transfer-count-data) u1))
        )
        ;; Only current owner can transfer
        (asserts! (is-eq tx-sender current-owner) err-unauthorized)

        ;; Update ownership
        (map-set satellite-ip-registry
            { registry-id: registry-id }
            (merge ip-data { owner: new-owner })
        )

        ;; Record transfer history
        (map-set transfer-history
            { registry-id: registry-id, transfer-index: new-transfer-count }
            {
                from: current-owner,
                to: new-owner,
                transferred-at: block-height
            }
        )

        ;; Update transfer counter
        (map-set transfer-counter
            { registry-id: registry-id }
            { count: new-transfer-count }
        )

        (ok true)
    )
)

;; Grant license to use satellite data IP
(define-public (grant-license
    (registry-id uint)
    (licensee principal)
    (license-type (string-ascii 32))
    (duration uint))
    (let
        (
            (ip-data (unwrap! (map-get? satellite-ip-registry { registry-id: registry-id }) err-not-found))
            (owner (get owner ip-data))
        )
        ;; Only owner can grant licenses
        (asserts! (is-eq tx-sender owner) err-unauthorized)

        ;; Grant license
        (map-set ip-licenses
            { registry-id: registry-id, licensee: licensee }
            {
                license-type: license-type,
                granted-at: block-height,
                expires-at: (+ block-height duration),
                is-active: true
            }
        )

        (ok true)
    )
)

;; Revoke license
(define-public (revoke-license (registry-id uint) (licensee principal))
    (let
        (
            (ip-data (unwrap! (map-get? satellite-ip-registry { registry-id: registry-id }) err-not-found))
            (owner (get owner ip-data))
            (license-data (unwrap! (map-get? ip-licenses { registry-id: registry-id, licensee: licensee }) err-not-found))
        )
        ;; Only owner can revoke licenses
        (asserts! (is-eq tx-sender owner) err-unauthorized)

        ;; Revoke license
        (map-set ip-licenses
            { registry-id: registry-id, licensee: licensee }
            (merge license-data { is-active: false })
        )

        (ok true)
    )
)

;; Deactivate IP registry entry
(define-public (deactivate-ip (registry-id uint))
    (let
        (
            (ip-data (unwrap! (map-get? satellite-ip-registry { registry-id: registry-id }) err-not-found))
            (owner (get owner ip-data))
        )
        ;; Only owner can deactivate
        (asserts! (is-eq tx-sender owner) err-unauthorized)

        ;; Deactivate
        (map-set satellite-ip-registry
            { registry-id: registry-id }
            (merge ip-data { is-active: false })
        )

        (ok true)
    )
)

;; Update metadata URI
(define-public (update-metadata-uri (registry-id uint) (new-uri (string-ascii 256)))
    (let
        (
            (ip-data (unwrap! (map-get? satellite-ip-registry { registry-id: registry-id }) err-not-found))
            (owner (get owner ip-data))
        )
        ;; Only owner can update metadata
        (asserts! (is-eq tx-sender owner) err-unauthorized)

        ;; Update URI
        (map-set satellite-ip-registry
            { registry-id: registry-id }
            (merge ip-data { metadata-uri: new-uri })
        )

        (ok true)
    )
)

;; read only functions
;;

;; Get IP registry entry by ID
(define-read-only (get-ip-by-id (registry-id uint))
    (map-get? satellite-ip-registry { registry-id: registry-id })
)

;; Get IP registry entry by data hash
(define-read-only (get-ip-by-hash (data-hash (buff 32)))
    (match (map-get? hash-to-id { data-hash: data-hash })
        id-data (map-get? satellite-ip-registry { registry-id: (get registry-id id-data) })
        none
    )
)

;; Get registry counter (total registered IPs)
(define-read-only (get-registry-count)
    (ok (var-get registry-counter))
)

;; Get license information
(define-read-only (get-license (registry-id uint) (licensee principal))
    (map-get? ip-licenses { registry-id: registry-id, licensee: licensee })
)

;; Check if license is valid (active and not expired)
(define-read-only (is-license-valid (registry-id uint) (licensee principal))
    (match (map-get? ip-licenses { registry-id: registry-id, licensee: licensee })
        license-data
            (ok (and
                (get is-active license-data)
                (< block-height (get expires-at license-data))
            ))
        (ok false)
    )
)

;; Get transfer history entry
(define-read-only (get-transfer-history (registry-id uint) (transfer-index uint))
    (map-get? transfer-history { registry-id: registry-id, transfer-index: transfer-index })
)

;; Get transfer count for a registry entry
(define-read-only (get-transfer-count (registry-id uint))
    (match (map-get? transfer-counter { registry-id: registry-id })
        counter-data (ok (get count counter-data))
        err-not-found
    )
)

;; Check if caller is owner of IP
(define-read-only (is-owner (registry-id uint) (caller principal))
    (match (map-get? satellite-ip-registry { registry-id: registry-id })
        ip-data (ok (is-eq caller (get owner ip-data)))
        err-not-found
    )
)

;; private functions
;;
