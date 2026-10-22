# Справочник публичного TypeScript SDK

**Language:** [EN](API-Reference) | [RU](API-Reference-RU)

---

Пакет: **`@vontaq/fs@0.2.5`**; `@vontaq/fs/figma` — дополнительный адаптер Figma. Таблицы перечисляют публичные методы, а точные option/result типы содержатся в TypeScript declarations SDK.

### Подключение и `VontaqFS`

| API | Назначение |
|---|---|
| `VontaqFS.connect(options)` | Поиск Runtime, pairing, открытие space по умолчанию |
| `fs.status()` / `fs.capabilities()` | Состояние Runtime и согласованные возможности |
| `fs.openSpace(options)` / `fs.listSpaces()` | Пространства приложения |
| `fs.workspace(key,options?)` | Группа persistent/cache/generated/index spaces |
| `fs.files`, `fs.kv`, `fs.defaultSpace` | Операции над постоянным хранилищем |
| `fs.formats`, `fs.destinations`, `fs.exportPresets` | Форматы, разрешения на папки, профили экспорта |
| `fs.watch(path,callback,options?)` | Подписка на изменения space по умолчанию |
| `fs.close()` | Закрывает подключение, данные остаются |
| `fs.receiptStatus(scope,requestId)` | Текущая квитанция |
| `fs.retainedOperationStatus(id)`, `.retainedStreamStatus(spaceId,requestId)`, `.retainedReceiptStatus(scope,id)` | Чтение долговечной истории |
| `VontaqFS.lookupRetainedOperation(...)`, `.lookupRetainedStream(...)`, `.lookupRetainedReceipt(...)` | Подтверждение исторического результата исходной идентичностью без нового pairing |
| `resetPairingState(stateStore)` | Явное удаление локального credential SDK, **не** данных |

`VontaqFSConnectOptions`: обязательны `application`, `stateStore`; дополнительно `supportedChunkMethods`, `onPairingRequired`, поддерживаемые `transport`/`secureRandom`, timeout-настройки, тестовый `developmentEndpoint`.

### Файлы: `space.files` / `fs.files`

| Метод | Результат |
|---|---|
| `stat(path)` / `exists(path)` | `FileInfo \| null` / boolean |
| `readFile`, `readText`, `readJSON<T>` | Байты, текст, JSON |
| `readMany(paths)` | Ограниченный набор результатов по путям |
| `writeFile`, `writeText`, `writeJSON` | Запись, поддержка `ifMatch` |
| `copy(from,to)`, `move(from,to)`, `delete(path,{recursive?,ifMatch?})` | Операции над файлами |
| `createReader(path)` | `read()`/`close()` |
| `createWriter(path)` | `write()`/`commit()`/`abort()`/`status()` |

### KV, spaces, batch

- `space.kv.get<T>(key)`, `.set(key,value,{ifVersion?,ifMatch?})` — JSON-совместимые значения.
- `space.clear(options?)` — только `cache`/`temporary`, не persistent.
- `space.batch(...)`, `space.resumeBatch(...)` — упорядоченные, **не атомарные** операции с исходными ID.
- `space.writeTree(...)`, `space.resumeWriteTree(...)` — группировка малых файлов + потоки для больших; возможен частичный результат.
- `space.watch(path,callback,{waitMs?,onError?})` — long-poll; при `overflow-resync-required` перечитайте источник.
- `workspace.persistent`, `.cache()`, `.generated()`, `.index()` — обычные категоризированные spaces.

### Папки ОС, snapshots, форматы

| API | Методы |
|---|---|
| `fs.destinations` | `create({label?,capability?})`, `list()`, `revoke(id)` |
| `fs.exportPresets` | `save(options)`, `list()`, `delete(id)` |
| `space.export(source,options)`, `space.exportPreset(preset,options?)` | Нативный экспорт |
| `space.resumeExport(source,options)` | Явное продолжение экспорта с оригинальными IDs |
| `space['import'](options)`, `space.resumeImport(options)` | Нативный импорт/продолжение |
| `space.snapshots` | `create`, `list`, `get`, `restore`, `delete` |
| `fs.formats` | `register`, `list`, `delete` |

### Options и ошибки

`OperationOptions`: `signal?: AbortSignal`, `progress?: {presentation?,onProgress?}`. `FileWriteOptions`: `ifMatch?`, `metadata?`. `FileDeleteOptions`: `recursive?`, `ifMatch?`. Для import/export используйте строго объявленные типы `NativeImportOptions`/`NativeExportOptions`: `mode`, ID сохранённой папки, conflict-policy, layout, относительные source paths и оригинальные operation/request IDs. Сверяйте литеральные значения и результаты с `packages/sdk/src/index.ts` и `protocol.ts`.

Ошибки обрабатывайте по `VontaqFSError.code` / `isVontaqFSError()`. Публичный SDK не предоставляет метод полного удаления записи приложения — это действие Desktop. Не используйте приватные HTTP-эндпоинты вместо SDK. Наличие типа не включает production `durableReplay`.

См. [Быстрый старт](Getting-Started-RU), [Batch](Batch-and-WriteTree-RU), [Восстановление](PUT-POST-Transport-and-Recovery-RU), [Безопасность](Security-Model-RU).

---

[Главная](Home-RU) · [English home](Home)
