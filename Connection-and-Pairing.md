# Connection and Pairing / Подключение и pairing

## `VontaqFS.connect()`

```ts
const client = await VontaqFS.connect({
  application,
  stateStore,
  onPairingRequired,
});
```

Required fields:

- `application: ClientIdentity`
- `stateStore: ClientStateStore`

Optional fields:

- `developmentEndpoint` — development/test-only endpoint override;
- `transport` — custom `VontaqFSTransport`;
- `pairingPollIntervalMs`;
- `pairingTimeoutMs`;
- `requestTimeoutMs`;
- `retryCount`;
- `materializationLimitBytes`;
- `onPairingRequired`.

Published integrations should use official discovery rather than `developmentEndpoint`.

## Client identity

```ts
interface ClientIdentity {
  kind: 'figma-plugin' | 'figma-widget' | 'other-supported-client';
  externalId: string;
  displayName: string;
}
```

`externalId` must be stable for the same application. Changing it creates a different VontaqFS application identity and therefore a different pairing/data boundary.

## Pairing lifecycle

On first connection:

1. SDK discovers compatible official runtime candidates.
2. SDK verifies runtime identity.
3. Runtime creates a pairing request.
4. `onPairingRequired` receives `{ pairingId, expiresAtMs, application }`.
5. User approves or denies in VontaqFS Desktop.
6. SDK persists the approved pairing credential in `stateStore`.
7. SDK creates short-lived runtime sessions automatically.

If a pairing is revoked, the SDK exposes `AUTH_REVOKED`; integrations should ask the user to approve again instead of silently deleting trust state or repeatedly retrying.

## Runtime discovery

Official endpoints are exported as `VONTAQ_FS_ENDPOINTS` and currently correspond to loopback ports `47833` through `47836`. The SDK handles deterministic fallback and identity verification; clients should not implement their own port scan.

## Status and capabilities

```ts
const status = await client.status();
const capabilities = await client.capabilities();
```

`RuntimeStatus` includes runtime version, protocol range, storage format version, status, and raw capability IDs.

## Custom transport

Environments that cannot use global `fetch()` may provide `VontaqFSTransport`:

```ts
interface VontaqFSTransport {
  request(request: VontaqFSHttpRequest): Promise<VontaqFSHttpResponse>;
}
```

The transport must preserve request method, URL, headers, body, timeout semantics, and binary/text response behavior. Use the default `FetchTransport` unless the host environment requires an adapter.
