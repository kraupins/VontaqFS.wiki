# Connection, pairing and permissions

**Language:** [EN](Connection-and-Pairing) | [RU](Connection-and-Pairing-RU)

---

### Three separate permissions
1. **Pairing:** an instance of an app is approved by the user; a private credential persists in `ClientStateStore`.
2. **Session:** SDK proves its credential to the local Runtime for subsequent authorized calls.
3. **Directory grant:** user selects a specific OS directory through the native picker. The grant is opaque, capability-scoped and separately revocable.

Use a stable `application.externalId` and a private state store. The SDK automatically discovers `localhost:47833–47836` and verifies Runtime identity. `developmentEndpoint` is for development/testing, not public distribution.

To disconnect, Desktop → **Applications → app → Access & connections → Revoke access**. This **does not erase** managed spaces. After revocation, a new connection requires fresh user approval. `resetPairingState(stateStore)` only discards SDK-owned local pairing state; do not reset on any generic network failure.

**Saved directories:** `fs.destinations.create({label,capability})`, `.list()`, `.revoke(id)`. Revoking a directory grant leaves already exported OS files untouched. `capability: 'read-write'` is appropriate only when both import and export are authorized. Applications never need raw OS paths.

### Transfer method
The app declares `supportedChunkMethods` when connecting; Runtime and Desktop policy determine allowed PUT/POST methods. The user selects one under **Settings → Data transfer** when both are permitted. Choice applies to **new** streams only; there is no automatic PUT↔POST fallback or retroactive change to running streams. Existing PUT-only pairings need explicit reauthorization to add POST.

Trouble connecting? See [Troubleshooting](Troubleshooting).

---

[Documentation home](Home) · [Russian home](Home-RU)
