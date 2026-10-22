# Нативный импорт и экспорт

**Language:** [EN](Native-Import-Export) | [RU](Native-Import-Export-RU)

---

Нативные операции — это доступ к обычным файлам/папкам ОС, выбранным пользователем в системном диалоге или через сохранённое разрешение. Они не равны логическим путям VFS. SDK не должен знать физический путь папки.

### Экспорт
```ts
const destination = await fs.destinations.create({ label:'Экспорт', capability:'read-write' });
const report = await fs.defaultSpace.export('/project', {
  mode:'directory', destinationId:destination.id, conflict:'update-changed',
});
```

`mode` выбирает файлы/папку/архив согласно контракту Runtime. Правила конфликтов, структура выходной папки и очистка учитываются отдельно. **Tracked prune** не удаляет файлы без доказанного прошлого учёта. Экспортированные файлы ОС больше не находятся под управлением внутреннего VFS storage.

### Импорт
```ts
const report = await fs.defaultSpace['import']({ mode:'file', targetPath:'/imported' });
// Открывается системный диалог; sourceId и относительные sourcePaths — для сохранённого разрешения.
```

Для импорта нужно разрешение `read` или `read-write`. `sourcePaths` — безопасные **относительные** пути внутри разрешённой папки, не `C:\...`. Для явного продолжения сохраняйте `requestId` и `operationId`; `resumeExport()`/`resumeImport()` должны использовать исходную операцию, а не новый ID после неопределённого ответа.

### Отзыв доступа
`fs.destinations.revoke(id)` отменяет **будущий** доступ. Уже экспортированные файлы остаются. В Desktop то же действие: **Applications → Saved directories & destinations**. Профиль экспорта отдельно от разрешения: удаление профиля не отзывает доступ к папке.

---

[Главная](Home-RU) · [English home](Home)
