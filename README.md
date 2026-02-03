# Reentrancy Attack Example

Educational Solidity project demonstrating reentrancy vulnerabilities and attack vectors with Foundry testing framework.

## 📋 Overview

This project implements a practical demonstration of one of the most critical smart contract vulnerabilities: the reentrancy attack. It includes a vulnerable banking contract (`CryptoBank`) and an attack contract (`ReentrancyAttack`) that exploits this vulnerability, along with comprehensive tests to demonstrate both the attack and the mitigation strategy.

**Purpose:** Educational resource for understanding reentrancy vulnerabilities and secure smart contract development practices.

## ✨ Features

- ✅ Vulnerable smart contract implementation
- ✅ Attack vector demonstration
- ✅ Fixed implementation with security best practices
- ✅ Comprehensive test suite with Foundry
- ✅ Step-by-step attack scenario
- ✅ Balance tracking and event emission
- ✅ Gas-efficient implementation

## 🏗️ Smart Contract Details

### CryptoBank.sol

A banking contract that allows users to deposit and withdraw Ether. Contains both vulnerable and secure withdrawal implementations.

**State Variables:**
- `userBalance`: Mapping that tracks each user's balance in the bank

**Main Functions:**

```solidity
function deposit() public payable
```
Allows users to deposit Ether into their bank account. Updates balance and emits a `Deposit` event.

```solidity
function withdrawVulnerable() public
```
**⚠️ VULNERABLE FUNCTION:** Withdraws user's balance with a reentrancy vulnerability. The balance is updated AFTER the external call, allowing malicious contracts to re-enter and drain funds.

```solidity
function withdrawFixed() external
```
**✅ SECURE FUNCTION:** Safe withdrawal implementation following the Checks-Effects-Interactions pattern. Updates the balance BEFORE making the external call.

**Events:**

| Event | Parameters | Description |
|-------|-----------|-------------|
| `Deposit(address indexed user, uint256 amount)` | user, amount | Emitted when a user deposits funds |
| `Withdraw(address indexed user, uint256 amount)` | user, amount | Emitted when a user withdraws funds |

### ReentrancyAttack.sol

Malicious contract designed to exploit the reentrancy vulnerability in `CryptoBank`.

**State Variables:**
- `bank`: Address of the target CryptoBank contract
- `deployer`: Address of the attacker who deployed the contract

**Main Functions:**

```solidity
function depositBankVulnerable(bool _attack) external payable
```
Deposits Ether into the vulnerable bank and optionally triggers the attack. If `_attack` is true, initiates the withdrawal immediately after deposit.

```solidity
receive() external payable
```
Fallback function that triggers the reentrancy attack. Recursively calls `withdrawVulnerable()` while the bank still has funds (≥ 1 ether).

```solidity
function withdrawContract() external
```
Allows the deployer to withdraw all stolen funds from the attack contract.

## 📦 Installation & Setup

### Prerequisites

- [Foundry](https://book.getfoundry.sh/getting-started/installation) installed
- Git

### Installation Steps

1. **Clone the repository**
```bash
git clone <repository-url>
cd reentrancy-attack-example
```

2. **Install dependencies**
```bash
forge install
```

3. **Build the project**
```bash
forge build
```

## 🚀 Usage Guide

### Building the Project

Compile all smart contracts:
```bash
forge build
```

### Running Tests

Execute the complete test suite:
```bash
forge test
```

Run tests with detailed output:
```bash
forge test -vvv
```

Run specific test:
```bash
forge test --match-test testAttack -vvv
```

### Gas Reports

Generate gas usage report:
```bash
forge test --gas-report
```

### Local Development

Start a local Anvil node:
```bash
anvil
```

Deploy to local network (in another terminal):
```bash
forge script script/Deploy.s.sol --rpc-url http://localhost:8545 --broadcast
```

### Test Coverage

Check test coverage:
```bash
forge coverage
```

## ⚙️ Configuration

### Foundry Configuration

The `foundry.toml` file contains project settings:

```toml
[profile.default]
src = "src"
out = "out"
libs = ["lib"]
solc_version = "0.8.30"
```

### Customization

To modify the attack parameters, edit the test file:
- Change initial deposits in `depositUsers()` function
- Modify attack threshold in `receive()` function (currently 1 ether)
- Adjust user funds and test scenarios

## 🔍 Attack Mechanics

### How the Reentrancy Attack Works

1. **Initial Setup**: Multiple users deposit funds into CryptoBank (50 ETH total)
2. **Attack Initiation**: Attacker deposits 1 ETH through ReentrancyAttack contract
3. **Exploitation**: 
   - Attacker calls `depositBankVulnerable(true)` to deposit and trigger withdrawal
   - `withdrawVulnerable()` sends funds to the attack contract
   - Attack contract's `receive()` function is triggered
   - Before the balance is updated, `receive()` calls `withdrawVulnerable()` again
   - This loop continues until the bank is drained
4. **Profit**: Attacker withdraws all stolen funds (52 ETH from 1 ETH investment)

### The Vulnerability

```solidity
// ❌ VULNERABLE - Balance updated AFTER external call
(bool success, ) = msg.sender.call{value: _amountToWithdraw}("");
userBalance[msg.sender] = 0;  // Too late!
```

### The Fix

```solidity
// ✅ SECURE - Balance updated BEFORE external call
userBalance[msg.sender] = 0;  // Update state first
(bool success, ) = msg.sender.call{value: _amountToWithdraw}("");
```

## 🛠️ Technology Stack

- **Solidity**: 0.8.30
- **Foundry**: Smart contract development framework
  - **Forge**: Testing and deployment
  - **Anvil**: Local Ethereum node
- **Forge Standard Library**: Testing utilities and console logging

## 🔐 Security Considerations

### Reentrancy Prevention Patterns

1. **Checks-Effects-Interactions Pattern** (Used in `withdrawFixed()`)
   - Check conditions first
   - Update state variables
   - Interact with external contracts last

2. **ReentrancyGuard** (Alternative - not implemented here)
   - Use OpenZeppelin's ReentrancyGuard modifier
   - Prevents nested calls to protected functions

3. **Pull over Push Payments**
   - Let users withdraw funds instead of pushing them
   - Reduces attack surface

### Best Practices Demonstrated

- ✅ State changes before external calls
- ✅ Explicit balance checks
- ✅ Proper event emission
- ✅ Access control on sensitive functions
- ✅ Clear distinction between vulnerable and secure implementations

### ⚠️ Warning

**EDUCATIONAL PURPOSES ONLY**: This code intentionally contains vulnerabilities for learning purposes. **NEVER** deploy the vulnerable contract to production. Always use:
- Audited security patterns
- OpenZeppelin's battle-tested libraries
- Professional security audits before mainnet deployment
- Comprehensive test coverage including edge cases

## 📝 License

MIT

---

**Disclaimer**: This project is for educational purposes only. The vulnerable contract demonstrates real attack vectors. Use this knowledge responsibly and only for learning and testing in controlled environments.
