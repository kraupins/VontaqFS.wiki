# Files, key/value and spaces

**Language:** [EN](Files-KV-and-Spaces) | [RU](Files-KV-and-Spaces-RU)

---

**Logical paths** are absolute VFS paths (`/notes/today.txt`), never host OS paths. `fs.files` targets the default persistent space; other spaces provide their own `.files` and `.kv`.

```ts
await fs.files.writeText('/notes/today.txt', 'hello');
await fs.files.writeJSON('/settings.json', { autosave: true });
const bytes = await fs.files.readFile('/assets/data.bin');
const info = await fs.files.stat('/notes/today.txt');
const exists = await fs.files.exists('/notes/today.txt');
await fs.files.copy('/notes/today.txt', '/notes/copy.txt');
await fs.files.delete('/notes/copy.txt');
await fs.kv.set('last-project', { id: 'p1' });
const item = await fs.kv.get<{id: string}>('last-project');
```

Use `writeFile`/`readFile` for binary bytes and arbitrary custom formats. VontaqFS does not parse opaque payloads simply to store them. `readMany()` is a bounded optimization for **known small paths**, not a recursive listing. File writes support conditional `ifMatch`; KV supports `ifVersion` or `ifMatch`.

```ts
const cache = await fs.openSpace({ key:'thumbnails', storageClass:'cache', storageCategory:'generated' });
await cache.files.writeJSON('/manifest.json', { v:1 });
await cache.clear(); // only cache/temporary
```

Classes: `persistent`, `cache`, `temporary`. Categories: `user-data`, `generated`, `index`, `backup`, `snapshot`, `custom`. `fs.listSpaces()` lists spaces in the caller's application scope. `space.clear()` on persistent storage **fails**. `fs.workspace('project-id')` groups persistent/cache/generated/index spaces without inventing another file format.

To **delete** a persistent space, the user uses Desktop → **Applications → Storage → Delete storage** and enters `DELETE`. It is not a public `space.clear()` operation.

---

[Documentation home](Home) · [Russian home](Home-RU)
