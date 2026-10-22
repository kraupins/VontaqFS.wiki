# Large files, progress and cancellation

**Language:** [EN](Large-Files-Progress-and-Cancellation) | [RU](Large-Files-Progress-and-Cancellation-RU)

---

`writeFile()` selects direct or streaming transfer automatically. For incremental data or a file larger than the SDK's materialization limit, use explicit streams. All file contents remain opaque bytes.

```ts
const writer = await fs.files.createWriter('/large/output.bin');
try { await writer.write(partA); await writer.write(partB); await writer.commit(); }
catch (error) {
  // Outcome of commit may be unknown; do not blindly retry with a new ID.
  const status = await writer.status().catch(() => null);
  console.warn('Reconcile before retrying', status, error);
  throw error;
}
const reader = await fs.files.createReader('/large/output.bin');
try {
  for (;;) { const chunk = await reader.read(); if (chunk === null) break; consume(chunk); }
} finally { await reader.close(); }
```

Use `OperationOptions.progress` with `presentation: 'silent' | 'client'` or the supported presentation mode. Pass an `AbortSignal` to request cancellation; **cancellation does not guarantee rollback**. If the network drops during chunk/commit/abort, query the original status, including retained status when applicable. Never claim that a missing response means the operation was aborted.

Direct target: **256 KiB**; stream chunk max **512 KiB**; default materialization **64 MiB**; max logical file **16 GiB**. Use exported `VONTAQ_FS_*` constants. Large files should be consumed as streams instead of collecting every chunk in memory. Read [Transport & recovery](PUT-POST-Transport-and-Recovery) for PUT/POST negotiation.

---

[Documentation home](Home) · [Russian home](Home-RU)
