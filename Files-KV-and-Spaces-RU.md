# Файлы, KV и spaces

**Language:** [EN](Files-KV-and-Spaces) | [RU](Files-KV-and-Spaces-RU)

---

**Логические пути** — абсолютные пути внутри VFS (`/notes/today.txt`), а не пути файловой системы ОС. `fs.files` работает с постоянным space по умолчанию; другие spaces имеют собственные `.files` и `.kv`.

```ts
await fs.files.writeText('/notes/today.txt', 'Привет');
await fs.files.writeJSON('/settings.json', { autosave: true });
const info = await fs.files.stat('/notes/today.txt');
await fs.files.copy('/notes/today.txt', '/notes/copy.txt');
await fs.files.delete('/notes/copy.txt');
await fs.kv.set('last-project', { id: 'p1' });
const item = await fs.kv.get('last-project');
```

`writeFile`/`readFile` позволяют хранить бинарные данные и собственные форматы без их интерпретации. `readMany()` читает **заранее известные небольшие файлы**, а не выполняет обход дерева. Для контроля конкуренции файловые записи поддерживают `ifMatch`, KV — `ifVersion` и `ifMatch`.

```ts
const cache = await fs.openSpace({ key:'thumbnails', storageClass:'cache', storageCategory:'generated' });
await cache.files.writeJSON('/manifest.json', { v:1 });
await cache.clear(); // только cache/temporary
```

Классы хранения: `persistent`, `cache`, `temporary`. Категории: `user-data`, `generated`, `index`, `backup`, `snapshot`, `custom`. `fs.listSpaces()` показывает spaces приложения. `space.clear()` для `persistent` **отклоняется**. `fs.workspace('project-id')` — удобная группировка обычных spaces.

Чтобы удалить постоянное space, пользователь выбирает Desktop → **Applications → Storage → Delete storage** и вводит `DELETE`. Обычный публичный `space.clear()` не заменяет административное удаление.

---

[Главная](Home-RU) · [English home](Home)
