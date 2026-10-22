# Security model

**Language:** [EN](Security-Model) | [RU](Security-Model-RU)

---

### Trust boundaries
1. **User approval:** explicit pairing identifies an application and one client instance.
2. **Local Runtime:** authenticated loopback access, Runtime identity verification and a controlled endpoint pool; arbitrary localhost callers do not automatically gain storage access.
3. **Per-application spaces:** operations are scoped to owner/space. Logical paths are not direct OS paths.
4. **Native directory grants:** user-chosen, capability-scoped, opaque IDs; grants can be revoked separately from app pairing.
5. **Durable operation evidence:** partial/uncertain writes are not silently treated as absent or successful. Recovery data is kept while needed.

### Safe application design
- Store pairing state privately; do not log or transmit credentials to a service.
- Never use `Math.random()` for security identifiers. Use host Web Crypto or an approved SDK host adapter.
- Check capability negotiation; do not construct privileged HTTP requests outside public SDK contracts.
- Validate user-controlled logical paths and treat custom binary payloads as opaque.
- Use conditional writes and preserve original operation IDs for reconciliation.
- Treat `Revoke access`, `Revoke directory access`, `Delete storage`, and `Remove application completely` as **different** actions.

**Registry v3:** An older Runtime that does not understand escrow/recovery records cannot safely downgrade or rewrite the database. Restore a compatible backup instead. Do not delete root lock/journal/registry files manually. `durableReplay` remains OFF in production, even though internal durable evidence exists.

VontaqFS does not bypass host app sandbox boundaries, read undisclosed host documents, or automatically upload stored user files to external servers. Update checks/downloads are a separate opt-in/configured network activity.

---

[Documentation home](Home) · [Russian home](Home-RU)
