# Desktop user guide

**Language:** [EN](Desktop-User-Guide) | [RU](Desktop-User-Guide-RU)

---

The Desktop interface is the **user's control panel** for independent client applications. No SDK programming is needed.

### First use
1. Install and run VontaqFS Desktop.
2. Start a compatible app and request a VontaqFS connection.
3. Check its name in the pairing approval window; approve only requests you initiated.
4. Open **Applications**, select the app and inspect **Access & connections**, **Storage**, **Saved directories & destinations**, **Export presets**.

### Manage access and data

| Action | Result |
|---|---|
| **Revoke access** | Connection revoked; data retained |
| **Revoke directory access** | Saved OS folder permission revoked; previously exported files retained |
| **Remove preset** | Removes the export preset, not the underlying grant |
| **Clear cache** | Clears the selected cache space |
| **Delete storage** + `DELETE` | Removes one selected space |
| **Remove application completely** + `DELETE` | Removes app identity, managed spaces, grants and pairings; not external software or exported OS files |

For app deletion, disconnect active sessions and allow unresolved streams to settle first. Create a backup before destructive changes. Uninstalling VontaqFS is **not** a reliable user-data purge.

### Storage and recovery
- **Export**: export a space to a user-selected destination.
- **Backup**: make a portable copy; **Restore backup**: choose a backup to restore.
- **Create snapshot** / **Snapshots → Restore**: restore a local per-space point. Clients should reload after restore.
- **Repair storage**: reconcile indexing; does not delete user content to "fix" an unknown mutation.
- **Reveal folder**: for inspection, **not** for manual modification of managed contents.

### Settings
Launch at login; authorized PUT/POST method for **new** streams; automatic update checks; **Diagnostics → Refresh / Export diagnostic report**. Ordinary local storage works offline. A recovered backup does not automatically restore revoked permissions.

---

[Documentation home](Home) · [Russian home](Home-RU)
