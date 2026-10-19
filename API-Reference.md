# API Reference / Справочник API

> **Since VontaqFS 0.2.3 / Начиная с 0.2.3:** Authorized binary PUT/POST streaming and status-based recovery require compatible Runtime/Desktop/SDK versions (0.2.3 or newer). Previously approved pairings remain PUT-only until reauthorization. [Transport & Recovery](PUT-POST-Transport-and-Recovery) explains permissions and registry v2 migration.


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
- `watch(path, callback, options?): Promise<Unsubscribe>` — space по умолчанию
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
- `clear(options?): Promise<SpaceClearReport>` — only `cache` / `temporary`; persistent spaces are rejected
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

Default fetch-based implementation of `VontaqFSTransport`. In `0.2.1`, request timing is purpose-aware: discovery and long-poll requests may use hard deadlines, while authenticated operational requests use no hard timeout when `requestTimeoutMs` is omitted.

## Files API

```ts
interface FileAPI {
  stat(path: string): Promise<FileInfo | null>;
  exists(path: string): Promise<boolean>;
  readFile(path: string, options?: FileReadOptions): Promise<Uint8Array>;
  readMany(paths: readonly string[], options?: FileReadOptions): Promise<ReadManyReport>;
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

`ReadManyReport` contains per-path results: `{ path, ok: true, bytes, file }` or `{ path, ok: false, error }`, plus completed/failed/total byte counts. It is bounded by the exported `VONTAQ_FS_READ_MANY_*` constants and requires the `bulk-read` capability.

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

`CreateDestinationOptions`: optional `label`, optional `capability: 'read' | 'write' | 'read-write'`, optional opaque `initialDestinationId`, optional `reuseInitialIfSame`. Picker cancellation is `USER_CANCELLED`.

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
- `bookkeeping?: 'destination' | 'internal'` (default `destination`)
- `prune?: 'none' | 'tracked'` (default `none`)
- `trackingKey?: string` (opaque application-owned tracking scope)
- `directoryLayout?: 'preserve' | 'contents'` (default `preserve`)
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

Top-level helper: `resetPairingState(stateStore): Promise<void>` — explicit removal of only the saved pairing credential; client/application identity and VontaqFS data are preserved.

`ClientStateStore`: `get`, `set`, optional `delete`.

`VontaqFSSecureRandomSource`: synchronous `getRandomValues(target: Uint8Array): Uint8Array`. The source must be cryptographically secure; no weak fallback is used.

`VontaqFSTransport`: `request(VontaqFSHttpRequest)`.

`VontaqFSHttpRequest` includes method, URL, headers, optional text/binary body, response type, `timeoutMs`, request `purpose`, and `timeoutMode`.

`VontaqFSConnectOptions` includes:

- `application`, `stateStore`;
- optional `developmentEndpoint`, `transport`;
- `pairingPollIntervalMs`, `pairingTimeoutMs`;
- `requestTimeoutMs`, `discoveryTimeoutMs`;
- `secureRandom`;
- `retryCount`, `materializationLimitBytes`;
- `onPairingRequired`.

If `requestTimeoutMs` is omitted, authenticated operational requests do not use an arbitrary hard wall-clock timeout. `discoveryTimeoutMs` remains bounded for endpoint discovery.

## Figma entry point

From `@vontaq/fs/figma`:

- `FigmaClientStateStore`
- `getFigmaClientIdentity(figma, options?)`
- `createFigmaConnectOptions(figma, options?)`
- `createFigmaMainHostAdapter(options)`
- `handleVontaqFSFigmaUiMessage(message, options)`
- `bindFigmaDocument(figma, options?)`
- `VONTAQ_FS_FIGMA_NETWORK_ACCESS`
- `createVontaqFSFigmaNetworkAccess()`
- `FigmaMainHostAdapter`
- `FigmaMainHostAdapterOptions`
- `FigmaUiHostOptions`
- `FigmaClientStorageLike`
- `FigmaDocumentNodeLike`
- `FigmaApiLike`
- `FigmaDocumentBinding`
- `FigmaDocumentBindingOptions`
- `FigmaConnectOptions`

The release-gated Figma Plugin path uses `createFigmaMainHostAdapter()` in plugin main and `handleVontaqFSFigmaUiMessage()` in the UI iframe.

## Error utilities

- `VontaqFSError`
- `VontaqFSErrorCode`
- `VONTAQ_FS_ERROR_CODES`
- `isVontaqFSError(value)`
- `normalizeErrorCode(value)`

## Protocol/data types

The main entry point re-exports protocol types/constants including `ClientIdentity`, `RuntimeStatus`, `SpaceInfo`, `FileInfo`, `KeyValueEntry`, format descriptors, native import/export reports, `ReadManyReport`, `SpaceClearReport`, snapshot types, batch/writeTree types, runtime event types, stream wire types, capability IDs, and protocol/limit constants including `VONTAQ_FS_READ_MANY_MAX_ITEMS`, `VONTAQ_FS_READ_MANY_MAX_ITEM_BYTES`, and `VONTAQ_FS_READ_MANY_MAX_RESPONSE_BYTES`.

---

## RU

Эта страница перечисляет публичную поверхность SDK пакетов `@vontaq/fs` и `@vontaq/fs/figma`.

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
- `readFile`, `writeFile`, `readText`, `writeText`, `readJSON`, `writeJSON` — удобные обёртки над `files` space по умолчанию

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
- `clear(options?): Promise<SpaceClearReport>` — только `cache` / `temporary`; постоянные spaces отклоняются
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

Стандартная реализация `VontaqFSTransport` на базе `fetch`. В `0.2.1` timing зависит от назначения запроса: discovery и long-poll могут иметь hard deadline, а authenticated operational requests не получают hard timeout, если `requestTimeoutMs` не задан.

## Files API

```ts
interface FileAPI {
  stat(path: string): Promise<FileInfo | null>;
  exists(path: string): Promise<boolean>;
  readFile(path: string, options?: FileReadOptions): Promise<Uint8Array>;
  readMany(paths: readonly string[], options?: FileReadOptions): Promise<ReadManyReport>;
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

- `FileWriteOptions`: параметры операции + `ifMatch`, `metadata`
- `FileDeleteOptions`: параметры операции + `recursive`, `ifMatch`
- `FileCopyOptions`: параметры операции + `overwrite`
- `FileMoveOptions`: параметры операции + `overwrite`, `ifMatch`

`FileMetadataInput`: `contentType?`, `formatId?`, `opaque?`.

`ReadManyReport` содержит отдельный результат для каждого path: `{ path, ok: true, bytes, file }` или `{ path, ok: false, error }`, а также completed/failed/total byte counts. API ограничен экспортируемыми `VONTAQ_FS_READ_MANY_*` constants и требует capability `bulk-read`.

`FileInfo`: `path`, `version`, `etag`, `size`, `updatedAtMs` и необязательные metadata fields.

## KV API

```ts
interface KeyValueAPI {
  get<T = unknown>(key: string): Promise<KeyValueEntry<T> | null>;
  set<T = unknown>(key: string, value: T, options?: KeyValueWriteOptions): Promise<KeyValueEntry<T>>;
}
```

`KeyValueWriteOptions`: `ifVersion?`, `ifMatch?`.

## API форматов

```ts
interface FormatAPI {
  register(descriptor: FormatDescriptorInput): Promise<FormatDescriptor>;
  list(): Promise<readonly FormatDescriptor[]>;
  delete(id: string): Promise<boolean>;
}
```

Входной descriptor содержит `id`, необязательные `extension`, `contentType`, `opaque` и обязательный `displayName`.

## API destinations

```ts
interface DestinationAPI {
  create(options?: CreateDestinationOptions): Promise<DestinationGrant>;
  list(): Promise<readonly DestinationGrant[]>;
  revoke(destinationId: string): Promise<boolean>;
}
```

`CreateDestinationOptions`: необязательный `label`, необязательный `capability: 'read' | 'write' | 'read-write'`, необязательный opaque `initialDestinationId`, необязательный `reuseInitialIfSame`. Отмена picker возвращает `USER_CANCELLED`.

## API export presets

```ts
interface ExportPresetAPI {
  save(options: SaveExportPresetOptions): Promise<ExportPreset>;
  list(): Promise<readonly ExportPreset[]>;
  delete(id: string): Promise<boolean>;
}
```

`SaveExportPresetOptions`: `id?`, `name`, `destinationId`, `mode`, `conflict?`, `sourcePath`, `archiveFormat?: 'zip'`.

## API snapshots

```ts
interface SnapshotAPI {
  create(label?: string, options?: OperationOptions): Promise<SnapshotInfo>;
  list(): Promise<readonly SnapshotInfo[]>;
  get(snapshotId: string): Promise<SnapshotInfo | null>;
  restore(snapshotId: string, options?: OperationOptions): Promise<SnapshotRestoreReport>;
  delete(snapshotId: string): Promise<boolean>;
}
```

## Потоковое чтение и запись

`VontaqFSReader`: `streamId`, `file`, `read()`, `close()`.

`VontaqFSWriter`: `streamId`, `bytesWritten`, `write(chunk)`, `commit()`, `abort()`.

## Параметры операций

```ts
interface OperationOptions {
  progress?: {
    presentation?: 'silent' | 'client' | 'vontaqfs';
    onProgress?: (progress: OperationProgress) => void | Promise<void>;
  };
  signal?: AbortSignal;
}
```

`OperationProgress` содержит ID/kind/phase/presentation/status/cancellable и необязательные completion, byte/item totals, throughput, ETA, result и error.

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
- `bookkeeping?: 'destination' | 'internal'` (default `destination`)
- `prune?: 'none' | 'tracked'` (default `none`)
- `trackingKey?: string` (opaque application-owned tracking scope)
- `directoryLayout?: 'preserve' | 'contents'` (default `preserve`)
- поля прогресса и отмены операции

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
- поля прогресса и отмены операции

## Batch и writeTree

Варианты `BatchOperation`: `write-file`, `delete`, `copy`, `move`, `kv-set`.

`WriteTreeEntry`: `path`, `bytes`, необязательные `ifMatch` и `metadata`.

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

## Интерфейсы подключения

Top-level helper `resetPairingState(stateStore): Promise<void>` явно удаляет только сохранённый pairing credential; identity клиента/приложения и данные VontaqFS сохраняются.

`ClientStateStore`: `get`, `set`, необязательный `delete`.

`VontaqFSSecureRandomSource`: синхронный `getRandomValues(target: Uint8Array): Uint8Array`. Источник должен быть криптографически стойким; слабый fallback не используется.

`VontaqFSTransport`: `request(VontaqFSHttpRequest)`.

`VontaqFSHttpRequest` содержит method, URL, headers, optional text/binary body, response type, `timeoutMs`, назначение запроса (`purpose`) и `timeoutMode`.

`VontaqFSConnectOptions` включает:

- `application`, `stateStore`;
- необязательные `developmentEndpoint`, `transport`;
- `pairingPollIntervalMs`, `pairingTimeoutMs`;
- `requestTimeoutMs`, `discoveryTimeoutMs`;
- `secureRandom`;
- `retryCount`, `materializationLimitBytes`;
- `onPairingRequired`.

Если `requestTimeoutMs` не задан, authenticated operational requests не получают произвольный hard wall-clock timeout. `discoveryTimeoutMs` остаётся ограниченным для поиска runtime endpoints.

## Figma entry point

Из `@vontaq/fs/figma`:

- `FigmaClientStateStore`
- `getFigmaClientIdentity(figma, options?)`
- `createFigmaConnectOptions(figma, options?)`
- `createFigmaMainHostAdapter(options)`
- `handleVontaqFSFigmaUiMessage(message, options)`
- `bindFigmaDocument(figma, options?)`
- `VONTAQ_FS_FIGMA_NETWORK_ACCESS`
- `createVontaqFSFigmaNetworkAccess()`
- `FigmaMainHostAdapter`
- `FigmaMainHostAdapterOptions`
- `FigmaUiHostOptions`
- `FigmaClientStorageLike`
- `FigmaDocumentNodeLike`
- `FigmaApiLike`
- `FigmaDocumentBinding`
- `FigmaDocumentBindingOptions`
- `FigmaConnectOptions`

Release-gated Figma Plugin path использует `createFigmaMainHostAdapter()` в plugin main и `handleVontaqFSFigmaUiMessage()` в UI iframe.

## Утилиты ошибок

- `VontaqFSError`
- `VontaqFSErrorCode`
- `VONTAQ_FS_ERROR_CODES`
- `isVontaqFSError(value)`
- `normalizeErrorCode(value)`

## Protocol и типы данных

Основной entry point re-export'ит protocol types/constants, включая `ClientIdentity`, `RuntimeStatus`, `SpaceInfo`, `FileInfo`, `KeyValueEntry`, format descriptors, native import/export reports, `ReadManyReport`, `SpaceClearReport`, snapshot types, batch/writeTree types, runtime event types, stream wire types, capability IDs и protocol/limit constants, включая `VONTAQ_FS_READ_MANY_MAX_ITEMS`, `VONTAQ_FS_READ_MANY_MAX_ITEM_BYTES`, `VONTAQ_FS_READ_MANY_MAX_RESPONSE_BYTES`.
