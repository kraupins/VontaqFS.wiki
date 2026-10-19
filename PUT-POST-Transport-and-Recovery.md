# PUT/POST Stream Transport & Recovery — 0.2.3 / Передача PUT/POST и восстановление

VontaqFS 0.2.4 supports per-connection, Runtime-authorized binary PUT or POST stream uploads through the public `@vontaq/fs` SDK (introduced in 0.2.3). This feature is available to integrations built by independent developers; it does not require a particular host application.

## English

### Authorization and method selection

- During pairing, the client can declare `supportedChunkMethods: ['PUT', 'POST']`. This declaration identifies implementation support, **not** independent proof of security authorization.
- The user approves the connection and selects one available method in VontaqFS Desktop → Settings → **Data transfer**. The selection is persisted per pairing with revision-based concurrency control (CAS). An HTTP client cannot change this trusted setting.
- A new pairing declaring both methods initially uses PUT. Previously authorized connections retain PUT-only permissions until explicitly reauthorized.
- A method change affects **new stream begins only**. Every active stream retains its pinned method until commit or abort.
- Both HTTP methods transfer raw `application/octet-stream` chunks to the same Runtime storage layer. There is no JSON/Base64 POST wrapper or automatic PUT → POST failover.

### Versions and compatibility

| Component | Minimum compatible release | Function |
| --- | --- | --- |
| VontaqFS Runtime / Desktop | `0.2.3` | Authorizes and persists selected stream method and outcomes |
| Public `@vontaq/fs` SDK | `0.2.3` | Uses the selected method; verifies ACKs and reconciles outcomes |
| HTTP wire protocol | v1 | Negotiates `chunk-upload-post` and `stream-status` capabilities |
| Portable Storage Format | v1 | Remains unchanged |
| Private SQLite registry | schema v2 | Stores pairing policy and operation journal; needs backup for rollback |

Existing high-level Files APIs remain available. A client that does not declare supported methods defaults to PUT. When an optional capability is unavailable, the SDK fails explicitly rather than silently changing the transport method. New stream-write behavior requires the matching Runtime and SDK versions.

### SDK example

```ts
import { VontaqFS } from '@vontaq/fs';

const fs = await VontaqFS.connect({
  application: {
    kind: 'other-supported-client',
    externalId: 'com.example.plugin',
    displayName: 'Example Plugin',
  },
  stateStore, // supply a ClientStateStore supported by your host
  supportedChunkMethods: ['PUT', 'POST'],
});

await fs.writeFile('/data/large.bin', bytes); // Uint8Array supplied by your integration
```

There is no per-write PUT/POST override. `writeFile`, `writeText`, `writeJSON` and `createWriter` use the Runtime-authorized method when streaming is needed.

### Wire endpoints (protocol v1)

| Operation | Route | Behavior |
| --- | --- | --- |
| Begin | `POST /v1/streams/write/begin` | Includes the pinned `chunkMethod` and `requestId` |
| PUT chunk | `PUT /v1/streams/write/{streamId}/{seq}` | Binary chunk, only for PUT streams |
| POST chunk | `POST /v1/streams/write/{streamId}/{seq}/chunk` | Binary chunk, only for POST streams |
| Current method | `POST /v1/streams/write/capability` | Authenticated pairing-scoped selection |
| Commit | `POST /v1/streams/write/{streamId}/commit` | Final checksum and outcome |
| Abort | `POST /v1/streams/write/{streamId}/abort` | Must be confirmed; not implicit rollback |
| Status | `GET /v1/streams/write/{streamId}/status` | Reads pairing-scoped outcome |
| Resolve | `POST /v1/streams/write/resolve` | Reconciles `{spaceId, requestId}` under the pairing |

The maximum chunk payload is 512 KiB, the SDK target is 256 KiB, and the maximum file size is 16 GiB. `bytesWritten` counts confirmed bytes, not bytes merely sent on the network.

### Acknowledgements and recovery

- An ACK is validated against stream ID, sequence, byte count and SHA-256. An unacknowledged request is **not** proof of failure, success or cancellation.
- Status and resolve may establish that an earlier chunk or commit was durably accepted. Unknown outcomes remain `UNCERTAIN` or under `RECONCILING`; never start an unrelated replacement write or silently switch methods just because the response was lost.
- A retry of an individual chunk is safe only when the authoritative operation state permits retransmission of the **same sequence and bytes on the same pinned stream**.
- Restart recovery consults the persistent operation journal and commit receipt where available. A missing status response is not evidence of rollback.
- Transfers that continue receiving data are not subject to a 30-second total-body wall-clock timeout; idle and resource limits still apply.

### Upgrade and security

1. Before upgrading, create and securely store a backup of the private SQLite registry. Registry schema v2 is **not readable by older Runtime versions**. A downgrade requires restoring a compatible backup alongside the older binary, not editing the schema number.
2. Update Runtime/Desktop and SDK to current version `0.2.4` (PUT/POST support was introduced in `0.2.3`). Explicitly reauthorize an existing pairing if you want to grant POST support.
3. Always obey your organization’s permitted network methods. POST is not an authorization bypass; application pairing and space permissions still apply.
4. Revoking a connection removes future access, but does not undo already committed application data.

---

## Русский

### Выбор метода и разрешения

- При первом запросе pairing интеграция может объявить `supportedChunkMethods: ['PUT', 'POST']`. Это только информация о поддержке методов клиентом, **не** самостоятельное разрешение.
- Пользователь подтверждает подключение и выбирает один разрешённый метод в VontaqFS Desktop → Settings → **Передача данных**. Выбор сохраняется отдельно для подключения с контролем ревизии (CAS). Через публичный HTTP интерфейс интеграция менять этот параметр не может.
- Новое подключение с поддержкой обоих методов начинает с PUT. Старые подключения остаются PUT-only до явного повторного разрешения.
- Изменение настройки применяется только к **новым** потокам. Уже начатый поток использует закреплённый за ним PUT или POST.
- POST отправляет те же бинарные чанки `application/octet-stream` в общий Runtime Storage Engine. Никакого Base64/JSON wrapper и автоматического fallback PUT → POST нет.

### Совместимость

Runtime/Desktop и публичный SDK `@vontaq/fs` версии **0.2.4** поддерживают потоковый контракт, впервые реализованный в 0.2.3. HTTP protocol остаётся v1 с согласованием `chunk-upload-post` и `stream-status`. Переносимый Storage Format остаётся v1; внутренний SQLite registry обновлён до schema v2. Отсутствующие возможности вызывают явную ошибку, а не скрытое переключение метода.

### Восстановление

- Количество подтверждённых байт увеличивается после корректного ACK или авторитетного доказательства принятия чанка через `status`/`resolve`.
- Потеря ответа о чанке, commit или abort **не равна** подтверждённой неудаче, успеху или отмене.
- При `UNCERTAIN`/`RECONCILING` нужно сверить результат с Runtime. Повтор допустим только для того же потока, метода, последовательности и байтов, если состояние Runtime это разрешает.
- Журнал исходов операций и подтверждённые commit receipts используются для согласования состояния после прерывания. Отсутствие ответа status не доказывает откат.
- Продолжительная передача с прогрессом не обрывается по общему 30-секундному лимиту; лимиты бездействия и ресурсов остаются.

### Обновление и безопасность

1. **Сделайте резервную копию SQLite registry до обновления.** Старый Runtime не читает schema v2. Для отката необходимы ранее сохранённая совместимая registry и соответствующая версия Runtime; менять номер schema вручную нельзя.
2. Обновите Runtime/Desktop и SDK до актуальной версии `0.2.4` (PUT/POST впервые появился в `0.2.3`). Чтобы разрешить POST существующему подключению, выполните явную повторную авторизацию.
3. Соблюдайте требования организации к HTTP-методам. POST не обходит ограничения сети, pairing или права доступа к space.
4. Отзыв доступа запрещает будущие операции, но не отменяет уже сохранённые данные.

См. [Release 0.2.3](Release-0.2.3) и [Connection and Pairing](Connection-and-Pairing).
