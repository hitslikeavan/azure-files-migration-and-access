[← Project overview](../README.md) · [Implementation](implementation.md) · [Troubleshooting](troubleshooting.md)

# Security and rollback

**Access.** Use a scoped read identity for manifests and a separate authorized test identity for write checks. The mapper uses the interactive Windows identity. No storage key belongs in a drive script. Keep path inventories and ticket output out of source control.

**Change boundary.** The offline commands never connect to a share. The mapper can persist a new drive. Review `-WhatIf` first and use an unused letter. Do not apply recursive permission resets to solve a single failed child folder.

**Rollback.** Record the original target, grants and inheritance. Remove only a drive mapping introduced by the pilot, restore its original target if needed and reverse the specific ACL change. If users have written to both locations, pause writes and reconcile changes before reverting routing. Keep the recovery copy until sign-off.

## Scope of verification

The bundled test suite uses synthetic inputs and temporary local files. It does not check a live tenant, deploy software or change enterprise settings. The decision table and screenshot were produced for this portfolio. No production export is included.
