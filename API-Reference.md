# API Reference / Справочник API

## EN

This page lists the public SDK surface from `@vontaq/fs` and `@vontaq/fs/figma`.

## Main classes

### `VontaqFS`

```ts
VontaqFS.connect(options: VontaqFSConnectOptions): Promise<VontaqFS>
```

Properties:

- `files: FileAPI`
- `kv: KeyValueAPI`
- `defaultSpace: VontaqFSSpace`
- `formats: FormatAPI`
- `destinations: DestinationAPI`
- `exportPresets: ExportPresetAPI`

Methods:

- `status(): Promise<RuntimeStatus>`
- `capabilities(): Promise<VontaqFSCapabilities>`
- `openSpace(options: OpenSpaceOptions): Promise<VontaqFSSpace>`
- `listSpaces(): Promise<readonly SpaceInfo[]>`
- `workspace(key, options?): Promise<VontaqFSWorkspace>`
- `watch(path, callback, options?): Promise<Unsubscribe>` — default space
- `close(): Promise<void>`
- `readFile`, `writeFile`, `readText`, `writeText`, `readJSON`, `writeJSON` — convenience wrappers over default `files`

### `VontaqFSSpace`

Properties/getters:

- `info: SpaceInfo`
- `files: FileAPI`
- `kv: KeyValueAPI`
- `snapshots: SnapshotAPI`
- `id`
- `key`
- `storageClass`
- `storageCategory`

Methods:

- `batch(operations, options?): Promise<BatchReport>`
- `writeTree(entries, options?): Promise<WriteTreeReport>`
- `export(source, options): Promise<NativeExportReport>`
- `exportPreset(preset, options?): Promise<NativeExportReport>`
- `import(options): Promise<NativeImportReport>`
- `watch(path, callback, options?): Promise<Unsubscribe>`
- `close(): Promise<void>`

### `VontaqFSWorkspace`

Properties:

- `key`
- `displayName`
- `storage` / `persistent: VontaqFSSpace`
- `files: FileAPI`
- `kv: KeyValueAPI`
- `snapshots: SnapshotAPI`
- `destinations: DestinationAPI`
- `exportPresets: ExportPresetAPI`

Methods:

- `cache(): Promise<VontaqFSSpace>`
- `generated(): Promise<VontaqFSSpace>`
- `index(): Promise<VontaqFSSpace>`

### `FetchTransport`

Default fetch-based implementation of `VontaqFSTransport`.

## File API

```ts
interface FileAPI {
  stat(path: string): Promise<FileInfo | null>;
  exists(path: string): Promise<boolean>;
  readFile(path: string, options?: FileReadOptions): Promise<Uint8Array>;
  writeFile(path: string, bytes: Uint8Array, options?: FileWriteOptions): Promise<FileInfo>;
  readText(path: string, options?: FileReadOptions): Promise<string>;
  writeText(path: string, value: string, options?: FileWriteOptions): Promise<FileInfo>;
  readJSON<T = unknown>(path: string, options?: FileReadOptions): Promise<T>;
  writeJSON(path: string, value: unknown, options?: FileWriteOptions): Promise<FileInfo>;
  delete(path: string, options?: FileDeleteOptions): Promise<{ deletedFiles: number }>;
  copy(from: string, to: string, options?: FileCopyOptions): Promise<{ copiedFiles: number }>;
  move(from: string, to: string, options?: FileMoveOptions): Promise<{ movedFiles: number }>;
  createReader(path: string, options?: FileReadOptions): Promise<VontaqFSReader>;
  createWriter(path: string, options?: FileWriteOptions & { declaredSize?: number }): Promise<VontaqFSWriter>;
}
```

Options:

- `FileWriteOptions`: operation options + `ifMatch`, `metadata`
- `FileDeleteOptions`: operation options + `recursive`, `ifMatch`
- `FileCopyOptions`: operation options + `overwrite`
- `FileMoveOptions`: operation options + `overwrite`, `ifMatch`

`FileMetadataInput`: `contentType?`, `formatId?`, `opaque?`.

`FileInfo`: `path`, `version`, `etag`, `size`, `updatedAtMs`, optional metadata fields.

## KV API

```ts
interface KeyValueAPI {
  get<T = unknown>(key: string): Promise<KeyValueEntry<T> | null>;
  set<T = unknown>(key: string, value: T, options?: KeyValueWriteOptions): Promise<KeyValueEntry<T>>;
}
```

`KeyValueWriteOptions`: `ifVersion?`, `ifMatch?`.

## Format API

```ts
interface FormatAPI {
  register(descriptor: FormatDescriptorInput): Promise<FormatDescriptor>;
  list(): Promise<readonly FormatDescriptor[]>;
  delete(id: string): Promise<boolean>;
}
```

Descriptor input: `id`, optional `extension`, `displayName`, optional `contentType`, optional `opaque`.

## Destination API

```ts
interface DestinationAPI {
  create(options?: CreateDestinationOptions): Promise<DestinationGrant>;
  list(): Promise<readonly DestinationGrant[]>;
  revoke(destinationId: string): Promise<boolean>;
}
```

`CreateDestinationOptions`: optional `label`, optional `capability: 'read' | 'write' | 'read-write'`.

## Export preset API

```ts
interface ExportPresetAPI {
  save(options: SaveExportPresetOptions): Promise<ExportPreset>;
  list(): Promise<readonly ExportPreset[]>;
  delete(id: string): Promise<boolean>;
}
```

`SaveExportPresetOptions`: `id?`, `name`, `destinationId`, `mode`, `conflict?`, `sourcePath`, `archiveFormat?: 'zip'`.

## Snapshot API

```ts
interface SnapshotAPI {
  create(label?: string, options?: OperationOptions): Promise<SnapshotInfo>;
  list(): Promise<readonly SnapshotInfo[]>;
  get(snapshotId: string): Promise<SnapshotInfo | null>;
  restore(snapshotId: string, options?: OperationOptions): Promise<SnapshotRestoreReport>;
  delete(snapshotId: string): Promise<boolean>;
}
```

## Streaming

`VontaqFSReader`: `streamId`, `file`, `read()`, `close()`.

`VontaqFSWriter`: `streamId`, `bytesWritten`, `write(chunk)`, `commit()`, `abort()`.

## Operation options

```ts
interface OperationOptions {
  progress?: {
    presentation?: 'silent' | 'client' | 'vontaqfs';
    onProgress?: (progress: OperationProgress) => void | Promise<void>;
  };
  signal?: AbortSignal;
}
```

`OperationProgress` exposes ID/kind/phase/presentation/status/cancellable plus optional completion, byte/item totals, throughput, ETA, result, and error.

## Native export

```ts
space.export(source: string | readonly string[], options: NativeExportOptions)
```

`NativeExportOptions`:

- `mode: 'file' | 'files' | 'directory' | 'archive'`
- `destinationId?`
- `conflict?: 'replace' | 'skip' | 'rename' | 'ask' | 'update-changed'`
- `format?: 'zip'`
- `archiveName?`
- operation progress/cancellation fields

## Native import

```ts
space.import(options: NativeImportOptions)
```

Options:

- `mode: 'file' | 'files' | 'directory' | 'archive'`
- `sourceId?`
- `sourcePaths?`
- `targetPath?`
- `conflict?: 'replace' | 'skip' | 'rename' | 'ask'`
- operation progress/cancellation fields

## Batch and writeTree

`BatchOperation` variants: `write-file`, `delete`, `copy`, `move`, `kv-set`.

`WriteTreeEntry`: `path`, `bytes`, optional `ifMatch`, optional `metadata`.

## Watch API

```ts
space.watch(path, callback, options?)
```

`WatchOptions`: `waitMs?`, `onError?`.

`RuntimeEventType`:

- `file-created`
- `file-changed`
- `file-deleted`
- `file-moved`
- `kv-changed`
- `permission-changed`
- `storage-removed`
- `runtime-shutting-down`
- `overflow-resync-required`

## Connection interfaces

`ClientStateStore`: `get`, `set`, optional `delete`.

`VontaqFSTransport`: `request(VontaqFSHttpRequest)`.

`VontaqFSConnectOptions`: application/state store plus discovery/transport/pairing/request/retry/materialization callbacks and limits.

## Figma entry point

From `@vontaq/fs/figma`:

- `FigmaClientStateStore`
- `getFigmaClientIdentity(figma, options?)`
- `createFigmaConnectOptions(figma, options?)`
- `bindFigmaDocument(figma)`
- `VONTAQ_FS_FIGMA_NETWORK_ACCESS`
- `createVontaqFSFigmaNetworkAccess()`
- `FigmaClientStorageLike`
- `FigmaDocumentNodeLike`
- `FigmaApiLike`
- `FigmaDocumentBinding`
- `FigmaConnectOptions`

## Error utilities

- `VontaqFSError`
- `VontaqFSErrorCode`
- `VONTAQ_FS_ERROR_CODES`
- `isVontaqFSError(value)`
- `normalizeErrorCode(value)`

## Protocol/data types

The main entry point re-exports protocol types/constants including `ClientIdentity`, `RuntimeStatus`, `SpaceInfo`, `FileInfo`, `KeyValueEntry`, format descriptors, native import/export reports, snapshot types, batch/writeTree types, runtime event types, stream wire types, and protocol/limit constants.

---

## RU

Эта страница перечисляет публичный SDK surface пакетов `@vontaq/fs` и `@vontaq/fs/figma`.

## Основные классы

### `VontaqFS`

```ts
VontaqFS.connect(options: VontaqFSConnectOptions): Promise<VontaqFS>
```

Свойства:

- `files: FileAPI`
- `kv: KeyValueAPI`
- `defaultSpace: VontaqFSSpace`
- `formats: FormatAPI`
- `destinations: DestinationAPI`
- `exportPresets: ExportPresetAPI`

Методы:

- `status(): Promise<RuntimeStatus>`
- `capabilities(): Promise<VontaqFSCapabilities>`
- `openSpace(options: OpenSpaceOptions): Promise<VontaqFSSpace>`
- `listSpaces(): Promise<readonly SpaceInfo[]>`
- `workspace(key, options?): Promise<VontaqFSWorkspace>`
- `watch(path, callback, options?): Promise<Unsubscribe>` — default space
- `close(): Promise<void>`
- `readFile`, `writeFile`, `readText`, `writeText`, `readJSON`, `writeJSON` — convenience wrappers над default `files`

### `VontaqFSSpace`

Свойства/getters:

- `info: SpaceInfo`
- `files: FileAPI`
- `kv: KeyValueAPI`
- `snapshots: SnapshotAPI`
- `id`
- `key`
- `storageClass`
- `storageCategory`

Методы:

- `batch(operations, options?): Promise<BatchReport>`
- `writeTree(entries, options?): Promise<WriteTreeReport>`
- `export(source, options): Promise<NativeExportReport>`
- `exportPreset(preset, options?): Promise<NativeExportReport>`
- `import(options): Promise<NativeImportReport>`
- `watch(path, callback, options?): Promise<Unsubscribe>`
- `close(): Promise<void>`

### `VontaqFSWorkspace`

Свойства:

- `key`
- `displayName`
- `storage` / `persistent: VontaqFSSpace`
- `files: FileAPI`
- `kv: KeyValueAPI`
- `snapshots: SnapshotAPI`
- `destinations: DestinationAPI`
- `exportPresets: ExportPresetAPI`

Методы:

- `cache(): Promise<VontaqFSSpace>`
- `generated(): Promise<VontaqFSSpace>`
- `index(): Promise<VontaqFSSpace>`

### `FetchTransport`

Стандартная fetch-based реализация `VontaqFSTransport`.

## File API

```ts
interface FileAPI {
  stat(path: string): Promise<FileInfo | null>;
  exists(path: string): Promise<boolean>;
  readFile(path: string, options?: FileReadOptions): Promise<Uint8Array>;
  writeFile(path: string, bytes: Uint8Array, options?: FileWriteOptions): Promise<FileInfo>;
  readText(path: string, options?: FileReadOptions): Promise<string>;
  writeText(path: string, value: string, options?: FileWriteOptions): Promise<FileInfo>;
  readJSON<T = unknown>(path: string, options?: FileReadOptions): Promise<T>;
  writeJSON(path: string, value: unknown, options?: FileWriteOptions): Promise<FileInfo>;
  delete(path: string, options?: FileDeleteOptions): Promise<{ deletedFiles: number }>;
  copy(from: string, to: string, options?: FileCopyOptions): Promise<{ copiedFiles: number }>;
  move(from: string, to: string, options?: FileMoveOptions): Promise<{ movedFiles: number }>;
  createReader(path: string, options?: FileReadOptions): Promise<VontaqFSReader>;
  createWriter(path: string, options?: FileWriteOptions & { declaredSize?: number }): Promise<VontaqFSWriter>;
}
```

Options:

- `FileWriteOptions`: operation options + `ifMatch`, `metadata`
- `FileDeleteOptions`: operation options + `recursive`, `ifMatch`
- `FileCopyOptions`: operation options + `overwrite`
- `FileMoveOptions`: operation options + `overwrite`, `ifMatch`

`FileMetadataInput`: `contentType?`, `formatId?`, `opaque?`.

`FileInfo`: `path`, `version`, `etag`, `size`, `updatedAtMs` и optional metadata fields.

## KV API

```ts
interface KeyValueAPI {
  get<T = unknown>(key: string): Promise<KeyValueEntry<T> | null>;
  set<T = unknown>(key: string, value: T, options?: KeyValueWriteOptions): Promise<KeyValueEntry<T>>;
}
```

`KeyValueWriteOptions`: `ifVersion?`, `ifMatch?`.

## Format API

```ts
interface FormatAPI {
  register(descriptor: FormatDescriptorInput): Promise<FormatDescriptor>;
  list(): Promise<readonly FormatDescriptor[]>;
  delete(id: string): Promise<boolean>;
}
```

Descriptor input: `id`, optional `extension`, `displayName`, optional `contentType`, optional `opaque`.

## Destination API

```ts
interface DestinationAPI {
  create(options?: CreateDestinationOptions): Promise<DestinationGrant>;
  list(): Promise<readonly DestinationGrant[]>;
  revoke(destinationId: string): Promise<boolean>;
}
```

`CreateDestinationOptions`: optional `label`, optional `capability: 'read' | 'write' | 'read-write'`.

## Export preset API

```ts
interface ExportPresetAPI {
  save(options: SaveExportPresetOptions): Promise<ExportPreset>;
  list(): Promise<readonly ExportPreset[]>;
  delete(id: string): Promise<boolean>;
}
```

`SaveExportPresetOptions`: `id?`, `name`, `destinationId`, `mode`, `conflict?`, `sourcePath`, `archiveFormat?: 'zip'`.

## Snapshot API

```ts
interface SnapshotAPI {
  create(label?: string, options?: OperationOptions): Promise<SnapshotInfo>;
  list(): Promise<readonly SnapshotInfo[]>;
  get(snapshotId: string): Promise<SnapshotInfo | null>;
  restore(snapshotId: string, options?: OperationOptions): Promise<SnapshotRestoreReport>;
  delete(snapshotId: string): Promise<boolean>;
}
```

## Streaming

`VontaqFSReader`: `streamId`, `file`, `read()`, `close()`.

`VontaqFSWriter`: `streamId`, `bytesWritten`, `write(chunk)`, `commit()`, `abort()`.

## Operation options

```ts
interface OperationOptions {
  progress?: {
    presentation?: 'silent' | 'client' | 'vontaqfs';
    onProgress?: (progress: OperationProgress) => void | Promise<void>;
  };
  signal?: AbortSignal;
}
```

`OperationProgress` содержит ID/kind/phase/presentation/status/cancellable и optional completion, byte/item totals, throughput, ETA, result и error.

## Native export

```ts
space.export(source: string | readonly string[], options: NativeExportOptions)
```

`NativeExportOptions`:

- `mode: 'file' | 'files' | 'directory' | 'archive'`
- `destinationId?`
- `conflict?: 'replace' | 'skip' | 'rename' | 'ask' | 'update-changed'`
- `format?: 'zip'`
- `archiveName?`
- operation progress/cancellation fields

## Native import

```ts
space.import(options: NativeImportOptions)
```

Options:

- `mode: 'file' | 'files' | 'directory' | 'archive'`
- `sourceId?`
- `sourcePaths?`
- `targetPath?`
- `conflict?: 'replace' | 'skip' | 'rename' | 'ask'`
- operation progress/cancellation fields

## Batch и writeTree

`BatchOperation` variants: `write-file`, `delete`, `copy`, `move`, `kv-set`.

`WriteTreeEntry`: `path`, `bytes`, optional `ifMatch`, optional `metadata`.

## Watch API

```ts
space.watch(path, callback, options?)
```

`WatchOptions`: `waitMs?`, `onError?`.

`RuntimeEventType`:

- `file-created`
- `file-changed`
- `file-deleted`
- `file-moved`
- `kv-changed`
- `permission-changed`
- `storage-removed`
- `runtime-shutting-down`
- `overflow-resync-required`

## Connection interfaces

`ClientStateStore`: `get`, `set`, optional `delete`.

`VontaqFSTransport`: `request(VontaqFSHttpRequest)`.

`VontaqFSConnectOptions`: application/state store плюс discovery/transport/pairing/request/retry/materialization callbacks и limits.

## Figma entry point

Из `@vontaq/fs/figma`:

- `FigmaClientStateStore`
- `getFigmaClientIdentity(figma, options?)`
- `createFigmaConnectOptions(figma, options?)`
- `bindFigmaDocument(figma)`
- `VONTAQ_FS_FIGMA_NETWORK_ACCESS`
- `createVontaqFSFigmaNetworkAccess()`
- `FigmaClientStorageLike`
- `FigmaDocumentNodeLike`
- `FigmaApiLike`
- `FigmaDocumentBinding`
- `FigmaConnectOptions`

## Error utilities

- `VontaqFSError`
- `VontaqFSErrorCode`
- `VONTAQ_FS_ERROR_CODES`
- `isVontaqFSError(value)`
- `normalizeErrorCode(value)`

## Protocol/data types

Основной entry point re-export'ит protocol types/constants, включая `ClientIdentity`, `RuntimeStatus`, `SpaceInfo`, `FileInfo`, `KeyValueEntry`, format descriptors, native import/export reports, snapshot types, batch/writeTree types, runtime event types, stream wire types и protocol/limit constants.
