# Large Files, Progress and Cancellation / Большие файлы, прогресс и отмена

> **Since VontaqFS 0.2.3 / Начиная с 0.2.3:** Authorized binary PUT/POST streaming and status-based recovery require compatible Runtime/Desktop/SDK versions (0.2.3 or newer). Previously approved pairings remain PUT-only until reauthorization. [Transport & Recovery](PUT-POST-Transport-and-Recovery) explains permissions and registry v2 migration.


## EN

## Automatic streaming

High-level `writeFile()` automatically chooses streaming when the payload exceeds the direct-transfer threshold. Callers do not need to manually chunk normal writes.

High-level reads materialize the entire result and therefore enforce a materialization ceiling. For large files that should be consumed incrementally, use `createReader()`.

## Reader

```ts
const reader = await client.files.createReader('/large/input.bin');
try {
  for (;;) {
    const chunk = await reader.read();
    if (!chunk) break;
    consume(chunk);
  }
} finally {
  await reader.close();
}
```

`VontaqFSReader` exposes:

- `streamId`
- `file`
- `read()`
- `close()`

## Writer

```ts
const writer = await client.files.createWriter('/large/output.bin', {
  declaredSize: totalBytes,
});

try {
  await writer.write(chunkA);
  await writer.write(chunkB);
  const info = await writer.commit();
} catch (error) {
  await writer.abort();
  throw error;
}
```

`VontaqFSWriter` exposes `streamId`, `bytesWritten`, `write`, `commit`, `abort`.

## Progress

Operations that accept `OperationOptions` may report runtime-owned progress:

```ts
await client.files.writeFile('/large/data.bin', bytes, {
  progress: {
    presentation: 'client',
    onProgress(progress) {
      console.log(progress.status, progress.bytesCompleted, progress.bytesTotal);
    },
  },
});
```

Presentation modes:

- `silent` — no client/system progress presentation requested;
- `client` — integration owns progress UI;
- `vontaqfs` — VontaqFS may present progress in its operations window.

`OperationProgress` can include byte/item totals, throughput, ETA, phase, status, cancellation capability, result, and error.

## Cancellation

```ts
const controller = new AbortController();

const promise = client.defaultSpace.export('/project', {
  mode: 'archive',
  format: 'zip',
  signal: controller.signal,
  progress: { presentation: 'vontaqfs' },
});

controller.abort();
await promise;
```

Abort requests backend cancellation. The SDK does not claim an operation is cancelled before the runtime acknowledges its final state.

---

---

## RU

## Автоматический streaming

Высокоуровневый `writeFile()` автоматически переключается на streaming, когда payload превышает порог прямой передачи. Для обычной записи вручную делить данные на chunks не нужно.

Высокоуровневое чтение материализует результат целиком и поэтому ограничено materialization ceiling. Для больших файлов используйте `createReader()` и обрабатывайте chunks постепенно.

## Reader

```ts
const reader = await client.files.createReader('/large/input.bin');
try {
  while (true) {
    const chunk = await reader.read();
    if (chunk.byteLength === 0) break;
    consume(chunk);
  }
} finally {
  await reader.close();
}
```

`VontaqFSReader` предоставляет `streamId`, `file`, `read()` и `close()`.

## Writer

```ts
const writer = await client.files.createWriter('/large/output.bin', {
  declaredSize: expectedBytes,
});

try {
  for (const chunk of chunks) {
    await writer.write(chunk);
  }
  await writer.commit();
} catch (error) {
  await writer.abort().catch(() => {});
  throw error;
}
```

`VontaqFSWriter` предоставляет `streamId`, `bytesWritten`, `write()`, `commit()` и `abort()`.

В `0.2.1` streamed writes используют idempotent same-sequence retry contract runtime. При неопределённом результате transport SDK повторяет тот же stream ID, sequence и bytes; локальное состояние sequence/checksum продвигается только после подтверждённого ACK.

## Прогресс

Операции с `OperationOptions` могут сообщать прогресс:

```ts
await space.export('/generated', {
  mode: 'directory',
  progress: {
    presentation: 'client',
    onProgress(progress) {
      renderProgress(progress);
    },
  },
});
```

`presentation`:

- `silent` — UI прогресса не требуется;
- `client` — прогресс отображает интеграция;
- `vontaqfs` — прогресс может отображать системное окно VontaqFS, если capability доступна.

`OperationProgress` может содержать phase/status, byte/item totals, throughput, ETA, result/error и признак cancellable.

## Отмена

Передайте `AbortSignal` через operation options:

```ts
const controller = new AbortController();

await space.export('/generated', {
  mode: 'directory',
  signal: controller.signal,
});
```

Отмена пользователя должна быть отдельным lifecycle-сигналом. Не используйте произвольный общий wall-clock timeout как замену cancellation или liveness detection.

В `0.2.1`, если `requestTimeoutMs` не задан, authenticated operational requests не получают фиксированный hard deadline только из-за длительности операции.
