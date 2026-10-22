# Собственные форматы, папки и профили экспорта

**Language:** [EN](Custom-Formats-and-Export) | [RU](Custom-Formats-and-Export-RU)

---

VontaqFS хранит **произвольные байты**. Неизвестный или собственный формат не разбирается только ради сохранения/предпросмотра. Регистрация формата добавляет метаданные, но не обходит владельца данных или разрешения на папки.

`fs.formats.register(descriptor)`, `.list()`, `.delete(id)` управляют дескрипторами. Состав `FormatDescriptorInput` берите из публичных типов SDK; регистрация формата не устанавливает автоматически сторонний парсер.

### Сохранённые папки и профили
```ts
const destination = await fs.destinations.create({label:'Выгрузка',capability:'write'});
const preset = await fs.exportPresets.save({
  name:'Release',destinationId:destination.id,sourcePath:'/release',
  mode:'directory',conflict:'update-changed',
});
await fs.defaultSpace.exportPreset(preset);
```

Профиль ссылается на непрозрачный **ID разрешения**, не на путь ОС. `exportPresets.delete(preset.id)` удаляет лишь профиль. `destinations.revoke(destination.id)` отзывает разрешение. Уже экспортированные файлы остаются на месте. При необходимости повторного доступа пользователь должен выбрать папку заново.

Для импорта предусмотрены политики конфликтов `replace`, `skip`, `rename`, `ask`; у экспорта собственный тип `ExportConflictPolicy`. Не смешивайте их без проверки SDK типов.

---

[Главная](Home-RU) · [English home](Home)
