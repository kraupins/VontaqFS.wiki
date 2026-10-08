# Snapshots and Events / Snapshots и события

## EN

## Snapshots

Every `VontaqFSSpace` exposes `space.snapshots`.

```ts
const snapshot = await space.snapshots.create('Before migration', {
  progress: { presentation: 'vontaqfs' },
});

const all = await space.snapshots.list();
const one = await space.snapshots.get(snapshot.id);

await space.snapshots.restore(snapshot.id, {
  progress: { presentation: 'vontaqfs' },
});

await space.snapshots.delete(snapshot.id);
```

Snapshots are space-scoped. `SnapshotRestoreReport` reports restored files/bytes/KV entries and the restore guarantee.

A snapshot is appropriate before migrations, destructive transformations, or user-visible bulk edits.

## Watch

```ts
const unsubscribe = await space.watch('/project', async event => {
  switch (event.eventType) {
    case 'file-created':
    case 'file-changed':
    case 'file-deleted':
    case 'file-moved':
      refreshProjectState();
      break;
    case 'overflow-resync-required':
      await reloadEverythingRelevant();
      break;
  }
}, {
  onError(error) {
    console.error(error.code, error.message);
  },
});

// later
unsubscribe();
```

Runtime event types include file changes, KV changes, permission/storage changes, runtime shutdown, and `overflow-resync-required`.

After overflow or sequence reset, the integration must re-read the relevant state; it must not assume the missed event list can be reconstructed locally.

---

---

## RU

## Snapshots (снимки)

Каждый `VontaqFSSpace` предоставляет `space.snapshots`.

```ts
const snapshot = await space.snapshots.create('Before migration', {
  progress: { presentation: 'vontaqfs' },
});

const all = await space.snapshots.list();
const one = await space.snapshots.get(snapshot.id);

await space.snapshots.restore(snapshot.id, {
  progress: { presentation: 'vontaqfs' },
});

await space.snapshots.delete(snapshot.id);
```

Snapshots относятся к одному space. `SnapshotRestoreReport` сообщает количество восстановленных files/bytes/KV entries и guarantee восстановления.

Snapshot полезен перед миграциями, разрушительными преобразованиями или массовыми пользовательскими изменениями.

## Watch

```ts
const unsubscribe = await space.watch('/project', async event => {
  switch (event.eventType) {
    case 'file-created':
    case 'file-changed':
    case 'file-deleted':
    case 'file-moved':
      refreshProjectState();
      break;
    case 'overflow-resync-required':
      await reloadEverythingRelevant();
      break;
  }
}, {
  onError(error) {
    console.error(error.code, error.message);
  },
});

// позже
unsubscribe();
```

Runtime events включают изменения файлов и KV, изменения permission/storage, shutdown runtime и `overflow-resync-required`.

После overflow или sequence reset интеграция должна заново прочитать нужное состояние; нельзя предполагать, что список пропущенных events можно восстановить локально.
