# Connection and Pairing / Подключение и pairing

## EN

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

## Explicit pairing recovery

```ts
import { resetPairingState } from '@vontaq/fs';

await resetPairingState(stateStore);
const client = await VontaqFS.connect({ application, stateStore, onPairingRequired });
```

`resetPairingState(stateStore)` removes only the SDK-owned saved pairing credential. It preserves the client instance identity, application identity, spaces, grants, and application data. The next normal `connect()` follows the standard pairing approval flow.

Do not call this automatically after a generic connection error. Pairing reset is an explicit user recovery action.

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

---

## RU

## `VontaqFS.connect()`

```ts
const client = await VontaqFS.connect({
  application,
  stateStore,
  onPairingRequired,
});
```

Обязательные поля:

- `application: ClientIdentity`
- `stateStore: ClientStateStore`

Необязательные поля:

- `developmentEndpoint` — override endpoint только для development/test;
- `transport` — пользовательский `VontaqFSTransport`;
- `pairingPollIntervalMs`;
- `pairingTimeoutMs`;
- `requestTimeoutMs`;
- `retryCount`;
- `materializationLimitBytes`;
- `onPairingRequired`.

Опубликованные интеграции должны использовать официальный discovery, а не `developmentEndpoint`.

## Identity клиента

```ts
interface ClientIdentity {
  kind: 'figma-plugin' | 'figma-widget' | 'other-supported-client';
  externalId: string;
  displayName: string;
}
```

`externalId` должен быть стабильным для одного приложения. Его изменение создаёт новую application identity VontaqFS, а значит отдельные pairing и data boundaries.

## Жизненный цикл pairing

При первом подключении:

1. SDK находит совместимые официальные runtime endpoints.
2. SDK проверяет identity runtime.
3. Runtime создаёт pairing request.
4. `onPairingRequired` получает `{ pairingId, expiresAtMs, application }`.
5. Пользователь разрешает или отклоняет доступ в VontaqFS Desktop.
6. SDK сохраняет approved pairing credential в `stateStore`.
7. SDK автоматически создаёт короткоживущие runtime sessions.

Если pairing отозван, SDK возвращает `AUTH_REVOKED`. Интеграция должна показать пользователю повторное подтверждение, а не молча удалять trust state или бесконечно ретраить запрос.

## Явное восстановление pairing

```ts
import { resetPairingState } from '@vontaq/fs';

await resetPairingState(stateStore);
const client = await VontaqFS.connect({ application, stateStore, onPairingRequired });
```

`resetPairingState(stateStore)` удаляет только сохранённый SDK pairing credential. Client instance identity, application identity, spaces, grants и application data сохраняются. Следующий обычный `connect()` снова проходит стандартный approval flow.

Не вызывайте reset автоматически после общей ошибки соединения. Это явное пользовательское действие восстановления.

## Runtime discovery

Официальные endpoints экспортируются как `VONTAQ_FS_ENDPOINTS` и сейчас соответствуют loopback-портам `47833`–`47836`. SDK сам выполняет deterministic fallback и identity verification; клиентам не нужно реализовывать собственный port scan.

## Status и capabilities

```ts
const status = await client.status();
const capabilities = await client.capabilities();
```

`RuntimeStatus` содержит runtime version, protocol range, storage format version, status и raw capability IDs.

## Пользовательский transport

Среды без глобального `fetch()` могут передать `VontaqFSTransport`:

```ts
interface VontaqFSTransport {
  request(request: VontaqFSHttpRequest): Promise<VontaqFSHttpResponse>;
}
```

Transport обязан сохранять method, URL, headers, body, timeout semantics и binary/text response behavior. Используйте стандартный `FetchTransport`, если host environment не требует адаптер.
