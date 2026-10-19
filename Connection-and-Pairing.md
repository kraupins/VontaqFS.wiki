# Connection and Pairing / Подключение и сопряжение

> **Since VontaqFS 0.2.3 / Начиная с 0.2.3:** Authorized binary PUT/POST streaming and status-based recovery require compatible Runtime/Desktop/SDK versions (0.2.3 or newer). Previously approved pairings remain PUT-only until reauthorization. [Transport & Recovery](PUT-POST-Transport-and-Recovery) explains permissions and registry v2 migration.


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
- `discoveryTimeoutMs`;
- `secureRandom`;
- `retryCount`;
- `materializationLimitBytes`;
- `onPairingRequired`.

Published integrations should use official discovery rather than `developmentEndpoint`.

### Timeout semantics in 0.2.1

- `discoveryTimeoutMs` bounds endpoint discovery attempts.
- If `requestTimeoutMs` is omitted, authenticated operational requests do not receive an arbitrary wall-clock hard timeout.
- If `requestTimeoutMs` is explicitly provided, legacy hard-timeout behavior is retained for operational requests.
- Watch/event long polling uses its own bounded policy.

Elapsed operation time alone is not proof that the runtime disconnected.

## Client identity

```ts
interface ClientIdentity {
  kind: 'figma-plugin' | 'figma-widget' | 'other-supported-client';
  externalId: string;
  displayName: string;
}
```

`externalId` must remain stable for the same application. Changing it creates a different VontaqFS application identity and therefore a separate pairing/data boundary.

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

`resetPairingState(stateStore)` removes only the SDK-owned saved pairing credential. It preserves the client instance identity, application identity, spaces, grants, and application data. The next normal `connect()` follows the standard approval flow.

Do not call this automatically after a generic connection or transport error. Pairing reset is an explicit user recovery action.

## Runtime discovery

Official endpoints are exported as `VONTAQ_FS_ENDPOINTS` and currently correspond to loopback ports `47833` through `47836`. The SDK handles deterministic fallback and identity verification; clients should not implement their own port scan.

`RUNTIME_UNREACHABLE` means initial discovery could not find a usable runtime. For a client that was already connected, a confirmed loss of runtime reachability is reported as `RUNTIME_DISCONNECTED`.

## Status and capabilities

```ts
const status = await client.status();
const capabilities = await client.capabilities();
```

`RuntimeStatus` includes runtime version, protocol range, storage format version, status, and raw capability IDs.

## Custom transport

Environments that cannot use the default transport may provide `VontaqFSTransport`:

```ts
interface VontaqFSTransport {
  request(request: VontaqFSHttpRequest): Promise<VontaqFSHttpResponse>;
}
```

Transport implementations must preserve request method, URL, headers, body, response type, purpose, and timeout mode. Transport failures should remain distinguishable as `TRANSPORT_ERROR`, `TRANSPORT_TIMEOUT`, or `TRANSPORT_CANCELLED`; they must not be collapsed into `RUNTIME_UNREACHABLE` unless discovery itself failed.

For Figma Plugin, use the official adapter from `@vontaq/fs/figma` rather than implementing a localhost transport inside Figma main.

## Secure random source

`VontaqFSConnectOptions.secureRandom` allows a host integration to provide a synchronous cryptographically secure random source:

```ts
interface VontaqFSSecureRandomSource {
  getRandomValues(target: Uint8Array): Uint8Array;
}
```

If the environment has native Web Crypto, the SDK can use it by default. If no secure source is available, the SDK fails closed; there is no weak `Math.random()` fallback.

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

- `developmentEndpoint` — подмена endpoint только для разработки и тестов;
- `transport` — пользовательский `VontaqFSTransport`;
- `pairingPollIntervalMs`;
- `pairingTimeoutMs`;
- `requestTimeoutMs`;
- `discoveryTimeoutMs`;
- `secureRandom`;
- `retryCount`;
- `materializationLimitBytes`;
- `onPairingRequired`.

Опубликованные интеграции должны использовать официальный discovery, а не `developmentEndpoint`.

### Семантика timeout в 0.2.1

- `discoveryTimeoutMs` ограничивает попытки обнаружения runtime.
- Если `requestTimeoutMs` не задан, authenticated operational requests не получают произвольный wall-clock hard timeout.
- Если `requestTimeoutMs` задан явно, для operational requests сохраняется legacy hard-timeout behavior.
- Watch/event long polling использует отдельную ограниченную политику.

Само по себе прошедшее время не доказывает, что runtime отключился.

## Identity клиента

```ts
interface ClientIdentity {
  kind: 'figma-plugin' | 'figma-widget' | 'other-supported-client';
  externalId: string;
  displayName: string;
}
```

`externalId` должен оставаться стабильным для одного приложения. Его изменение создаёт новую application identity VontaqFS, а значит отдельную границу pairing и данных.

## Жизненный цикл pairing

При первом подключении:

1. SDK находит совместимые официальные runtime endpoints.
2. SDK проверяет identity runtime.
3. Runtime создаёт pairing request.
4. `onPairingRequired` получает `{ pairingId, expiresAtMs, application }`.
5. Пользователь разрешает или отклоняет доступ в VontaqFS Desktop.
6. SDK сохраняет подтверждённый pairing credential в `stateStore`.
7. SDK автоматически создаёт короткоживущие runtime sessions.

Если pairing отозван, SDK возвращает `AUTH_REVOKED`. Интеграция должна предложить повторное подтверждение, а не молча удалять trust state или бесконечно повторять запросы.

## Явное восстановление pairing

```ts
import { resetPairingState } from '@vontaq/fs';

await resetPairingState(stateStore);
const client = await VontaqFS.connect({ application, stateStore, onPairingRequired });
```

`resetPairingState(stateStore)` удаляет только сохранённый SDK pairing credential. Identity экземпляра клиента, application identity, spaces, grants и данные приложения сохраняются. Следующий обычный `connect()` снова запускает стандартный approval flow.

Не вызывайте reset автоматически после общей ошибки соединения или transport error. Сброс pairing — явное пользовательское действие восстановления.

## Обнаружение runtime

Официальные endpoints экспортируются как `VONTAQ_FS_ENDPOINTS` и сейчас соответствуют loopback-портам `47833`–`47836`. SDK сам выполняет deterministic fallback и identity verification; клиенту не нужно реализовывать собственное сканирование портов.

`RUNTIME_UNREACHABLE` означает, что initial discovery не нашёл доступный runtime. Если клиент уже был подключён и потеря runtime подтверждена, возвращается `RUNTIME_DISCONNECTED`.

## Status и capabilities

```ts
const status = await client.status();
const capabilities = await client.capabilities();
```

`RuntimeStatus` содержит версию runtime, диапазон protocol, версию storage format, status и исходные capability IDs.

## Пользовательский transport

Среды, которым не подходит стандартный transport, могут передать `VontaqFSTransport`:

```ts
interface VontaqFSTransport {
  request(request: VontaqFSHttpRequest): Promise<VontaqFSHttpResponse>;
}
```

Transport должен сохранять method, URL, headers, body, response type, purpose и timeout mode запроса. Ошибки транспорта должны оставаться различимыми как `TRANSPORT_ERROR`, `TRANSPORT_TIMEOUT` или `TRANSPORT_CANCELLED`; нельзя превращать их в `RUNTIME_UNREACHABLE`, если discovery не доказал отсутствие runtime.

Для Figma Plugin используйте официальный adapter из `@vontaq/fs/figma`, а не собственный localhost transport внутри Figma main.

## Безопасный источник случайных байтов

`VontaqFSConnectOptions.secureRandom` позволяет host-интеграции передать синхронный криптографически стойкий источник случайных байтов:

```ts
interface VontaqFSSecureRandomSource {
  getRandomValues(target: Uint8Array): Uint8Array;
}
```

Если среда предоставляет Web Crypto, SDK может использовать его по умолчанию. Если безопасного источника нет, SDK завершает операцию ошибкой. Слабого fallback через `Math.random()` нет.
