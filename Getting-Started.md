# Getting Started / Быстрый старт

> **Since VontaqFS 0.2.3 / Начиная с 0.2.3:** Authorized binary PUT/POST streaming and status-based recovery require compatible Runtime/Desktop/SDK versions (0.2.3 or newer). Previously approved pairings remain PUT-only until reauthorization. [Transport & Recovery](PUT-POST-Transport-and-Recovery) explains permissions and registry v2 migration.


## EN

## 1. Install the SDK

```bash
npm install @vontaq/fs
```

The package is ESM-first and includes TypeScript declarations. A compatible VontaqFS Desktop runtime must also be installed and running.

## 2. Provide client-local state

The SDK stores its client instance identifier and pairing credential through `ClientStateStore`. This state belongs to the integrating application; it is not VontaqFS user payload storage.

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

For Figma Plugin integrations, do **not** stop at `createFigmaConnectOptions()` alone. Use the supported main↔UI host adapter from `@vontaq/fs/figma`; it provides the Figma-compatible VFS transport and secure random source. See [Figma Integration](Figma-Integration).

## 4. Write and read

```ts
await client.writeText('/hello.txt', 'Hello VontaqFS');
const text = await client.readText('/hello.txt');

await client.writeJSON('/settings.json', { theme: 'dark' });
const settings = await client.readJSON<{ theme: string }>('/settings.json');

await client.writeFile('/data.bin', new Uint8Array([1, 2, 3]));
const bytes = await client.readFile('/data.bin');
```

These convenience methods target the default persistent space. The same operations are available through `client.files`.

## 5. Close when finished

```ts
await client.close();
```

Closing the SDK connection does not delete spaces or application data. Revoking a pairing also leaves managed data intact. The **unpublished 0.2.4 Desktop source candidate** adds a separate `DELETE`-confirmed operation for permanently removing an application and its VontaqFS-managed spaces; it does not uninstall the external plugin or delete previously exported OS files.

## Logical paths

VontaqFS paths are logical absolute POSIX-style paths such as:

```text
/project/state.json
/cache/preview.bin
```

They are **not** Windows/macOS filesystem paths. Native OS access is handled through user-selected grants and import/export APIs.

## Recommended integration sequence

1. connect;
2. call `capabilities()` when optional features matter;
3. open a workspace/space if the default space is not enough;
4. use high-level Files/KV APIs first;
5. use explicit streaming only when the application wants incremental consumption/production;
6. use native import/export only for user-visible OS interaction;
7. handle `VontaqFSError.code`, not message text;
8. for Figma Plugin, create and initialize the official host adapter before `VontaqFS.connect()`.

---

## RU

## 1. Установка SDK

```bash
npm install @vontaq/fs
```

Пакет ориентирован на ESM и содержит TypeScript declarations. На компьютере также должен быть установлен и запущен совместимый VontaqFS Desktop.

## 2. Локальное состояние клиента

SDK хранит идентификатор экземпляра клиента и pairing credential через `ClientStateStore`. Это состояние принадлежит интегрирующему приложению и не является пользовательским хранилищем данных VontaqFS.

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

## 3. Подключение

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

Первое подключение может потребовать подтверждения в VontaqFS Desktop. Следующие сессии автоматически используют сохранённый pairing credential.

Для Figma Plugin недостаточно использовать только `createFigmaConnectOptions()`. Подключайте официальный main↔UI host adapter из `@vontaq/fs/figma`: он предоставляет совместимый с Figma transport и безопасный источник случайных байтов. Подробности: [Интеграция с Figma](Figma-Integration).

## 4. Запись и чтение

```ts
await client.writeText('/hello.txt', 'Hello VontaqFS');
const text = await client.readText('/hello.txt');

await client.writeJSON('/settings.json', { theme: 'dark' });
const settings = await client.readJSON<{ theme: string }>('/settings.json');

await client.writeFile('/data.bin', new Uint8Array([1, 2, 3]));
const bytes = await client.readFile('/data.bin');
```

Эти convenience-методы работают с постоянным space по умолчанию. Те же операции доступны через `client.files`.

## 5. Закрытие соединения

```ts
await client.close();
```

Закрытие SDK-соединения и отзыв pairing не удаляют spaces или данные приложения. В **неопубликованном исходном кандидате Desktop 0.2.4** добавлено отдельное удаление приложения с управляемыми хранилищами после ввода `DELETE`; это не деинсталляция внешнего плагина и не удаление ранее экспортированных файлов ОС.

## Логические пути

VontaqFS использует абсолютные POSIX-style логические пути:

```text
/project/state.json
/cache/preview.bin
```

Это **не** Windows/macOS filesystem paths. Доступ к файловой системе ОС выполняется через выбранные пользователем grants и native import/export API.

## Рекомендуемая последовательность интеграции

1. выполнить `connect()`;
2. вызвать `capabilities()`, если используются опциональные функции;
3. открыть workspace/space, если space по умолчанию недостаточно;
4. сначала использовать высокоуровневые Files/KV API;
5. использовать streaming напрямую только при необходимости инкрементального чтения/записи;
6. native import/export использовать только для пользовательского взаимодействия с ОС;
7. обрабатывать `VontaqFSError.code`, а не текст сообщения;
8. для Figma Plugin создать и инициализировать официальный host adapter до `VontaqFS.connect()`.
