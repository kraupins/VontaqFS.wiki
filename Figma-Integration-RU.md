# Дополнительный адаптер Figma Plugin

**Language:** [EN](Figma-Integration) | [RU](Figma-Integration-RU)

---

VontaqFS **не привязан к Figma**. `@vontaq/fs/figma` — необязательный поддерживаемый адаптер для окружения Figma Plugin **main ↔ UI**. UI предоставляет браузерную сеть и Web Crypto, остальные приложения используют общий `@vontaq/fs` и свой разрешённый transport.

### Код Figma main
```ts
import { VontaqFS } from '@vontaq/fs';
import { createFigmaMainHostAdapter, createFigmaConnectOptions } from '@vontaq/fs/figma';
figma.showUI(__html__, { visible:false, width:1, height:1 });
const host = createFigmaMainHostAdapter({ postMessage: msg => figma.ui.postMessage(msg) });
figma.ui.onmessage = message => { if (host.handleUiMessage(message)) return; /* сообщения приложения */ };
await host.ready();
const fs = await VontaqFS.connect({
  ...createFigmaConnectOptions(figma,{displayName:'Example Plugin',host}),
  onPairingRequired:()=>figma.notify('Подтвердите доступ в VontaqFS Desktop'),
});
// при закрытии: await fs.close(); host.close();
```

### Код Figma UI
```ts
import { handleVontaqFSFigmaUiMessage } from '@vontaq/fs/figma';
window.onmessage = async event => {
  const msg = event.data?.pluginMessage;
  if (await handleVontaqFSFigmaUiMessage(msg, {
    postMessage: reply => parent.postMessage({pluginMessage:reply},'*'),
  })) return;
  // сообщения приложения
};
```

Инициализируйте `host.ready()` перед connect; соединяйте SDK handler с уже существующим обработчиком сообщений хоста. `createFigmaConnectOptions` использует `figma.clientStorage` для pairing. Стабильный ID берётся из `figma.pluginId` или `figma.widgetId`, не придумывается вручную. В манифесте нужно разрешить **все** четыре локальных endpoint (`http://localhost:47833`…`47836`). SDK экспортирует `VONTAQ_FS_FIGMA_NETWORK_ACCESS` / `createVontaqFSFigmaNetworkAccess`.

Адаптер использует безопасную случайность из UI и отказывает, если её нельзя получить. Это не разрешает доступ к внутреннему root VFS, облачную выгрузку или обход ограничений Figma.

---

[Главная](Home-RU) · [English home](Home)
