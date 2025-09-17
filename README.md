# BitPulse Protocol

## Overview

BitPulse is a decentralized prediction market platform built on Stacks Layer 2 that allows users to forecast Bitcoin (BTC) price movements with unmatched accuracy, leveraging the collective intelligence of the Bitcoin community. Through this protocol, participants can stake STX tokens on Bitcoin's future price direction, earning proportional rewards when their predictions are correct.

BitPulse is designed to provide a trustless, transparent, and decentralized mechanism for market participants to predict Bitcoin price trends, using sophisticated cryptographic proof systems and automatic settlement mechanisms. Each prediction market is time-bound, allowing the community to express their sentiment on Bitcoin's price movement during a specific period.

### Key Features

* **Decentralized Prediction Markets**: Users stake STX tokens on Bitcoin price direction predictions.
* **Trustless Oracle Integration**: Ensures tamper-proof and reliable price data.
* **Dynamic Liquidity Pools**: Automatically balances market efficiency.
* **Zero-Knowledge Settlement**: Protects user privacy while ensuring transparency.
* **Community Governance**: Market parameters evolve based on community participation and consensus.

### Target Audience

* **Bitcoin Maximalists**
* **DeFi Enthusiasts**
* **Prediction Market Participants**
* **Financial Institutions Seeking Decentralized Infrastructure**

## System Overview

BitPulse is composed of several key components, each designed to deliver seamless, decentralized prediction markets on Stacks:

1. **Prediction Market Infrastructure**: Each market is defined by a unique time window, with participants able to forecast Bitcoin price direction (Bullish/Bearish) during this window.
2. **Oracle Integration**: A trusted oracle provides reliable price data to settle the market at the end of its lifecycle.
3. **Liquidity Pools**: Participants can stake STX tokens in bullish or bearish pools. The market settles at the end of the prediction window, and the rewards are distributed proportionally.
4. **Zero-Knowledge Settlement**: Ensures that participants' privacy is respected, and rewards are distributed transparently.

## Contract Architecture

### 1. **Market Management**

* **initialize-market**: Deploys a new market, setting the opening price, start height, and end height.
* **settle-market**: Settles the market using the oracle price feed when the market's end height is reached.
* **update-min-stake**: Allows the admin to change the minimum stake amount required for participation.
* **update-protocol-fee**: Allows the admin to modify the protocol fee, up to a maximum of 10%.

### 2. **Participant Interaction**

* **submit-prediction**: Participants submit their prediction (Bullish or Bearish) and commit a stake (in STX tokens).
* **claim-rewards**: Allows users to claim rewards based on the market settlement and their prediction accuracy.

### 3. **Governance & Administration**

* **update-oracle**: The contract owner can update the oracle used for price feeds.
* **withdraw-protocol-fees**: The contract owner can withdraw accumulated protocol fees.
* **get-protocol-config**: Provides information about the protocol’s current configuration, such as oracle principal and fee percentage.

### 4. **Data Queries**

* **get-market-info**: Retrieves the details of a specific market (opening/closing price, pools, etc.).
* **get-user-position**: Retrieves a participant’s position in a specific market (direction, amount staked, etc.).
* **get-contract-balance**: Returns the balance of STX tokens held by the contract.

## Data Flow

### Market Lifecycle

1. **Market Initialization**: An administrator (Contract Owner) creates a market by specifying the opening price, start height, and end height. This process stores the market's data in the `prediction-markets` map.
2. **Prediction Submission**: Participants submit their predictions for the market (either Bullish or Bearish) along with their stake. The staked amount is transferred to the contract, and the market’s liquidity pools (`bullish-pool` and `bearish-pool`) are updated.
3. **Market Settlement**: At the market's end height, the oracle provides the closing Bitcoin price, and the market is settled. Based on the final price, the protocol identifies the winning direction and calculates the reward distribution.
4. **Reward Claiming**: After settlement, participants can claim their rewards if they predicted correctly. Rewards are distributed proportionally from the respective liquidity pool (Bullish or Bearish).

### Protocol Revenue Model

* **Protocol Fee**: A small fee (up to 10%) is deducted from the winnings, which goes to the protocol owner. This fee is configurable by the contract owner.
* **Reward Distribution**: After deducting the protocol fee, the rewards are distributed to the winning participants in proportion to their stake in the winning pool.

### Data Structures

* **Prediction Markets (`prediction-markets`)**: Stores the data for each market, including the opening/closing price, liquidity pools, and settlement status.
* **Participant Positions (`participant-positions`)**: Stores the details of each participant’s position in a market, including the direction, staked amount, and reward claim status.

### Error Handling

* Unauthorized access to sensitive functions such as market initialization and settlement is prevented.
* Strict validation checks ensure that market parameters are valid and that user actions (like submitting predictions or claiming rewards) occur only within appropriate time frames.
* Errors such as insufficient funds, market inactivity, or invalid direction are managed with specific error codes to maintain smooth contract execution.

## Deployment & Usage

To deploy and interact with BitPulse, follow these steps:

1. **Deploy the Contract**: Upload the Clarity smart contract to the Stacks blockchain.
2. **Initialize Market**: As the Contract Owner, create a new prediction market using the `initialize-market` function.
3. **Participate in Prediction Markets**: Users submit predictions and stakes using the `submit-prediction` function.
4. **Market Settlement**: The Oracle settles the market based on the actual Bitcoin price at the end of the market period.
5. **Claim Rewards**: Eligible participants can claim their rewards after the market is settled using the `claim-rewards` function.

## Security Considerations

* **Oracle Security**: The contract relies on a trusted oracle for price data. This ensures that market settlements are based on reliable, tamper-proof price feeds.
* **Zero-Knowledge Settlement**: This ensures that participant privacy is maintained, even while ensuring transparency and fairness in reward distribution.
* **Access Control**: Only the Contract Owner can update critical parameters such as the oracle principal and the protocol fee.

## Conclusion

BitPulse offers a robust, decentralized framework for Bitcoin price prediction markets, utilizing the power of community intelligence, trustless mechanisms, and a secure economic model. With its innovative approach to liquidity management, zero-knowledge settlement, and decentralized governance, BitPulse is a valuable addition to the Bitcoin and DeFi ecosystems.
