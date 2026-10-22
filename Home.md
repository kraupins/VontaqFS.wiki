# VontaqFS documentation

**Language:** [EN](Home) | [RU](Home-RU)

---

**VontaqFS** is a local-first storage runtime and Windows desktop manager for independent applications and plugins. Applications use the same public `@vontaq/fs` SDK, regardless of their host. The user controls client pairing, directories, storage and deletion in Desktop.

**Versions:** Desktop/Runtime **0.2.6** · SDK **0.2.5** · HTTP protocol **v1** · portable storage format **v1** · private SQLite registry **v3**.

### Choose your path

| I want to… | Read |
|---|---|
| Use VontaqFS as an end user | [User README](https://github.com/kraupins/VontaqFS#readme), [Desktop guide](Desktop-User-Guide) |
| Integrate an application | [Getting started](Getting-Started), [Connection & pairing](Connection-and-Pairing) |
| Store data | [Files, KV & spaces](Files-KV-and-Spaces), [Streaming](Large-Files-Progress-and-Cancellation) |
| Import/export to OS folders | [Native import/export](Native-Import-Export), [Formats & presets](Custom-Formats-and-Export) |
| Safely handle partial operations | [Batch & writeTree](Batch-and-WriteTree), [Recovery](PUT-POST-Transport-and-Recovery) |
| Understand limitations | [Capabilities & limits](Capabilities-and-Limits), [Security](Security-Model) |
| Diagnose a problem | [Troubleshooting](Troubleshooting), [Error reference](Errors-and-Troubleshooting) |
| Look up methods | [SDK API reference](API-Reference) |

### Architecture in one minute

`Application or plugin → public SDK → authenticated local Runtime → isolated storage space`.

Every app has a stable identity and its own storage spaces; native file/directory permissions are granted through the OS picker. Runtime never treats an arbitrary remote HTTP caller as an authorized app. SDK method names are **not** arbitrary HTTP endpoints.

> Data protection: revoking access does not delete stored data. Deleting a space or an app is a distinct Desktop action. A lost response does not mean a write failed. Production `durableReplay` is not enabled.

[Source repository](https://github.com/kraupins/VontaqFS) · [SDK on npm](https://www.npmjs.com/package/@vontaq/fs) · [Issues](https://github.com/kraupins/VontaqFS/issues) · [License](https://github.com/kraupins/VontaqFS/blob/main/LICENSE)

---

[Documentation home](Home) · [Russian home](Home-RU)
