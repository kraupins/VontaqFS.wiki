# Практические сценарии

**Language:** [EN](Recipes) | [RU](Recipes-RU)

---

### Настройки в постоянном space
```ts
await fs.writeJSON('/preferences.json',{theme:'dark'});
const prefs = await fs.readJSON('/preferences.json');
```

### Кэш превью
```ts
const previews = await fs.openSpace({key:'previews',storageClass:'cache',storageCategory:'generated'});
await previews.files.writeFile('/thumb.bin',new Uint8Array([1,2,3]));
await previews.clear();
```

### Группа малых файлов с явным отчётом
```ts
const result = await fs.defaultSpace.writeTree([
  {path:'/project/a.json',bytes:new TextEncoder().encode('{"a":1}')},
  {path:'/project/b.json',bytes:new TextEncoder().encode('{"b":2}')},
]);
if (result.failedItems) console.warn('Часть файлов не записана',result);
```

### Экспорт с разрешением на папку
```ts
const grant = await fs.destinations.create({label:'Выгрузка проекта',capability:'write'});
await fs.defaultSpace.export('/project',{mode:'directory',destinationId:grant.id});
// Позднее: await fs.destinations.revoke(grant.id);
```

### Снимок перед изменениями
```ts
const before = await fs.defaultSpace.snapshots.create('До изменений');
// Позднее: await fs.defaultSpace.snapshots.restore(before.id);
```

Сохраняйте исходные IDs для explicit resume. Неполученный ответ не означает rollback. Точные options: [Справочник API](API-Reference-RU).

---

[Главная](Home-RU) · [English home](Home)
