# Troubleshooting / Диагностика интеграции

## EN

## “VontaqFS is not reachable”

1. Confirm VontaqFS Desktop is installed and running.
2. Do not hard-code only port 47833; use SDK discovery.
3. Do not use `developmentEndpoint` in published integrations.
4. Handle `RUNTIME_STARTING` separately from permanent failure when appropriate.

## Pairing keeps appearing

The integration must provide a persistent `ClientStateStore`. If state is stored only in memory, pairing state disappears on restart.

For Figma, use `createFigmaConnectOptions()` so pairing state is backed by `figma.clientStorage`.

## `AUTH_REVOKED`

The user revoked the application. Surface a re-approval flow. Do not convert it into `AUTH_INVALID` handling or silently delete unrelated stored application data. When the user explicitly chooses reconnect, call `resetPairingState(stateStore)` and then run the normal `VontaqFS.connect()` approval flow. Do not auto-reset pairing after generic connection failures.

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
2. Не hard-code только порт 47833 — используйте SDK discovery.
3. Не используйте `developmentEndpoint` в published integrations.
4. При необходимости отличайте `RUNTIME_STARTING` от постоянной ошибки.

## Pairing появляется каждый запуск

Интеграция должна передавать persistent `ClientStateStore`. Если state хранится только в памяти, pairing исчезнет после restart.

Для Figma используйте `createFigmaConnectOptions()`, чтобы pairing state сохранялся в `figma.clientStorage`.

## `AUTH_REVOKED`

Пользователь отозвал доступ приложения. Покажите re-approval flow. Не превращайте это в обработку `AUTH_INVALID` и не удаляйте unrelated application data. Когда пользователь явно выбирает reconnect, вызовите `resetPairingState(stateStore)`, затем обычный approval flow через `VontaqFS.connect()`. Не делайте pairing reset автоматически после общих connection errors.

## `MATERIALIZATION_LIMIT`

High-level read потребовал бы слишком много памяти. Перейдите на `createReader()` и обрабатывайте chunks постепенно.

## Export destination перестал работать

Проверьте `client.destinations.list()`. Статусы `revoked`, `permission-lost`, `missing`, `read-only`, `needs-user-action` требуют user-visible recovery/reselection flow.

## Watch пропустил изменения

При `overflow-resync-required` полностью перечитайте relevant logical state и затем продолжайте watch.

## Конфликт конкурентных writers

Получите актуальные `etag`/`version`, merge application state при необходимости и повторите операцию с обновлёнными `ifMatch`/`ifVersion`.

## Custom binary неожиданно изменился

VontaqFS хранит arbitrary bytes отдельно от format metadata. Проверьте собственный encoder/decoder приложения. Для application-specific binary при необходимости задайте `opaque: true`.

## Нужна функция, которой нет в старом runtime

Вызовите `client.capabilities()` и явно degrade behavior. Не определяйте поддержку только по строке версии. Новый optional call 0.2 на старом совместимом runtime возвращает `CAPABILITY_UNAVAILABLE`.

## Export возвращает `DESTINATION_BUSY`

Другой native export уже работает с тем же canonical destination root. Дождитесь/завершите ту операцию и повторите пользовательское действие; не запускайте конкурентный export в тот же destination.

## Export возвращает `EXPORT_SOURCE_CHANGED`

Прочитанные во время export bytes перестали совпадать с source hash, выбранным при старте операции. Заново подготовьте/freeze source и повторите. При этой ошибке VontaqFS не заменяет затронутый destination target.

## Export возвращает `OPERATION_LOST`

Tracked operation успешно стартовала, но исчезла из runtime memory, обычно после restart/loss runtime. Outcome считается uncertain: не повторяйте native export автоматически, сначала reconcile application state и предложите пользователю явный retry.

## Picker возвращает `USER_CANCELLED`

Это нормальная пользовательская отмена, а не permission/runtime failure. Завершите текущую action без изменения committed application state.
