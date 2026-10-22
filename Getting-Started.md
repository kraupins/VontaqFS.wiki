# Getting started with the SDK

**Language:** [EN](Getting-Started) | [RU](Getting-Started-RU)

---

**Requirement:** VontaqFS Desktop/Runtime 0.2.6 running on the user's computer, Node-compatible build tooling and the public SDK 0.2.5. The SDK is host-independent; Figma has its own optional adapter.

```bash
npm install @vontaq/fs@0.2.5
```

```ts
import { VontaqFS, type ClientStateStore } from '@vontaq/fs';
const stateStore: ClientStateStore = {
  get: async key => localStorage.getItem(key),
  set: async (key, value) => { localStorage.setItem(key, value); },
  delete: async key => { localStorage.removeItem(key); },
};
const fs = await VontaqFS.connect({
  application: { kind: 'other-supported-client', externalId: 'com.example.tool', displayName: 'Example Tool' },
  stateStore,
  onPairingRequired: () => console.info('Approve in VontaqFS Desktop'),
});
try {
  await fs.writeJSON('/settings.json', { theme: 'dark' });
  const settings = await fs.readJSON('/settings.json');
  console.log(settings);
} finally { await fs.close(); }
```

Keep the state store **private and persistent**. On first use, approve the app in Desktop; later sessions reuse the pairing. `close()` ends the connection without deleting stored data. Use logical paths such as `/settings.json`, **never** Windows paths. For hosts lacking fetch/Web Crypto, use a supported adapter rather than insecure shims.

Next: [Pairing & permissions](Connection-and-Pairing) → [Files/KV/spaces](Files-KV-and-Spaces) → [Errors](Errors-and-Troubleshooting). For Figma Plugin main/UI transport: [Figma adapter](Figma-Integration).

---

[Documentation home](Home) · [Russian home](Home-RU)
