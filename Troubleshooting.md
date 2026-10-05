# Troubleshooting / Диагностика интеграции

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
