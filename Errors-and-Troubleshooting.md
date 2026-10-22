# Error handling and recovery states

**Language:** [EN](Errors-and-Troubleshooting) | [RU](Errors-and-Troubleshooting-RU)

---

`VontaqFSError.code` is the stable programmatic contract. Do **not** match English error text. Codes returned by Runtime depend on the failing route and state; the categories below are guidance, not an exhaustive enumeration.

| Category / example | Correct action |
|---|---|
| `RUNTIME_UNREACHABLE` or transport timeout | Check Desktop/endpoint; outcome of any in-flight write may be uncertain |
| Pairing revoked / authorization denied | Ask the user to authorize again; do not erase application files |
| Conflict / `ifMatch` / `ifVersion` mismatch | Re-read current value; merge or request user decision |
| Storage capacity / disk exhaustion | Free space or reduce operation size; retry only after checking original status |
| `PARTIALLY_APPLIED` | Use the reported confirmed prefix; reconcile unknown children |
| `RECOVERY_REQUIRED`, `RECONCILING`, `NEEDS_REPAIR` | Preserve evidence, consult status/Repair; do not forge a completed result |
| Cancellation | Cancellation request is not always a terminal proof or rollback |
| Picker cancelled | Treat as a user cancellation; do not silently reuse a different directory grant |

```ts
import { isVontaqFSError } from '@vontaq/fs';
try { await fs.files.writeText('/notes.txt', 'hello'); }
catch (error) {
  if (isVontaqFSError(error)) {
    console.error(error.code);
    // Route-specific handling; do not blindly issue a new mutation ID.
  }
  throw error;
}
```

For a lost stream commit use `writer.status()`. For an already-admitted job, use existing operation IDs and public status/resume APIs; never infer failure from missing HTTP ACK. Users can export **Settings → Diagnostics → Export diagnostic report** without exposing file bytes or credentials. See the [step-by-step troubleshooting guide](Troubleshooting).

---

[Documentation home](Home) · [Russian home](Home-RU)
