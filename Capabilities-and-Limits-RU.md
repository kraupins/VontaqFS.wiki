# Возможности и лимиты

**Language:** [EN](Capabilities-and-Limits) | [RU](Capabilities-and-Limits-RU)

---

Версии: Desktop/Runtime **0.2.6**, публичный SDK `@vontaq/fs` **0.2.5**. SDK обнаруживает локальный порт **47833–47836**. HTTP protocol и переносимый Storage Format — **v1**. SQLite Registry **v3** — внутренний формат.

### Основные SDK-константы

| Константа | Значение |
|---|---:|
| `VONTAQ_FS_MATERIALIZATION_LIMIT_BYTES` | 64 МиБ |
| `VONTAQ_FS_MAX_FILE_BYTES` | 16 ГиБ |
| `VONTAQ_FS_DIRECT_PAYLOAD_TARGET_BYTES` | 256 КиБ |
| `VONTAQ_FS_STREAM_CHUNK_BYTES` | 256 КиБ |
| `VONTAQ_FS_STREAM_CHUNK_MAX_BYTES` | 512 КиБ |
| `VONTAQ_FS_MAX_BATCH_OPERATIONS` | 64 |
| `VONTAQ_FS_MAX_BATCH_PAYLOAD_BYTES` | 512 КиБ |
| `VONTAQ_FS_READ_MANY_MAX_ITEMS` | 64 |
| `VONTAQ_FS_READ_MANY_MAX_ITEM_BYTES` | 256 КиБ |
| `VONTAQ_FS_READ_MANY_MAX_RESPONSE_BYTES` | 4 МиБ |
| `VONTAQ_FS_EVENT_LONG_POLL_MAX_MS` | 25 000 мс |

В приложении используйте **экспортируемые константы** SDK, а не собственные числа. Выполнение запроса дополнительно зависит от места на диске, квот и разрешений.

### Ограничения и capabilities

- Проверяйте `await fs.capabilities()` для необязательных возможностей.
- Production `durableReplay` не рекламируется. Наличие типов не означает включённую функцию.
- `batch()` упорядочен, но **не атомарен**; `writeTree()` может сохранить часть файлов.
- История `watch()` конечна; при overflow перечитайте состояние.
- `space.clear()` разрешён только для `cache` / `temporary`.
- Для внешней папки нужен системный диалог/grant; произвольный доступ к диску не предоставляется.
- Обычное хранение локально и работает офлайн, проверка обновлений может использовать сеть.

Подробности: [API reference](API-Reference-RU).

---

[Главная](Home-RU) · [English home](Home)
