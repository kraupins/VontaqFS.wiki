# Optional Figma Plugin adapter

**Language:** [EN](Figma-Integration) | [RU](Figma-Integration-RU)

---

VontaqFS is **not Figma-specific**. `@vontaq/fs/figma` is one optional, supported host adapter for the Figma Plugin **main ↔ UI** environment, where the UI supplies browser networking and Web Crypto. Other applications use `@vontaq/fs` directly through their own supported transports.

### Figma main code
```ts
import { VontaqFS } from '@vontaq/fs';
import { createFigmaMainHostAdapter, createFigmaConnectOptions } from '@vontaq/fs/figma';
figma.showUI(__html__, { visible:false, width:1, height:1 });
const host = createFigmaMainHostAdapter({ postMessage: msg => figma.ui.postMessage(msg) });
figma.ui.onmessage = message => { if (host.handleUiMessage(message)) return; /* app messages */ };
await host.ready();
const fs = await VontaqFS.connect({
  ...createFigmaConnectOptions(figma,{displayName:'Example Plugin',host}),
  onPairingRequired:()=>figma.notify('Approve access in VontaqFS Desktop'),
});
// when closing: await fs.close(); host.close();
```

### Figma UI code
```ts
import { handleVontaqFSFigmaUiMessage } from '@vontaq/fs/figma';
window.onmessage = async event => {
  const msg = event.data?.pluginMessage;
  if (await handleVontaqFSFigmaUiMessage(msg, {
    postMessage: reply => parent.postMessage({pluginMessage:reply},'*'),
  })) return;
  // app-specific messages
};
```

Initialize `host.ready()` before connecting, and compose SDK handlers with the host's existing message handlers. Use `figma.clientStorage` for persistent pairing state via `createFigmaConnectOptions`. `figma.pluginId` or `figma.widgetId` forms a stable application identity; do not invent one. UI iframe network permissions must allow **each** official loopback endpoint (`http://localhost:47833`…`47836`), not just one port. Review the SDK-exported `VONTAQ_FS_FIGMA_NETWORK_ACCESS` / `createVontaqFSFigmaNetworkAccess` helpers.

The adapter uses secure entropy from the UI and must fail closed if unavailable. This is **not** a reason to expose the private storage directory, upload files off-device or bypass Figma host restrictions.

---

[Documentation home](Home) · [Russian home](Home-RU)
