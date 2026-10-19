# Figma Integration / Интеграция с Figma

> **Since VontaqFS 0.2.3 / Начиная с 0.2.3:** Authorized binary PUT/POST streaming and status-based recovery require compatible Runtime/Desktop/SDK versions (0.2.3 or newer). Previously approved pairings remain PUT-only until reauthorization. [Transport & Recovery](PUT-POST-Transport-and-Recovery) explains permissions and registry v2 migration.


## EN

`@vontaq/fs/figma` contains the supported host integration for Figma **Plugin** main code. The production path in `0.2.1` is main↔UI: Figma main owns document access, while the hidden UI iframe provides browser `fetch()` and Web Crypto.

The SDK still exposes Figma identity helpers that understand `pluginId`/`widgetId`, but the release-gated transport example is the Figma Plugin main + UI iframe flow below.

## Supported connection flow

### Figma main

```ts
import { VontaqFS } from '@vontaq/fs';
import {
  bindFigmaDocument,
  createFigmaConnectOptions,
  createFigmaMainHostAdapter,
} from '@vontaq/fs/figma';

figma.showUI(__html__, { visible: false, width: 1, height: 1 });

const host = createFigmaMainHostAdapter({
  postMessage: message => figma.ui.postMessage(message),
});

figma.ui.onmessage = async message => {
  if (host.handleUiMessage(message)) return;
  // Handle application-specific messages here.
};

await host.ready();

const client = await VontaqFS.connect({
  ...createFigmaConnectOptions(figma, {
    displayName: 'Example Figma Plugin',
    host,
  }),
  onPairingRequired() {
    figma.notify('Approve access in VontaqFS Desktop');
  },
});

const binding = await bindFigmaDocument(figma, {
  secureRandom: host.secureRandom,
});

const workspace = await client.workspace(binding.id, {
  displayName: binding.displayName,
});
```

### Figma UI

```ts
import { handleVontaqFSFigmaUiMessage } from '@vontaq/fs/figma';

window.onmessage = async event => {
  const message = event.data?.pluginMessage;
  if (await handleVontaqFSFigmaUiMessage(message, {
    postMessage: reply => parent.postMessage({ pluginMessage: reply }, '*'),
  })) return;

  // Handle application-specific messages here.
};
```

The helpers are composable. They do not replace the application's global message handlers: your existing `figma.ui.onmessage` and `window.onmessage` remain the owners and simply delegate VontaqFS host messages first.

## What `createFigmaConnectOptions()` does

With no `host`, the helper derives application identity and uses `figma.clientStorage` through `FigmaClientStateStore`.

When a `FigmaMainHostAdapter` is supplied, it also adds:

- the supported Figma VFS transport;
- `host.secureRandom` as the connection-owned CSPRNG source.

Do not treat `createFigmaConnectOptions()` without a host adapter as a complete production transport setup for Figma Plugin main.

## Secure randomness

Figma main does not need a global Web Crypto implementation when the official adapter is used. `host.ready()` prewarms secure entropy from the UI iframe. `host.secureRandom` is synchronous, cryptographically secure, and fail-closed. There is no `Math.random()` or deterministic fallback.

Call `host.close()` when the integration is shutting down so pending relay/entropy requests are cancelled.

## Document binding

```ts
const binding = await bindFigmaDocument(figma, {
  secureRandom: host.secureRandom,
});
```

`bindFigmaDocument()` stores a stable versioned non-secret document binding in root plugin data. Legacy raw IDs are migrated into the current envelope. Future unsupported binding versions fail closed rather than being overwritten.

## Manifest network access

Published Figma plugins must allow **all** official VontaqFS loopback endpoints:

```json
{
  "networkAccess": {
    "allowedDomains": [
      "http://localhost:47833",
      "http://localhost:47834",
      "http://localhost:47835",
      "http://localhost:47836"
    ],
    "reasoning": "Connects to the locally installed VontaqFS runtime for local persistent storage."
  }
}
```

Build tooling can use:

```ts
import {
  VONTAQ_FS_FIGMA_NETWORK_ACCESS,
  createVontaqFSFigmaNetworkAccess,
} from '@vontaq/fs/figma';
```

Do not hard-code only port `47833`; connection refusal on another official endpoint during discovery is normal fallback behavior.

## Host neutrality

With the official Figma adapter, VontaqFS execution in Figma main does not require global:

- `fetch`;
- `crypto` / Web Crypto;
- `AbortController`;
- `TextEncoder`;
- `TextDecoder`.

The SDK core includes portable UTF-8 handling. Browser networking and Web Crypto stay in the UI iframe.

## Parser-safe import syntax

Figma's scanner can reject raw `import(` source patterns. The public API remains compatible, but Figma code should write the native-import method using bracket syntax:

```ts
await space["import"]({ /* options */ });
```

## Timeout and liveness

- `discoveryTimeoutMs` bounds discovery attempts.
- If `requestTimeoutMs` is omitted, authenticated operational requests have no arbitrary wall-clock hard deadline.
- If `requestTimeoutMs` is explicitly supplied, legacy hard-timeout behavior is retained for operational requests.
- Watch/event long polling remains separately bounded.
- Elapsed time alone is not evidence of runtime disconnect.

## Binary and streamed data

The UI relay supports text and binary request/response bodies. Binary request bodies are materialized as ordinary `ArrayBuffer` values before browser `fetch()`.

Streamed writes use the runtime's idempotent same-sequence retry contract: retry the same stream ID, sequence, and bytes after an uncertain transport result. Local sequence/checksum state advances only after a confirmed ACK.

## Error recovery

- `RUNTIME_UNREACHABLE` during `connect()`: start/update VontaqFS Desktop and verify all official loopback endpoints are present in the manifest.
- `PAIRING_REQUIRED`: approve the request in VontaqFS Desktop.
- `TRANSPORT_ERROR` / `TRANSPORT_TIMEOUT`: do not erase pairing state automatically; the request path may have failed while the runtime is still healthy.
- `RUNTIME_DISCONNECTED`: reconnect with the same application identity/state store after the runtime becomes available again.
- Use `resetPairingState(stateStore)` only for an explicit forget/reconnect action.

## Public Figma exports

From `@vontaq/fs/figma`:

- `FigmaClientStateStore`
- `getFigmaClientIdentity`
- `createFigmaConnectOptions`
- `createFigmaMainHostAdapter`
- `handleVontaqFSFigmaUiMessage`
- `bindFigmaDocument`
- `VONTAQ_FS_FIGMA_NETWORK_ACCESS`
- `createVontaqFSFigmaNetworkAccess`
- `FigmaMainHostAdapter`
- `FigmaMainHostAdapterOptions`
- `FigmaUiHostOptions`
- `FigmaClientStorageLike`
- `FigmaDocumentNodeLike`
- `FigmaApiLike`
- `FigmaDocumentBinding`
- `FigmaDocumentBindingOptions`
- `FigmaConnectOptions`

The repository fixture `examples/figma-plugin/` is the standalone public integration example and builds both main and UI bundles using only public SDK APIs.

---

## RU

`@vontaq/fs/figma` содержит поддерживаемую host-интеграцию для main-кода **Figma Plugin**. В `0.2.1` production-путь строится через main↔UI: Figma main работает с документом, а скрытый UI iframe предоставляет browser `fetch()` и Web Crypto.

SDK по-прежнему содержит identity helpers, понимающие `pluginId`/`widgetId`, но release-gated transport example — именно Figma Plugin main + UI iframe, описанный ниже.

## Поддерживаемая схема подключения

### Main-код Figma

```ts
import { VontaqFS } from '@vontaq/fs';
import {
  bindFigmaDocument,
  createFigmaConnectOptions,
  createFigmaMainHostAdapter,
} from '@vontaq/fs/figma';

figma.showUI(__html__, { visible: false, width: 1, height: 1 });

const host = createFigmaMainHostAdapter({
  postMessage: message => figma.ui.postMessage(message),
});

figma.ui.onmessage = async message => {
  if (host.handleUiMessage(message)) return;
  // Здесь обрабатываются сообщения самого приложения.
};

await host.ready();

const client = await VontaqFS.connect({
  ...createFigmaConnectOptions(figma, {
    displayName: 'Example Figma Plugin',
    host,
  }),
  onPairingRequired() {
    figma.notify('Подтвердите доступ в VontaqFS Desktop');
  },
});

const binding = await bindFigmaDocument(figma, {
  secureRandom: host.secureRandom,
});

const workspace = await client.workspace(binding.id, {
  displayName: binding.displayName,
});
```

### UI Figma

```ts
import { handleVontaqFSFigmaUiMessage } from '@vontaq/fs/figma';

window.onmessage = async event => {
  const message = event.data?.pluginMessage;
  if (await handleVontaqFSFigmaUiMessage(message, {
    postMessage: reply => parent.postMessage({ pluginMessage: reply }, '*'),
  })) return;

  // Здесь обрабатываются сообщения самого приложения.
};
```

Helpers composable: они не перехватывают глобальные message handlers приложения. Владельцами `figma.ui.onmessage` и `window.onmessage` остаётся ваше приложение; оно просто сначала передаёт VontaqFS host messages соответствующему helper.

## Что делает `createFigmaConnectOptions()`

Без `host` helper определяет application identity и использует `figma.clientStorage` через `FigmaClientStateStore`.

Если передан `FigmaMainHostAdapter`, helper также добавляет:

- поддерживаемый VFS transport для Figma;
- `host.secureRandom` как connection-owned CSPRNG source.

Не считайте `createFigmaConnectOptions()` без host adapter полноценной production-настройкой transport для Figma Plugin main.

## Криптографически стойкие случайные байты

При использовании официального adapter Figma main не требует глобального Web Crypto. `host.ready()` заранее получает безопасную энтропию из UI iframe. `host.secureRandom` синхронный, криптографически стойкий и fail-closed. Fallback через `Math.random()` или детерминированные значения отсутствует.

При завершении интеграции вызывайте `host.close()`, чтобы отменить ожидающие relay/entropy requests.

## Привязка документа

```ts
const binding = await bindFigmaDocument(figma, {
  secureRandom: host.secureRandom,
});
```

`bindFigmaDocument()` хранит стабильную versioned non-secret привязку документа в root plugin data. Старые raw IDs мигрируют в текущий envelope. Неизвестные будущие версии binding завершаются ошибкой и не перезаписываются.

## Network access в manifest

Опубликованный Figma plugin должен разрешать **все** официальные loopback endpoints VontaqFS:

```json
{
  "networkAccess": {
    "allowedDomains": [
      "http://localhost:47833",
      "http://localhost:47834",
      "http://localhost:47835",
      "http://localhost:47836"
    ],
    "reasoning": "Connects to the locally installed VontaqFS runtime for local persistent storage."
  }
}
```

Для build tooling можно использовать:

```ts
import {
  VONTAQ_FS_FIGMA_NETWORK_ACCESS,
  createVontaqFSFigmaNetworkAccess,
} from '@vontaq/fs/figma';
```

Не фиксируйте только порт `47833`: `ERR_CONNECTION_REFUSED` на другом официальном endpoint во время discovery — нормальная часть fallback.

## Независимость SDK от browser globals

При использовании официального Figma adapter выполнение VontaqFS в Figma main не требует глобальных:

- `fetch`;
- `crypto` / Web Crypto;
- `AbortController`;
- `TextEncoder`;
- `TextDecoder`.

SDK core содержит portable UTF-8 implementation. Browser networking и Web Crypto остаются в UI iframe.

## Parser-safe вызов import

Figma scanner может отклонять raw source pattern `import(`. Публичный API остаётся совместимым, но в Figma-коде native-import метод следует писать через bracket syntax:

```ts
await space["import"]({ /* options */ });
```

## Timeout и liveness

- `discoveryTimeoutMs` ограничивает попытки discovery.
- Если `requestTimeoutMs` не задан, authenticated operational requests не получают произвольный wall-clock hard deadline.
- Если `requestTimeoutMs` задан явно, сохраняется legacy hard-timeout behavior для operational requests.
- Watch/event long polling ограничивается отдельно.
- Само по себе прошедшее время не является доказательством runtime disconnect.

## Binary и streaming

UI relay поддерживает text и binary request/response bodies. Binary request body перед browser `fetch()` материализуется в обычный `ArrayBuffer`.

Streamed writes используют idempotent same-sequence retry contract runtime: после неопределённого результата повторяется тот же stream ID, sequence и bytes. Локальные sequence/checksum продвигаются только после подтверждённого ACK.

## Восстановление после ошибок

- `RUNTIME_UNREACHABLE` во время `connect()`: запустите/обновите VontaqFS Desktop и проверьте наличие всех официальных loopback endpoints в manifest.
- `PAIRING_REQUIRED`: подтвердите запрос в VontaqFS Desktop.
- `TRANSPORT_ERROR` / `TRANSPORT_TIMEOUT`: не удаляйте pairing state автоматически; мог сломаться только request path.
- `RUNTIME_DISCONNECTED`: после возвращения runtime подключитесь заново с той же application identity/state store.
- `resetPairingState(stateStore)` используйте только для явного действия forget/reconnect.

## Публичные Figma exports

Из `@vontaq/fs/figma`:

- `FigmaClientStateStore`
- `getFigmaClientIdentity`
- `createFigmaConnectOptions`
- `createFigmaMainHostAdapter`
- `handleVontaqFSFigmaUiMessage`
- `bindFigmaDocument`
- `VONTAQ_FS_FIGMA_NETWORK_ACCESS`
- `createVontaqFSFigmaNetworkAccess`
- `FigmaMainHostAdapter`
- `FigmaMainHostAdapterOptions`
- `FigmaUiHostOptions`
- `FigmaClientStorageLike`
- `FigmaDocumentNodeLike`
- `FigmaApiLike`
- `FigmaDocumentBinding`
- `FigmaDocumentBindingOptions`
- `FigmaConnectOptions`

Repository fixture `examples/figma-plugin/` — standalone public example; он собирает main и UI bundle только на публичных API SDK.
