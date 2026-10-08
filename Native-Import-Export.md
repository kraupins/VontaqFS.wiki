# Native Import and Export / Native import и export

## EN

Native import/export crosses the VontaqFS logical storage boundary and therefore requires user-controlled filesystem access.

## Saved directory grants

```ts
const grant = await client.destinations.create({
  label: 'Project folder',
  capability: 'read-write',
});
```

Capabilities:

- `read`
- `write`
- `read-write`

A previous opaque destination can be used only as the next picker location hint:

```ts
const nextGrant = await client.destinations.create({
  label: 'Project folder',
  capability: 'read-write',
  initialDestinationId: previousGrant.id,
  reuseInitialIfSame: true,
});
```

`initialDestinationId` never exposes the physical path. With `reuseInitialIfSame: true`, the runtime may return the same grant only when the user selects the same canonical directory and the existing application-owned grant is still active and sufficient. Picker cancellation is reported as `USER_CANCELLED`.

Grant state is represented by `DestinationGrant.status`, for example `available`, `revoked`, `permission-lost`, `missing`, `read-only`, or `needs-user-action`.

List/revoke:

```ts
const grants = await client.destinations.list();
await client.destinations.revoke(grant.id);
```

Revoking the grant removes access; it does not delete external files.

## Export modes

```ts
await space.export(source, {
  mode: 'file' | 'files' | 'directory' | 'archive',
  destinationId,
  conflict,
});
```

If `destinationId` is omitted, VontaqFS can ask the user for a one-off destination.

`NativeExportReport` reports added/changed/skipped/unchanged/conflicts/deleted counts, exported bytes, guarantee, and manifest status.

### Native export 0.2 options

```ts
await space.export('/runs/run-123', {
  mode: 'directory',
  destinationId: grant.id,
  conflict: 'update-changed',
  bookkeeping: 'internal',
  prune: 'tracked',
  trackingKey: 'project-main-export',
  directoryLayout: 'contents',
});
```

- `bookkeeping?: 'destination' | 'internal'` — default `destination`. `internal` keeps VontaqFS technical tracking/journal state outside the user-selected folder.
- `prune?: 'none' | 'tracked'` — default `none`. `tracked` removes only stale paths from the previous authoritative tracking scope when the destination file still matches the checksum previously written by VontaqFS. User-modified and untracked files are preserved.
- `trackingKey?: string` — opaque application-owned tracking scope, 1–256 characters without control characters.
- `directoryLayout?: 'preserve' | 'contents'` — default `preserve`. `contents` is valid for one directory source and exports its children directly into the destination root.

Native export is **file-atomic**, not a whole-directory transaction. Concurrent operations targeting the same canonical destination root report `DESTINATION_BUSY`. If source bytes change after selection but before replacement, the operation reports `EXPORT_SOURCE_CHANGED` and does not replace that destination target. If a started tracked operation disappears after runtime restart/loss, the SDK reports `OPERATION_LOST`; uncertain exports are not automatically retried.

## Import through the native picker

```ts
await space.import({
  mode: 'file',
  targetPath: '/imports',
  conflict: 'ask',
});
```

## Import from a saved read-capable grant

```ts
await space.import({
  mode: 'files',
  sourceId: grant.id,
  sourcePaths: ['folder/a.bin', 'folder/b.bin'],
  targetPath: '/imports',
  conflict: 'replace',
});
```

`sourcePaths` must be safe relative POSIX-style paths inside the saved grant. Absolute paths, backslashes, empty segments, `.` and `..` are rejected.

For `file`/`archive` import from a saved directory, exactly one `sourcePath` is required. `files` requires at least one path. Directory import may import the whole granted root.

Import conflict policies:

- `replace`
- `skip`
- `rename`
- `ask`

ZIP import is defense-in-depth checked by the runtime; unsafe archive paths are not extracted into VontaqFS.

---

---

## RU

Native import/export пересекает границу логического storage VontaqFS, поэтому доступ к файловой системе ОС всегда контролируется пользователем.

## Сохранённые directory grants

```ts
const grant = await client.destinations.create({
  label: 'Exports',
  capability: 'read-write',
});
```

Capabilities доступа:

- `read`
- `write`
- `read-write`

Интеграция получает opaque grant ID, а не абсолютный путь ОС.

Предыдущий opaque destination можно передать только как initial-location hint для следующего picker:

```ts
const next = await client.destinations.create({
  initialDestinationId: grant.id,
  reuseInitialIfSame: true,
  capability: 'write',
});
```

`initialDestinationId` не раскрывает physical path. При `reuseInitialIfSame: true` runtime может вернуть тот же grant только если пользователь выбрал ту же canonical directory, старый application-owned grant всё ещё активен и имеет достаточный capability. Отмена picker возвращает `USER_CANCELLED`.

## Режимы export

```ts
await space.export('/generated', {
  mode: 'directory',
  destinationId: grant.id,
  conflict: 'update-changed',
});
```

Поддерживаются режимы `file`, `files`, `directory`, `archive`.

`NativeExportReport` содержит counts added/changed/skipped/unchanged/conflicts/deleted, объём exported bytes, guarantee и status manifest.

### Параметры native export 0.2

```ts
await space.export('/runs/run-123', {
  mode: 'directory',
  destinationId: grant.id,
  conflict: 'update-changed',
  bookkeeping: 'internal',
  prune: 'tracked',
  trackingKey: 'project-main-export',
  directoryLayout: 'contents',
});
```

- `bookkeeping?: 'destination' | 'internal'` — по умолчанию `destination`. `internal` хранит техническое tracking/journal state VontaqFS вне пользовательской папки.
- `prune?: 'none' | 'tracked'` — по умолчанию `none`. `tracked` удаляет только stale paths предыдущего authoritative tracking scope, если destination file всё ещё совпадает с checksum, ранее записанным VontaqFS. Изменённые пользователем и untracked files сохраняются.
- `trackingKey?: string` — opaque application-owned tracking scope, 1–256 символов без control characters.
- `directoryLayout?: 'preserve' | 'contents'` — по умолчанию `preserve`. `contents` работает для одного directory source и экспортирует его содержимое прямо в destination root.

Native export гарантирует **file-atomic**, а не whole-directory transaction. Параллельный export в один canonical destination root возвращает `DESTINATION_BUSY`. Если source bytes изменились после выбора, но до replacement, возвращается `EXPORT_SOURCE_CHANGED`, а destination target не заменяется. Если уже запущенная tracked operation исчезла после restart/loss runtime, SDK возвращает `OPERATION_LOST`; такой неопределённый export автоматически не повторяется.

## Import через native picker

В scanner-constrained Figma bundle используйте bracket syntax:

```ts
await space["import"]({
  mode: 'file',
  targetPath: '/imports',
  conflict: 'ask',
});
```

В обычной среде совместим и вызов `space.import(...)`.

## Import из сохранённого read-capable grant

```ts
await space["import"]({
  mode: 'files',
  sourceId: grant.id,
  sourcePaths: ['assets/a.png', 'assets/b.png'],
  targetPath: '/imports',
  conflict: 'replace',
});
```

`sourcePaths` должны быть безопасными относительными POSIX-style путями внутри grant. Absolute paths, backslashes, пустые segments, `.` и `..` отклоняются.

Для `file`/`archive` import из сохранённой directory нужен ровно один `sourcePath`. Для `files` — минимум один. Directory import может импортировать весь granted root.

Политики конфликтов import:

- `replace`
- `skip`
- `rename`
- `ask`

ZIP import дополнительно валидируется runtime; небезопасные archive paths не извлекаются в VontaqFS.
