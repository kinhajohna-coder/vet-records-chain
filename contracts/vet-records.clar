;; Veterinary Records Chain Smart Contract
;; Blockchain-secured pet medical records, vaccinations, and treatment history

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-authorized (err u101))
(define-constant err-pet-not-found (err u102))
(define-constant err-pet-already-exists (err u103))
(define-constant err-invalid-input (err u104))
(define-constant err-not-pet-owner (err u105))
(define-constant err-record-not-found (err u106))
(define-constant err-already-veterinarian (err u107))
(define-constant err-not-veterinarian (err u108))

;; Data Variables
(define-data-var next-pet-id uint u1)
(define-data-var next-medical-record-id uint u1)
(define-data-var next-vaccination-id uint u1)
(define-data-var next-treatment-id uint u1)
(define-data-var next-prescription-id uint u1)

;; Data Maps

;; Veterinarian authorization mapping
(define-map authorized-veterinarians principal bool)

;; Pet information storage
(define-map pets
    uint
    {
        owner: principal,
        pet-name: (string-ascii 50),
        species: (string-ascii 30),
        breed: (string-ascii 50),
        birth-date: uint,
        weight-kg: uint,
        microchip: (string-ascii 20),
        registration-date: uint,
        is-active: bool
    }
)

;; Pet owner reverse lookup
(define-map pet-ownership principal (list 50 uint))

;; Medical records for each pet
(define-map medical-records
    uint
    {
        pet-id: uint,
        record-date: uint,
        veterinarian: principal,
        diagnosis: (string-ascii 200),
        treatment-notes: (string-ascii 300),
        severity: (string-ascii 20),
        follow-up-required: bool,
        follow-up-date: (optional uint)
    }
)

;; Pet medical history tracking
(define-map pet-medical-history uint (list 100 uint))

;; Vaccination records
(define-map vaccinations
    uint
    {
        pet-id: uint,
        vaccine-name: (string-ascii 100),
        vaccine-type: (string-ascii 50),
        administration-date: uint,
        batch-number: (string-ascii 50),
        next-due-date: uint,
        veterinarian: principal,
        notes: (string-ascii 200)
    }
)

;; Pet vaccination history
(define-map pet-vaccination-history uint (list 50 uint))

;; Treatment records
(define-map treatments
    uint
    {
        pet-id: uint,
        treatment-date: uint,
        procedure-name: (string-ascii 100),
        medication: (string-ascii 100),
        dosage: (string-ascii 50),
        duration-days: uint,
        cost-ustx: uint,
        veterinarian: principal,
        notes: (string-ascii 250)
    }
)

;; Pet treatment history
(define-map pet-treatment-history uint (list 100 uint))

;; Prescription records
(define-map prescriptions
    uint
    {
        pet-id: uint,
        prescription-date: uint,
        medication-name: (string-ascii 100),
        dosage-instructions: (string-ascii 200),
        quantity: uint,
        refills-allowed: uint,
        expiration-date: uint,
        veterinarian: principal
    }
)

;; Pet prescription history
(define-map pet-prescription-history uint (list 50 uint))

;; Private Functions

(define-private (is-contract-owner)
    (is-eq tx-sender contract-owner)
)

(define-private (is-authorized-veterinarian (vet principal))
    (default-to false (map-get? authorized-veterinarians vet))
)

(define-private (is-pet-owner (pet-id uint) (caller principal))
    (match (map-get? pets pet-id)
        pet-data (is-eq (get owner pet-data) caller)
        false
    )
)

;; Public Functions - Administrative

(define-public (register-veterinarian (vet-address principal))
    (begin
        (asserts! (is-contract-owner) err-owner-only)
        (asserts! (not (is-authorized-veterinarian vet-address)) err-already-veterinarian)
        (ok (map-set authorized-veterinarians vet-address true))
    )
)

(define-public (revoke-veterinarian (vet-address principal))
    (begin
        (asserts! (is-contract-owner) err-owner-only)
        (asserts! (is-authorized-veterinarian vet-address) err-not-veterinarian)
        (ok (map-delete authorized-veterinarians vet-address))
    )
)

;; Public Functions - Pet Management

(define-public (register-pet 
    (pet-name (string-ascii 50))
    (species (string-ascii 30))
    (breed (string-ascii 50))
    (birth-date uint)
    (weight-kg uint)
    (microchip (string-ascii 20)))
    (let
        (
            (pet-id (var-get next-pet-id))
            (owner-pets (default-to (list) (map-get? pet-ownership tx-sender)))
        )
        (asserts! (> (len pet-name) u0) err-invalid-input)
        (asserts! (> (len species) u0) err-invalid-input)
        (map-set pets pet-id
            {
                owner: tx-sender,
                pet-name: pet-name,
                species: species,
                breed: breed,
                birth-date: birth-date,
                weight-kg: weight-kg,
                microchip: microchip,
                registration-date: stacks-block-height,
                is-active: true
            }
        )
        (map-set pet-ownership tx-sender (unwrap-panic (as-max-len? (append owner-pets pet-id) u50)))
        (var-set next-pet-id (+ pet-id u1))
        (ok pet-id)
    )
)

(define-public (update-pet-info (pet-id uint) (weight-kg uint) (microchip (string-ascii 20)))
    (let
        ((pet-data (unwrap! (map-get? pets pet-id) err-pet-not-found)))
        (asserts! (is-pet-owner pet-id tx-sender) err-not-pet-owner)
        (ok (map-set pets pet-id
            (merge pet-data {
                weight-kg: weight-kg,
                microchip: microchip
            })
        ))
    )
)

(define-public (transfer-ownership (pet-id uint) (new-owner principal))
    (let
        (
            (pet-data (unwrap! (map-get? pets pet-id) err-pet-not-found))
            (current-owner (get owner pet-data))
        )
        (asserts! (is-pet-owner pet-id tx-sender) err-not-pet-owner)
        (ok (map-set pets pet-id
            (merge pet-data { owner: new-owner })
        ))
    )
)

;; Public Functions - Medical Records

(define-public (add-medical-record
    (pet-id uint)
    (diagnosis (string-ascii 200))
    (treatment-notes (string-ascii 300))
    (severity (string-ascii 20))
    (follow-up-required bool)
    (follow-up-date (optional uint)))
    (let
        (
            (record-id (var-get next-medical-record-id))
            (pet-history (default-to (list) (map-get? pet-medical-history pet-id)))
        )
        (asserts! (is-some (map-get? pets pet-id)) err-pet-not-found)
        (asserts! (is-authorized-veterinarian tx-sender) err-not-authorized)
        (asserts! (> (len diagnosis) u0) err-invalid-input)
        (map-set medical-records record-id
            {
                pet-id: pet-id,
                record-date: stacks-block-height,
                veterinarian: tx-sender,
                diagnosis: diagnosis,
                treatment-notes: treatment-notes,
                severity: severity,
                follow-up-required: follow-up-required,
                follow-up-date: follow-up-date
            }
        )
        (map-set pet-medical-history pet-id (unwrap-panic (as-max-len? (append pet-history record-id) u100)))
        (var-set next-medical-record-id (+ record-id u1))
        (ok record-id)
    )
)

(define-public (add-vaccination
    (pet-id uint)
    (vaccine-name (string-ascii 100))
    (vaccine-type (string-ascii 50))
    (batch-number (string-ascii 50))
    (next-due-date uint)
    (notes (string-ascii 200)))
    (let
        (
            (vaccination-id (var-get next-vaccination-id))
            (pet-vacc-history (default-to (list) (map-get? pet-vaccination-history pet-id)))
        )
        (asserts! (is-some (map-get? pets pet-id)) err-pet-not-found)
        (asserts! (is-authorized-veterinarian tx-sender) err-not-authorized)
        (asserts! (> (len vaccine-name) u0) err-invalid-input)
        (map-set vaccinations vaccination-id
            {
                pet-id: pet-id,
                vaccine-name: vaccine-name,
                vaccine-type: vaccine-type,
                administration-date: stacks-block-height,
                batch-number: batch-number,
                next-due-date: next-due-date,
                veterinarian: tx-sender,
                notes: notes
            }
        )
        (map-set pet-vaccination-history pet-id (unwrap-panic (as-max-len? (append pet-vacc-history vaccination-id) u50)))
        (var-set next-vaccination-id (+ vaccination-id u1))
        (ok vaccination-id)
    )
)

(define-public (add-treatment
    (pet-id uint)
    (procedure-name (string-ascii 100))
    (medication (string-ascii 100))
    (dosage (string-ascii 50))
    (duration-days uint)
    (cost-ustx uint)
    (notes (string-ascii 250)))
    (let
        (
            (treatment-id (var-get next-treatment-id))
            (pet-treat-history (default-to (list) (map-get? pet-treatment-history pet-id)))
        )
        (asserts! (is-some (map-get? pets pet-id)) err-pet-not-found)
        (asserts! (is-authorized-veterinarian tx-sender) err-not-authorized)
        (asserts! (> (len procedure-name) u0) err-invalid-input)
        (map-set treatments treatment-id
            {
                pet-id: pet-id,
                treatment-date: stacks-block-height,
                procedure-name: procedure-name,
                medication: medication,
                dosage: dosage,
                duration-days: duration-days,
                cost-ustx: cost-ustx,
                veterinarian: tx-sender,
                notes: notes
            }
        )
        (map-set pet-treatment-history pet-id (unwrap-panic (as-max-len? (append pet-treat-history treatment-id) u100)))
        (var-set next-treatment-id (+ treatment-id u1))
        (ok treatment-id)
    )
)

(define-public (add-prescription
    (pet-id uint)
    (medication-name (string-ascii 100))
    (dosage-instructions (string-ascii 200))
    (quantity uint)
    (refills-allowed uint)
    (expiration-date uint))
    (let
        (
            (prescription-id (var-get next-prescription-id))
            (pet-presc-history (default-to (list) (map-get? pet-prescription-history pet-id)))
        )
        (asserts! (is-some (map-get? pets pet-id)) err-pet-not-found)
        (asserts! (is-authorized-veterinarian tx-sender) err-not-authorized)
        (asserts! (> (len medication-name) u0) err-invalid-input)
        (map-set prescriptions prescription-id
            {
                pet-id: pet-id,
                prescription-date: stacks-block-height,
                medication-name: medication-name,
                dosage-instructions: dosage-instructions,
                quantity: quantity,
                refills-allowed: refills-allowed,
                expiration-date: expiration-date,
                veterinarian: tx-sender
            }
        )
        (map-set pet-prescription-history pet-id (unwrap-panic (as-max-len? (append pet-presc-history prescription-id) u50)))
        (var-set next-prescription-id (+ prescription-id u1))
        (ok prescription-id)
    )
)

;; Read-Only Functions

(define-read-only (get-pet-info (pet-id uint))
    (ok (map-get? pets pet-id))
)

(define-read-only (get-pet-owner (pet-id uint))
    (ok (get owner (unwrap! (map-get? pets pet-id) err-pet-not-found)))
)

(define-read-only (get-owner-pets (owner principal))
    (ok (map-get? pet-ownership owner))
)

(define-read-only (get-medical-record (record-id uint))
    (ok (map-get? medical-records record-id))
)

(define-read-only (get-pet-medical-history (pet-id uint))
    (ok (map-get? pet-medical-history pet-id))
)

(define-read-only (get-vaccination (vaccination-id uint))
    (ok (map-get? vaccinations vaccination-id))
)

(define-read-only (get-pet-vaccination-history (pet-id uint))
    (ok (map-get? pet-vaccination-history pet-id))
)

(define-read-only (get-treatment (treatment-id uint))
    (ok (map-get? treatments treatment-id))
)

(define-read-only (get-pet-treatment-history (pet-id uint))
    (ok (map-get? pet-treatment-history pet-id))
)

(define-read-only (get-prescription (prescription-id uint))
    (ok (map-get? prescriptions prescription-id))
)

(define-read-only (get-pet-prescription-history (pet-id uint))
    (ok (map-get? pet-prescription-history pet-id))
)

(define-read-only (is-veterinarian (vet-address principal))
    (ok (is-authorized-veterinarian vet-address))
)

(define-read-only (get-contract-owner)
    (ok contract-owner)
)

