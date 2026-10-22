# Release 0.2.4 (history)

**Language:** [EN](Release-0.2.4) | [RU](Release-0.2.4-RU)

---

**Historical release** — not the current version. Refer to [0.2.6](Release-0.2.6) for current behavior and [Changelog](https://github.com/kraupins/VontaqFS/blob/main/CHANGELOG.md) for chronological details.

0.2.4 introduced Desktop **Delete storage** and **Remove application completely** with `DELETE` confirmation and active-session/stream protections. The SDK improved bounded stream encoding and Runtime improved per-stream synchronization and read handling. Portable Storage Format and HTTP protocol remained v1. The registry for that historical line was v2; the current Runtime uses **private Registry v3**.

The distinction still matters: revoking app access does not delete managed data; full app removal does not uninstall the external app or erase exported OS files.

---

[Documentation home](Home) · [Russian home](Home-RU)
