# Satellite Data IP Registry

A smart contract for registering, managing, and licensing intellectual property rights for satellite imagery and geospatial data on the Stacks blockchain.

## Overview

The Satellite Data IP Registry provides a decentralized solution for establishing and managing intellectual property rights over satellite imagery and geospatial data. Built on the Stacks blockchain using Clarity, this contract enables content creators, satellite operators, and data providers to register their work, transfer ownership, and grant licenses while maintaining an immutable record of provenance.

## Features

- **IP Registration**: Register satellite imagery and geospatial data with cryptographic proof of ownership
- **Ownership Management**: Transfer IP ownership with complete audit trail
- **License Management**: Grant and revoke time-bound licenses to third parties
- **Data Verification**: Hash-based verification prevents duplicate registrations
- **Metadata Storage**: Store essential metadata including capture date, coordinates, and resolution
- **Transfer History**: Complete on-chain history of all ownership transfers
- **License Validation**: Automated checking of license validity and expiration

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity 2
- **Epoch**: 2.5
- **Contract Name**: satellite-data
- **Version**: 1.0.0

### Data Structures

The contract maintains four primary data maps:

1. **satellite-ip-registry**: Core registry mapping registry-id to IP details
2. **hash-to-id**: Quick lookup mapping data-hash to registry-id
3. **ip-licenses**: License grants mapping (registry-id, licensee) to license terms
4. **transfer-history**: Complete ownership transfer history

### Error Codes

- `u100`: Owner-only operation attempted by non-owner
- `u101`: Registry entry not found
- `u102`: Unauthorized action
- `u103`: Data already exists in registry
- `u104`: Invalid data provided
- `u105`: Transfer operation failed
- `u106`: License has expired

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed
- [Stacks CLI](https://docs.stacks.co/docs/write-smart-contracts/cli-crash-course) (optional, for deployment)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd satellite-data
```

2. Navigate to the contract directory:
```bash
cd satellite-data_contract
```

3. Verify the contract setup:
```bash
clarinet check
```

4. Run tests (if available):
```bash
clarinet test
```

## Usage Examples

### Registering Satellite Data IP

Register a new satellite imagery IP with metadata:

```clarity
(contract-call? .satellite-data register-ip
    0x1234567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef  ;; data-hash
    "ipfs://QmXxXxXxXxXxXxXxXxXxXxXxXxXxXxXxXxXxXxXxXxXx"  ;; metadata-uri
    "optical-imagery"  ;; data-type
    u1704067200  ;; capture-date (Unix timestamp)
    "37.7749,-122.4194,50km"  ;; coordinates
    "10m"  ;; resolution
)
```

### Transferring IP Ownership

Transfer ownership of registered IP to a new owner:

```clarity
(contract-call? .satellite-data transfer-ip
    u1  ;; registry-id
    'ST2JHG361ZXG51QTKY2NQCVBPPRRE2KZB1HR05NNC  ;; new-owner principal
)
```

### Granting a License

Grant a time-bound license to use satellite data:

```clarity
(contract-call? .satellite-data grant-license
    u1  ;; registry-id
    'ST2JHG361ZXG51QTKY2NQCVBPPRRE2KZB1HR05NNC  ;; licensee
    "commercial"  ;; license-type
    u52560  ;; duration (in blocks, ~1 year)
)
```

### Querying IP Information

Get IP details by registry ID:

```clarity
(contract-call? .satellite-data get-ip-by-id u1)
```

Get IP details by data hash:

```clarity
(contract-call? .satellite-data get-ip-by-hash
    0x1234567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef
)
```

Check if a license is valid:

```clarity
(contract-call? .satellite-data is-license-valid
    u1  ;; registry-id
    'ST2JHG361ZXG51QTKY2NQCVBPPRRE2KZB1HR05NNC  ;; licensee
)
```

## Contract Functions Documentation

### Public Functions

#### `register-ip`
Registers new satellite data IP with comprehensive metadata.

**Parameters:**
- `data-hash` (buff 32): Cryptographic hash of the satellite data
- `metadata-uri` (string-ascii 256): URI pointing to detailed metadata
- `data-type` (string-ascii 64): Type of satellite data (e.g., "optical-imagery", "radar", "multispectral")
- `capture-date` (uint): Unix timestamp of data capture
- `coordinates` (string-ascii 128): Geographic coordinates and coverage area
- `resolution` (string-ascii 32): Spatial resolution (e.g., "10m", "30cm")

**Returns:** `(ok uint)` with the new registry-id, or error

**Errors:**
- `err-already-exists`: Data hash already registered

#### `transfer-ip`
Transfers IP ownership to a new principal.

**Parameters:**
- `registry-id` (uint): ID of the registered IP
- `new-owner` (principal): Address of the new owner

**Returns:** `(ok true)` on success, or error

**Errors:**
- `err-not-found`: Registry entry doesn't exist
- `err-unauthorized`: Caller is not the current owner

#### `grant-license`
Grants a time-bound license to use the satellite data.

**Parameters:**
- `registry-id` (uint): ID of the registered IP
- `licensee` (principal): Address receiving the license
- `license-type` (string-ascii 32): Type of license (e.g., "commercial", "research", "personal")
- `duration` (uint): License duration in blocks

**Returns:** `(ok true)` on success, or error

**Errors:**
- `err-not-found`: Registry entry doesn't exist
- `err-unauthorized`: Caller is not the IP owner

#### `revoke-license`
Revokes a previously granted license.

**Parameters:**
- `registry-id` (uint): ID of the registered IP
- `licensee` (principal): Address whose license is being revoked

**Returns:** `(ok true)` on success, or error

**Errors:**
- `err-not-found`: Registry entry or license doesn't exist
- `err-unauthorized`: Caller is not the IP owner

#### `deactivate-ip`
Deactivates an IP registry entry.

**Parameters:**
- `registry-id` (uint): ID of the registered IP

**Returns:** `(ok true)` on success, or error

**Errors:**
- `err-not-found`: Registry entry doesn't exist
- `err-unauthorized`: Caller is not the IP owner

#### `update-metadata-uri`
Updates the metadata URI for registered IP.

**Parameters:**
- `registry-id` (uint): ID of the registered IP
- `new-uri` (string-ascii 256): New metadata URI

**Returns:** `(ok true)` on success, or error

**Errors:**
- `err-not-found`: Registry entry doesn't exist
- `err-unauthorized`: Caller is not the IP owner

### Read-Only Functions

#### `get-ip-by-id`
Retrieves IP registry entry by ID.

**Parameters:**
- `registry-id` (uint): ID of the registered IP

**Returns:** Optional IP registry data

#### `get-ip-by-hash`
Retrieves IP registry entry by data hash.

**Parameters:**
- `data-hash` (buff 32): Hash of the satellite data

**Returns:** Optional IP registry data

#### `get-registry-count`
Returns the total number of registered IPs.

**Returns:** `(ok uint)` with the count

#### `get-license`
Retrieves license information for a specific licensee.

**Parameters:**
- `registry-id` (uint): ID of the registered IP
- `licensee` (principal): Address of the licensee

**Returns:** Optional license data

#### `is-license-valid`
Checks if a license is currently valid (active and not expired).

**Parameters:**
- `registry-id` (uint): ID of the registered IP
- `licensee` (principal): Address of the licensee

**Returns:** `(ok bool)` indicating validity

#### `get-transfer-history`
Retrieves a specific transfer history entry.

**Parameters:**
- `registry-id` (uint): ID of the registered IP
- `transfer-index` (uint): Index of the transfer

**Returns:** Optional transfer history data

#### `get-transfer-count`
Returns the number of times an IP has been transferred.

**Parameters:**
- `registry-id` (uint): ID of the registered IP

**Returns:** `(ok uint)` with the transfer count, or error

#### `is-owner`
Checks if a principal is the owner of an IP.

**Parameters:**
- `registry-id` (uint): ID of the registered IP
- `caller` (principal): Address to check

**Returns:** `(ok bool)` indicating ownership, or error

## Deployment Guide

### Deploy to Devnet

1. Start Clarinet console:
```bash
clarinet console
```

2. Deploy the contract:
```clarity
::deploy_contract satellite-data
```

### Deploy to Testnet

1. Update `settings/Testnet.toml` with your deployer account details

2. Deploy using Clarinet:
```bash
clarinet deployments generate --testnet
clarinet deployments apply -p deployments/testnet-plan.yaml
```

### Deploy to Mainnet

1. Update `settings/Mainnet.toml` with your deployer account details

2. Generate deployment plan:
```bash
clarinet deployments generate --mainnet
```

3. Review the deployment plan carefully

4. Deploy to mainnet:
```bash
clarinet deployments apply -p deployments/mainnet-plan.yaml
```

## Security Notes

### Access Control
- Only IP owners can transfer ownership, grant/revoke licenses, and update metadata
- All ownership changes are recorded in transfer history for auditability
- License validity is automatically checked against block height and active status

### Best Practices

1. **Data Hash Uniqueness**: Each data hash can only be registered once to prevent duplicate claims
2. **Metadata Storage**: Store large metadata off-chain (IPFS, Arweave) and reference via URI
3. **License Duration**: Choose appropriate block-based durations (1 block ≈ 10 minutes on Stacks)
4. **Transfer Verification**: Always verify transfer history before purchasing IP rights
5. **License Validation**: Check license validity before granting access to satellite data

### Known Limitations

- Maximum metadata URI length: 256 ASCII characters
- Maximum data type string: 64 ASCII characters
- Maximum coordinates string: 128 ASCII characters
- Maximum resolution string: 32 ASCII characters
- Maximum license type string: 32 ASCII characters

### Audit Status

This contract has not undergone a professional security audit. Use at your own risk, especially on mainnet. Consider getting an audit before deploying to production.

## License

Please refer to the LICENSE file in this repository for licensing information.

## Contributing

Contributions are welcome. Please open an issue or submit a pull request with any improvements or bug fixes.

## Support

For questions, issues, or feature requests, please open an issue on the repository's issue tracker.
