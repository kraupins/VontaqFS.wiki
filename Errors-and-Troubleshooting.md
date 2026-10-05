# Errors and Troubleshooting / Ошибки и диагностика

## EN

## Handle typed errors

```ts
import { isVontaqFSError } from '@vontaq/fs';

try {
  await client.readJSON('/state.json');
} catch (error) {
  if (isVontaqFSError(error)) {
    console.error(error.code, error.message, error.details);
  } else {
    throw error;
  }
}
```

Code should branch on `error.code`, not localized/user-facing message text.

## Complete exported error-code set

Connection/runtime:

- `RUNTIME_UNREACHABLE`
- `RUNTIME_STARTING`
- `RUNTIME_STOPPED`
- `PORT_CONFLICT`
- `RUNTIME_IDENTITY_MISMATCH`
- `RUNTIME_IDENTITY_AMBIGUOUS`
- `PAIRING_RUNTIME_NOT_FOUND`
- `PROTOCOL_INCOMPATIBLE`
- `RUNTIME_UPDATING`
- `RUNTIME_SHUTTING_DOWN`

Pairing/auth:

- `PAIRING_REQUIRED`
- `PAIRING_PENDING`
- `PAIRING_DENIED`
- `PAIRING_EXPIRED`
- `AUTH_INVALID`
- `AUTH_REVOKED`
- `PERMISSION_DENIED`

Storage/path/concurrency:

- `SPACE_NOT_FOUND`
- `PATH_INVALID`
- `PATH_CONFLICT`
- `NOT_FOUND`
- `ALREADY_EXISTS`
- `CONFLICT`
- `REQUEST_TOO_LARGE`
- `MATERIALIZATION_LIMIT`
- `FILE_TOO_LARGE`
- `QUOTA_EXCEEDED`
- `DISK_SPACE_LOW`
- `RATE_LIMITED`
- `STORAGE_UNAVAILABLE`
- `STORAGE_CORRUPT`

Streams:

- `STREAM_NOT_FOUND`
- `STREAM_SEQUENCE_INVALID`
- `STREAM_CHECKSUM_MISMATCH`
- `STREAM_EXPIRED`

Operations/native access:

- `OPERATION_NOT_FOUND`
- `OPERATION_NOT_OWNED`
- `OPERATION_NOT_CANCELLABLE`
- `DESTINATION_GRANT_REQUIRED`
- `DESTINATION_GRANT_REVOKED`
- `DESTINATION_UNAVAILABLE`
- `DESTINATION_READ_ONLY`
- `EXPORT_CANCELLED`
- `EXPORT_CONFLICT`
- `IMPORT_CANCELLED`
- `ARCHIVE_UNSUPPORTED`
- `SNAPSHOT_NOT_FOUND`
- `SNAPSHOT_RESTORE_CONFLICT`
- `BATCH_CANCELLED`
- `REQUEST_INVALID`
- `INTERNAL_ERROR`

The canonical list is exported as `VONTAQ_FS_ERROR_CODES`.

## Common recovery rules

- `RUNTIME_UNREACHABLE`: tell the user to start/install VontaqFS; retry with backoff rather than tight polling.
- `PAIRING_REQUIRED` / `PAIRING_PENDING`: wait for Desktop approval flow.
- `AUTH_REVOKED`: require re-approval; do not silently treat it as an arbitrary network failure.
- `CONFLICT`: re-read latest state and resolve/merge intentionally.
- `MATERIALIZATION_LIMIT`: switch to `createReader()` rather than increasing memory usage blindly.
- `DESTINATION_GRANT_REVOKED` / `DESTINATION_UNAVAILABLE`: ask the user to select/grant a destination again.
- `overflow-resync-required` event: re-read the affected state.

---

## RU

## Обработка typed errors

```ts
import { isVontaqFSError } from '@vontaq/fs';

try {
  await client.readJSON('/state.json');
} catch (error) {
  if (isVontaqFSError(error)) {
    console.error(error.code, error.message, error.details);
  } else {
    throw error;
  }
}
```

Логика приложения должна ветвиться по `error.code`, а не по локализованному/user-facing тексту сообщения.

## Полный набор экспортируемых error codes

Connection/runtime:

- `RUNTIME_UNREACHABLE`
- `RUNTIME_STARTING`
- `RUNTIME_STOPPED`
- `PORT_CONFLICT`
- `RUNTIME_IDENTITY_MISMATCH`
- `RUNTIME_IDENTITY_AMBIGUOUS`
- `PAIRING_RUNTIME_NOT_FOUND`
- `PROTOCOL_INCOMPATIBLE`
- `RUNTIME_UPDATING`
- `RUNTIME_SHUTTING_DOWN`

Pairing/auth:

- `PAIRING_REQUIRED`
- `PAIRING_PENDING`
- `PAIRING_DENIED`
- `PAIRING_EXPIRED`
- `AUTH_INVALID`
- `AUTH_REVOKED`
- `PERMISSION_DENIED`

Storage/path/concurrency:

- `SPACE_NOT_FOUND`
- `PATH_INVALID`
- `PATH_CONFLICT`
- `NOT_FOUND`
- `ALREADY_EXISTS`
- `CONFLICT`
- `REQUEST_TOO_LARGE`
- `MATERIALIZATION_LIMIT`
- `FILE_TOO_LARGE`
- `QUOTA_EXCEEDED`
- `DISK_SPACE_LOW`
- `RATE_LIMITED`
- `STORAGE_UNAVAILABLE`
- `STORAGE_CORRUPT`

Streams:

- `STREAM_NOT_FOUND`
- `STREAM_SEQUENCE_INVALID`
- `STREAM_CHECKSUM_MISMATCH`
- `STREAM_EXPIRED`

Operations/native access:

- `OPERATION_NOT_FOUND`
- `OPERATION_NOT_OWNED`
- `OPERATION_NOT_CANCELLABLE`
- `DESTINATION_GRANT_REQUIRED`
- `DESTINATION_GRANT_REVOKED`
- `DESTINATION_UNAVAILABLE`
- `DESTINATION_READ_ONLY`
- `EXPORT_CANCELLED`
- `EXPORT_CONFLICT`
- `IMPORT_CANCELLED`
- `ARCHIVE_UNSUPPORTED`
- `SNAPSHOT_NOT_FOUND`
- `SNAPSHOT_RESTORE_CONFLICT`
- `BATCH_CANCELLED`
- `REQUEST_INVALID`
- `INTERNAL_ERROR`

Канонический список экспортируется как `VONTAQ_FS_ERROR_CODES`.

## Типовые правила восстановления

- `RUNTIME_UNREACHABLE`: попросить пользователя установить/запустить VontaqFS; retry с backoff, а не tight polling.
- `PAIRING_REQUIRED` / `PAIRING_PENDING`: дождаться подтверждения в Desktop.
- `AUTH_REVOKED`: запросить повторное разрешение; не трактовать как обычную сетевую ошибку.
- `CONFLICT`: перечитать актуальное состояние и явно merge/resolve.
- `MATERIALIZATION_LIMIT`: перейти на `createReader()`, а не бесконтрольно увеличивать память.
- `DESTINATION_GRANT_REVOKED` / `DESTINATION_UNAVAILABLE`: попросить пользователя заново выбрать/разрешить destination.
- event `overflow-resync-required`: полностью перечитать затронутое состояние.
