;; Plagiarism Proof Smart Contract
;; Verifies originality by referencing prior blockchain-stored research hashes

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-not-found (err u201))
(define-constant err-duplicate-hash (err u202))
(define-constant err-invalid-input (err u203))
(define-constant err-unauthorized (err u204))
(define-constant similarity-threshold u80)

;; Data Variables
(define-data-var hash-counter uint u0)
(define-data-var check-counter uint u0)

;; Data Maps
(define-map content-hashes
    (buff 32)
    {
        submitter: principal,
        submission-height: uint,
        submission-timestamp: uint,
        document-type: (string-ascii 50),
        verified: bool,
        flagged: bool
    }
)

(define-map originality-checks
    uint
    {
        checker: principal,
        content-hash: (buff 32),
        check-timestamp: uint,
        is-original: bool,
        similarity-score: uint,
        matched-hash: (optional (buff 32)),
        notes: (string-utf8 500)
    }
)

(define-map submitter-hashes
    principal
    (list 100 (buff 32))
)

(define-map hash-check-history
    (buff 32)
    (list 50 uint)
)

(define-map similar-hashes
    (buff 32)
    (list 20 (buff 32))
)

;; Read-only functions

(define-read-only (get-hash-info (content-hash (buff 32)))
    (map-get? content-hashes content-hash)
)

(define-read-only (check-hash-registered (content-hash (buff 32)))
    (is-some (map-get? content-hashes content-hash))
)

(define-read-only (get-originality-check (check-id uint))
    (map-get? originality-checks check-id)
)

(define-read-only (get-submitter-hashes (submitter principal))
    (default-to (list) (map-get? submitter-hashes submitter))
)

(define-read-only (get-hash-check-history (content-hash (buff 32)))
    (default-to (list) (map-get? hash-check-history content-hash))
)

(define-read-only (get-similar-hashes (content-hash (buff 32)))
    (default-to (list) (map-get? similar-hashes content-hash))
)

(define-read-only (is-hash-flagged (content-hash (buff 32)))
    (match (map-get? content-hashes content-hash)
        hash-info (get flagged hash-info)
        false
    )
)

(define-read-only (get-total-checks)
    (var-get check-counter)
)

(define-read-only (get-total-hashes)
    (var-get hash-counter)
)

(define-read-only (is-hash-verified (content-hash (buff 32)))
    (match (map-get? content-hashes content-hash)
        hash-info (get verified hash-info)
        false
    )
)

;; Private functions

(define-private (add-to-submitter-list (submitter principal) (content-hash (buff 32)))
    (let
        (
            (current-list (default-to (list) (map-get? submitter-hashes submitter)))
        )
        (map-set submitter-hashes submitter (unwrap-panic (as-max-len? (append current-list content-hash) u100)))
    )
)

(define-private (add-to-check-history (content-hash (buff 32)) (check-id uint))
    (let
        (
            (current-history (default-to (list) (map-get? hash-check-history content-hash)))
        )
        (map-set hash-check-history content-hash (unwrap-panic (as-max-len? (append current-history check-id) u50)))
    )
)

(define-private (calculate-similarity (hash1 (buff 32)) (hash2 (buff 32)))
    ;; Simplified similarity calculation - in real implementation would compare bytes
    (if (is-eq hash1 hash2)
        u100
        u0
    )
)

;; Public functions

(define-public (register-hash 
    (content-hash (buff 32))
    (document-type (string-ascii 50))
)
    (begin
        ;; Check if hash already exists
        (asserts! (is-none (map-get? content-hashes content-hash)) err-duplicate-hash)
        
        ;; Store hash information
        (map-set content-hashes content-hash
            {
                submitter: tx-sender,
                submission-height: stacks-block-height,
                submission-timestamp: stacks-block-height,
                document-type: document-type,
                verified: false,
                flagged: false
            }
        )
        
        ;; Add to submitter's hash list
        (add-to-submitter-list tx-sender content-hash)
        
        ;; Increment counter
        (var-set hash-counter (+ (var-get hash-counter) u1))
        
        (ok true)
    )
)

(define-public (check-originality 
    (content-hash (buff 32))
    (notes (string-utf8 500))
)
    (let
        (
            (check-id (+ (var-get check-counter) u1))
            (existing-hash (map-get? content-hashes content-hash))
            (is-original (is-none existing-hash))
        )
        ;; Store originality check
        (map-set originality-checks check-id
            {
                checker: tx-sender,
                content-hash: content-hash,
                check-timestamp: stacks-block-height,
                is-original: is-original,
                similarity-score: (if is-original u0 u100),
                matched-hash: (if is-original none (some content-hash)),
                notes: notes
            }
        )
        
        ;; Add to check history
        (add-to-check-history content-hash check-id)
        
        ;; Increment counter
        (var-set check-counter check-id)
        
        (ok { check-id: check-id, is-original: is-original })
    )
)

(define-public (verify-hash (content-hash (buff 32)))
    (let
        (
            (hash-info (unwrap! (map-get? content-hashes content-hash) err-not-found))
        )
        ;; Only contract owner can verify
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        
        (map-set content-hashes content-hash
            (merge hash-info { verified: true })
        )
        (ok true)
    )
)

(define-public (flag-hash (content-hash (buff 32)))
    (let
        (
            (hash-info (unwrap! (map-get? content-hashes content-hash) err-not-found))
        )
        ;; Only contract owner can flag
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        
        (map-set content-hashes content-hash
            (merge hash-info { flagged: true })
        )
        (ok true)
    )
)

(define-public (unflag-hash (content-hash (buff 32)))
    (let
        (
            (hash-info (unwrap! (map-get? content-hashes content-hash) err-not-found))
        )
        ;; Only contract owner can unflag
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        
        (map-set content-hashes content-hash
            (merge hash-info { flagged: false })
        )
        (ok true)
    )
)

(define-public (add-similar-hash 
    (original-hash (buff 32))
    (similar-hash (buff 32))
)
    (let
        (
            (current-similar (default-to (list) (map-get? similar-hashes original-hash)))
        )
        ;; Only contract owner can add similar hashes
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        
        ;; Both hashes must be registered
        (asserts! (is-some (map-get? content-hashes original-hash)) err-not-found)
        (asserts! (is-some (map-get? content-hashes similar-hash)) err-not-found)
        
        (map-set similar-hashes original-hash 
            (unwrap-panic (as-max-len? (append current-similar similar-hash) u20))
        )
        (ok true)
    )
)

(define-public (batch-register-hashes 
    (hashes (list 10 (buff 32)))
    (document-type (string-ascii 50))
)
    (let
        (
            (results (map register-single-hash hashes))
        )
        (ok (len hashes))
    )
)

(define-private (register-single-hash (content-hash (buff 32)))
    (begin
        (map-set content-hashes content-hash
            {
                submitter: tx-sender,
                submission-height: stacks-block-height,
                submission-timestamp: stacks-block-height,
                document-type: "batch",
                verified: false,
                flagged: false
            }
        )
        (add-to-submitter-list tx-sender content-hash)
        true
    )
)

;; title: plagiarism-proof-contract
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

