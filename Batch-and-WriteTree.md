# Batch and writeTree / Batch и writeTree

## EN

## `space.batch()`

Use batch for a bounded group of small mutations that should be sent as one logical runtime request.

```ts
const report = await client.defaultSpace.batch([
  { type: 'write-file', path: '/a.bin', bytes: new Uint8Array([1]) },
  { type: 'kv-set', key: 'ready', value: true },
  { type: 'copy', from: '/a.bin', to: '/b.bin' },
]);
```

Supported `BatchOperation` variants:

- `write-file`
- `delete`
- `copy`
- `move`
- `kv-set`

Limits are exported as `VONTAQ_FS_MAX_BATCH_OPERATIONS` and `VONTAQ_FS_MAX_BATCH_PAYLOAD_BYTES`. A `write-file` item larger than the direct-transfer threshold should use `writeFile()`/`writeTree()` instead.

`BatchReport` contains per-item results. If cancellation applies only a bounded prefix, the SDK throws `BATCH_CANCELLED` with completion counts.

## `space.writeTree()`

Use `writeTree()` when an integration already has a set/tree of files:

```ts
const report = await client.defaultSpace.writeTree([
  { path: '/tree/a.txt', bytes: new TextEncoder().encode('A') },
  { path: '/tree/b.bin', bytes: binaryB },
  { path: '/tree/c.bin', bytes: veryLargeC },
], {
  continueOnError: false,
  progress: {
    presentation: 'client',
    onProgress(progress) {
      renderProgress(progress.itemsCompleted, progress.itemsTotal);
    },
  },
});
```

The SDK batches suitable small files and automatically routes large entries through ordinary streaming. This avoids forcing the caller to design chunk metadata or separate small/large code paths.

`continueOnError: true` permits later entries to continue after a per-file failure. Successful writes are not rolled back.

---

## RU

## `space.batch()`

Используйте batch для ограниченной группы небольших mutations, которые должны уйти одним логическим runtime request.

```ts
const report = await client.defaultSpace.batch([
  { type: 'write-file', path: '/a.bin', bytes: new Uint8Array([1]) },
  { type: 'kv-set', key: 'ready', value: true },
  { type: 'copy', from: '/a.bin', to: '/b.bin' },
]);
```

Поддерживаемые `BatchOperation`:

- `write-file`
- `delete`
- `copy`
- `move`
- `kv-set`

Лимиты экспортируются как `VONTAQ_FS_MAX_BATCH_OPERATIONS` и `VONTAQ_FS_MAX_BATCH_PAYLOAD_BYTES`. Если `write-file` больше direct-transfer threshold, используйте `writeFile()` или `writeTree()`.

`BatchReport` содержит результат каждого item. Если cancellation успела применить только ограниченный prefix, SDK выбрасывает `BATCH_CANCELLED` с completion counts.

## `space.writeTree()`

Используйте `writeTree()`, когда интеграция уже имеет набор или дерево файлов:

```ts
const report = await client.defaultSpace.writeTree([
  { path: '/tree/a.txt', bytes: new TextEncoder().encode('A') },
  { path: '/tree/b.bin', bytes: binaryB },
  { path: '/tree/c.bin', bytes: veryLargeC },
], {
  continueOnError: false,
  progress: {
    presentation: 'client',
    onProgress(progress) {
      renderProgress(progress.itemsCompleted, progress.itemsTotal);
    },
  },
});
```

SDK объединяет подходящие маленькие файлы в batches, а большие автоматически проводит через обычный streaming. Вызывать chunk API или писать разные code paths для маленьких/больших файлов не нужно.

`continueOnError: true` позволяет продолжать следующие entries после ошибки отдельного файла. Уже успешные записи не откатываются.
