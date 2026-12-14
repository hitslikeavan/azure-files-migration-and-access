# Restoring access during an Azure Files migration

![Azure Files · Entra ID · Kerberos · PowerShell](diagrams/technologies.svg)

**Enterprise experience** · Cloud infrastructure · [Implementation](documentation/implementation.md) · [Troubleshooting](documentation/troubleshooting.md) · [Security](documentation/security-considerations.md)

## Project overview

I helped move users from an on-premises share to Azure Files. When users could open the share but couldn't save in a particular folder, I worked through the identity and permission layers and checked for missing content separately.

### Business problem

A synchronization gap left files on the old share. People could keep editing a copy that other users couldn't see. Giving everyone broader rights would have left that data problem untouched.

### What I did

I checked group membership, share roles and inherited permissions, investigated Kerberos ticket retrieval and moved requested files manually while the migration was underway. I also documented a recurring case where password sign-in restored access after PIN sign-in failed.

## Results and business impact

Group-based access started working and I recovered requested files. The password sign-in workaround was temporary. I would keep the old share available for recovery until full reconciliation and owner acceptance. Final retirement of that share is unconfirmed.

> **Evidence note** — The demonstration uses synthetic inputs. Its results are separate from my historical observations above.

## Architecture and workflow

```mermaid
flowchart TD
  A["Windows session"] --> B{"DNS and SMB reachable?"}
  B -->|No| C["Check name and route"]
  B -->|Yes| D{"CIFS ticket available?"}
  D -->|No| E["Inspect sign-in context"]
  D -->|Yes| F["Share role and folder ACL"]
  F --> G["Test the required operation"]
  H["Source and target manifests"] --> I["Reconcile missing and changed files"]
  G --> J["Owner acceptance"]
  I --> J
```

A passing write test and a complete migration require different evidence.

## Implementation

Record the failing operation, verify the session and test one folder. Reconcile content separately before cutover.

[Read the step-by-step guide](documentation/implementation.md) · [Workflow SVG](diagrams/workflow.svg) · [Decision diagram](diagrams/decision.svg)

### Run the demonstration

From the repository root, use Windows PowerShell 5.1 or PowerShell 7 on Windows. This command reads local examples and requires no tenant credentials.

```powershell
./scripts/Test-SharePath.ps1 | Format-Table -AutoSize
```

![Synthetic PowerShell results for Cloud infrastructure](screenshots/lab-results.png)

**How to read the result.** The child-folder case passes the network, ticket and share checks. The next investigation belongs at the folder. The retest shows the expected result in the lab.

[Captured JSON](examples/observed.json) · [Standalone HTML report](examples/report.html) · [Test cases](tests/Project.Tests.ps1)

## Scripts and source code

| File | Purpose |
|---|---|
| [Test-SharePath.ps1](scripts/Test-SharePath.ps1) | Classifies the first failed or unknown gate. Optional live mode needs Windows DNS and networking cmdlets. |
| [Get-ShareManifest.ps1](scripts/Get-ShareManifest.ps1) | Reads a stable directory and emits relative path, byte count and SHA-256. |
| [Compare-ShareManifest.ps1](scripts/Compare-ShareManifest.ps1) | Compares two manifests without copying or deleting files. |
| [Connect-LabShare.ps1](scripts/Connect-LabShare.ps1) | Maps one free Windows drive in the user context. Supports `-WhatIf`. |

<details>
<summary>Verify the example and inspect the workflow</summary>

Run `./tests/Verify.ps1` from the project root with Pester installed. It parses the PowerShell files, compares the demonstration with the captured output and runs the [project tests](tests/Project.Tests.ps1). The [Windows workflow](.github/workflows/checks.yml) supports manual runs and relevant pull requests. It checks both PowerShell hosts and runs PSScriptAnalyzer when available.

Treat any optional connected step in the implementation guide as a separate lab exercise.

</details>

## Challenges and troubleshooting

**Browse succeeds but save fails.** The share accepted the session. Check effective Modify rights at the exact folder and whether the application needs create and rename. Create, edit and rename a disposable file as the intended user.

[Review the other failure cases and validation steps](documentation/troubleshooting.md)

## Security considerations

**Access.** Use a scoped read identity for manifests and a separate authorized test identity for write checks. The mapper uses the interactive Windows identity. No storage key belongs in a drive script. Keep path inventories and ticket output out of source control.

[Deployment boundaries and rollback](documentation/security-considerations.md)

## What I learned

Seeing someone browse a folder and fail to save taught me where a drive-mapping test falls short. I now check the exact operation in a child folder, then compare the copies independently.

### Skills demonstrated

SMB fault isolation, least-privilege access, ACL inheritance, migration planning and data reconciliation.

### Future improvements

I would automate the exception list from consistent snapshots and add a sign-off step for each folder owner before cutover.

---

[Change log](CHANGELOG.md) · [Portfolio](https://github.com/hitslikeavan/hitslikeavan)
