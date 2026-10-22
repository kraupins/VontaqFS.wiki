# Snapshots and events

**Language:** [EN](Snapshots-and-Events) | [RU](Snapshots-and-Events-RU)

---

### Snapshots
Each space has its own snapshot lifecycle: `create(label?)`, `list()`, `get(id)`, `restore(id)`, `delete(id)`. Restoration is a data operation; client caches and open views need resynchronization. Snapshots are **not** portable backups: Desktop separately provides Backup/Restore backup.

```ts
const shot = await fs.defaultSpace.snapshots.create('Before changes');
await fs.defaultSpace.snapshots.restore(shot.id);
```

### Change events
`space.watch(prefix, callback, {onError})` polls the authenticated Runtime for space-scoped changes. It returns `Unsubscribe`. Events are **notifications, not a durable transaction log**. On `overflow-resync-required` or a sequence reset, reload authoritative state.

```ts
const unsubscribe = await fs.defaultSpace.watch('/', event => {
  if (event.eventType === 'overflow-resync-required') void reloadState();
}, { onError(error) { console.warn(error.code); } });
// later: unsubscribe();
```

Never assume receiving an event is proof of full atomic batch success. Do not use event sequence as a permanent request identity.

---

[Documentation home](Home) · [Russian home](Home-RU)
