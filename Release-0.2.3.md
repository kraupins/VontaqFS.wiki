# Release 0.2.3 / Релиз 0.2.3

**VontaqFS Runtime, Desktop and public SDK `@vontaq/fs` — version 0.2.3.**

## English

### Highlights

- **Authorized PUT/POST streaming.** A client declares supported methods during pairing; the user selects one permitted method for each authorized connection in VontaqFS Desktop. Active streams do not change methods mid-transfer.
- **Stream recovery.** Strict SDK acknowledgement verification, stream status/resolve endpoints and a persistent operation outcome journal support recovery after missing responses or interrupted connections.
- **Improved transfer liveness.** Request bodies are monitored for inactivity rather than being subject to a fixed 30-second total transfer deadline. Idle/resource limits remain.
- **Safe defaults.** Previous pairings stay PUT-only until reauthorization; a newly approved dual-method pairing defaults to PUT. There is no automatic PUT-to-POST fallback.

### Compatibility and migration

- HTTP protocol v1 with explicit `chunk-upload-post` and `stream-status` feature negotiation.
- Portable Storage Format v1 unchanged; application files and metadata remain byte-preserving.
- Private SQLite registry schema v2 holds pairing policies and stream operation state. **Back up the registry before upgrading.** Older Runtime binaries cannot open v2; downgrades require an older compatible registry backup and the matching binary.
- The new streaming contract uses Runtime/Desktop `0.2.3` with SDK `@vontaq/fs@0.2.3`. Integrations may inspect capabilities to handle older Runtime versions explicitly.

See [PUT/POST Transport & Recovery](PUT-POST-Transport-and-Recovery) and [Security Model](Security-Model).

---

## Русский

**VontaqFS Runtime, Desktop и публичный SDK `@vontaq/fs` — релиз 0.2.3.**

### Основные изменения

- **Авторизованные PUT/POST-потоки.** Интеграция объявляет поддерживаемые методы при pairing, пользователь выбирает разрешённый метод для подключения в Desktop Settings. Активный поток не переключается на другой метод.
- **Восстановление операций.** Проверка ACK в SDK, `status`/`resolve` и сохраняемый журнал исходов помогают восстановить состояние после потери ответа или соединения.
- **Улучшенная передача больших данных.** Общий 30-секундный deadline тела запроса заменён контролем бездействия. Лимиты ресурсов сохраняются.
- **Безопасные настройки по умолчанию.** Старые pairing остаются PUT-only до явной повторной авторизации, новые dual-method подключения по умолчанию используют PUT. Автоматического fallback PUT → POST нет.

### Совместимость и миграция

- HTTP protocol v1 с согласуемыми возможностями `chunk-upload-post` и `stream-status`.
- Переносимый Storage Format v1 не меняется; файлы и метаданные приложения сохраняются.
- Внутренняя SQLite registry обновляется до schema v2. **Перед обновлением сделайте резервную копию.** Для отката потребуется совместимая старая registry вместе со старым Runtime.
- Новый потоковый контракт реализован в Runtime/Desktop `0.2.3` и SDK `@vontaq/fs@0.2.3`. Для старых Runtime интеграциям следует проверять доступные capabilities.

Подробнее: [PUT/POST и восстановление](PUT-POST-Transport-and-Recovery), [Модель безопасности](Security-Model).
