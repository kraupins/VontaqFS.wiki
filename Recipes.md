# Recipes / Практические сценарии

## EN

## Store one project per Figma document

```ts
const binding = await bindFigmaDocument(figma);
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

## RU

## Один project workspace на документ Figma

```ts
const binding = await bindFigmaDocument(figma);
const workspace = await client.workspace(binding.id, {
  displayName: binding.displayName,
});

await workspace.files.writeJSON('/state.json', projectState);
const generated = await workspace.generated();
await generated.writeTree(renderedFiles);
```

## Экспорт custom format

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

## Эффективный повторный export generated content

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

## Сохранить конфигурацию export button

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

## Безопасное конкурентное обновление settings

```ts
const current = await client.kv.get<Settings>('settings');
await client.kv.set('settings', next, {
  ifVersion: current?.version,
  ifMatch: current?.etag,
});
```

При `CONFLICT` перечитайте состояние и разрешите конфликт, а не перезаписывайте более новую версию.

## Трансформация большого binary без materialization целиком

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

## Миграция с rollback point

```ts
const snapshot = await space.snapshots.create('Before schema v2');
try {
  await migrate(space);
} catch (error) {
  await space.snapshots.restore(snapshot.id);
  throw error;
}
```

## Безопасная реакция на изменения

```ts
const stop = await space.watch('/project', event => {
  if (event.eventType === 'overflow-resync-required') {
    void fullReload();
    return;
  }
  void applyEvent(event);
});
```
