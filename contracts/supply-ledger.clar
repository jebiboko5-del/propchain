;; PropChain Supply Ledger Smart Contract
;; Blockchain-based production supply verification and tracking system

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-invalid-status (err u104))
(define-constant err-invalid-participant (err u105))
(define-constant err-not-current-owner (err u106))
(define-constant err-item-not-verified (err u107))
(define-constant err-batch-not-found (err u108))

;; Data Variables
(define-data-var item-id-counter uint u0)
(define-data-var participant-id-counter uint u0)
(define-data-var batch-id-counter uint u0)
(define-data-var transfer-id-counter uint u0)
(define-data-var verification-id-counter uint u0)
(define-data-var quality-record-id-counter uint u0)
(define-data-var location-log-id-counter uint u0)

;; Data Maps

;; Supply Items
(define-map supply-items
  { item-id: uint }
  {
    name: (string-ascii 100),
    origin: (string-ascii 100),
    supplier: principal,
    current-owner: principal,
    registration-timestamp: uint,
    status: (string-ascii 20),
    verified: bool,
    batch-id: (optional uint),
    description: (string-ascii 200)
  }
)

;; Participants (suppliers, manufacturers, distributors)
(define-map participants
  { participant-id: uint }
  {
    address: principal,
    name: (string-ascii 100),
    role: (string-ascii 20),
    registration-timestamp: uint,
    verified: bool,
    contact-info: (string-ascii 100)
  }
)

;; Principal to participant ID mapping
(define-map participant-lookup
  { address: principal }
  { participant-id: uint }
)

;; Batches for grouping items
(define-map batches
  { batch-id: uint }
  {
    created-by: principal,
    creation-timestamp: uint,
    status: (string-ascii 20),
    item-count: uint,
    description: (string-ascii 200)
  }
)

;; Transfer records
(define-map transfers
  { transfer-id: uint }
  {
    item-id: uint,
    from-address: principal,
    to-address: principal,
    transfer-timestamp: uint,
    notes: (string-ascii 200)
  }
)

;; Item transfer history (item-id -> list of transfer-ids)
(define-map item-transfer-history
  { item-id: uint }
  { transfer-ids: (list 100 uint) }
)

;; Verification records
(define-map verifications
  { verification-id: uint }
  {
    item-id: uint,
    validator: principal,
    verification-timestamp: uint,
    verification-status: bool,
    notes: (string-ascii 200)
  }
)

;; Quality records
(define-map quality-records
  { quality-record-id: uint }
  {
    item-id: uint,
    inspector: principal,
    inspection-timestamp: uint,
    quality-status: (string-ascii 20),
    findings: (string-ascii 200)
  }
)

;; Location logs
(define-map location-logs
  { location-log-id: uint }
  {
    item-id: uint,
    location: (string-ascii 100),
    timestamp: uint,
    logged-by: principal
  }
)

;; Item location history (item-id -> list of location-log-ids)
(define-map item-location-history
  { item-id: uint }
  { location-log-ids: (list 100 uint) }
)

;; Private Functions

(define-private (increment-item-id)
  (let ((current-id (var-get item-id-counter)))
    (var-set item-id-counter (+ current-id u1))
    current-id
  )
)

(define-private (increment-participant-id)
  (let ((current-id (var-get participant-id-counter)))
    (var-set participant-id-counter (+ current-id u1))
    current-id
  )
)

(define-private (increment-batch-id)
  (let ((current-id (var-get batch-id-counter)))
    (var-set batch-id-counter (+ current-id u1))
    current-id
  )
)

(define-private (increment-transfer-id)
  (let ((current-id (var-get transfer-id-counter)))
    (var-set transfer-id-counter (+ current-id u1))
    current-id
  )
)

(define-private (increment-verification-id)
  (let ((current-id (var-get verification-id-counter)))
    (var-set verification-id-counter (+ current-id u1))
    current-id
  )
)

(define-private (increment-quality-record-id)
  (let ((current-id (var-get quality-record-id-counter)))
    (var-set quality-record-id-counter (+ current-id u1))
    current-id
  )
)

(define-private (increment-location-log-id)
  (let ((current-id (var-get location-log-id-counter)))
    (var-set location-log-id-counter (+ current-id u1))
    current-id
  )
)

;; Public Functions

;; Register a new participant
(define-public (register-participant (name (string-ascii 100)) (role (string-ascii 20)) (contact-info (string-ascii 100)))
  (let
    (
      (new-id (increment-participant-id))
      (timestamp stacks-block-height)
    )
    (map-set participants
      { participant-id: new-id }
      {
        address: tx-sender,
        name: name,
        role: role,
        registration-timestamp: timestamp,
        verified: false,
        contact-info: contact-info
      }
    )
    (map-set participant-lookup
      { address: tx-sender }
      { participant-id: new-id }
    )
    (print { event: "participant-registered", participant-id: new-id, address: tx-sender, role: role })
    (ok new-id)
  )
)

;; Verify a participant (only contract owner)
(define-public (verify-participant (participant-id uint))
  (let
    (
      (participant-data (unwrap! (map-get? participants { participant-id: participant-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set participants
      { participant-id: participant-id }
      (merge participant-data { verified: true })
    )
    (print { event: "participant-verified", participant-id: participant-id })
    (ok true)
  )
)

;; Register a new supply item
(define-public (register-item 
  (name (string-ascii 100)) 
  (origin (string-ascii 100)) 
  (description (string-ascii 200))
  (initial-location (string-ascii 100))
)
  (let
    (
      (new-id (increment-item-id))
      (timestamp stacks-block-height)
      (location-log-id (increment-location-log-id))
    )
    (map-set supply-items
      { item-id: new-id }
      {
        name: name,
        origin: origin,
        supplier: tx-sender,
        current-owner: tx-sender,
        registration-timestamp: timestamp,
        status: "registered",
        verified: false,
        batch-id: none,
        description: description
      }
    )
    ;; Log initial location
    (map-set location-logs
      { location-log-id: location-log-id }
      {
        item-id: new-id,
        location: initial-location,
        timestamp: timestamp,
        logged-by: tx-sender
      }
    )
    (map-set item-location-history
      { item-id: new-id }
      { location-log-ids: (list location-log-id) }
    )
    (print { event: "item-registered", item-id: new-id, name: name, origin: origin })
    (ok new-id)
  )
)

;; Transfer item ownership
(define-public (transfer-item (item-id uint) (to-address principal) (notes (string-ascii 200)))
  (let
    (
      (item-data (unwrap! (map-get? supply-items { item-id: item-id }) err-not-found))
      (current-owner (get current-owner item-data))
      (transfer-id (increment-transfer-id))
      (timestamp stacks-block-height)
      (existing-history (default-to { transfer-ids: (list) } (map-get? item-transfer-history { item-id: item-id })))
      (transfer-list (get transfer-ids existing-history))
    )
    (asserts! (is-eq tx-sender current-owner) err-not-current-owner)
    ;; Update item ownership
    (map-set supply-items
      { item-id: item-id }
      (merge item-data { current-owner: to-address, status: "in-transit" })
    )
    ;; Record transfer
    (map-set transfers
      { transfer-id: transfer-id }
      {
        item-id: item-id,
        from-address: tx-sender,
        to-address: to-address,
        transfer-timestamp: timestamp,
        notes: notes
      }
    )
    ;; Update transfer history
    (map-set item-transfer-history
      { item-id: item-id }
      { transfer-ids: (unwrap! (as-max-len? (append transfer-list transfer-id) u100) err-invalid-status) }
    )
    (print { event: "item-transferred", item-id: item-id, from: tx-sender, to: to-address, transfer-id: transfer-id })
    (ok transfer-id)
  )
)

;; Update item status
(define-public (update-item-status (item-id uint) (new-status (string-ascii 20)))
  (let
    (
      (item-data (unwrap! (map-get? supply-items { item-id: item-id }) err-not-found))
      (current-owner (get current-owner item-data))
    )
    (asserts! (is-eq tx-sender current-owner) err-not-current-owner)
    (map-set supply-items
      { item-id: item-id }
      (merge item-data { status: new-status })
    )
    (print { event: "item-status-updated", item-id: item-id, status: new-status })
    (ok true)
  )
)

;; Create a batch
(define-public (create-batch (description (string-ascii 200)))
  (let
    (
      (new-id (increment-batch-id))
      (timestamp stacks-block-height)
    )
    (map-set batches
      { batch-id: new-id }
      {
        created-by: tx-sender,
        creation-timestamp: timestamp,
        status: "active",
        item-count: u0,
        description: description
      }
    )
    (print { event: "batch-created", batch-id: new-id, created-by: tx-sender })
    (ok new-id)
  )
)

;; Add item to batch
(define-public (add-item-to-batch (item-id uint) (batch-id uint))
  (let
    (
      (item-data (unwrap! (map-get? supply-items { item-id: item-id }) err-not-found))
      (batch-data (unwrap! (map-get? batches { batch-id: batch-id }) err-batch-not-found))
      (current-owner (get current-owner item-data))
      (batch-creator (get created-by batch-data))
      (current-item-count (get item-count batch-data))
    )
    (asserts! (is-eq tx-sender current-owner) err-not-current-owner)
    ;; Update item with batch-id
    (map-set supply-items
      { item-id: item-id }
      (merge item-data { batch-id: (some batch-id) })
    )
    ;; Increment batch item count
    (map-set batches
      { batch-id: batch-id }
      (merge batch-data { item-count: (+ current-item-count u1) })
    )
    (print { event: "item-added-to-batch", item-id: item-id, batch-id: batch-id })
    (ok true)
  )
)

;; Update batch status
(define-public (update-batch-status (batch-id uint) (new-status (string-ascii 20)))
  (let
    (
      (batch-data (unwrap! (map-get? batches { batch-id: batch-id }) err-batch-not-found))
      (created-by (get created-by batch-data))
    )
    (asserts! (is-eq tx-sender created-by) err-unauthorized)
    (map-set batches
      { batch-id: batch-id }
      (merge batch-data { status: new-status })
    )
    (print { event: "batch-status-updated", batch-id: batch-id, status: new-status })
    (ok true)
  )
)

;; Verify an item
(define-public (verify-item (item-id uint) (verification-status bool) (notes (string-ascii 200)))
  (let
    (
      (item-data (unwrap! (map-get? supply-items { item-id: item-id }) err-not-found))
      (verification-id (increment-verification-id))
      (timestamp stacks-block-height)
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    ;; Update item verification status
    (map-set supply-items
      { item-id: item-id }
      (merge item-data { verified: verification-status })
    )
    ;; Record verification
    (map-set verifications
      { verification-id: verification-id }
      {
        item-id: item-id,
        validator: tx-sender,
        verification-timestamp: timestamp,
        verification-status: verification-status,
        notes: notes
      }
    )
    (print { event: "item-verified", item-id: item-id, verification-id: verification-id, status: verification-status })
    (ok verification-id)
  )
)

;; Record quality inspection
(define-public (record-quality-inspection 
  (item-id uint) 
  (quality-status (string-ascii 20)) 
  (findings (string-ascii 200))
)
  (let
    (
      (item-data (unwrap! (map-get? supply-items { item-id: item-id }) err-not-found))
      (quality-record-id (increment-quality-record-id))
      (timestamp stacks-block-height)
    )
    (map-set quality-records
      { quality-record-id: quality-record-id }
      {
        item-id: item-id,
        inspector: tx-sender,
        inspection-timestamp: timestamp,
        quality-status: quality-status,
        findings: findings
      }
    )
    (print { event: "quality-inspection-recorded", item-id: item-id, quality-record-id: quality-record-id, status: quality-status })
    (ok quality-record-id)
  )
)

;; Log location change
(define-public (log-location (item-id uint) (location (string-ascii 100)))
  (let
    (
      (item-data (unwrap! (map-get? supply-items { item-id: item-id }) err-not-found))
      (current-owner (get current-owner item-data))
      (location-log-id (increment-location-log-id))
      (timestamp stacks-block-height)
      (existing-history (default-to { location-log-ids: (list) } (map-get? item-location-history { item-id: item-id })))
      (location-list (get location-log-ids existing-history))
    )
    (asserts! (is-eq tx-sender current-owner) err-not-current-owner)
    ;; Record location
    (map-set location-logs
      { location-log-id: location-log-id }
      {
        item-id: item-id,
        location: location,
        timestamp: timestamp,
        logged-by: tx-sender
      }
    )
    ;; Update location history
    (map-set item-location-history
      { item-id: item-id }
      { location-log-ids: (unwrap! (as-max-len? (append location-list location-log-id) u100) err-invalid-status) }
    )
    (print { event: "location-logged", item-id: item-id, location: location, location-log-id: location-log-id })
    (ok location-log-id)
  )
)

;; Read-only Functions

;; Get supply item details
(define-read-only (get-item (item-id uint))
  (map-get? supply-items { item-id: item-id })
)

;; Get participant details
(define-read-only (get-participant (participant-id uint))
  (map-get? participants { participant-id: participant-id })
)

;; Get participant by address
(define-read-only (get-participant-by-address (address principal))
  (match (map-get? participant-lookup { address: address })
    lookup-data (map-get? participants { participant-id: (get participant-id lookup-data) })
    none
  )
)

;; Get batch details
(define-read-only (get-batch (batch-id uint))
  (map-get? batches { batch-id: batch-id })
)

;; Get transfer details
(define-read-only (get-transfer (transfer-id uint))
  (map-get? transfers { transfer-id: transfer-id })
)

;; Get item transfer history
(define-read-only (get-item-transfer-history (item-id uint))
  (map-get? item-transfer-history { item-id: item-id })
)

;; Get verification details
(define-read-only (get-verification (verification-id uint))
  (map-get? verifications { verification-id: verification-id })
)

;; Get quality record
(define-read-only (get-quality-record (quality-record-id uint))
  (map-get? quality-records { quality-record-id: quality-record-id })
)

;; Get location log
(define-read-only (get-location-log (location-log-id uint))
  (map-get? location-logs { location-log-id: location-log-id })
)

;; Get item location history
(define-read-only (get-item-location-history (item-id uint))
  (map-get? item-location-history { item-id: item-id })
)

;; Get current item counter
(define-read-only (get-item-counter)
  (var-get item-id-counter)
)

;; Get current participant counter
(define-read-only (get-participant-counter)
  (var-get participant-id-counter)
)

;; Get current batch counter
(define-read-only (get-batch-counter)
  (var-get batch-id-counter)
)

;; Get contract owner
(define-read-only (get-contract-owner)
  contract-owner
)

;; title: supply-ledger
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

