# Troubleshooting checklist

**Language:** [EN](Troubleshooting) | [RU](Troubleshooting-RU)

---

### Application cannot connect
1. Start VontaqFS Desktop and check **Settings → Diagnostics**.
2. Confirm the client actually initiated pairing and is shown under **Applications**.
3. If revoked, request a new pairing approval; **do not** auto-reset credentials on every timeout.
4. Let the SDK discover the official localhost endpoint pool (`47833–47836`). Port conflicts appear in diagnostics.
5. For special hosts, ensure the supported transport and secure random adapter is initialized.

### Import/export cannot access a folder
- Native picker cancellation means **no grant** was approved.
- Check the saved grant's `read`/`write`/`read-write` capability and whether it was revoked.
- An old grant ID cannot authorize a *different* physical folder. Reopen the picker to choose a new destination.
- Exported files remain in the OS folder after revocation; removal of an export preset does not revoke the grant.

### Write or job ended with timeout/uncertainty
- Do not blindly retry with a new `requestId`.
- Look up stream, operation or retained status using the original owner and IDs.
- On `PARTIALLY_APPLIED`, list confirmed children and reconcile the rest.
- On `NEEDS_REPAIR`/`RECOVERY_REQUIRED`, preserve contents and use Desktop **Repair storage**, then review the result.

### Restore or delete fails
- Disconnect active clients/streams before destructive deletion.
- Back up before permanent changes; type `DELETE` where the Desktop explicitly requests it.
- Restore may require clients to refresh their caches; restored data does **not** reapprove pairings.
- Do not manually remove SQLite registry, lock or recovery journal files.

### Need assistance?
Open **Settings → Diagnostics → Export diagnostic report** and share sanitized technical details, Runtime/SDK versions, operation ID and the typed error code. Never send pairing credentials or unredacted personal file contents. [Issues](https://github.com/kraupins/VontaqFS/issues).

---

[Documentation home](Home) · [Russian home](Home-RU)
