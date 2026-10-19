# Troubleshooting / Диагностика интеграции

> **Since VontaqFS 0.2.3 / Начиная с 0.2.3:** Authorized binary PUT/POST streaming and status-based recovery require compatible Runtime/Desktop/SDK versions (0.2.3 or newer). Previously approved pairings remain PUT-only until reauthorization. [Transport & Recovery](PUT-POST-Transport-and-Recovery) explains permissions and registry v2 migration.


## EN

## “VontaqFS is not reachable”

1. Confirm VontaqFS Desktop is installed and running.
2. Do not hard-code only port `47833`; use SDK discovery across the official endpoint set.
3. Do not use `developmentEndpoint` in published integrations.
4. Distinguish `RUNTIME_UNREACHABLE` from `TRANSPORT_ERROR`, `TRANSPORT_TIMEOUT`, and `RUNTIME_DISCONNECTED`.
5. For Figma Plugin, confirm the manifest allows all four official loopback endpoints and the main↔UI host adapter is initialized before `VontaqFS.connect()`.

## Figma Plugin connects in docs but not in the real plugin

Use the full `@vontaq/fs/figma` integration:

- `createFigmaMainHostAdapter()` in main;
- `host.handleUiMessage()` from your existing `figma.ui.onmessage`;
- `await host.ready()` before `VontaqFS.connect()`;
- pass `host` to `createFigmaConnectOptions()`;
- pass `host.secureRandom` to `bindFigmaDocument()`;
- `handleVontaqFSFigmaUiMessage()` in the UI iframe;
- call `host.close()` during shutdown.

`createFigmaConnectOptions()` without a host adapter supplies identity/state storage, but is not the complete production transport setup for Figma Plugin main.

## Figma reports parser/import syntax errors

In scanner-constrained Figma bundles call the native-import method with bracket syntax:

```ts
await space["import"]({ /* options */ });
```

The normal `space.import(...)` API remains compatible outside that scanner constraint.

## Pairing keeps appearing

The integration must provide a persistent `ClientStateStore`. If state is stored only in memory, pairing state disappears on restart.

For Figma, `createFigmaConnectOptions()` stores pairing state in `figma.clientStorage`. Keep the same plugin/application identity between restarts.

## `AUTH_REVOKED`

The user revoked the application. Surface a re-approval flow. Do not convert it into `AUTH_INVALID` handling or silently delete unrelated application data. When the user explicitly chooses reconnect, call `resetPairingState(stateStore)` and then run the normal `VontaqFS.connect()` approval flow. Do not auto-reset pairing after generic connection/transport failures.

## `TRANSPORT_ERROR` or `TRANSPORT_TIMEOUT`

These codes do not prove that the runtime is absent. Preserve pairing state. Retry only according to the operation's safety/idempotency rules; do not convert every transport failure into `RUNTIME_UNREACHABLE`.

If the client was already connected and the SDK confirms the runtime disappeared, it reports `RUNTIME_DISCONNECTED`.

## Long write/analyze flow exceeds 10/60/90 seconds

In `0.2.1`, authenticated operational requests have no arbitrary hard wall-clock deadline when `requestTimeoutMs` is omitted. Do not add application-level fixed-duration aborts merely because an operation is slow.

`discoveryTimeoutMs` remains bounded because discovery must quickly test official endpoints. If you explicitly set `requestTimeoutMs`, you are opting into legacy hard-timeout behavior for operational requests.

## `MATERIALIZATION_LIMIT`

The high-level read would allocate too much memory. Switch to `createReader()` and process chunks incrementally.

## Export destination no longer works

Check `client.destinations.list()`. Grant statuses such as `revoked`, `permission-lost`, `missing`, `read-only`, or `needs-user-action` require a user-visible recovery/reselection flow.

## Watch missed changes

When receiving `overflow-resync-required`, perform a full re-read of the relevant logical state and then continue watching.

## Concurrent writer conflict

Use the latest `etag`/`version`, merge application state if necessary, then retry with updated `ifMatch`/`ifVersion`.

## Custom binary changed unexpectedly

VontaqFS stores arbitrary bytes and format metadata independently. Verify that the application's own encoder/decoder does not mutate the payload. Mark application-specific binary data `opaque: true` when appropriate.

## Need a feature not present on an older runtime

Call `client.capabilities()` and degrade explicitly. Do not infer availability solely from version strings. A 0.2-only optional call on an older compatible runtime reports `CAPABILITY_UNAVAILABLE`.

## Export reports `DESTINATION_BUSY`

Another native export currently owns the same canonical destination root. End or wait for that operation and retry the user action; do not run a second conflicting export concurrently.

## Export reports `EXPORT_SOURCE_CHANGED`

The bytes read during export no longer matched the source hash selected at the start of the operation. Regenerate/freeze the source and retry. VontaqFS does not replace the affected destination target on this error.

## Export reports `OPERATION_LOST`

A tracked operation started successfully but disappeared from runtime memory, typically after a runtime restart/loss. Treat the result as uncertain and do not automatically retry native export. Reconcile application state and let the user retry intentionally.

## Picker returns `USER_CANCELLED`

This is normal user cancellation, not a permission/runtime failure. End the current action without changing committed application state.

---

## RU

## «VontaqFS недоступен»

1. Убедитесь, что VontaqFS Desktop установлен и запущен.
2. Не фиксируйте только порт `47833`; используйте SDK discovery по всему официальному набору endpoints.
3. Не используйте `developmentEndpoint` в опубликованных интеграциях.
4. Различайте `RUNTIME_UNREACHABLE`, `TRANSPORT_ERROR`, `TRANSPORT_TIMEOUT` и `RUNTIME_DISCONNECTED`.
5. Для Figma Plugin проверьте, что manifest разрешает все четыре официальных loopback endpoints, а main↔UI host adapter инициализирован до `VontaqFS.connect()`.

## Пример из документации работает, а реальный Figma Plugin — нет

Используйте полный flow `@vontaq/fs/figma`:

- `createFigmaMainHostAdapter()` в main;
- `host.handleUiMessage()` из вашего существующего `figma.ui.onmessage`;
- `await host.ready()` до `VontaqFS.connect()`;
- передайте `host` в `createFigmaConnectOptions()`;
- передайте `host.secureRandom` в `bindFigmaDocument()`;
- используйте `handleVontaqFSFigmaUiMessage()` в UI iframe;
- при shutdown вызывайте `host.close()`.

`createFigmaConnectOptions()` без host adapter предоставляет identity/state storage, но не является полной production-настройкой transport для Figma Plugin main.

## Figma сообщает parser/import syntax error

В scanner-constrained Figma bundle вызывайте native-import метод через bracket syntax:

```ts
await space["import"]({ /* options */ });
```

Обычный API `space.import(...)` остаётся совместимым вне этого ограничения scanner.

## Pairing появляется после каждого запуска

Интеграция должна передавать постоянный `ClientStateStore`. Если state хранится только в памяти, pairing state исчезнет после restart.

Для Figma `createFigmaConnectOptions()` хранит pairing state в `figma.clientStorage`. Между запусками сохраняйте ту же plugin/application identity.

## `AUTH_REVOKED`

Пользователь отозвал доступ приложения. Покажите flow повторного подтверждения. Не превращайте ошибку в обработку `AUTH_INVALID` и не удаляйте несвязанные данные приложения. Когда пользователь явно выбирает reconnect, вызовите `resetPairingState(stateStore)`, затем обычный approval flow через `VontaqFS.connect()`. Не сбрасывайте pairing автоматически после общих connection/transport failures.

## `TRANSPORT_ERROR` или `TRANSPORT_TIMEOUT`

Эти коды не доказывают, что runtime отсутствует. Сохраняйте pairing state. Повторяйте операцию только в соответствии с её safety/idempotency contract; не превращайте любую transport failure в `RUNTIME_UNREACHABLE`.

Если клиент уже был подключён и SDK подтверждает исчезновение runtime, возвращается `RUNTIME_DISCONNECTED`.

## Долгая write/analyze операция превышает 10/60/90 секунд

В `0.2.1` authenticated operational requests не имеют произвольного hard wall-clock deadline, если `requestTimeoutMs` не задан. Не добавляйте application-level fixed-duration abort только потому, что операция выполняется долго.

`discoveryTimeoutMs` остаётся ограниченным, потому что discovery должен быстро проверять официальные endpoints. Если вы явно задаёте `requestTimeoutMs`, вы сознательно включаете legacy hard-timeout behavior для operational requests.

## `MATERIALIZATION_LIMIT`

Высокоуровневое чтение потребовало бы слишком много памяти. Перейдите на `createReader()` и обрабатывайте chunks постепенно.

## Destination для export больше не работает

Проверьте `client.destinations.list()`. Статусы `revoked`, `permission-lost`, `missing`, `read-only`, `needs-user-action` требуют видимого пользователю flow восстановления или повторного выбора.

## Watch пропустил изменения

При `overflow-resync-required` полностью перечитайте соответствующее логическое состояние и затем продолжайте watch.

## Конфликт конкурентной записи

Получите актуальные `etag`/`version`, при необходимости объедините состояние приложения и повторите операцию с обновлёнными `ifMatch`/`ifVersion`.

## Пользовательский binary неожиданно изменился

VontaqFS хранит произвольные bytes и format metadata независимо друг от друга. Проверьте собственный encoder/decoder приложения. Для application-specific binary при необходимости задайте `opaque: true`.

## Нужна функция, которой нет в старом runtime

Вызовите `client.capabilities()` и явно предусмотрите деградацию. Не определяйте поддержку только по строке версии. Новый optional call 0.2 на старом совместимом runtime возвращает `CAPABILITY_UNAVAILABLE`.

## Export возвращает `DESTINATION_BUSY`

Другой native export уже работает с тем же canonical destination root. Дождитесь завершения той операции и повторите пользовательское действие; не запускайте второй конфликтующий export параллельно.

## Export возвращает `EXPORT_SOURCE_CHANGED`

Прочитанные во время export bytes больше не совпадают с source hash, выбранным в начале операции. Заново подготовьте/freeze source и повторите. При этой ошибке VontaqFS не заменяет затронутый destination target.

## Export возвращает `OPERATION_LOST`

Tracked operation успешно стартовала, но исчезла из runtime memory, обычно после restart/loss runtime. Результат считается неопределённым: не повторяйте native export автоматически, сначала reconcile application state и предложите пользователю явный retry.

## Picker возвращает `USER_CANCELLED`

Это нормальная пользовательская отмена, а не permission/runtime failure. Завершите текущее действие без изменения уже committed application state.
