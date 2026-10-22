# Снимки и события

**Language:** [EN](Snapshots-and-Events) | [RU](Snapshots-and-Events-RU)

---

### Снимки
У каждого space собственный жизненный цикл snapshots: `create(label?)`, `list()`, `get(id)`, `restore(id)`, `delete(id)`. Восстановление меняет данные, поэтому клиентские кэши и открытые представления должны обновиться. Snapshot — **не** переносный backup: в Desktop есть отдельные Backup/Restore backup.

```ts
const shot = await fs.defaultSpace.snapshots.create('До изменений');
await fs.defaultSpace.snapshots.restore(shot.id);
```

### События
`space.watch(prefix, callback, {onError})` опрашивает авторизованный Runtime и возвращает `Unsubscribe`. События — **уведомления, не долговечный журнал транзакций**. При `overflow-resync-required` или сбросе sequence прочитайте актуальные данные.

```ts
const unsubscribe = await fs.defaultSpace.watch('/', event => {
  if (event.eventType === 'overflow-resync-required') void reloadState();
}, { onError(error) { console.warn(error.code); } });
// позднее: unsubscribe();
```

Событие не означает полной атомарности batch. Sequence события не заменяет уникальный ID запроса.

---

[Главная](Home-RU) · [English home](Home)
