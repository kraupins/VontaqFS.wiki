# Capabilities and limits

**Language:** [EN](Capabilities-and-Limits) | [RU](Capabilities-and-Limits-RU)

---

VontaqFS versions: Desktop/Runtime **0.2.6**; public SDK `@vontaq/fs` **0.2.5**. The SDK discovers the local endpoint among **47833–47836**, negotiates HTTP protocol **v1**, and uses portable Storage Format **v1**. SQLite Registry **v3** is internal (not a portable project format).

### Selected SDK constants

| Public constant | Value |
|---|---:|
| `VONTAQ_FS_MATERIALIZATION_LIMIT_BYTES` | 64 MiB |
| `VONTAQ_FS_MAX_FILE_BYTES` | 16 GiB |
| `VONTAQ_FS_DIRECT_PAYLOAD_TARGET_BYTES` | 256 KiB |
| `VONTAQ_FS_STREAM_CHUNK_BYTES` | 256 KiB |
| `VONTAQ_FS_STREAM_CHUNK_MAX_BYTES` | 512 KiB |
| `VONTAQ_FS_MAX_BATCH_OPERATIONS` | 64 |
| `VONTAQ_FS_MAX_BATCH_PAYLOAD_BYTES` | 512 KiB |
| `VONTAQ_FS_READ_MANY_MAX_ITEMS` | 64 |
| `VONTAQ_FS_READ_MANY_MAX_ITEM_BYTES` | 256 KiB |
| `VONTAQ_FS_READ_MANY_MAX_RESPONSE_BYTES` | 4 MiB |
| `VONTAQ_FS_EVENT_LONG_POLL_MAX_MS` | 25,000 ms |

Use these **exported constants** from `@vontaq/fs` rather than duplicating numbers in your app. They are not a promise that every request of that size can succeed regardless of available disk, quota or grants.

### Feature negotiation and behavioral limits

- Call `await fs.capabilities()` before relying on an **optional** feature.
- `durableReplay` is not advertised in production. Do not enable a replay-specific code path just because a source type exists.
- `batch()` is ordered but **not atomic**; `writeTree()` can leave confirmed files after an error.
- `watch()` has finite event history. On overflow re-read authoritative state.
- `space.clear()` works for `cache` / `temporary`, not persistent spaces.
- Native folder access requires an authorized native picker/grant and is not equivalent to unrestricted OS filesystem access.
- Ordinary storage is local and works offline; update checks may use network access.

Exact `VontaqFSCapabilities` members and contracts: [API reference](API-Reference).

---

[Documentation home](Home) · [Russian home](Home-RU)
