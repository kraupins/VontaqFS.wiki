# VontaqFS Developer Wiki

## EN

VontaqFS is a local-first desktop storage runtime for integrations that need persistent files, key/value state, large binary payloads, native import/export, snapshots, and user-controlled local storage without exposing arbitrary operating-system paths to the integration.

## Start here

- [Getting Started](Getting-Started) — install `@vontaq/fs`, connect, and perform the first read/write.
- [Connection and Pairing](Connection-and-Pairing) — application identity, pairing lifecycle, discovery, timeout/liveness rules.
- [Figma Integration](Figma-Integration) — the supported Figma Plugin main↔UI host adapter, secure randomness, document binding, and manifest network access.
- [Recipes](Recipes) — task-oriented examples: project workspaces, custom export, large files, presets, safe overwrite.
- [API Reference](API-Reference) — public SDK surface for `@vontaq/fs` and `@vontaq/fs/figma`.
- [Errors and Troubleshooting](Errors-and-Troubleshooting) — stable error codes and recovery strategies.

## Public package

Current **published release**: `@vontaq/fs@0.2.4` / VontaqFS Runtime and Desktop `0.2.4`. See [Release 0.2.4](Release-0.2.4) for the latest changes.

```bash
npm install @vontaq/fs
```

Public entry points:

```ts
import { VontaqFS } from '@vontaq/fs';
import {
  createFigmaConnectOptions,
  createFigmaMainHostAdapter,
} from '@vontaq/fs/figma';
```

A compatible VontaqFS Desktop runtime must be installed and running on the user's computer. Production clients use automatic discovery across the official loopback endpoint set and should not probe arbitrary ports themselves.

### Release compatibility

- `0.2.4` — bounded SDK streaming, per-stream Runtime synchronization and read-path improvements; Desktop storage/application deletion (with `DELETE` confirmation); see [Release 0.2.4](Release-0.2.4).
- `0.2.3` — authorized PUT/POST stream transport and status-based recovery; see [PUT/POST Transport & Recovery](PUT-POST-Transport-and-Recovery).
- `0.1.x` — early preview baseline.
- `0.2.0` — integration preview; existing protocol/storage data remains compatible, but the documented Figma path did not yet cover the real Figma main sandbox end to end.
- `0.2.1` — stabilized compatibility baseline for new Figma Plugin integrations.

In current release `0.2.4`, the wire protocol and portable storage format remain v1; the private SQLite registry uses schema v2 (introduced in 0.2.3, with backup required for downgrades). Existing application files and spaces remain compatible.

## Core model

1. The application connects with a stable application identity and a client-local state store.
2. The user approves the application in VontaqFS Desktop on first pairing.
3. The application receives isolated spaces for files and KV data.
4. High-level file methods automatically choose direct or streamed transfer.
5. Native filesystem access is represented by opaque grants selected by the user; ordinary integrations do not pass absolute OS paths.
6. Long operations support progress and cancellation.
7. Feature availability is discovered through `client.capabilities()`.
8. Host-specific primitives belong in the host adapter. For Figma Plugin integrations, use `@vontaq/fs/figma` instead of recreating transport, secure-random, or binary relay logic inside the application.

## Compatibility constants

The SDK exports runtime protocol/storage limits and the official endpoint set, including:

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

### 0.2.1 highlights

VontaqFS `0.2.1` stabilizes host compatibility and transport/liveness behavior without changing protocol or storage formats. It adds the supported Figma Plugin main↔UI adapter, connection-owned secure randomness, portable UTF-8 handling in SDK core, parser-safe Figma usage guidance, separate discovery timeout semantics, and distinct runtime/transport error codes.

---

## RU

VontaqFS — локальный desktop-runtime для хранения данных. Он предназначен для интеграций, которым нужны постоянные файлы, key/value-состояние, большие бинарные данные, native import/export, snapshots и локальное хранилище под контролем пользователя без передачи произвольных путей файловой системы ОС в код интеграции.

## С чего начать

- [Быстрый старт](Getting-Started) — установка `@vontaq/fs`, подключение, первая запись и чтение.
- [Подключение и сопряжение](Connection-and-Pairing) — identity приложения, pairing, discovery и правила timeout/liveness.
- [Интеграция с Figma](Figma-Integration) — поддерживаемый main↔UI adapter для Figma Plugin, безопасная энтропия, document binding и network access в manifest.
- [Практические сценарии](Recipes) — workspace проекта, пользовательский экспорт, большие файлы, presets и безопасная перезапись.
- [Справочник API](API-Reference) — публичный API `@vontaq/fs` и `@vontaq/fs/figma`.
- [Ошибки и диагностика](Errors-and-Troubleshooting) — стабильные коды ошибок и правила восстановления.

## Публичный пакет

Текущая **опубликованная версия**: `@vontaq/fs@0.2.4` / VontaqFS Runtime и Desktop `0.2.4`. Актуальные изменения — в [Release 0.2.4](Release-0.2.4).

```bash
npm install @vontaq/fs
```

Публичные точки входа:

```ts
import { VontaqFS } from '@vontaq/fs';
import {
  createFigmaConnectOptions,
  createFigmaMainHostAdapter,
} from '@vontaq/fs/figma';
```

На компьютере пользователя должен быть установлен и запущен совместимый VontaqFS Desktop. Production-клиенты используют автоматическое discovery по официальному набору loopback endpoints и не должны самостоятельно сканировать произвольные порты.

### Совместимость версий

- `0.2.4` — потоковая передача SDK с ограниченным буфером, отдельные блокировки потоков и улучшенное чтение Runtime, удаление хранилищ и приложений в Desktop с `DELETE`; см. [Release 0.2.4](Release-0.2.4).
- `0.2.3` — авторизованный PUT/POST streaming и восстановление через статус; внутренняя SQLite registry schema v2.
- `0.1.x` — ранний preview-baseline.
- `0.2.0` — integration preview; protocol/storage data совместимы с последующей версией, но документированный Figma-путь ещё не закрывал ограничения реального Figma main sandbox end to end.
- `0.2.1` — стабилизированный compatibility baseline для новых интеграций Figma Plugin.

В текущем релизе `0.2.4` HTTP protocol и переносимый Storage Format остаются v1, внутренняя SQLite registry использует schema v2 (введённую в 0.2.3; для отката нужна совместимая резервная копия). Существующие файлы и spaces приложений остаются совместимыми.

## Базовая модель

1. Приложение подключается со стабильной identity и локальным `ClientStateStore`.
2. При первом pairing пользователь подтверждает приложение в VontaqFS Desktop.
3. Приложение получает изолированные spaces для файлов и KV.
4. Высокоуровневые файловые методы сами выбирают прямую или потоковую передачу.
5. Доступ к файловой системе ОС представлен непрозрачными grants, выбранными пользователем; обычная интеграция не передаёт абсолютные пути ОС.
6. Долгие операции поддерживают прогресс и отмену.
7. Доступность опциональных функций определяется через `client.capabilities()`.
8. Host-specific primitives должны находиться в host adapter. Для Figma Plugin используйте `@vontaq/fs/figma`, а не собственные реализации transport, secure random или binary relay внутри приложения.

## Константы совместимости

SDK экспортирует protocol/storage limits и официальный набор endpoints, включая:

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

Поведение и лимиты подробно описаны на странице [Возможности и лимиты](Capabilities-and-Limits).

### Что изменилось в 0.2.1

VontaqFS `0.2.1` стабилизирует host compatibility и transport/liveness без изменения protocol или storage formats. Добавлены поддерживаемый main↔UI adapter для Figma Plugin, connection-owned secure random, portable UTF-8 внутри SDK core, parser-safe рекомендации для Figma, отдельная семантика discovery timeout и более точные runtime/transport error codes.

> **Wiki publication:** Wiki is a separate GitHub repository. In the distribution archive, `PUBLISH_WIKI.cmd` publishes only this Wiki; application and npm releases are handled separately.
