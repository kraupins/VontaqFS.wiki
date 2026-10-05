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

The user revoked the application. Surface a re-approval flow. Do not convert it into `AUTH_INVALID` handling or silently delete unrelated stored application data.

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

Call `client.capabilities()` and degrade explicitly. Do not infer availability solely from version strings.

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

Пользователь отозвал доступ приложения. Покажите re-approval flow. Не превращайте это в обработку `AUTH_INVALID` и не удаляйте unrelated application data.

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

Вызовите `client.capabilities()` и явно degrade behavior. Не определяйте поддержку только по строке версии.
