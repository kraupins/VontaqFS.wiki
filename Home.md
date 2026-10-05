# VontaqFS Developer Wiki

VontaqFS is a local-first desktop storage runtime for integrations that need persistent files, key/value state, large binary payloads, native import/export, snapshots, and user-controlled local storage without exposing arbitrary operating-system paths to the integration.

VontaqFS — локальный desktop-runtime хранения данных для интеграций, которым нужны persistent files, KV-state, большие бинарные payload, native import/export, snapshots и контролируемое пользователем локальное хранение без передачи произвольных путей ОС в клиентский код.

## Start here / С чего начать

- [Getting Started](Getting-Started) — install `@vontaq/fs`, connect, first read/write.
- [Recipes](Recipes) — task-oriented examples: custom export, project workspace, large files, presets, safe overwrite.
- [API Reference](API-Reference) — complete public SDK surface.
- [Figma Integration](Figma-Integration) — plugin/widget identity, clientStorage, document binding, manifest network access.
- [Errors and Troubleshooting](Errors-and-Troubleshooting) — stable error codes and recovery strategies.

## Public package

```bash
npm install @vontaq/fs
```

Public entry points:

```ts
import { VontaqFS } from '@vontaq/fs';
import { createFigmaConnectOptions } from '@vontaq/fs/figma';
```

A compatible VontaqFS Desktop runtime must be installed and running on the user's computer. Production clients use automatic discovery across the official loopback endpoint set; they should not probe arbitrary ports themselves.

## Core model / Базовая модель

1. The application connects with a stable application identity and a client-local state store.
2. The user approves the application in VontaqFS Desktop on first pairing.
3. The application receives isolated spaces for files and KV data.
4. High-level file methods automatically choose direct or streamed transport.
5. Native filesystem access is represented by opaque grants selected by the user; ordinary integrations do not pass absolute OS paths.
6. Long operations support progress and cancellation.
7. Feature availability is discoverable through `client.capabilities()`.

## Compatibility constants

The SDK exports the runtime protocol/storage limits and endpoint set, including:

- `VONTAQ_FS_PROTOCOL_MIN` / `VONTAQ_FS_PROTOCOL_MAX`
- `VONTAQ_FS_STORAGE_FORMAT_VERSION`
- `VONTAQ_FS_ENDPOINT_PORTS` / `VONTAQ_FS_ENDPOINTS`
- `VONTAQ_FS_DIRECT_PAYLOAD_TARGET_BYTES`
- `VONTAQ_FS_STREAM_CHUNK_BYTES`
- `VONTAQ_FS_STREAM_CHUNK_MAX_BYTES`
- `VONTAQ_FS_MATERIALIZATION_LIMIT_BYTES`
- `VONTAQ_FS_MAX_FILE_BYTES`
- `VONTAQ_FS_MAX_BATCH_OPERATIONS`
- `VONTAQ_FS_MAX_BATCH_PAYLOAD_BYTES`

See [Capabilities and Limits](Capabilities-and-Limits) for behavior and limits.
