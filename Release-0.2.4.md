# Release 0.2.4 / Релиз 0.2.4

## English

VontaqFS Runtime, Desktop and public SDK `@vontaq/fs` — **0.2.4**.

### Highlights

- **Public SDK:** `writeJSON` and `writeText` combine small serialized segments into bounded UTF-8 chunks during streaming. Existing direct/stream thresholds and confirmed-ACK semantics remain unchanged.
- **Runtime:** per-stream writer locking and blocking-worker write/commit/abort avoid holding the global stream lookup mutex across disk I/O and SQLite journal updates.
- **Read streams:** reuse an open file handle with independent-offset reads; ETag, version and size checks protect against stale or replaced files.
- **Desktop:** improved dark-theme radio controls for authorized PUT/POST selection, including keyboard focus and forced-colors support.
- **Deletion:** Desktop → Applications can delete an individual managed storage space or permanently remove an application and its VontaqFS-managed data. Both require entering `DELETE`; active sessions/streams or unresolved operations can block removal. External plugin installation and files previously exported to user-selected OS folders are not deleted.
- **Storage safety:** transactional cleanup of related registry rows and recovery of quarantined directories if deletion is interrupted before registry commit.

### Compatibility

- HTTP wire protocol **v1** and portable Storage Format **v1** are unchanged.
- Private SQLite registry remains **schema v2**, introduced in 0.2.3. Back up the registry before upgrades; older Runtimes require a compatible backup for rollback.
- PUT/POST selection remains pairing-authorized; there is no silent method fallback or bypass of local permissions.
- For transport details, see [PUT/POST Transport & Recovery](PUT-POST-Transport-and-Recovery). Previous changes remain available in [Release 0.2.3](Release-0.2.3).

## Русский

VontaqFS Runtime, Desktop и публичный SDK `@vontaq/fs` — **0.2.4**.

### Основные изменения

- **Публичный SDK:** `writeJSON` и `writeText` объединяют небольшие сегменты при потоковой записи в ограниченные по размеру UTF-8 чанки. Пороги direct/stream и правила подтверждения ACK сохранены.
- **Runtime:** отдельные блокировки writer-потоков и выполнение блокирующих write/commit/abort вне async-пула; глобальный mutex карты потоков не удерживается во время дисковой записи и обновления журнала SQLite.
- **Чтение потоков:** повторное использование открытого файлового handle, позиционное чтение и проверки ETag, версии и размера для защиты от устаревших или заменённых файлов.
- **Desktop:** улучшены радиокнопки авторизованного PUT/POST для тёмной темы, поддержаны клавиатурный фокус и forced colors.
- **Удаление:** в Desktop → Applications можно удалить отдельное хранилище или полностью удалить приложение и его управляемые данные VontaqFS. Для обеих операций требуется `DELETE`; активные подключения, потоки и незавершённые операции могут блокировать удаление. Установка внешнего плагина и файлы, ранее экспортированные в папки ОС, не удаляются.
- **Безопасность хранения:** транзакционная очистка связанных записей и восстановление временно перемещённых директорий при прерывании удаления до фиксации реестра.

### Совместимость

- HTTP protocol **v1** и переносимый Storage Format **v1** не изменены.
- Внутренняя SQLite registry остаётся **schema v2**, введённой в 0.2.3. Перед обновлением делайте резервную копию; для отката к старому Runtime нужна совместимая резервная копия registry.
- Выбор PUT/POST остаётся авторизованным для конкретного pairing. Автоматического переключения метода или обхода разрешений нет.
- Подробности — [PUT/POST и восстановление](PUT-POST-Transport-and-Recovery). История предыдущей версии — [Release 0.2.3](Release-0.2.3).
