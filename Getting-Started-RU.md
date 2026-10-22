# Быстрый старт SDK

**Language:** [EN](Getting-Started) | [RU](Getting-Started-RU)

---

**Необходимо:** работающий VontaqFS Desktop/Runtime 0.2.6 и публичный SDK 0.2.5. SDK не зависит от конкретного хоста; для Figma существует отдельный необязательный адаптер.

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
  onPairingRequired: () => console.info('Подтвердите подключение в VontaqFS Desktop'),
});
try {
  await fs.writeJSON('/settings.json', { theme: 'dark' });
  console.log(await fs.readJSON('/settings.json'));
} finally { await fs.close(); }
```

`ClientStateStore` должен быть **приватным и постоянным**. Первое подключение подтверждается в Desktop, последующие используют сохранённый credential. `close()` закрывает соединение, **не** удаляя данные. Пути VFS — `/settings.json`, а не `C:\...`. Если в хосте нет fetch/Web Crypto, используйте штатный адаптер, не небезопасную подмену.

Далее: [Сопряжение](Connection-and-Pairing-RU) → [Файлы/KV/spaces](Files-KV-and-Spaces-RU) → [Ошибки](Errors-and-Troubleshooting-RU). Для Figma: [Адаптер](Figma-Integration-RU).

---

[Главная](Home-RU) · [English home](Home)
