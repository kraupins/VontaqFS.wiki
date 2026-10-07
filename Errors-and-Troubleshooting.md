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
- `CAPABILITY_UNAVAILABLE`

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
- `OPERATION_LOST`
- `OPERATION_NOT_OWNED`
- `OPERATION_NOT_CANCELLABLE`
- `DESTINATION_GRANT_REQUIRED`
- `DESTINATION_GRANT_REVOKED`
- `DESTINATION_BUSY`
- `DESTINATION_UNAVAILABLE`
- `DESTINATION_READ_ONLY`
- `USER_CANCELLED`
- `EXPORT_CANCELLED`
- `EXPORT_CONFLICT`
- `EXPORT_SOURCE_CHANGED`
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
- `CAPABILITY_UNAVAILABLE`: update the runtime or avoid the optional feature; do not infer support from version text alone.
- `USER_CANCELLED`: normal picker cancellation; usually end the current action without presenting a runtime failure.
- `DESTINATION_BUSY`: another native export is using the same destination; wait/retry the user action rather than running a conflicting export.
- `EXPORT_SOURCE_CHANGED`: regenerate/freeze the source and retry; VontaqFS did not replace the affected destination target.
- `OPERATION_LOST`: the runtime lost a started tracked operation; treat the outcome as uncertain and do not automatically retry destructive/native export work.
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
- `CAPABILITY_UNAVAILABLE`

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
- `OPERATION_LOST`
- `OPERATION_NOT_OWNED`
- `OPERATION_NOT_CANCELLABLE`
- `DESTINATION_GRANT_REQUIRED`
- `DESTINATION_GRANT_REVOKED`
- `DESTINATION_BUSY`
- `DESTINATION_UNAVAILABLE`
- `DESTINATION_READ_ONLY`
- `USER_CANCELLED`
- `EXPORT_CANCELLED`
- `EXPORT_CONFLICT`
- `EXPORT_SOURCE_CHANGED`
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
- `CAPABILITY_UNAVAILABLE`: обновить runtime или не использовать optional feature; поддержку нельзя определять только по строке версии.
- `USER_CANCELLED`: нормальная отмена picker; обычно нужно просто завершить текущую action без runtime error.
- `DESTINATION_BUSY`: другой native export уже использует тот же destination; дождитесь/повторите действие вместо конкурентного export.
- `EXPORT_SOURCE_CHANGED`: заново подготовьте/freeze source и повторите; VontaqFS не заменил затронутый destination target.
- `OPERATION_LOST`: runtime потерял уже запущенную tracked operation; outcome считается uncertain, поэтому destructive/native export нельзя автоматически повторять.
- event `overflow-resync-required`: полностью перечитать затронутое состояние.
