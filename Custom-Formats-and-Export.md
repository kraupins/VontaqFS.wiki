# Custom Formats and Custom Export / Пользовательские форматы и экспорт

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
  conflict: 'ask',
});
```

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
