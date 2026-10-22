# Batch и writeTree

**Language:** [EN](Batch-and-WriteTree) | [RU](Batch-and-WriteTree-RU)

---

### Последовательно — не значит атомарно
`space.batch(operations)` выполняет ограниченный упорядоченный набор действий над файлами/KV. Результат раннего дочернего шага **остаётся** после ошибки позднего. Отсутствующие в отчёте шаги нельзя объявлять неуспешными или успешными. Ограничения: **64** операции и **512 КиБ** прямых записей на batch.

`space.writeTree(entries)` — удобный способ записать дерево файлов: малые файлы группируются, большие идут через streaming. Это также **не** all-or-none транзакция.

```ts
const report = await fs.defaultSpace.writeTree([
  {path:'/project/config.json', bytes:new TextEncoder().encode('{"version":1}')},
  {path:'/project/notes.txt', bytes:new TextEncoder().encode('Привет')},
]);
console.log(report.completedItems, report.failedItems);
```

### Восстановление
Заранее сохраняйте оригинальный `operationId` и идентификаторы `requestId` дочерних элементов batch. `space.resumeBatch(operations,{operationId})` требует исходных IDs, `space.resumeWriteTree(entries,{operationId})` — исходную идентичность дерева. Не подменяйте сомнительную операцию новой с другими ID. Даже при ошибке SDK часть элементов могла подтвердиться.

Runtime хранит долговечные доказательства результатов; production `durableReplay` выключен. `PARTIALLY_APPLIED` и неопределённые результаты требуют сверки, а не слепого повтора. [Транспорт и восстановление](PUT-POST-Transport-and-Recovery-RU).

---

[Главная](Home-RU) · [English home](Home)
