# Figma Integration

The `@vontaq/fs/figma` entry point adapts VontaqFS connection state to Figma plugin/widget APIs.

## Connect

```ts
import { VontaqFS } from '@vontaq/fs';
import {
  createFigmaConnectOptions,
  bindFigmaDocument,
} from '@vontaq/fs/figma';

const client = await VontaqFS.connect({
  ...createFigmaConnectOptions(figma, {
    displayName: 'Example Figma Plugin',
  }),
  onPairingRequired() {
    figma.notify('Approve access in VontaqFS Desktop');
  },
});
```

`createFigmaConnectOptions()`:

- derives application identity from `figma.pluginId` or `figma.widgetId`;
- uses `figma.clientStorage` through `FigmaClientStateStore`;
- returns the `application` + `stateStore` fields expected by `VontaqFS.connect()`.

## Document binding

```ts
const binding = await bindFigmaDocument(figma);
const workspace = await client.workspace(binding.id, {
  displayName: binding.displayName,
});
```

`bindFigmaDocument()` stores a stable versioned non-secret document binding in root plugin data. Legacy raw IDs are migrated into the current envelope. Future unsupported binding versions fail closed rather than being overwritten.

## Manifest network access

The Figma helper exports the official endpoint fragment:

```ts
import {
  VONTAQ_FS_FIGMA_NETWORK_ACCESS,
  createVontaqFSFigmaNetworkAccess,
} from '@vontaq/fs/figma';
```

Use the returned `allowedDomains`/`reasoning` data when constructing the plugin manifest network access settings instead of maintaining a separate mutable endpoint list.

## Public Figma exports

- `FigmaClientStateStore`
- `getFigmaClientIdentity`
- `createFigmaConnectOptions`
- `bindFigmaDocument`
- `VONTAQ_FS_FIGMA_NETWORK_ACCESS`
- `createVontaqFSFigmaNetworkAccess`
- associated Figma-like interfaces/types
