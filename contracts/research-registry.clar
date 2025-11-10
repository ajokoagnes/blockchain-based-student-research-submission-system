;; Research Registry Smart Contract
;; Records all research submissions with timestamps and author data

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-invalid-input (err u103))
(define-constant err-unauthorized (err u104))

;; Data Variables
(define-data-var research-counter uint u0)

;; Data Maps
(define-map research-submissions
    uint
    {
        author: principal,
        title: (string-ascii 256),
        content-hash: (buff 32),
        abstract: (string-utf8 1000),
        keywords: (string-ascii 500),
        submission-height: uint,
        submission-timestamp: uint,
        institution: (string-ascii 200),
        department: (string-ascii 200),
        status: (string-ascii 20),
        verified: bool
    }
)

(define-map author-submissions
    principal
    (list 100 uint)
)

(define-map research-hash-lookup
    (buff 32)
    uint
)

;; Read-only functions

(define-read-only (get-research-by-id (research-id uint))
    (map-get? research-submissions research-id)
)

(define-read-only (get-author-submissions (author principal))
    (default-to (list) (map-get? author-submissions author))
)

(define-read-only (get-research-count)
    (var-get research-counter)
)

(define-read-only (check-hash-exists (content-hash (buff 32)))
    (is-some (map-get? research-hash-lookup content-hash))
)

(define-read-only (get-research-by-hash (content-hash (buff 32)))
    (match (map-get? research-hash-lookup content-hash)
        research-id (map-get? research-submissions research-id)
        none
    )
)

(define-read-only (is-research-verified (research-id uint))
    (match (map-get? research-submissions research-id)
        research (get verified research)
        false
    )
)

(define-read-only (get-research-status (research-id uint))
    (match (map-get? research-submissions research-id)
        research (some (get status research))
        none
    )
)

(define-read-only (get-submission-timestamp (research-id uint))
    (match (map-get? research-submissions research-id)
        research (some (get submission-timestamp research))
        none
    )
)

;; Private functions

(define-private (add-to-author-list (author principal) (research-id uint))
    (let
        (
            (current-list (default-to (list) (map-get? author-submissions author)))
        )
        (map-set author-submissions author (unwrap-panic (as-max-len? (append current-list research-id) u100)))
    )
)

;; Public functions

(define-public (submit-research 
    (title (string-ascii 256))
    (content-hash (buff 32))
    (abstract (string-utf8 1000))
    (keywords (string-ascii 500))
    (institution (string-ascii 200))
    (department (string-ascii 200))
)
    (let
        (
            (research-id (+ (var-get research-counter) u1))
            (submission-time stacks-block-height)
        )
        ;; Check if hash already exists
        (asserts! (is-none (map-get? research-hash-lookup content-hash)) err-already-exists)
        
        ;; Check if title is not empty
        (asserts! (> (len title) u0) err-invalid-input)
        
        ;; Store research submission
        (map-set research-submissions research-id
            {
                author: tx-sender,
                title: title,
                content-hash: content-hash,
                abstract: abstract,
                keywords: keywords,
                submission-height: stacks-block-height,
                submission-timestamp: submission-time,
                institution: institution,
                department: department,
                status: "submitted",
                verified: false
            }
        )
        
        ;; Store hash lookup
        (map-set research-hash-lookup content-hash research-id)
        
        ;; Add to author's submission list
        (add-to-author-list tx-sender research-id)
        
        ;; Increment counter
        (var-set research-counter research-id)
        
        (ok research-id)
    )
)

(define-public (update-research-status (research-id uint) (new-status (string-ascii 20)))
    (let
        (
            (research (unwrap! (map-get? research-submissions research-id) err-not-found))
        )
        ;; Only author or contract owner can update
        (asserts! (or (is-eq tx-sender (get author research)) (is-eq tx-sender contract-owner)) err-unauthorized)
        
        (map-set research-submissions research-id
            (merge research { status: new-status })
        )
        (ok true)
    )
)

(define-public (verify-research (research-id uint))
    (let
        (
            (research (unwrap! (map-get? research-submissions research-id) err-not-found))
        )
        ;; Only contract owner can verify
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        
        (map-set research-submissions research-id
            (merge research { verified: true, status: "verified" })
        )
        (ok true)
    )
)

(define-public (update-research-metadata 
    (research-id uint)
    (new-abstract (string-utf8 1000))
    (new-keywords (string-ascii 500))
)
    (let
        (
            (research (unwrap! (map-get? research-submissions research-id) err-not-found))
        )
        ;; Only author can update metadata
        (asserts! (is-eq tx-sender (get author research)) err-unauthorized)
        
        ;; Cannot update if already verified
        (asserts! (not (get verified research)) err-unauthorized)
        
        (map-set research-submissions research-id
            (merge research { abstract: new-abstract, keywords: new-keywords })
        )
        (ok true)
    )
)

;; title: research-registry
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;

