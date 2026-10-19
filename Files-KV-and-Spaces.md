# Files, KV and Spaces / Files, KV и spaces

> **Since VontaqFS 0.2.3 / Начиная с 0.2.3:** Authorized binary PUT/POST streaming and status-based recovery require compatible Runtime/Desktop/SDK versions (0.2.3 or newer). Previously approved pairings remain PUT-only until reauthorization. [Transport & Recovery](PUT-POST-Transport-and-Recovery) explains permissions and registry v2 migration.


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

**Separate Desktop administration (unpublished 0.2.4 source candidate):** The user can delete any managed space via Desktop → Applications, or permanently remove an application record with all its VontaqFS-managed spaces and pairings. Both destructive actions require entering `DELETE` and cannot proceed with active/unresolved streams; application removal also requires disconnecting active sessions. They do not uninstall an external plugin or delete files previously exported outside VontaqFS. This functionality is not an SDK `space.clear()` replacement and is not part of the published 0.2.3 release.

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

---

## RU

## Files API по умолчанию

`client.files` и convenience-методы на `VontaqFS` работают с постоянным space по умолчанию.

```ts
await client.writeText('/notes/readme.txt', 'Hello');
const text = await client.readText('/notes/readme.txt');

await client.writeJSON('/settings.json', { theme: 'dark' });
const settings = await client.readJSON('/settings.json');
```

Основные методы:

- `stat(path)`
- `exists(path)`
- `readFile(path, options?)`
- `readMany(paths, options?)`
- `writeFile(path, bytes, options?)`
- `readText(path, options?)`
- `writeText(path, text, options?)`
- `readJSON(path, options?)`
- `writeJSON(path, value, options?)`
- `delete(path, options?)`
- `copy(from, to, options?)`
- `move(from, to, options?)`
- `createReader(path, options?)`
- `createWriter(path, options?)`

## Ограниченное чтение нескольких файлов

`readMany()` предназначен для заранее известных небольших путей:

```ts
const report = await client.files.readMany([
  '/settings.json',
  '/project/index.json',
]);
```

Запрос ограничен экспортируемыми `VONTAQ_FS_READ_MANY_*` constants. Слишком большой элемент возвращается как per-path failure, чтобы приложение могло перейти на обычное single-file/streaming чтение.

## Условные изменения файлов

Для optimistic concurrency используйте `etag`:

```ts
const current = await client.files.stat('/state.json');
await client.files.writeJSON('/state.json', nextState, {
  ifMatch: current?.etag,
});
```

При конфликте runtime возвращает `CONFLICT`; приложение должно перечитать актуальное состояние и выполнить merge/retry осознанно.

## Metadata файлов

При записи можно указать:

```ts
await client.files.writeFile('/model.bin', bytes, {
  metadata: {
    contentType: 'application/octet-stream',
    formatId: 'my-format',
    opaque: true,
  },
});
```

VontaqFS хранит bytes и presentation metadata независимо. `opaque: true` не меняет содержимое файла и не разрешает runtime интерпретировать пользовательский формат.

## KV API

`client.kv` хранит JSON-compatible значения в space по умолчанию:

```ts
await client.kv.set('settings', { theme: 'dark' });
const entry = await client.kv.get<{ theme: string }>('settings');
```

Для конкурентного обновления используйте `ifVersion` или `ifMatch` из предыдущего `KeyValueEntry`.

## Spaces

```ts
const space = await client.openSpace({
  key: 'project-data',
  storageClass: 'persistent',
  storageCategory: 'user-data',
  displayName: 'Project data',
});
```

Space изолирует files/KV/snapshots и имеет собственную identity.

Поддерживаемые high-level storage classes включают постоянные и disposable пространства. Для optional/newer categories проверяйте `client.capabilities()`.

### Очистка disposable spaces

```ts
await cacheSpace.clear();
```

`clear()` разрешён только для disposable `cache`/`temporary` spaces. SDK не позволяет случайно очистить persistent space через этот API.

**Отдельные операции Desktop (неопубликованный исходный кандидат 0.2.4):** пользователь может удалить любое управляемое хранилище через Desktop → Applications либо полностью удалить запись приложения вместе с его хранилищами и pairing. Обе опасные операции требуют ввода `DELETE` и недоступны при активных/незавершённых потоках; для удаления приложения нужно также отключить активные сессии. Внешний плагин не деинсталлируется, ранее экспортированные файлы ОС не удаляются. Это не замена SDK `space.clear()`; в опубликованном релизе 0.2.3 этих действий нет.

## Workspace helper

```ts
const workspace = await client.workspace('project-123', {
  displayName: 'Project 123',
});

await workspace.files.writeJSON('/state.json', state);
const cache = await workspace.cache();
const generated = await workspace.generated();
const index = await workspace.index();
```

Workspace группирует устойчивые application-owned spaces под стабильным ключом. Используйте стабильный key, связанный с реальной identity проекта/документа, а не случайное значение на каждый запуск.
