# Practical recipes

**Language:** [EN](Recipes) | [RU](Recipes-RU)

---

### Preferences in the default persistent space
```ts
await fs.writeJSON('/preferences.json', { theme:'dark' });
const preferences = await fs.readJSON('/preferences.json');
```

### Disposable thumbnail cache
```ts
const previews = await fs.openSpace({key:'previews',storageClass:'cache',storageCategory:'generated'});
await previews.files.writeFile('/thumb.bin',new Uint8Array([1,2,3]));
await previews.clear();
```

### Save a small tree with an honest report
```ts
const result = await fs.defaultSpace.writeTree([
  {path:'/project/a.json',bytes:new TextEncoder().encode('{"a":1}')},
  {path:'/project/b.json',bytes:new TextEncoder().encode('{"b":2}')},
]);
if (result.failedItems) console.warn('Partial tree',result);
```

### Save and export with an explicit directory grant
```ts
const grant = await fs.destinations.create({label:'Project exports',capability:'write'});
await fs.defaultSpace.export('/project',{mode:'directory',destinationId:grant.id});
// Later: await fs.destinations.revoke(grant.id);
```

### Create a restore point
```ts
const before = await fs.defaultSpace.snapshots.create('Before changes');
// Later: await fs.defaultSpace.snapshots.restore(before.id);
```

Keep original IDs for explicit resume flows; do not assume an unsuccessful network response rolled back a mutation. Use [API reference](API-Reference) for exact options.

---

[Documentation home](Home) · [Russian home](Home-RU)
