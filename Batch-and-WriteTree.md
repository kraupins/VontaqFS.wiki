# Batch and writeTree

**Language:** [EN](Batch-and-WriteTree) | [RU](Batch-and-WriteTree-RU)

---

### Ordered does not mean atomic
`space.batch(operations)` executes a bounded ordered list of file/KV actions. An earlier successful child **remains committed** if a later child fails or is cancelled. A report may be partial; do not infer outcomes for absent items. At most **64** operations and **512 KiB** of direct write payload are accepted in one batch.

`space.writeTree(entries)` is the recommended high-level API for writing a tree of mixed small and large files: small files are grouped into bounded batches; larger ones use ordinary streaming. It is also **not an all-or-none transaction**.

```ts
const report = await fs.defaultSpace.writeTree([
  {path:'/project/config.json', bytes:new TextEncoder().encode('{"version":1}')},
  {path:'/project/notes.txt', bytes:new TextEncoder().encode('hello')},
]);
console.log(report.completedItems, report.failedItems);
```

### Recovery
Save original `operationId` (and each child `requestId` for `batch`) **before starting** if explicit resume is required. `space.resumeBatch(operations,{operationId})` requires original child request IDs; `space.resumeWriteTree(entries,{operationId})` requires the original tree identity. Never create new IDs to replay an uncertain mutation. A failed SDK call can have a confirmed successful prefix.

The Runtime durably accounts for protected outcomes; production `durableReplay` remains disabled. `PARTIALLY_APPLIED` and unknown outcomes require reconciliation, not a blind retry. See [Transport & recovery](PUT-POST-Transport-and-Recovery).

---

[Documentation home](Home) · [Russian home](Home-RU)
