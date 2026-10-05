# Native Import and Export / Native import и export

Native import/export crosses the VontaqFS logical storage boundary and therefore requires user-controlled filesystem access.

## Saved directory grants

```ts
const grant = await client.destinations.create({
  label: 'Project folder',
  capability: 'read-write',
});
```

Capabilities:

- `read`
- `write`
- `read-write`

Grant state is represented by `DestinationGrant.status`, for example `available`, `revoked`, `permission-lost`, `missing`, `read-only`, or `needs-user-action`.

List/revoke:

```ts
const grants = await client.destinations.list();
await client.destinations.revoke(grant.id);
```

Revoking the grant removes access; it does not delete external files.

## Export modes

```ts
await space.export(source, {
  mode: 'file' | 'files' | 'directory' | 'archive',
  destinationId,
  conflict,
});
```

If `destinationId` is omitted, VontaqFS can ask the user for a one-off destination.

`NativeExportReport` reports added/changed/skipped/unchanged/conflicts/deleted counts, exported bytes, guarantee, and manifest status.

## Import through the native picker

```ts
await space.import({
  mode: 'file',
  targetPath: '/imports',
  conflict: 'ask',
});
```

## Import from a saved read-capable grant

```ts
await space.import({
  mode: 'files',
  sourceId: grant.id,
  sourcePaths: ['folder/a.bin', 'folder/b.bin'],
  targetPath: '/imports',
  conflict: 'replace',
});
```

`sourcePaths` must be safe relative POSIX-style paths inside the saved grant. Absolute paths, backslashes, empty segments, `.` and `..` are rejected.

For `file`/`archive` import from a saved directory, exactly one `sourcePath` is required. `files` requires at least one path. Directory import may import the whole granted root.

Import conflict policies:

- `replace`
- `skip`
- `rename`
- `ask`

ZIP import is defense-in-depth checked by the runtime; unsafe archive paths are not extracted into VontaqFS.
