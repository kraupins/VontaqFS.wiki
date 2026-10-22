# Public TypeScript SDK API reference

**Language:** [EN](API-Reference) | [RU](API-Reference-RU)

---

Package: **`@vontaq/fs@0.2.5`** (`@vontaq/fs/figma` is an optional Figma-specific adapter). APIs below are exported/public; use TypeScript declarations as the exact source for option types and result shapes.

### Connection & top-level `VontaqFS`

| API | Purpose |
|---|---|
| `VontaqFS.connect(options)` | Discover, pair/authorize, open default space |
| `fs.status()` / `fs.capabilities()` | Runtime status and negotiated feature map |
| `fs.openSpace(options)` / `fs.listSpaces()` | Manage app-owned spaces |
| `fs.workspace(key, options?)` | Group related persistent/cache/generated/index spaces |
| `fs.files`, `fs.kv`, `fs.defaultSpace` | Default persistent space handles |
| `fs.formats`, `fs.destinations`, `fs.exportPresets` | Format descriptors, directory grants, presets |
| `fs.watch(path,callback,options?)` | Events in default space; returns unsubscribe |
| `fs.close()` | Close the connection; data survives |
| `fs.receiptStatus(scope,requestId)` | Read current authenticated receipt status |
| `fs.retainedOperationStatus(id)` / `fs.retainedStreamStatus(spaceId,requestId)` / `fs.retainedReceiptStatus(scope,id)` | Authenticated retained outcome access |
| `VontaqFS.lookupRetainedOperation(options,id)` / `.lookupRetainedStream(options,spaceId,id)` / `.lookupRetainedReceipt(options,scope,id)` | Verify retained history using original paired identity without new pairing |
| `resetPairingState(stateStore)` | Explicitly discard local SDK pairing credential only |

**`VontaqFSConnectOptions`**: `application`, `stateStore`; optionally `supportedChunkMethods`, `onPairingRequired`, compatible `transport`/`secureRandom`, timeout overrides and *development-only* `developmentEndpoint`.

### Files API: `space.files` / `fs.files`

| Method | Result / role |
|---|---|
| `stat(path)`, `exists(path)` | `FileInfo \| null`, boolean |
| `readFile(path,options?)`, `readText`, `readJSON<T>` | Bytes, UTF-8 string, parsed JSON |
| `readMany(paths,options?)` | Bounded per-path success/failure result |
| `writeFile(path,bytes,options?)`, `writeText`, `writeJSON` | File metadata, optional `ifMatch` |
| `copy(from,to,options?)`, `move(from,to,options?)` | Confirmed file counts (not atomic batch) |
| `delete(path,{recursive?,ifMatch?,...})` | Confirmed deleted count |
| `createReader(path)` | `read(): Promise<Uint8Array \| null>`, `close()` |
| `createWriter(path,{declaredSize?,...})` | `write(chunk)`, `commit()`, `abort()`, `status()` |

### KV, spaces and batch

- `space.kv.get<T>(key)`, `.set(key,value,{ifVersion?,ifMatch?})` — versioned JSON-compatible values.
- `space.clear(options?)` — **only** cache/temporary; persistent spaces reject clear.
- `space.batch(operations,options?)`, `space.resumeBatch(operations,{operationId,...})` — **ordered, non-atomic**; original child request IDs required for resume.
- `space.writeTree(entries,options?)`, `space.resumeWriteTree(entries,{operationId,...})` — small-file grouping with streaming for large payloads; partial results possible.
- `space.watch(path,callback,{waitMs?,onError?})` — filtered event polling; `overflow-resync-required` requires refresh.
- `workspace.persistent`, `.cache()`, `.generated()`, `.index()` — ordinary categorized spaces.

### Native IO, snapshots, formats

| Surface | Methods |
|---|---|
| `fs.destinations` | `create({label?,capability?})`, `list()`, `revoke(id)` |
| `fs.exportPresets` | `save(options)`, `list()`, `delete(id)` |
| `space.export(source,options)` / `space.exportPreset(preset,options?)` | Native OS export with picker/saved destination |
| `space.resumeExport(source, options)` | Explicit continuation with original request/operation ID and grant |
| `space['import'](options)` / `space.resumeImport(options)` | Native import or explicit saved-grant resume |
| `space.snapshots` | `create(label?, options?)`, `list()`, `get(id)`, `restore(id,options?)`, `delete(id)` |
| `fs.formats` | `register(descriptor)`, `list()`, `delete(id)` |

### Options, errors and behavior

`OperationOptions`: `signal?: AbortSignal`, `progress?: { presentation?, onProgress? }`. `FileWriteOptions`: `ifMatch?`, `metadata?`. `FileDeleteOptions`: `recursive?`, `ifMatch?`. `NativeExportOptions`: `mode`, `destinationId?`, `conflict?`, `format?`, `archiveName?`, `bookkeeping?`, `prune?`, `trackingKey?`, `directoryLayout?`, optional stable IDs. `NativeImportOptions`: `mode`, `sourceId?`, relative `sourcePaths?`, `targetPath?`, `conflict?`, optional stable IDs. Check exact literal unions and result types in `packages/sdk/src/index.ts` and `protocol.ts`.

Use `VontaqFSError.code` / `isVontaqFSError()`. No public SDK method directly deletes a whole application record. Avoid raw Runtime endpoints for normal integrations. Public types **do not imply** production `durableReplay` is enabled.

Further detail: [Getting started](Getting-Started), [Batch](Batch-and-WriteTree), [Recovery](PUT-POST-Transport-and-Recovery), [Security](Security-Model).

---

[Documentation home](Home) · [Russian home](Home-RU)
