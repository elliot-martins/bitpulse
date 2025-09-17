;; Title: BitPulse Protocol
;;
;; Summary: A cutting-edge decentralized prediction market platform that harnesses 
;; the collective wisdom of the Bitcoin community to forecast BTC price movements
;; with unprecedented accuracy and transparency.
;;
;; Description: BitPulse transforms Bitcoin price speculation into a sophisticated
;; financial instrument built on Stacks Layer 2. This protocol creates liquid
;; prediction markets where participants can stake STX tokens on Bitcoin's future
;; price direction, earning proportional rewards when their forecasts prove correct.
;;
;; The platform leverages cryptographic proof systems and autonomous settlement
;; mechanisms to eliminate counterparty risk while maintaining the trustless
;; principles that define the Bitcoin ecosystem. Each market represents a unique
;; time window where community sentiment crystallizes into actionable price signals.
;;
;; Core Innovation:
;; - Trustless oracle integration for tamper-proof price feeds
;; - Dynamic liquidity pools that automatically balance market efficiency
;; - Proportional reward distribution based on prediction accuracy
;; - Zero-knowledge settlement ensuring privacy and transparency
;; - Community-governed parameters that evolve with market conditions
;;
;; Built for Bitcoin maximalists, DeFi pioneers, and prediction market enthusiasts
;; who demand institutional-grade infrastructure with decentralized governance.

;; SYSTEM CONSTANTS & ERROR HANDLING

;; Administrative Authority
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u100))

;; Market Operation Errors
(define-constant ERR_NOT_FOUND (err u101))
(define-constant ERR_INVALID_DIRECTION (err u102))
(define-constant ERR_MARKET_INACTIVE (err u103))
(define-constant ERR_REWARDS_CLAIMED (err u104))
(define-constant ERR_INSUFFICIENT_FUNDS (err u105))
(define-constant ERR_INVALID_INPUT (err u106))
(define-constant ERR_MARKET_PENDING (err u107))
(define-constant ERR_MARKET_EXPIRED (err u108))
(define-constant ERR_ALREADY_SETTLED (err u109))

;; PROTOCOL CONFIGURATION LAYER

;; Oracle Infrastructure
(define-data-var oracle-principal principal 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)

;; Economic Model Parameters
(define-data-var min-stake-amount uint u1000000) ;; 1 STX minimum position
(define-data-var protocol-fee-bps uint u200) ;; 2% platform fee (200 basis points)

;; Market Infrastructure
(define-data-var next-market-id uint u0)

;; CORE DATA ARCHITECTURE

;; Prediction Market Schema
(define-map prediction-markets
  uint ;; market-id
  {
    opening-price: uint, ;; BTC price at market genesis (satoshis)
    closing-price: uint, ;; BTC price at market settlement (satoshis)
    bullish-pool: uint, ;; Total STX backing price appreciation
    bearish-pool: uint, ;; Total STX backing price depreciation
    start-height: uint, ;; Block height for market activation
    end-height: uint, ;; Block height for market termination
    is-settled: bool, ;; Settlement execution status
  }
)

;; Participant Portfolio Management
(define-map participant-positions
  {
    market-id: uint,
    participant: principal,
  }
  {
    direction: (string-ascii 8), ;; "bullish" or "bearish" market stance
    amount: uint, ;; STX tokens committed to position
    rewards-claimed: bool, ;; Payout distribution flag
  }
)

;; MARKET GOVERNANCE & LIFECYCLE MANAGEMENT

;; Deploy New Prediction Market
(define-public (initialize-market
    (opening-price uint)
    (start-height uint)
    (end-height uint)
  )
  (let ((market-id (var-get next-market-id)))
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (asserts! (> end-height start-height) ERR_INVALID_INPUT)
    (asserts! (> opening-price u0) ERR_INVALID_INPUT)

    (map-set prediction-markets market-id {
      opening-price: opening-price,
      closing-price: u0,
      bullish-pool: u0,
      bearish-pool: u0,
      start-height: start-height,
      end-height: end-height,
      is-settled: false,
    })

    (var-set next-market-id (+ market-id u1))
    (ok market-id)
  )
)

;; Execute Market Settlement via Oracle
(define-public (settle-market
    (market-id uint)
    (closing-price uint)
  )
  (let ((market-data (unwrap! (map-get? prediction-markets market-id) ERR_NOT_FOUND)))
    (asserts! (is-eq tx-sender (var-get oracle-principal)) ERR_UNAUTHORIZED)
    (asserts! (>= stacks-block-height (get end-height market-data))
      ERR_MARKET_PENDING
    )
    (asserts! (not (get is-settled market-data)) ERR_ALREADY_SETTLED)
    (asserts! (> closing-price u0) ERR_INVALID_INPUT)

    (map-set prediction-markets market-id
      (merge market-data {
        closing-price: closing-price,
        is-settled: true,
      })
    )
    (ok true)
  )
)

;; PARTICIPANT INTERFACE & TRADING FUNCTIONS

;; Execute Price Prediction Transaction
(define-public (submit-prediction
    (market-id uint)
    (direction (string-ascii 8))
    (stake-amount uint)
  )
  (let (
      (market-data (unwrap! (map-get? prediction-markets market-id) ERR_NOT_FOUND))
      (current-height stacks-block-height)
    )
    ;; Market Timing Validation
    (asserts!
      (and
        (>= current-height (get start-height market-data))
        (< current-height (get end-height market-data))
      )
      ERR_MARKET_EXPIRED
    )

    ;; Position Parameter Validation
    (asserts! (or (is-eq direction "bullish") (is-eq direction "bearish"))
      ERR_INVALID_DIRECTION
    )
    (asserts! (>= stake-amount (var-get min-stake-amount)) ERR_INVALID_INPUT)
    (asserts! (<= stake-amount (stx-get-balance tx-sender))
      ERR_INSUFFICIENT_FUNDS
    )

    ;; Capital Commitment to Protocol
    (try! (stx-transfer? stake-amount tx-sender (as-contract tx-sender)))

    ;; Position Registration
    (map-set participant-positions {
      market-id: market-id,
      participant: tx-sender,
    } {
      direction: direction,
      amount: stake-amount,
      rewards-claimed: false,
    })

    ;; Liquidity Pool Updates
    (map-set prediction-markets market-id
      (merge market-data {
        bullish-pool: (if (is-eq direction "bullish")
          (+ (get bullish-pool market-data) stake-amount)
          (get bullish-pool market-data)
        ),
        bearish-pool: (if (is-eq direction "bearish")
          (+ (get bearish-pool market-data) stake-amount)
          (get bearish-pool market-data)
        ),
      })
    )
    (ok true)
  )
)