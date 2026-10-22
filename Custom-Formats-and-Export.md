# Custom formats, destinations and presets

**Language:** [EN](Custom-Formats-and-Export) | [RU](Custom-Formats-and-Export-RU)

---

VontaqFS stores **arbitrary bytes**; a custom/opaque file is not parsed just to store or preview it. Registered formats provide metadata about handling, but never bypass ownership and directory permission checks.

`fs.formats.register(descriptor)`, `.list()`, `.delete(id)` manage registered descriptors. Follow the precise `FormatDescriptorInput` type from `@vontaq/fs`; do not claim arbitrary file parsers or executable converters are automatically installed.

### Saved destinations and presets
```ts
const destination = await fs.destinations.create({label:'Release output',capability:'write'});
const preset = await fs.exportPresets.save({
  name:'Release',destinationId:destination.id,sourcePath:'/release',
  mode:'directory',conflict:'update-changed',
});
await fs.defaultSpace.exportPreset(preset);
```

A preset references a **grant ID**, not a raw OS path. `exportPresets.delete(preset.id)` removes only the preset. `destinations.revoke(destination.id)` revokes directory permission. Previously exported external files remain untouched. Use native picker flow to choose a new directory when an old grant is revoked.

For file conflicts, select an explicit policy; `replace`, `skip`, `rename`, `ask` are import conflict choices. For exports, use the `ExportConflictPolicy` union from the SDK rather than assuming import and export policies are identical.

---

[Documentation home](Home) · [Russian home](Home-RU)
