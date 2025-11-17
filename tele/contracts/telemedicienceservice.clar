;; Telemedicine Service Provider Registry Contract (concise, fixed)
;; Simple, verified flow for provider registration, verification, scheduling, and session transitions

(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-UNAUTHORIZED (err u100))
(define-constant ERR-NOT-FOUND (err u101))
(define-constant ERR-INVALID (err u102))
(define-constant ERR-INVALID-SESSION (err u103))

(define-data-var next-provider-id uint u1)
(define-data-var next-session-id uint u1)
(define-data-var platform-operational bool false)

(define-constant STATUS-PENDING u0)
(define-constant STATUS-VERIFIED u1)
(define-constant STATUS-SUSPENDED u2)

(define-constant SESSION-SCHEDULED u0)
(define-constant SESSION-ACTIVE u1)
(define-constant SESSION-COMPLETED u2)
(define-constant SESSION-CANCELLED u3)

(define-map providers uint {
  provider-id: uint,
  account: principal,
  name: (string-ascii 128),
  license: (string-ascii 64),
  specialty: uint,
  status: uint,
  available: bool
})

(define-map sessions uint {
  session-id: uint,
  patient: principal,
  provider-id: uint,
  scheduled: uint,
  state: uint
})

(define-private (is-admin (acct principal))
  (is-eq acct CONTRACT-OWNER))

(define-private (is-verified (provider-id uint))
  (match (map-get? providers provider-id)
    p (and (is-eq (get status p) STATUS-VERIFIED) (get available p))
    false))

(define-private (is-valid-session-transition (curr uint) (new uint))
  (or
    (and (is-eq curr SESSION-SCHEDULED) (is-eq new SESSION-ACTIVE))
    (and (is-eq curr SESSION-SCHEDULED) (is-eq new SESSION-CANCELLED))
    (and (is-eq curr SESSION-ACTIVE) (is-eq new SESSION-COMPLETED))))

(define-public (initialize-platform)
  (begin
    (asserts! (is-admin tx-sender) ERR-UNAUTHORIZED)
    (asserts! (not (var-get platform-operational)) ERR-INVALID)
    (var-set platform-operational true)
    (ok true)))

(define-public (submit-provider (name (string-ascii 128)) (license (string-ascii 64)) (specialty uint))
  (let ((id (var-get next-provider-id)))
    (begin
      (asserts! (var-get platform-operational) ERR-INVALID)
      (asserts! (> (len name) u0) ERR-INVALID)
      (asserts! (> (len license) u0) ERR-INVALID)
      (asserts! (>= specialty u0) ERR-INVALID)
      (asserts! (map-set providers id { provider-id: id, account: tx-sender, name: name, license: license, specialty: specialty, status: STATUS-PENDING, available: false }) ERR-INVALID)
      (var-set next-provider-id (+ id u1))
      (ok id))))

(define-public (verify-provider (provider-id uint) (license-ok bool) (background-ok bool))
  (match (map-get? providers provider-id)
    p (begin
        (asserts! (is-admin tx-sender) ERR-UNAUTHORIZED)
        (let ((ok (and license-ok background-ok)))
          (if ok
            (begin
              (asserts! (map-set providers provider-id (merge p { status: STATUS-VERIFIED, available: true })) ERR-INVALID)
              (ok true))
            (begin
              (asserts! (map-set providers provider-id (merge p { status: STATUS-SUSPENDED, available: false })) ERR-INVALID)
              (ok false)))))
    ERR-NOT-FOUND))

(define-public (schedule-session (provider-id uint) (scheduled uint))
  (let ((sid (var-get next-session-id)))
    (begin
      (asserts! (var-get platform-operational) ERR-INVALID)
      (asserts! (is-verified provider-id) ERR-INVALID)
      (asserts! (> scheduled stacks-block-height) ERR-INVALID)
      (asserts! (map-set sessions sid { session-id: sid, patient: tx-sender, provider-id: provider-id, scheduled: scheduled, state: SESSION-SCHEDULED }) ERR-INVALID)
      (var-set next-session-id (+ sid u1))
      (ok sid))))

(define-public (update-session (session-id uint) (new-state uint))
  (match (map-get? sessions session-id)
    s (begin
        (asserts! (is-valid-session-transition (get state s) new-state) ERR-INVALID-SESSION)
        (asserts! (map-set sessions session-id (merge s { state: new-state })) ERR-INVALID)
        (ok true))
    ERR-INVALID-SESSION))

(define-read-only (get-provider (provider-id uint)) (map-get? providers provider-id))
(define-read-only (get-session (session-id uint)) (map-get? sessions session-id))
