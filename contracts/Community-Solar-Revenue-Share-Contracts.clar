(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-insufficient-balance (err u102))
(define-constant err-insufficient-shares (err u103))
(define-constant err-zero-amount (err u104))
(define-constant err-project-not-active (err u105))
(define-constant err-already-distributed (err u106))

(define-constant err-cannot-transfer-to-self (err u107))
(define-constant err-invalid-recipient (err u108))

(define-constant vesting-3-months u4320)
(define-constant vesting-6-months u8640)
(define-constant vesting-12-months u17280)
(define-constant multiplier-3-months u110)
(define-constant multiplier-6-months u125)
(define-constant multiplier-12-months u150)
(define-constant err-vesting-active (err u109))
(define-constant err-vesting-not-complete (err u110))
(define-constant err-invalid-vesting-period (err u111))

(define-data-var transfer-count uint u0)

(define-data-var total-shares uint u0)
(define-data-var share-price uint u1000000)
(define-data-var project-active bool true)
(define-data-var total-revenue uint u0)
(define-data-var last-distribution-block uint u0)

(define-map shareholders principal uint)
(define-map revenue-records uint {amount: uint, block-height: uint, distributed: bool})
(define-map shareholder-claims principal uint)

(define-read-only (get-share-price)
  (var-get share-price))

(define-read-only (get-total-shares)
  (var-get total-shares))

(define-read-only (get-shareholder-balance (shareholder principal))
  (default-to u0 (map-get? shareholders shareholder)))

(define-read-only (get-project-status)
  (var-get project-active))

(define-read-only (get-total-revenue)
  (var-get total-revenue))

(define-read-only (get-revenue-record (record-id uint))
  (map-get? revenue-records record-id))

(define-read-only (get-claimable-amount (shareholder principal))
  (let ((shares (get-shareholder-balance shareholder))
        (total-shares-supply (var-get total-shares))
        (total-rev (var-get total-revenue))
        (already-claimed (default-to u0 (map-get? shareholder-claims shareholder))))
    (if (is-eq total-shares-supply u0)
        u0
        (- (/ (* shares total-rev) total-shares-supply) already-claimed))))

(define-public (buy-shares (num-shares uint))
  (let ((total-cost (* num-shares (var-get share-price)))
        (current-shares (get-shareholder-balance tx-sender)))
    (asserts! (var-get project-active) err-project-not-active)
    (asserts! (> num-shares u0) err-zero-amount)
    (try! (stx-transfer? total-cost tx-sender contract-owner))
    (map-set shareholders tx-sender (+ current-shares num-shares))
    (var-set total-shares (+ (var-get total-shares) num-shares))
    (ok num-shares)))

(define-public (sell-shares (num-shares uint))
  (let ((current-shares (get-shareholder-balance tx-sender))
        (refund-amount (* num-shares (var-get share-price))))
    (asserts! (var-get project-active) err-project-not-active)
    (asserts! (>= current-shares num-shares) err-insufficient-shares)
    (asserts! (> num-shares u0) err-zero-amount)
    (try! (as-contract (stx-transfer? refund-amount tx-sender contract-owner)))
    (map-set shareholders tx-sender (- current-shares num-shares))
    (var-set total-shares (- (var-get total-shares) num-shares))
    (ok num-shares)))

(define-public (add-revenue (amount uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (> amount u0) err-zero-amount)
    (let ((record-id (var-get total-revenue)))
      (map-set revenue-records record-id 
        {amount: amount, 
         block-height: stacks-block-height, 
         distributed: false})
      (var-set total-revenue (+ (var-get total-revenue) amount))
      (ok record-id))))

(define-public (claim-revenue)
  (let ((claimable (get-claimable-amount tx-sender)))
    (asserts! (> claimable u0) err-zero-amount)
    (asserts! (var-get project-active) err-project-not-active)
    (try! (as-contract (stx-transfer? claimable tx-sender contract-owner)))
    (map-set shareholder-claims tx-sender 
      (+ (default-to u0 (map-get? shareholder-claims tx-sender)) claimable))
    (ok claimable)))

(define-public (set-share-price (new-price uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (> new-price u0) err-zero-amount)
    (var-set share-price new-price)
    (ok new-price)))

(define-public (toggle-project-status)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set project-active (not (var-get project-active)))
    (ok (var-get project-active))))

(define-public (distribute-revenue-batch (shareholders-list (list 50 principal)))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (var-get project-active) err-project-not-active)
    (fold distribute-to-shareholder shareholders-list (ok true))))

(define-private (distribute-to-shareholder (shareholder principal) (prev-result (response bool uint)))
  (match prev-result
    prev-success (let ((claimable (get-claimable-amount shareholder)))
              (if (> claimable u0)
                   (match (as-contract (stx-transfer? claimable tx-sender shareholder))
                     transfer-success (begin
                                        (map-set shareholder-claims shareholder 
                                          (+ (default-to u0 (map-get? shareholder-claims shareholder)) claimable))
                                        (ok true))
                     transfer-error (ok true))
              (ok true)))
    error-result (err error-result)))

(define-read-only (get-contract-balance)
  (stx-get-balance (as-contract tx-sender)))

(define-read-only (get-shareholder-info (shareholder principal))
  {shares: (get-shareholder-balance shareholder),
   claimable: (get-claimable-amount shareholder),
   claimed: (default-to u0 (map-get? shareholder-claims shareholder))})

(define-public (emergency-withdraw)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (let ((contract-balance (stx-get-balance (as-contract tx-sender))))
      (try! (as-contract (stx-transfer? contract-balance tx-sender contract-owner)))
      (ok contract-balance))))

(define-read-only (get-project-stats)
  {total-shares: (var-get total-shares),
   share-price: (var-get share-price),
   total-revenue: (var-get total-revenue),
   active: (var-get project-active),
   contract-balance: (stx-get-balance (as-contract tx-sender))})


(define-map transfer-history 
  uint 
  {
    from: principal,
    to: principal,
    amount: uint,
    block-height: uint,
    timestamp: uint
  })

(define-map shareholder-transfer-count principal uint)

(define-read-only (get-transfer-history (transfer-id uint))
  (map-get? transfer-history transfer-id))

(define-read-only (get-total-transfers)
  (var-get transfer-count))

(define-read-only (get-shareholder-transfer-count (shareholder principal))
  (default-to u0 (map-get? shareholder-transfer-count shareholder)))

(define-public (transfer-shares (recipient principal) (num-shares uint))
  (let ((sender-balance (get-shareholder-balance tx-sender))
        (recipient-balance (get-shareholder-balance recipient))
        (current-transfer-id (var-get transfer-count)))
    (asserts! (var-get project-active) err-project-not-active)
    (asserts! (> num-shares u0) err-zero-amount)
    (asserts! (>= sender-balance num-shares) err-insufficient-shares)
    (asserts! (not (is-eq tx-sender recipient)) err-cannot-transfer-to-self)
    (asserts! (not (is-eq recipient contract-owner)) err-invalid-recipient)
    (map-set shareholders tx-sender (- sender-balance num-shares))
    (map-set shareholders recipient (+ recipient-balance num-shares))
    (map-set transfer-history current-transfer-id
      {
        from: tx-sender,
        to: recipient,
        amount: num-shares,
        block-height: stacks-block-height,
        timestamp: stacks-block-height
      })
    (map-set shareholder-transfer-count tx-sender 
      (+ (get-shareholder-transfer-count tx-sender) u1))
    (var-set transfer-count (+ current-transfer-id u1))
    (ok num-shares)))


(define-map vesting-positions 
  principal 
  {shares: uint, unlock-height: uint, multiplier: uint})

(define-read-only (get-vesting-position (shareholder principal))
  (map-get? vesting-positions shareholder))

(define-read-only (is-vesting-complete (shareholder principal))
  (match (map-get? vesting-positions shareholder)
    position (>= stacks-block-height (get unlock-height position))
    true))

(define-read-only (get-boosted-claimable (shareholder principal))
  (let ((base-claimable (get-claimable-amount shareholder)))
    (match (map-get? vesting-positions shareholder)
      position (/ (* base-claimable (get multiplier position)) u100)
      base-claimable)))

(define-public (vest-shares (num-shares uint) (period uint))
  (let ((current-balance (get-shareholder-balance tx-sender))
        (unlock-height (+ stacks-block-height 
          (if (is-eq period u3) vesting-3-months
          (if (is-eq period u6) vesting-6-months
          (if (is-eq period u12) vesting-12-months u0)))))
        (multiplier (if (is-eq period u3) multiplier-3-months
                    (if (is-eq period u6) multiplier-6-months
                    (if (is-eq period u12) multiplier-12-months u0)))))
    (asserts! (>= current-balance num-shares) err-insufficient-shares)
    (asserts! (> num-shares u0) err-zero-amount)
    (asserts! (> unlock-height stacks-block-height) err-invalid-vesting-period)
    (asserts! (is-none (map-get? vesting-positions tx-sender)) err-vesting-active)
    (map-set shareholders tx-sender (- current-balance num-shares))
    (map-set vesting-positions tx-sender 
      {shares: num-shares, unlock-height: unlock-height, multiplier: multiplier})
    (ok {shares: num-shares, unlock-height: unlock-height, multiplier: multiplier})))

(define-public (unlock-vested-shares)
  (match (map-get? vesting-positions tx-sender)
    position (let ((current-balance (get-shareholder-balance tx-sender))
                   (vested-shares (get shares position)))
              (asserts! (>= stacks-block-height (get unlock-height position)) 
                err-vesting-not-complete)
              (map-delete vesting-positions tx-sender)
              (map-set shareholders tx-sender (+ current-balance vested-shares))
              (ok vested-shares))
    err-not-found))

(define-public (claim-boosted-revenue)
  (let ((boosted-amount (get-boosted-claimable tx-sender)))
    (asserts! (> boosted-amount u0) err-zero-amount)
    (asserts! (var-get project-active) err-project-not-active)
    (asserts! (is-some (map-get? vesting-positions tx-sender)) err-not-found)
    (try! (as-contract (stx-transfer? boosted-amount tx-sender contract-owner)))
    (map-set shareholder-claims tx-sender 
      (+ (default-to u0 (map-get? shareholder-claims tx-sender)) boosted-amount))
    (ok boosted-amount)))