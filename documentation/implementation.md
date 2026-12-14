[← Project overview](../README.md) · [Troubleshooting](troubleshooting.md) · [Security and rollback](security-considerations.md)

# Restoring access during an Azure Files migration

**Implementation guide** · Enterprise experience

I checked group membership, share roles and inherited permissions, investigated Kerberos ticket retrieval and moved requested files manually while the migration was underway. I also documented a recurring case where password sign-in restored access after PIN sign-in failed.

![User session · Folder evidence · Write test passes? · Review failed layer · Check data parity](../diagrams/decision.svg)

**On this page**  
Capture the two separate failures · Decide whether to cut over · Technical references

## Capture the two separate failures

1. Record the path the application uses, the drive target, the user's sign-in method and whether the failure affects opening, creating, changing or renaming a file. Compare an affected user with a known-good one in the same folder.
2. In the user's session, check the approved storage endpoint. `Test-SharePath` in live mode resolves the Azure public-cloud name, tests TCP 445 and stops at an unknown identity check. A private endpoint still needs the correct DNS answer for that name.
3. Review the current ticket list for the intended CIFS service and check the actual identity source. Local group output alone cannot show every cloud role. Compare the share-level data role and the effective rights on the specific child folder. Check explicit deny entries, broken inheritance and the identity represented by any unresolved SID.
4. After an approved membership or ACL correction, refresh the affected session. Test a disposable file in a designated folder. Confirm the intended user can edit and a control user still cannot. Keep sign-in workarounds separate from permanent fixes.

```powershell
# Optional Windows checks, from an authorized user's session
$account = Read-Host 'Lab storage account name'
./scripts/Test-SharePath.ps1 -StorageAccount $account
Get-SmbMapping
klist
./scripts/Connect-LabShare.ps1 -StorageAccount $account -Share 'documents' -WhatIf
```

## Decide whether to cut over

The comparison in this repository is an independent recreation of a migration safeguard. Run the bundled example first.

```powershell
./scripts/Compare-ShareManifest.ps1 | Sort-Object Status
```

| Path in the exercise | Finding | Decision |
|---|---|---|
| `forms/brief.txt` | Match | File content agrees |
| `forms/blank.txt` | Missing | Confirm whether the source should be copied |
| `draft.txt` | Diverged | Same byte count, different digest. Keep both versions |
| `archive.txt` | TargetOnly | Check ownership before any cleanup |

For two small, approved snapshot directories, collect manifests outside both trees. Hashing reads every byte. Budget for transfer, tier recall and time before widening the scope.

```powershell
$left = Read-Host 'Source snapshot directory'
$right = Read-Host 'Target snapshot directory'
$source = @(./scripts/Get-ShareManifest.ps1 -Root $left)
$target = @(./scripts/Get-ShareManifest.ps1 -Root $right)
$source | Export-Csv ./source-local.csv -NoTypeInformation
$target | Export-Csv ./target-local.csv -NoTypeInformation
./scripts/Compare-ShareManifest.ps1 -Source ./source-local.csv -Target ./target-local.csv
```

The collector refuses reparse points, so a tiered tree needs a separate supported inventory method. Empty directories, alternate streams, ownership and ACL equivalence need their own checks. Freeze writes during the final comparison, retain both copies of diverged files and have owners validate application access before redirecting drives.

## Technical references

[File and directory permissions](https://learn.microsoft.com/en-us/azure/storage/files/storage-files-identity-configure-file-level-permissions) · [Azure Files connection troubleshooting](https://learn.microsoft.com/en-us/azure/storage/files/storage-troubleshoot-windows-file-connection-problems)
