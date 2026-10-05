# Large Files, Progress and Cancellation / Большие файлы, прогресс и отмена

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
