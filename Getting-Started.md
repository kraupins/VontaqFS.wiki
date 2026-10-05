# Getting Started / Быстрый старт

## 1. Install the SDK / Установка SDK

```bash
npm install @vontaq/fs
```

The package is ESM-first and includes TypeScript declarations.

## 2. Provide client-local state

The SDK stores its client instance identifier and pairing credential through `ClientStateStore`. This storage belongs to the integrating application; it is not VontaqFS user payload storage.

```ts
import { VontaqFS, type ClientStateStore } from '@vontaq/fs';

const stateStore: ClientStateStore = {
  async get(key) {
    return localStorage.getItem(key);
  },
  async set(key, value) {
    localStorage.setItem(key, value);
  },
  async delete(key) {
    localStorage.removeItem(key);
  },
};
```

## 3. Connect

```ts
const client = await VontaqFS.connect({
  application: {
    kind: 'other-supported-client',
    externalId: 'com.example.product',
    displayName: 'Example Product',
  },
  stateStore,
  onPairingRequired(event) {
    console.info(`Approve pairing ${event.pairingId} in VontaqFS Desktop`);
  },
});
```

The first connection may require approval in VontaqFS Desktop. Later sessions reuse the persisted pairing credential automatically.

For Figma, use `createFigmaConnectOptions()` instead of manually creating the identity/store. See [Figma Integration](Figma-Integration).

## 4. Write and read

```ts
await client.writeText('/hello.txt', 'Hello VontaqFS');
const text = await client.readText('/hello.txt');

await client.writeJSON('/settings.json', { theme: 'dark' });
const settings = await client.readJSON<{ theme: string }>('/settings.json');

await client.writeFile('/data.bin', new Uint8Array([1, 2, 3]));
const bytes = await client.readFile('/data.bin');
```

These convenience methods target the default persistent space. The same methods are available through `client.files`.

## 5. Close when finished

```ts
await client.close();
```

Closing invalidates the current SDK connection/session state. Application data in VontaqFS remains stored.

## Logical paths

VontaqFS paths are logical absolute POSIX-style paths such as:

```text
/project/state.json
/cache/preview.bin
```

They are **not** Windows/macOS filesystem paths. Native OS access is handled through user-selected grants and import/export APIs.

## Recommended integration sequence / Рекомендуемый порядок

1. connect;
2. call `capabilities()` when optional features matter;
3. open a workspace/space if the default space is not enough;
4. use high-level Files/KV APIs first;
5. use explicit streaming only when the application wants incremental consumption/production;
6. use native import/export only for user-visible OS interaction;
7. handle `VontaqFSError.code`, not message text.
