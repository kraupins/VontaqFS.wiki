# Capabilities and Limits / Возможности и лимиты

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

At SDK v0.1.0 the file safety ceiling is 16 GiB, the default materialization ceiling is 64 MiB, batch count is 64, and batch payload ceiling is 512 KiB. Integrations should import the constants instead of duplicating the numeric values.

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
