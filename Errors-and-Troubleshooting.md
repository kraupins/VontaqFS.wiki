# Errors and Troubleshooting / Ошибки и диагностика

> **Since VontaqFS 0.2.3 / Начиная с 0.2.3:** Authorized binary PUT/POST streaming and status-based recovery require compatible Runtime/Desktop/SDK versions (0.2.3 or newer). Previously approved pairings remain PUT-only until reauthorization. [Transport & Recovery](PUT-POST-Transport-and-Recovery) explains permissions and registry v2 migration.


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

Application logic should branch on `error.code`, not localized/user-facing message text.

## Complete exported error-code set

Connection/runtime/transport:

- `RUNTIME_UNREACHABLE`
- `RUNTIME_DISCONNECTED`
- `RUNTIME_STARTING`
- `RUNTIME_STOPPED`
- `PORT_CONFLICT`
- `TRANSPORT_ERROR`
- `TRANSPORT_TIMEOUT`
- `TRANSPORT_CANCELLED`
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

## 0.2.1 transport/liveness distinctions

Do not treat every request failure as “runtime unavailable”:

- `RUNTIME_UNREACHABLE` — initial discovery could not find a usable runtime.
- `RUNTIME_DISCONNECTED` — a previously connected client has evidence that the runtime is no longer reachable.
- `TRANSPORT_ERROR` — the request path failed, but runtime presence has not been disproven.
- `TRANSPORT_TIMEOUT` — an actual transport deadline fired.
- `TRANSPORT_CANCELLED` — explicit/local cancellation or abort.

Runtime-returned wire errors such as `STREAM_EXPIRED`, `AUTH_REVOKED`, or `STORAGE_UNAVAILABLE` remain authoritative and should not be remapped to generic transport errors.

## Common recovery rules

- `RUNTIME_UNREACHABLE`: tell the user to start/install/update VontaqFS; use normal SDK discovery rather than tight polling or a single hard-coded port.
- `RUNTIME_DISCONNECTED`: reconnect using the same application identity and state store after the runtime is available again.
- `TRANSPORT_ERROR` / `TRANSPORT_TIMEOUT`: do not erase pairing state automatically; the request path may have failed while the runtime is healthy.
- `TRANSPORT_CANCELLED`: treat explicit user/application cancellation separately from connectivity failures.
- `PAIRING_REQUIRED` / `PAIRING_PENDING`: wait for Desktop approval flow.
- `AUTH_REVOKED`: require re-approval; do not silently treat it as an arbitrary network failure.
- `CONFLICT`: re-read latest state and resolve/merge intentionally.
- `MATERIALIZATION_LIMIT`: switch to `createReader()` rather than increasing memory usage blindly.
- `DESTINATION_GRANT_REVOKED` / `DESTINATION_UNAVAILABLE`: ask the user to select/grant a destination again.
- `CAPABILITY_UNAVAILABLE`: update the runtime or avoid the optional feature; do not infer support from version text alone.
- `USER_CANCELLED`: normal picker cancellation; usually end the current action without presenting a runtime failure.
- `DESTINATION_BUSY`: another native export is using the same destination; wait/retry the user action rather than running a conflicting export.
- `EXPORT_SOURCE_CHANGED`: regenerate/freeze the source and retry; VontaqFS did not replace the affected destination target.
- `OPERATION_LOST`: the runtime lost a started tracked operation; treat the result as uncertain and do not automatically retry destructive/native export work.
- `overflow-resync-required` event: re-read the affected state.

For explicit pairing recovery, call `resetPairingState(stateStore)` only after the user chooses to forget/reconnect pairing. Generic transport errors are not a reason to reset pairing.

---

## RU

## Обработка типизированных ошибок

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

Логика приложения должна ветвиться по `error.code`, а не по локализованному или пользовательскому тексту сообщения.

## Полный набор экспортируемых кодов ошибок

Подключение/runtime/transport:

- `RUNTIME_UNREACHABLE`
- `RUNTIME_DISCONNECTED`
- `RUNTIME_STARTING`
- `RUNTIME_STOPPED`
- `PORT_CONFLICT`
- `TRANSPORT_ERROR`
- `TRANSPORT_TIMEOUT`
- `TRANSPORT_CANCELLED`
- `RUNTIME_IDENTITY_MISMATCH`
- `RUNTIME_IDENTITY_AMBIGUOUS`
- `PAIRING_RUNTIME_NOT_FOUND`
- `PROTOCOL_INCOMPATIBLE`
- `RUNTIME_UPDATING`
- `RUNTIME_SHUTTING_DOWN`
- `CAPABILITY_UNAVAILABLE`

Pairing и авторизация:

- `PAIRING_REQUIRED`
- `PAIRING_PENDING`
- `PAIRING_DENIED`
- `PAIRING_EXPIRED`
- `AUTH_INVALID`
- `AUTH_REVOKED`
- `PERMISSION_DENIED`

Хранилище/пути/конкурентный доступ:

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

Потоки:

- `STREAM_NOT_FOUND`
- `STREAM_SEQUENCE_INVALID`
- `STREAM_CHECKSUM_MISMATCH`
- `STREAM_EXPIRED`

Операции и native access:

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

## Разделение transport/liveness ошибок в 0.2.1

Не следует превращать любую ошибку запроса в «runtime недоступен»:

- `RUNTIME_UNREACHABLE` — initial discovery не нашёл доступный runtime.
- `RUNTIME_DISCONNECTED` — для уже подключённого клиента подтверждено, что runtime больше недоступен.
- `TRANSPORT_ERROR` — сломался путь запроса, но отсутствие runtime не доказано.
- `TRANSPORT_TIMEOUT` — действительно сработал transport deadline.
- `TRANSPORT_CANCELLED` — явная локальная отмена или abort.

Ошибки, возвращённые самим runtime, например `STREAM_EXPIRED`, `AUTH_REVOKED` или `STORAGE_UNAVAILABLE`, остаются authoritative и не должны переклассифицироваться в generic transport errors.

## Типовые правила восстановления

- `RUNTIME_UNREACHABLE`: предложить пользователю установить/запустить/обновить VontaqFS; использовать обычный SDK discovery, а не tight polling или один hard-coded port.
- `RUNTIME_DISCONNECTED`: после возвращения runtime подключиться заново с той же application identity и `stateStore`.
- `TRANSPORT_ERROR` / `TRANSPORT_TIMEOUT`: не удалять pairing state автоматически; мог сломаться только путь запроса.
- `TRANSPORT_CANCELLED`: отличать явную пользовательскую/локальную отмену от connectivity failure.
- `PAIRING_REQUIRED` / `PAIRING_PENDING`: дождаться подтверждения в Desktop.
- `AUTH_REVOKED`: запросить повторное разрешение; не трактовать как обычную сетевую ошибку.
- `CONFLICT`: перечитать актуальное состояние и явно выполнить merge/resolve.
- `MATERIALIZATION_LIMIT`: перейти на `createReader()`, а не бесконтрольно увеличивать объём памяти.
- `DESTINATION_GRANT_REVOKED` / `DESTINATION_UNAVAILABLE`: попросить пользователя заново выбрать или разрешить destination.
- `CAPABILITY_UNAVAILABLE`: обновить runtime или отказаться от опциональной функции; поддержку нельзя определять только по строке версии.
- `USER_CANCELLED`: нормальная отмена picker; обычно достаточно завершить текущее действие без показа runtime error.
- `DESTINATION_BUSY`: другой native export уже использует тот же destination; дождаться его завершения и повторить пользовательское действие.
- `EXPORT_SOURCE_CHANGED`: заново подготовить/freeze source и повторить; VontaqFS не заменил затронутый destination target.
- `OPERATION_LOST`: runtime потерял уже запущенную tracked operation; результат считается неопределённым, поэтому destructive/native export нельзя автоматически повторять.
- event `overflow-resync-required`: полностью перечитать затронутое состояние.

Для явного восстановления pairing вызывайте `resetPairingState(stateStore)` только после пользовательского действия forget/reconnect. Обычная transport error не является причиной сбрасывать pairing.
