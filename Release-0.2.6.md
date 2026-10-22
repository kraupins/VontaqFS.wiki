# Release 0.2.6

**Language:** [EN](Release-0.2.6) | [RU](Release-0.2.6-RU)

---

**Desktop / Runtime 0.2.6 · TypeScript SDK 0.2.5.**

Highlights of the current documentation baseline:

- Improved Runtime operation accounting: durable operation identity, receipts, scoped retained status and capacity escrow in **private Registry v3**.
- More predictable lifecycle: startup recovery before admission, bounded retention cleanup, shutdown draining and owner-scoped event delivery.
- Desktop administration: safe pairing/directory revocation, per-space and application deletion, Repair, diagnostics, snapshots/backups and updater state protection.
- SDK: portable JSON streaming encoder, bounded batching/read APIs and explicit resume/status methods. Public behavior stays host-independent.
- HTTP protocol **v1** and portable storage format **v1** remain unchanged. **Production `durableReplay` is disabled**; do not treat private v3 evidence as a negotiated public guarantee.

For older historical releases use [0.2.4](Release-0.2.4) and [0.2.3](Release-0.2.3). Complete details: [Changelog](https://github.com/kraupins/VontaqFS/blob/main/CHANGELOG.md).

---

[Documentation home](Home) · [Russian home](Home-RU)
