# PUT/POST, durable evidence and recovery

**Language:** [EN](PUT-POST-Transport-and-Recovery) | [RU](PUT-POST-Transport-and-Recovery-RU)

---

### Authorization is per connection
At first pairing an app declares `supportedChunkMethods?: ('PUT'|'POST')[]`. Desktop **Settings → Data transfer** permits a choice only within the intersection of app support, Runtime support and verified policy. The selected method applies to new streams; active streams keep their original method. No covert fallback between PUT and POST is permitted.

### Lost acknowledgements are ambiguous
A timeout, connection reset or interrupted process **does not prove** that a mutation failed. A chunk may have reached Runtime before its response was lost. For explicit streaming, inspect `writer.status()`. For tracked long jobs and retained operations, use the public SDK status/retained lookup methods with the original identity. Do not retry the same logical write with a fresh request ID until the prior outcome is resolved.

- **Completed with matching durable proof:** use the confirmed result; do not apply again.
- **Running, reconciling or recovery required:** do not force a terminal status, duplicate child writes or delete evidence.
- **Explicitly confirmed failed/cancelled with no effects:** handle according to the typed result.
- **Partially applied batch/import:** preserve the successful prefix and use the explicit resume contract if applicable.

### Storage identity
HTTP wire protocol is **v1**, portable Storage Format **v1**. The **private** local SQLite Registry is **v3** with retained receipts, operation identity and capacity escrow. It is not a user-facing portable format and cannot be downgraded to an older Runtime that ignores v3 without a compatible backup. Production `durableReplay` is not enabled or advertised; code must negotiate capabilities rather than assume it.

See [Errors](Errors-and-Troubleshooting) and [Batch](Batch-and-WriteTree).

---

[Documentation home](Home) · [Russian home](Home-RU)
