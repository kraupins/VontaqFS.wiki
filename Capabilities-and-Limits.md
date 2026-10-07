# Capabilities and Limits / Возможности и лимиты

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

At SDK v0.2.0 the file safety ceiling is 16 GiB, the default materialization ceiling is 64 MiB, batch count is 64, and batch payload ceiling is 512 KiB. Integrations should import the constants instead of duplicating the numeric values.

## Protocol compatibility

Import:

```ts
import {
  VONTAQ_FS_PROTOCOL_MIN,
  VONTAQ_FS_PROTOCOL_MAX,
  VONTAQ_FS_STORAGE_FORMAT_VERSION,
} from '@vontaq/fs';
```

The SDK performs compatibility checks during connection. A mismatched runtime surfaces `PROTOCOL_INCOMPATIBLE`.

VontaqFS 0.2 keeps wire protocol version `1` and storage/registry format version `1`. Existing 0.1 SDK calls remain compatible with runtime 0.2. When SDK 0.2 is connected to an older compatible runtime, 0.2-only optional calls must be capability-detected and fail explicitly with `CAPABILITY_UNAVAILABLE` when unsupported.

---

## RU

## Определение capabilities

```ts
const c = await client.capabilities();

if (c.snapshots) {
  // snapshot API доступен
}
```

`VontaqFSCapabilities` содержит:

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

Optional-функции нужно определять по capabilities, а не выводить из строки версии runtime.

## Экспортируемые лимиты

| Constant | Значение |
| --- | --- |
| `VONTAQ_FS_DIRECT_PAYLOAD_TARGET_BYTES` | threshold выбора direct или streamed transfer |
| `VONTAQ_FS_STREAM_CHUNK_BYTES` | обычный размер SDK stream chunk |
| `VONTAQ_FS_STREAM_CHUNK_MAX_BYTES` | максимальный stream chunk |
| `VONTAQ_FS_MATERIALIZATION_LIMIT_BYTES` | стандартный ceiling для high-level read materialization |
| `VONTAQ_FS_MAX_FILE_BYTES` | safety ceiling размера файла |
| `VONTAQ_FS_EVENT_LONG_POLL_MAX_MS` | максимальный event long-poll interval |
| `VONTAQ_FS_MAX_BATCH_OPERATIONS` | максимум операций в одном batch |
| `VONTAQ_FS_MAX_BATCH_PAYLOAD_BYTES` | максимум decoded write payload в одном batch |
| `VONTAQ_FS_READ_MANY_MAX_ITEMS` | максимум paths в одном bounded `readMany()` request |
| `VONTAQ_FS_READ_MANY_MAX_ITEM_BYTES` | максимум размера одного item для `readMany()` |
| `VONTAQ_FS_READ_MANY_MAX_RESPONSE_BYTES` | максимум aggregate bytes ответа `readMany()` |

В SDK v0.2.0 file safety ceiling — 16 GiB, стандартный materialization ceiling — 64 MiB, максимум batch operations — 64, batch payload ceiling — 512 KiB. Интеграции должны импортировать константы, а не дублировать числа.

## Protocol compatibility

```ts
import {
  VONTAQ_FS_PROTOCOL_MIN,
  VONTAQ_FS_PROTOCOL_MAX,
  VONTAQ_FS_STORAGE_FORMAT_VERSION,
} from '@vontaq/fs';
```

SDK проверяет совместимость при подключении. Несовместимый runtime возвращает `PROTOCOL_INCOMPATIBLE`.

VontaqFS 0.2 сохраняет wire protocol `1` и storage/registry format `1`. Существующие вызовы SDK 0.1 совместимы с runtime 0.2. При подключении SDK 0.2 к старому совместимому runtime новые optional calls нужно проверять по capabilities; неподдерживаемый вызов явно возвращает `CAPABILITY_UNAVAILABLE`.
