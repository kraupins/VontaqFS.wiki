# Files, KV and Spaces / Files, KV и spaces

## EN

## Default file API

`client.files` and the convenience methods on `VontaqFS` operate on the default persistent space.

```ts
await client.files.writeText('/notes/a.txt', 'A');
const info = await client.files.stat('/notes/a.txt');
const exists = await client.files.exists('/notes/a.txt');
```

`FileAPI` methods:

- `stat(path)`
- `exists(path)`
- `readFile(path, options?)`
- `readMany(paths, options?)`
- `writeFile(path, bytes, options?)`
- `readText(path, options?)`
- `writeText(path, value, options?)`
- `readJSON<T>(path, options?)`
- `writeJSON(path, value, options?)`
- `delete(path, options?)`
- `copy(from, to, options?)`
- `move(from, to, options?)`
- `createReader(path, options?)`
- `createWriter(path, options?)`

## Bounded multi-file reads

For workloads that already know a bounded list of small logical paths, use one capability-gated request:

```ts
const report = await space.files.readMany([
  '/index/a.json',
  '/index/b.json',
], { signal });

for (const item of report.results) {
  if (item.ok) {
    console.log(item.path, item.file.etag, item.bytes);
  } else {
    console.warn(item.path, item.error.code);
  }
}
```

Each path succeeds or fails independently. `readMany()` is intentionally limited to the direct-small-file class and is bounded by `VONTAQ_FS_READ_MANY_MAX_ITEMS`, `VONTAQ_FS_READ_MANY_MAX_ITEM_BYTES`, and `VONTAQ_FS_READ_MANY_MAX_RESPONSE_BYTES`. Use normal single-file/streaming APIs for larger files. Older runtimes without `bulk-read` return `CAPABILITY_UNAVAILABLE`.

## Conditional file mutations

`writeFile`/`writeText`/`writeJSON` can use `ifMatch` with a previous ETag. `delete` and `move` also support `ifMatch` where defined by their options.

```ts
const before = await client.files.stat('/state.json');
if (!before) throw new Error('missing');

await client.writeJSON('/state.json', nextState, {
  ifMatch: before.etag,
});
```

On stale state the SDK surfaces `CONFLICT` rather than silently overwriting.

## File metadata

```ts
await client.writeFile('/models/item.model', bytes, {
  metadata: {
    contentType: 'application/x-example-model',
    formatId: 'example-model',
    opaque: true,
  },
});
```

Metadata is descriptive; it does not rewrite payload bytes.

## KV API

```ts
await client.kv.set('project:last-opened', { id: 'abc' });
const entry = await client.kv.get<{ id: string }>('project:last-opened');
```

`KeyValueEntry<T>` includes `value`, `version`, `etag`, and `updatedAtMs`. Conditional KV writes use `ifVersion` and/or `ifMatch`.

## Spaces

```ts
const space = await client.openSpace({
  key: 'preview-cache',
  storageClass: 'cache',
  storageCategory: 'generated',
  displayName: 'Preview Cache',
});
```

Storage classes:

- `persistent`
- `cache`
- `temporary`

Storage categories:

- `user-data`
- `generated`
- `index`
- `backup`
- `snapshot`
- `custom`

List visible application spaces:

```ts
const spaces = await client.listSpaces();
```

### Clear disposable spaces

```ts
await cache.clear({ signal });
```

`space.clear()` is available only for `cache` and `temporary` spaces. It clears managed Files/KV state in that application-owned space. Calling it on a `persistent` space is rejected. Older runtimes without `space-clear` return `CAPABILITY_UNAVAILABLE`.

## Workspace helper

```ts
const workspace = await client.workspace('document-123', {
  displayName: 'Document 123',
});

await workspace.files.writeJSON('/state.json', { version: 1 });
const cache = await workspace.cache();
const generated = await workspace.generated();
const index = await workspace.index();
```

`workspace.persistent` is the main user-data space. The helper is a deterministic SDK layer over ordinary categorized spaces; it does not create a separate storage subsystem.

---

## RU

## Default Files API

`client.files` и convenience-методы на `VontaqFS` работают с default persistent space.

```ts
await client.files.writeText('/notes/a.txt', 'A');
const info = await client.files.stat('/notes/a.txt');
const exists = await client.files.exists('/notes/a.txt');
```

Методы `FileAPI`:

- `stat(path)`
- `exists(path)`
- `readFile(path, options?)`
- `readMany(paths, options?)`
- `writeFile(path, bytes, options?)`
- `readText(path, options?)`
- `writeText(path, value, options?)`
- `readJSON<T>(path, options?)`
- `writeJSON(path, value, options?)`
- `delete(path, options?)`
- `copy(from, to, options?)`
- `move(from, to, options?)`
- `createReader(path, options?)`
- `createWriter(path, options?)`

## Bounded multi-file reads

Если приложение заранее знает ограниченный список небольших logical paths, их можно прочитать одним capability-gated запросом:

```ts
const report = await space.files.readMany([
  '/index/a.json',
  '/index/b.json',
], { signal });

for (const item of report.results) {
  if (item.ok) {
    console.log(item.path, item.file.etag, item.bytes);
  } else {
    console.warn(item.path, item.error.code);
  }
}
```

Каждый path имеет отдельный success/failure result. `readMany()` предназначен только для direct-small-file class и ограничен `VONTAQ_FS_READ_MANY_MAX_ITEMS`, `VONTAQ_FS_READ_MANY_MAX_ITEM_BYTES`, `VONTAQ_FS_READ_MANY_MAX_RESPONSE_BYTES`. Для больших файлов используйте обычный single-file/streaming API. Старый runtime без `bulk-read` возвращает `CAPABILITY_UNAVAILABLE`.

## Условные изменения файлов

`writeFile` / `writeText` / `writeJSON` поддерживают `ifMatch` с предыдущим ETag. `delete` и `move` также поддерживают `ifMatch`, когда это предусмотрено их options.

```ts
const before = await client.files.stat('/state.json');
if (!before) throw new Error('missing');

await client.writeJSON('/state.json', nextState, {
  ifMatch: before.etag,
});
```

При устаревшем состоянии SDK возвращает `CONFLICT`, а не молча перезаписывает более новую версию.

## Metadata файлов

```ts
await client.writeFile('/models/item.model', bytes, {
  metadata: {
    contentType: 'application/x-example-model',
    formatId: 'example-model',
    opaque: true,
  },
});
```

Metadata является описательной и не изменяет payload bytes.

## KV API

```ts
await client.kv.set('project:last-opened', { id: 'abc' });
const entry = await client.kv.get<{ id: string }>('project:last-opened');
```

`KeyValueEntry<T>` содержит `value`, `version`, `etag`, `updatedAtMs`. Для conditional KV writes используются `ifVersion` и/или `ifMatch`.

## Spaces

```ts
const space = await client.openSpace({
  key: 'preview-cache',
  storageClass: 'cache',
  storageCategory: 'generated',
  displayName: 'Preview Cache',
});
```

Storage classes:

- `persistent`
- `cache`
- `temporary`

Storage categories:

- `user-data`
- `generated`
- `index`
- `backup`
- `snapshot`
- `custom`

Список доступных приложению spaces:

```ts
const spaces = await client.listSpaces();
```

### Очистка disposable spaces

```ts
await cache.clear({ signal });
```

`space.clear()` разрешён только для `cache` и `temporary` spaces и очищает managed Files/KV state только в этом application-owned space. Для `persistent` вызов отклоняется. Старый runtime без `space-clear` возвращает `CAPABILITY_UNAVAILABLE`.

## Workspace helper

```ts
const workspace = await client.workspace('document-123', {
  displayName: 'Document 123',
});

await workspace.files.writeJSON('/state.json', { version: 1 });
const cache = await workspace.cache();
const generated = await workspace.generated();
const index = await workspace.index();
```

`workspace.persistent` — основное user-data space. Workspace — deterministic SDK layer поверх обычных categorized spaces, а не отдельная подсистема хранения.
