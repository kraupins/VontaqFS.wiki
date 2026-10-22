# Native import and export

**Language:** [EN](Native-Import-Export) | [RU](Native-Import-Export-RU)

---

Native operations are **user-initiated access to ordinary OS files/folders** through a picker or previously approved opaque directory grant. They are separate from private VFS logical paths. The SDK never needs to know a physical OS directory path.

### Export
```ts
const destination = await fs.destinations.create({ label:'My exports', capability:'read-write' });
const report = await fs.defaultSpace.export('/project', {
  mode:'directory', destinationId:destination.id, conflict:'update-changed',
});
```

`mode` supports the Runtime's defined file/directory/archive forms. Directory layout, conflict, bookkeeping and prune controls are explicit; **tracked prune** must not delete files without proven prior tracking. An export to an OS folder does not make those files managed VFS data.

### Import
```ts
const report = await fs.defaultSpace['import']({ mode:'file', targetPath:'/imported' });
// Uses a native picker; for a saved grant use sourceId and relative sourcePaths.
```

An import can require a saved grant with `read` or `read-write` capability. `sourcePaths` must be safe **relative** paths beneath that grant, never `C:\...`. Before long-running operations, optionally persist `requestId` and `operationId`; explicit `resumeExport()`/`resumeImport()` use the original identity, not a fresh attempt after an unknown result.

### Revoke and recover
`fs.destinations.revoke(id)` removes future access. Already exported files in an OS folder are untouched. The Desktop **Applications → Saved directories & destinations** section exposes the same user control. Saved export profiles are distinct from grants: deleting a preset does not revoke its directory permission.

---

[Documentation home](Home) · [Russian home](Home-RU)
