# Security Model / Модель безопасности

VontaqFS is designed around a narrow local boundary rather than arbitrary filesystem access.

## Application isolation

Pairing and storage are scoped to the application identity. An integration should use a stable `externalId`; unrelated applications do not share pairing credentials or application-owned spaces by default.

## Loopback runtime identity

The SDK does not trust any HTTP service merely because it answers on localhost. Connection discovery includes runtime identity verification and protocol checks before saved credentials are reused.

## Pairing credentials

The client-local `stateStore` holds SDK pairing state. VontaqFS stores credential verification material rather than exposing plaintext pairing secrets through diagnostics/backups.

A revoked pairing surfaces `AUTH_REVOKED` and invalidates active runtime access.

## No arbitrary OS paths

Normal SDK calls work with logical VontaqFS paths. Native filesystem interaction is mediated by user selection and opaque directory grant IDs.

Integrations should never build hidden APIs around absolute Windows/macOS paths to bypass the grant model.

## Opaque bytes

Binary/custom payloads can be marked `opaque`. VontaqFS preserves payload bytes; format metadata is presentation metadata and does not authorize parsing arbitrary content.

## Backup/security boundary

Portable storage backup intentionally excludes pairing credentials. Restoring user data must not silently restore application trust credentials.

## Recommendations for integrations

- keep `stateStore` private to the application;
- use stable application IDs;
- feature-detect optional capabilities;
- validate data before deserializing application-defined formats;
- use CAS/ETag options for concurrent state;
- use snapshots before destructive migrations;
- surface user-visible permission/revocation events rather than hiding them.
