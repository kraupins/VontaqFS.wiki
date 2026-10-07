# Custom Formats and Export / Пользовательские форматы и экспорт

## EN

This page answers the common integration question: **“The application has its own file format. How should it store and export it?”**

## 1. Register presentation metadata

```ts
await client.formats.register({
  id: 'example-model',
  extension: '.model',
  displayName: 'Example Model',
  contentType: 'application/x-example-model',
  opaque: true,
});
```

Format descriptors are application-scoped presentation metadata. They do not parse, transform, compress, or reinterpret the bytes.

Available methods:

```ts
client.formats.register(descriptor)
client.formats.list()
client.formats.delete(id)
```

## 2. Produce the payload in application code

VontaqFS does not impose a serializer. The integration creates the bytes itself:

```ts
const payload = encodeMyModel(project);

await client.writeFile('/exports/project.model', payload, {
  metadata: {
    formatId: 'example-model',
    contentType: 'application/x-example-model',
    opaque: true,
  },
});
```

This is the recommended boundary: **application owns format semantics; VontaqFS owns durable storage and safe transport**.

## 3. Export one custom file to the OS

One-off picker:

```ts
await client.defaultSpace.export('/exports/project.model', {
  mode: 'file',
  conflict: 'ask',
  progress: { presentation: 'vontaqfs' },
});
```

Saved destination:

```ts
const destination = await client.destinations.create({
  label: 'Project exports',
  capability: 'write',
});

await client.defaultSpace.export('/exports/project.model', {
  mode: 'file',
  destinationId: destination.id,
  conflict: 'update-changed',
});
```

The client receives only an opaque `destinationId`, not an absolute OS directory path.

## 4. Export many generated files

```ts
await client.defaultSpace.writeTree(generatedFiles);

await client.defaultSpace.export(
  generatedFiles.map(file => file.path),
  {
    mode: 'files',
    destinationId: destination.id,
    conflict: 'update-changed',
  },
);
```

## 5. Export a directory

```ts
await client.defaultSpace.export('/generated/site', {
  mode: 'directory',
  destinationId: destination.id,
  conflict: 'update-changed',
  bookkeeping: 'internal',
  prune: 'tracked',
  trackingKey: 'generated-site',
  directoryLayout: 'contents',
});
```

`internal` bookkeeping keeps VontaqFS technical tracking files out of the selected folder. `tracked` prune removes only stale files that VontaqFS previously wrote and that the user has not modified.

## 6. Export ZIP

```ts
await client.defaultSpace.export('/project', {
  mode: 'archive',
  format: 'zip',
  archiveName: 'project-export.zip',
  destinationId: destination.id,
  conflict: 'replace',
});
```

ZIP is the public archive export format currently exposed by the SDK.

## 7. Save a reusable export preset

```ts
const preset = await client.exportPresets.save({
  name: 'Export project ZIP',
  destinationId: destination.id,
  mode: 'archive',
  conflict: 'update-changed',
  sourcePath: '/project',
  archiveFormat: 'zip',
});

await client.defaultSpace.exportPreset(preset, {
  progress: { presentation: 'vontaqfs' },
});
```

## Conflict policies

Export supports:

- `replace`
- `skip`
- `rename`
- `ask`
- `update-changed`

Use `update-changed` for repeatable generated exports where unchanged files should be skipped.

---

## RU

Эта страница отвечает на частый вопрос: **«У приложения свой формат файла. Как правильно хранить и экспортировать его через VontaqFS?»**

## 1. Зарегистрировать metadata формата

```ts
await client.formats.register({
  id: 'example-model',
  extension: '.model',
  displayName: 'Example Model',
  contentType: 'application/x-example-model',
  opaque: true,
});
```

Format descriptor — presentation metadata в scope конкретного приложения. VontaqFS не парсит, не преобразует, не сжимает и не переинтерпретирует payload.

Доступные методы:

```ts
client.formats.register(descriptor)
client.formats.list()
client.formats.delete(id)
```

## 2. Создать payload в коде приложения

VontaqFS не навязывает serializer. Интеграция сама формирует bytes:

```ts
const payload = encodeMyModel(project);

await client.writeFile('/exports/project.model', payload, {
  metadata: {
    formatId: 'example-model',
    contentType: 'application/x-example-model',
    opaque: true,
  },
});
```

Рекомендуемая граница ответственности: **приложение владеет семантикой формата; VontaqFS отвечает за durable storage и безопасный transport**.

## 3. Экспорт одного custom-файла в ОС

One-off picker:

```ts
await client.defaultSpace.export('/exports/project.model', {
  mode: 'file',
  conflict: 'ask',
  progress: { presentation: 'vontaqfs' },
});
```

Saved destination:

```ts
const destination = await client.destinations.create({
  label: 'Project exports',
  capability: 'write',
});

await client.defaultSpace.export('/exports/project.model', {
  mode: 'file',
  destinationId: destination.id,
  conflict: 'update-changed',
});
```

Клиент получает только opaque `destinationId`, а не абсолютный путь к директории ОС.

## 4. Экспорт нескольких сгенерированных файлов

```ts
await client.defaultSpace.writeTree(generatedFiles);

await client.defaultSpace.export(
  generatedFiles.map(file => file.path),
  {
    mode: 'files',
    destinationId: destination.id,
    conflict: 'update-changed',
  },
);
```

## 5. Экспорт директории

```ts
await client.defaultSpace.export('/generated/site', {
  mode: 'directory',
  destinationId: destination.id,
  conflict: 'update-changed',
  bookkeeping: 'internal',
  prune: 'tracked',
  trackingKey: 'generated-site',
  directoryLayout: 'contents',
});
```

`internal` bookkeeping не оставляет technical tracking files VontaqFS в выбранной папке. `tracked` prune удаляет только stale files, ранее записанные VontaqFS и не изменённые пользователем.

## 6. Экспорт ZIP

```ts
await client.defaultSpace.export('/project', {
  mode: 'archive',
  format: 'zip',
  archiveName: 'project-export.zip',
  destinationId: destination.id,
  conflict: 'replace',
});
```

ZIP — публичный archive export format, доступный в SDK на текущей версии.

## 7. Сохранить reusable export preset

```ts
const preset = await client.exportPresets.save({
  name: 'Export project ZIP',
  destinationId: destination.id,
  mode: 'archive',
  conflict: 'update-changed',
  sourcePath: '/project',
  archiveFormat: 'zip',
});

await client.defaultSpace.exportPreset(preset, {
  progress: { presentation: 'vontaqfs' },
});
```

## Conflict policies

Export поддерживает:

- `replace`
- `skip`
- `rename`
- `ask`
- `update-changed`

Для повторяемого generated export обычно подходит `update-changed`: неизменённые файлы будут пропущены.
