
;; title: WeightedChoice
;; version: 1.0.0
;; summary: A stake-based voting system for cryptocurrency community decisions
;; description: This contract implements a weighted voting mechanism where voting power
;;              is proportional to the amount of tokens staked by participants.

;; traits
;;

;; token definitions
;;

;; constants
;;
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u100))
(define-constant ERR_PROPOSAL_NOT_FOUND (err u101))
(define-constant ERR_PROPOSAL_EXPIRED (err u102))
(define-constant ERR_PROPOSAL_NOT_ACTIVE (err u103))
(define-constant ERR_ALREADY_VOTED (err u104))
(define-constant ERR_INSUFFICIENT_STAKE (err u105))
(define-constant ERR_INVALID_PROPOSAL (err u106))
(define-constant ERR_PROPOSAL_ALREADY_EXECUTED (err u107))

(define-constant VOTING_PERIOD_BLOCKS u1440) ;; ~10 days at 10-minute blocks
(define-constant MIN_STAKE_TO_PROPOSE u1000000) ;; Minimum stake required to create proposal (1 STX)

;; data vars
;;
(define-data-var proposal-counter uint u0)
(define-data-var total-staked uint u0)

;; data maps
;;
;; User stakes: principal -> stake amount
(define-map user-stakes principal uint)

;; Proposals: proposal-id -> proposal data
(define-map proposals uint {
    proposer: principal,
    title: (string-ascii 200),
    description: (string-ascii 1000),
    start-block: uint,
    end-block: uint,
    votes-for: uint,
    votes-against: uint,
    executed: bool,
    proposal-type: (string-ascii 50)
})

;; User votes: (proposal-id, voter) -> vote data
(define-map votes {proposal-id: uint, voter: principal} {
    vote: bool, ;; true for yes, false for no
    weight: uint,
    block-height: uint
})

;; Proposal voters: (proposal-id, voter) -> bool (to check if already voted)
(define-map proposal-voters {proposal-id: uint, voter: principal} bool)

;; public functions
;;

;; Stake tokens to gain voting power
(define-public (stake-tokens (amount uint))
    (let ((current-stake (default-to u0 (map-get? user-stakes tx-sender))))
        (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
        (map-set user-stakes tx-sender (+ current-stake amount))
        (var-set total-staked (+ (var-get total-staked) amount))
        (ok amount)
    )
)

;; Unstake tokens (simple version - in production might want time locks)
(define-public (unstake-tokens (amount uint))
    (let ((current-stake (default-to u0 (map-get? user-stakes tx-sender))))
        (asserts! (>= current-stake amount) ERR_INSUFFICIENT_STAKE)
        (try! (as-contract (stx-transfer? amount tx-sender tx-sender)))
        (map-set user-stakes tx-sender (- current-stake amount))
        (var-set total-staked (- (var-get total-staked) amount))
        (ok amount)
    )
)

;; Create a new proposal
(define-public (create-proposal (title (string-ascii 200)) (description (string-ascii 1000)) (proposal-type (string-ascii 50)))
    (let (
        (proposer-stake (default-to u0 (map-get? user-stakes tx-sender)))
        (proposal-id (+ (var-get proposal-counter) u1))
        (start-block block-height)
        (end-block (+ block-height VOTING_PERIOD_BLOCKS))
    )
        (asserts! (>= proposer-stake MIN_STAKE_TO_PROPOSE) ERR_INSUFFICIENT_STAKE)
        (asserts! (> (len title) u0) ERR_INVALID_PROPOSAL)
        (asserts! (> (len description) u0) ERR_INVALID_PROPOSAL)

        (map-set proposals proposal-id {
            proposer: tx-sender,
            title: title,
            description: description,
            start-block: start-block,
            end-block: end-block,
            votes-for: u0,
            votes-against: u0,
            executed: false,
            proposal-type: proposal-type
        })

        (var-set proposal-counter proposal-id)
        (ok proposal-id)
    )
)

;; Vote on a proposal
(define-public (vote-on-proposal (proposal-id uint) (vote bool))
    (let (
        (proposal (unwrap! (map-get? proposals proposal-id) ERR_PROPOSAL_NOT_FOUND))
        (voter-stake (default-to u0 (map-get? user-stakes tx-sender)))
        (current-block block-height)
    )
        (asserts! (> voter-stake u0) ERR_INSUFFICIENT_STAKE)
        (asserts! (<= current-block (get end-block proposal)) ERR_PROPOSAL_EXPIRED)
        (asserts! (>= current-block (get start-block proposal)) ERR_PROPOSAL_NOT_ACTIVE)
        (asserts! (is-none (map-get? proposal-voters {proposal-id: proposal-id, voter: tx-sender})) ERR_ALREADY_VOTED)

        ;; Record the vote
        (map-set votes {proposal-id: proposal-id, voter: tx-sender} {
            vote: vote,
            weight: voter-stake,
            block-height: current-block
        })

        ;; Mark as voted
        (map-set proposal-voters {proposal-id: proposal-id, voter: tx-sender} true)

        ;; Update proposal vote counts
        (if vote
            (map-set proposals proposal-id
                (merge proposal {votes-for: (+ (get votes-for proposal) voter-stake)}))
            (map-set proposals proposal-id
                (merge proposal {votes-against: (+ (get votes-against proposal) voter-stake)}))
        )

        (ok true)
    )
)

;; Execute a proposal (placeholder - specific execution logic would depend on proposal type)
(define-public (execute-proposal (proposal-id uint))
    (let ((proposal (unwrap! (map-get? proposals proposal-id) ERR_PROPOSAL_NOT_FOUND)))
        (asserts! (> block-height (get end-block proposal)) ERR_PROPOSAL_NOT_ACTIVE)
        (asserts! (not (get executed proposal)) ERR_PROPOSAL_ALREADY_EXECUTED)
        (asserts! (> (get votes-for proposal) (get votes-against proposal)) ERR_UNAUTHORIZED)

        ;; Mark as executed
        (map-set proposals proposal-id (merge proposal {executed: true}))

        ;; Specific execution logic would go here based on proposal-type
        (ok true)
    )
)

;; read only functions
;;

;; Get user's current stake
(define-read-only (get-user-stake (user principal))
    (default-to u0 (map-get? user-stakes user))
)

;; Get proposal details
(define-read-only (get-proposal (proposal-id uint))
    (map-get? proposals proposal-id)
)

;; Get vote details for a specific voter and proposal
(define-read-only (get-vote (proposal-id uint) (voter principal))
    (map-get? votes {proposal-id: proposal-id, voter: voter})
)

;; Check if user has voted on a proposal
(define-read-only (has-voted (proposal-id uint) (voter principal))
    (is-some (map-get? proposal-voters {proposal-id: proposal-id, voter: voter}))
)

;; Get proposal result
(define-read-only (get-proposal-result (proposal-id uint))
    (match (map-get? proposals proposal-id)
        proposal (ok {
            proposal-id: proposal-id,
            votes-for: (get votes-for proposal),
            votes-against: (get votes-against proposal),
            total-votes: (+ (get votes-for proposal) (get votes-against proposal)),
            passed: (> (get votes-for proposal) (get votes-against proposal)),
            executed: (get executed proposal)
        })
        ERR_PROPOSAL_NOT_FOUND
    )
)

;; Get total staked amount
(define-read-only (get-total-staked)
    (var-get total-staked)
)

;; Get current proposal counter
(define-read-only (get-proposal-counter)
    (var-get proposal-counter)
)

;; Check if proposal is active (within voting period)
(define-read-only (is-proposal-active (proposal-id uint))
    (match (map-get? proposals proposal-id)
        proposal (and
            (>= block-height (get start-block proposal))
            (<= block-height (get end-block proposal)))
        false
    )
)

;; private functions
;;

;; Calculate voting power based on stake (currently 1:1, but could be modified)
(define-private (calculate-voting-power (stake uint))
    stake
)
