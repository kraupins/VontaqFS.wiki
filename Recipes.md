# Recipes / Практические сценарии

> **Since VontaqFS 0.2.3 / Начиная с 0.2.3:** Authorized binary PUT/POST streaming and status-based recovery require compatible Runtime/Desktop/SDK versions (0.2.3 or newer). Previously approved pairings remain PUT-only until reauthorization. [Transport & Recovery](PUT-POST-Transport-and-Recovery) explains permissions and registry v2 migration.


## EN

## Store one project per Figma document

Assuming the Figma main host adapter has already been created and `await host.ready()` has completed:

```ts
const binding = await bindFigmaDocument(figma, { secureRandom: host.secureRandom });
const workspace = await client.workspace(binding.id, {
  displayName: binding.displayName,
});

await workspace.files.writeJSON('/state.json', projectState);
const generated = await workspace.generated();
await generated.writeTree(renderedFiles);
```

## Export a custom format

```ts
await client.formats.register({
  id: 'my-format',
  extension: '.myfmt',
  displayName: 'My Format',
  contentType: 'application/x-my-format',
  opaque: true,
});

const bytes = encodeMyFormat(model);
await client.writeFile('/exports/model.myfmt', bytes, {
  metadata: { formatId: 'my-format', opaque: true },
});

await client.defaultSpace.export('/exports/model.myfmt', {
  mode: 'file',
  conflict: 'ask',
});
```

## Re-export generated content efficiently

```ts
const destination = await client.destinations.create({
  label: 'Generated output',
  capability: 'write',
});

await generated.writeTree(files);
await generated.export('/site', {
  mode: 'directory',
  destinationId: destination.id,
  conflict: 'update-changed',
  bookkeeping: 'internal',
  prune: 'tracked',
  trackingKey: 'generated-site',
  directoryLayout: 'contents',
});
```

## Save an export button configuration

```ts
const preset = await client.exportPresets.save({
  name: 'Export ZIP',
  destinationId: destination.id,
  sourcePath: '/project',
  mode: 'archive',
  archiveFormat: 'zip',
  conflict: 'replace',
});

// Later
await client.defaultSpace.exportPreset(preset, {
  progress: { presentation: 'vontaqfs' },
});
```

## Safe concurrent settings update

```ts
const current = await client.kv.get<Settings>('settings');
await client.kv.set('settings', next, {
  ifVersion: current?.version,
  ifMatch: current?.etag,
});
```

On `CONFLICT`, re-read and resolve rather than overwriting newer state.

## Large binary transform without materializing the input

```ts
const reader = await client.files.createReader('/input.bin');
const writer = await client.files.createWriter('/output.bin');

try {
  for (;;) {
    const chunk = await reader.read();
    if (!chunk) break;
    await writer.write(transform(chunk));
  }
  await writer.commit();
} catch (error) {
  await writer.abort();
  throw error;
} finally {
  await reader.close();
}
```

## Migration with rollback point

```ts
const snapshot = await space.snapshots.create('Before schema v2');
try {
  await migrate(space);
} catch (error) {
  await space.snapshots.restore(snapshot.id);
  throw error;
}
```

## React to changes safely

```ts
const stop = await space.watch('/project', event => {
  if (event.eventType === 'overflow-resync-required') {
    void fullReload();
    return;
  }
  void applyEvent(event);
});
```

---

---

## RU

## Один workspace проекта на документ Figma

Предполагается, что Figma main host adapter уже создан и `await host.ready()` успешно завершён:

```ts
const binding = await bindFigmaDocument(figma, { secureRandom: host.secureRandom });
const workspace = await client.workspace(binding.id, {
  displayName: binding.displayName,
});

await workspace.files.writeJSON('/state.json', projectState);
const generated = await workspace.generated();
await generated.writeTree(renderedFiles);
```

Стабильный document binding подходит в качестве ключа workspace: после обычного restart плагина приложение получает тот же логический project scope.

## Экспорт пользовательского формата

```ts
await client.formats.register({
  id: 'my-format',
  extension: '.myfmt',
  displayName: 'My Format',
  contentType: 'application/x-my-format',
  opaque: true,
});

const bytes = encodeMyFormat(model);
await client.writeFile('/exports/model.myfmt', bytes, {
  metadata: { formatId: 'my-format', opaque: true },
});

await client.defaultSpace.export('/exports/model.myfmt', {
  mode: 'file',
  conflict: 'ask',
});
```

Семантикой формата управляет приложение; VontaqFS хранит и переносит bytes без изменения.

## Эффективный повторный экспорт сгенерированного содержимого

```ts
const destination = await client.destinations.create({
  label: 'Website export',
  capability: 'write',
});

await generated.writeTree(files);
await generated.export('/site', {
  mode: 'directory',
  destinationId: destination.id,
  conflict: 'update-changed',
  bookkeeping: 'internal',
  prune: 'tracked',
  trackingKey: 'site-main',
  directoryLayout: 'contents',
});
```

`tracked` prune удаляет только stale files из того же tracking scope, если пользователь не изменил их после предыдущего export.

## Сохранить конфигурацию кнопки экспорта

```ts
const preset = await client.exportPresets.save({
  name: 'Export ZIP',
  destinationId: destination.id,
  mode: 'archive',
  sourcePath: '/site',
  archiveFormat: 'zip',
  conflict: 'replace',
});

await client.defaultSpace.exportPreset(preset, {
  progress: { presentation: 'vontaqfs' },
});
```

Preset позволяет сохранить пользовательскую export-конфигурацию без хранения абсолютного пути ОС.

## Безопасное конкурентное обновление настроек

```ts
const current = await client.kv.get<Settings>('settings');
await client.kv.set('settings', next, {
  ifVersion: current?.version,
});
```

При `CONFLICT` перечитайте актуальное значение, выполните merge и повторите запись явно.

## Преобразование большого binary без полной materialization

```ts
const reader = await client.files.createReader('/input.bin');
const writer = await client.files.createWriter('/output.bin');

try {
  while (true) {
    const chunk = await reader.read();
    if (chunk.byteLength === 0) break;
    await writer.write(transform(chunk));
  }
  await writer.commit();
} catch (error) {
  await writer.abort().catch(() => {});
  throw error;
} finally {
  await reader.close();
}
```

Такой flow не требует держать весь входной файл в памяти.

## Миграция с точкой отката

```ts
const snapshot = await space.snapshots.create('Before schema v2');
try {
  await migrate(space);
} catch (error) {
  await space.snapshots.restore(snapshot.id);
  throw error;
}
```

Snapshot полезен перед разрушительной миграцией application-owned data.

## Безопасная реакция на изменения

```ts
const stop = await space.watch('/project', event => {
  if (event.eventType === 'overflow-resync-required') {
    void reloadProjectState();
    return;
  }
  void applyEvent(event);
});
```

После overflow/resync интеграция должна перечитать authoritative state, а не пытаться локально восстановить пропущенный список events.
