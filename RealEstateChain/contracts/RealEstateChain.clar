;; RealEstateChain - Tokenized Real Estate Investment Platform
;; Fractional ownership, rental income distribution, and property management

(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-insufficient-shares (err u103))
(define-constant err-invalid-amount (err u104))
(define-constant err-property-inactive (err u105))
(define-constant err-already-verified (err u106))
(define-constant err-insufficient-payment (err u107))
(define-constant err-not-shareholder (err u108))

(define-data-var next-property-id uint u1)
(define-data-var next-transaction-id uint u1)
(define-data-var total-properties uint u0)
(define-data-var total-rental-income uint u0)
(define-data-var total-transactions uint u0)
(define-data-var platform-fee-percentage uint u2)

(define-map properties
  uint
  {
    owner: principal,
    address-location: (string-ascii 256),
    total-shares: uint,
    share-price: uint,
    available-shares: uint,
    property-value: uint,
    rental-income-per-month: uint,
    total-income-collected: uint,
    active: bool,
    verified: bool,
    created-at: uint
  }
)

(define-map share-holdings
  {property-id: uint, holder: principal}
  uint
)

(define-map rental-distributions
  {property-id: uint, holder: principal}
  {
    total-received: uint,
    last-claim-block: uint,
    pending-amount: uint
  }
)

(define-map share-transactions
  uint
  {
    property-id: uint,
    seller: principal,
    buyer: principal,
    shares: uint,
    price-per-share: uint,
    timestamp: uint
  }
)

(define-map property-managers
  uint
  {
    manager: principal,
    commission-rate: uint,
    properties-managed: uint
  }
)

(define-map shareholder-votes
  {property-id: uint, voter: principal, proposal-id: uint}
  {
    vote: bool,
    voting-power: uint,
    voted-at: uint
  }
)

(define-public (list-property
    (address-location (string-ascii 256))
    (total-shares uint)
    (share-price uint)
    (property-value uint)
    (rental-income uint))
  (let ((property-id (var-get next-property-id)))
    (asserts! (> total-shares u0) err-invalid-amount)
    (asserts! (> share-price u0) err-invalid-amount)

    (map-set properties property-id {
      owner: tx-sender,
      address-location: address-location,
      total-shares: total-shares,
      share-price: share-price,
      available-shares: total-shares,
      property-value: property-value,
      rental-income-per-month: rental-income,
      total-income-collected: u0,
      active: true,
      verified: false,
      created-at: block-height
    })

    (var-set next-property-id (+ property-id u1))
    (var-set total-properties (+ (var-get total-properties) u1))

    (print {event: "property-listed", property-id: property-id})
    (ok property-id)
  )
)

(define-public (buy-shares (property-id uint) (share-count uint))
  (let (
    (property (unwrap! (map-get? properties property-id) err-not-found))
    (current-shares (default-to u0 (map-get? share-holdings {property-id: property-id, holder: tx-sender})))
  )
    (asserts! (get active property) err-property-inactive)
    (asserts! (<= share-count (get available-shares property)) err-insufficient-shares)

    (map-set share-holdings {property-id: property-id, holder: tx-sender}
      (+ current-shares share-count))

    (map-set properties property-id
      (merge property {
        available-shares: (- (get available-shares property) share-count)
      }))

    (print {event: "shares-purchased", property-id: property-id, shares: share-count, buyer: tx-sender})
    (ok true)
  )
)

(define-public (distribute-rental-income (property-id uint) (amount uint))
  (let ((property (unwrap! (map-get? properties property-id) err-not-found)))
    (asserts! (is-eq tx-sender (get owner property)) err-unauthorized)

    (map-set properties property-id
      (merge property {
        total-income-collected: (+ (get total-income-collected property) amount)
      }))

    (var-set total-rental-income (+ (var-get total-rental-income) amount))

    (print {event: "rental-distributed", property-id: property-id, amount: amount})
    (ok true)
  )
)

(define-public (claim-rental-income (property-id uint))
  (let (
    (shares-held (default-to u0 (map-get? share-holdings {property-id: property-id, holder: tx-sender})))
    (distribution (default-to {total-received: u0, last-claim-block: u0, pending-amount: u0}
      (map-get? rental-distributions {property-id: property-id, holder: tx-sender})))
  )
    (asserts! (> shares-held u0) err-insufficient-shares)

    (map-set rental-distributions {property-id: property-id, holder: tx-sender}
      (merge distribution {
        last-claim-block: block-height,
        pending-amount: u0
      }))

    (print {event: "rental-claimed", property-id: property-id, holder: tx-sender})
    (ok true)
  )
)

(define-read-only (get-property (property-id uint))
  (map-get? properties property-id)
)

(define-read-only (get-shares (property-id uint) (holder principal))
  (ok (default-to u0 (map-get? share-holdings {property-id: property-id, holder: holder})))
)

(define-read-only (get-platform-stats)
  (ok {
    total-properties: (var-get total-properties),
    total-income: (var-get total-rental-income),
    total-transactions: (var-get total-transactions)
  })
)

(define-public (transfer-shares (property-id uint) (recipient principal) (share-count uint) (price-per-share uint))
  (let (
    (property (unwrap! (map-get? properties property-id) err-not-found))
    (sender-shares (default-to u0 (map-get? share-holdings {property-id: property-id, holder: tx-sender})))
    (recipient-shares (default-to u0 (map-get? share-holdings {property-id: property-id, holder: recipient})))
    (transaction-id (var-get next-transaction-id))
  )
    (asserts! (get active property) err-property-inactive)
    (asserts! (>= sender-shares share-count) err-insufficient-shares)
    (asserts! (> share-count u0) err-invalid-amount)

    (map-set share-holdings {property-id: property-id, holder: tx-sender}
      (- sender-shares share-count))

    (map-set share-holdings {property-id: property-id, holder: recipient}
      (+ recipient-shares share-count))

    (map-set share-transactions transaction-id {
      property-id: property-id,
      seller: tx-sender,
      buyer: recipient,
      shares: share-count,
      price-per-share: price-per-share,
      timestamp: block-height
    })

    (var-set next-transaction-id (+ transaction-id u1))
    (var-set total-transactions (+ (var-get total-transactions) u1))

    (print {event: "shares-transferred", property-id: property-id, from: tx-sender, to: recipient, shares: share-count})
    (ok transaction-id)
  )
)

(define-public (verify-property (property-id uint))
  (let ((property (unwrap! (map-get? properties property-id) err-not-found)))
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (not (get verified property)) err-already-verified)

    (map-set properties property-id (merge property {verified: true}))

    (print {event: "property-verified", property-id: property-id})
    (ok true)
  )
)

(define-public (update-property-status (property-id uint) (active bool))
  (let ((property (unwrap! (map-get? properties property-id) err-not-found)))
    (asserts! (is-eq tx-sender (get owner property)) err-unauthorized)

    (map-set properties property-id (merge property {active: active}))

    (print {event: "property-status-updated", property-id: property-id, active: active})
    (ok true)
  )
)

(define-public (update-share-price (property-id uint) (new-price uint))
  (let ((property (unwrap! (map-get? properties property-id) err-not-found)))
    (asserts! (is-eq tx-sender (get owner property)) err-unauthorized)
    (asserts! (> new-price u0) err-invalid-amount)

    (map-set properties property-id (merge property {share-price: new-price}))

    (print {event: "share-price-updated", property-id: property-id, new-price: new-price})
    (ok true)
  )
)

(define-public (calculate-rental-share (property-id uint) (holder principal))
  (let (
    (property (unwrap! (map-get? properties property-id) err-not-found))
    (shares-held (default-to u0 (map-get? share-holdings {property-id: property-id, holder: holder})))
    (total-shares (get total-shares property))
    (total-income (get total-income-collected property))
  )
    (if (is-eq total-shares u0)
      (ok u0)
      (ok (/ (* total-income shares-held) total-shares))
    )
  )
)

(define-read-only (get-transaction (transaction-id uint))
  (map-get? share-transactions transaction-id)
)

(define-read-only (get-shareholder-info (property-id uint) (holder principal))
  (ok {
    shares: (default-to u0 (map-get? share-holdings {property-id: property-id, holder: holder})),
    distribution: (map-get? rental-distributions {property-id: property-id, holder: holder})
  })
)

(define-read-only (calculate-platform-fee (amount uint))
  (ok (/ (* amount (var-get platform-fee-percentage)) u100))
)
