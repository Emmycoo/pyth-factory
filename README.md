# Pyth Factory

A decentralized oracle registry and data provider management system built on the Stacks blockchain.

## Overview

Pyth Factory creates a robust, secure platform for oracle data providers to register, manage, and configure their data services. By leveraging blockchain technology, the system ensures transparent, auditable, and controlled data provider interactions across various financial and market data types.

### Key Features

- Secure oracle provider registration
- Flexible data type configuration
- Comprehensive access logging
- Granular data type management
- Immutable provider audit trail

## Architecture

The Pyth Factory system is built around a core smart contract that manages:
- Data provider registration
- Data type configuration
- Provider access control
- Audit logging
- Configuration tracking

```mermaid
graph TD
    A[Data Provider] --> B[Oracle Registry Contract]
    C[Financial Protocols] --> B
    D[Decentralized Applications] --> B
    B --> E[Provider Registry]
    B --> F[Data Type Configuration]
    B --> G[Access Logs]
```

## Contract Documentation

### Oracle Registry Contract

The main contract (`oracle-registry.clar`) handles core functionality for oracle provider management.

#### Supported Data Types
- Price Feeds
- Volatility Metrics
- Liquidity Indicators
- Trading Volume
- Derivative Pricing

#### Key Components

1. **Provider Management**
   - Provider registration
   - Data type configuration
   - Access tracking
   
2. **Configuration Control**
   - Secure data type registration
   - Configuration hash tracking
   - Type management

3. **Audit System**
   - Comprehensive action logging
   - Immutable provider interaction history

## Getting Started

### Prerequisites
- Clarinet
- Stacks wallet
- Access to the Stacks blockchain

### Basic Usage

1. **Register as a Provider**
```clarity
(contract-call? .oracle-registry register-provider "financial-data")
```

2. **Register a Data Type**
```clarity
(contract-call? .oracle-registry register-data-type 
    "price" 
    "config-hash-abc123")
```

3. **Update Data Type Configuration**
```clarity
(contract-call? .oracle-registry update-data-type-configuration 
    "price" 
    "new-config-hash-def456")
```

## Function Reference

### Public Functions

#### Provider Management
```clarity
(define-public (register-provider (provider-type (string-ascii 64))))
(define-public (register-data-type 
    (data-type (string-ascii 64)) 
    (configuration-hash (string-ascii 128))))
(define-public (update-data-type-configuration 
    (data-type (string-ascii 64)) 
    (new-configuration-hash (string-ascii 128))))
(define-public (remove-data-type (data-type (string-ascii 64))))
```

### Read-Only Functions
```clarity
(define-read-only (check-provider-registration (provider principal)))
(define-read-only (get-provider-details (provider principal)))
(define-read-only (check-provider-data-type 
    (provider principal) 
    (data-type (string-ascii 64))))
```

## Development

### Testing
1. Clone the repository
2. Install Clarinet
3. Run tests:
```bash
clarinet test
```

### Local Development
1. Start Clarinet console:
```bash
clarinet console
```
2. Deploy contracts:
```clarity
(contract-call? .oracle-registry register-provider "data-provider")
```

## Security Considerations

### Data Integrity
- Configuration hashes ensure data type integrity
- Immutable logging of all provider actions
- Strict access controls for provider management

### Best Practices
- Use unique, secure configuration hashes
- Regularly update and rotate data type configurations
- Monitor provider registration and modification logs
- Implement additional off-chain verification mechanisms