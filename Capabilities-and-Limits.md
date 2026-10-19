# Capabilities and Limits / Возможности и лимиты

> **Since VontaqFS 0.2.3 / Начиная с 0.2.3:** Authorized binary PUT/POST streaming and status-based recovery require compatible Runtime/Desktop/SDK versions (0.2.3 or newer). Previously approved pairings remain PUT-only until reauthorization. [Transport & Recovery](PUT-POST-Transport-and-Recovery) explains permissions and registry v2 migration.


## EN

## Capability detection

```ts
const c = await client.capabilities();

if (c.snapshots) {
  // snapshot API may be used
}
```

`VontaqFSCapabilities` exposes:

- `files`
- `kv`
- `spaces`
- `streams`
- `events`
- `formats`
- `operations`
- `nativeExport`
- `nativeImport`
- `savedDirectories`
- `exportPresets`
- `backup`
- `snapshots`
- `batch`
- `storageCategory`
- `systemProgressWindow`
- `bulkRead`
- `spaceClear`
- `destinationPickerHints`
- `internalExportBookkeeping`
- `trackedExportPrune`
- `directoryContentsExport`
- `raw` — original runtime capability IDs

Optional features should be feature-detected rather than inferred from runtime version text.

## Exported limits

| Constant | Meaning |
| --- | --- |
| `VONTAQ_FS_DIRECT_PAYLOAD_TARGET_BYTES` | threshold used by high-level direct vs streamed transfer |
| `VONTAQ_FS_STREAM_CHUNK_BYTES` | normal SDK stream chunk size |
| `VONTAQ_FS_STREAM_CHUNK_MAX_BYTES` | maximum stream chunk size |
| `VONTAQ_FS_MATERIALIZATION_LIMIT_BYTES` | default high-level read materialization ceiling |
| `VONTAQ_FS_MAX_FILE_BYTES` | file safety ceiling |
| `VONTAQ_FS_EVENT_LONG_POLL_MAX_MS` | maximum event long-poll interval |
| `VONTAQ_FS_MAX_BATCH_OPERATIONS` | maximum operations in one batch |
| `VONTAQ_FS_MAX_BATCH_PAYLOAD_BYTES` | maximum decoded write payload in one batch |
| `VONTAQ_FS_READ_MANY_MAX_ITEMS` | maximum paths in one bounded `readMany()` request |
| `VONTAQ_FS_READ_MANY_MAX_ITEM_BYTES` | maximum per-item size for `readMany()` |
| `VONTAQ_FS_READ_MANY_MAX_RESPONSE_BYTES` | maximum aggregate `readMany()` response bytes |

At SDK `0.2.1`, the file safety ceiling is 16 GiB, the default materialization ceiling is 64 MiB, batch count is 64, and batch payload ceiling is 512 KiB. Integrations should import the constants instead of duplicating numeric values.

## Connection timing limits

`0.2.1` separates discovery and operational request timing:

- `discoveryTimeoutMs` bounds discovery probes.
- Watch/event long polling remains bounded by the event long-poll policy.
- Authenticated operational requests have no arbitrary wall-clock hard deadline when `requestTimeoutMs` is omitted.
- Explicit `requestTimeoutMs` retains legacy hard-timeout behavior for operational requests.

Do not use the duration of a valid application operation as a substitute for liveness detection.

## Protocol compatibility

```ts
import {
  VONTAQ_FS_PROTOCOL_MIN,
  VONTAQ_FS_PROTOCOL_MAX,
  VONTAQ_FS_STORAGE_FORMAT_VERSION,
} from '@vontaq/fs';
```

The SDK performs compatibility checks during connection. A mismatched runtime surfaces `PROTOCOL_INCOMPATIBLE`.

In `0.2.1`, the wire protocol, portable storage format and private registry schema were all v1. **Starting in 0.2.3**, the wire protocol and portable storage format remain v1, but the **private SQLite registry schema is v2**; back up the registry before upgrading, and do not downgrade a v2 registry into an older Runtime without restoring a compatible backup. Application file payloads remain compatible. When an SDK connects to an older compatible Runtime, newer optional calls must be capability-detected and fail explicitly with `CAPABILITY_UNAVAILABLE` when unsupported.

---

## RU

## Определение возможностей

```ts
const c = await client.capabilities();

if (c.snapshots) {
  // Snapshot API доступен
}
```

`VontaqFSCapabilities` предоставляет:

- `files`
- `kv`
- `spaces`
- `streams`
- `events`
- `formats`
- `operations`
- `nativeExport`
- `nativeImport`
- `savedDirectories`
- `exportPresets`
- `backup`
- `snapshots`
- `batch`
- `storageCategory`
- `systemProgressWindow`
- `bulkRead`
- `spaceClear`
- `destinationPickerHints`
- `internalExportBookkeeping`
- `trackedExportPrune`
- `directoryContentsExport`
- `raw` — исходные runtime capability IDs

Опциональные возможности нужно проверять через `capabilities()`, а не выводить из строки версии runtime.

## Экспортируемые лимиты

| Константа | Значение |
| --- | --- |
| `VONTAQ_FS_DIRECT_PAYLOAD_TARGET_BYTES` | порог выбора прямой или потоковой передачи |
| `VONTAQ_FS_STREAM_CHUNK_BYTES` | обычный размер stream chunk в SDK |
| `VONTAQ_FS_STREAM_CHUNK_MAX_BYTES` | максимальный размер stream chunk |
| `VONTAQ_FS_MATERIALIZATION_LIMIT_BYTES` | стандартный лимит materialization для высокоуровневого чтения |
| `VONTAQ_FS_MAX_FILE_BYTES` | защитный лимит размера файла |
| `VONTAQ_FS_EVENT_LONG_POLL_MAX_MS` | максимальный интервал event long-poll |
| `VONTAQ_FS_MAX_BATCH_OPERATIONS` | максимум операций в одном batch |
| `VONTAQ_FS_MAX_BATCH_PAYLOAD_BYTES` | максимум decoded write payload в одном batch |
| `VONTAQ_FS_READ_MANY_MAX_ITEMS` | максимум путей в одном bounded `readMany()` request |
| `VONTAQ_FS_READ_MANY_MAX_ITEM_BYTES` | максимальный размер одного item для `readMany()` |
| `VONTAQ_FS_READ_MANY_MAX_RESPONSE_BYTES` | максимальный суммарный размер response для `readMany()` |

В SDK `0.2.1` защитный лимит размера файла — 16 GiB, стандартный materialization ceiling — 64 MiB, максимум batch operations — 64, batch payload ceiling — 512 KiB. Интеграции должны импортировать константы, а не дублировать числовые значения.

## Лимиты времени подключения и запросов

`0.2.1` разделяет discovery и operational request timing:

- `discoveryTimeoutMs` ограничивает discovery probes.
- Watch/event long polling остаётся ограниченным собственной политикой.
- Authenticated operational requests не имеют произвольного wall-clock hard deadline, если `requestTimeoutMs` не задан.
- Явно заданный `requestTimeoutMs` сохраняет legacy hard-timeout behavior для operational requests.

Не используйте длительность корректной application operation как замену реальной liveness detection.

## Совместимость protocol

```ts
import {
  VONTAQ_FS_PROTOCOL_MIN,
  VONTAQ_FS_PROTOCOL_MAX,
  VONTAQ_FS_STORAGE_FORMAT_VERSION,
} from '@vontaq/fs';
```

SDK проверяет совместимость во время подключения. Несовместимый runtime возвращает `PROTOCOL_INCOMPATIBLE`.

В `0.2.1` HTTP protocol, переносимый Storage Format и внутренняя registry schema имели версию 1. **Начиная с 0.2.3**, HTTP protocol и переносимый Storage Format остаются v1, но **внутренняя SQLite registry имеет schema v2**. Перед обновлением сохраните резервную копию registry; для отката к старому Runtime потребуется восстановить совместимую registry. Данные файлов приложений совместимы. Новые опциональные вызовы к старому совместимому Runtime нужно проверять через capabilities; неподдерживаемые методы явно возвращают `CAPABILITY_UNAVAILABLE`.
