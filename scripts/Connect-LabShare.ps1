#requires -Version 5.1
# Use the interactive user's Kerberos context. Never replace another mapping.
[CmdletBinding(SupportsShouldProcess)]
param([Parameter(Mandatory)][ValidatePattern('^[a-z0-9]{3,24}$')][string]$StorageAccount,
      [Parameter(Mandatory)][ValidatePattern('^[a-z0-9][a-z0-9-]{1,61}[a-z0-9]$')][string]$Share,
      [ValidatePattern('^[D-Z]$')][string]$Letter='R')
$ErrorActionPreference='Stop'
$unc="\\$StorageAccount.file.core.windows.net\$Share"
$drive=Get-PSDrive -Name $Letter -ErrorAction SilentlyContinue
if ($drive) {
    if ($drive.DisplayRoot -eq $unc -or $drive.Root -eq $unc) { return 'Already mapped' }
    throw 'Drive letter occupied. No changes made.'
}
if ($PSCmdlet.ShouldProcess("$Letter to $unc",'Map persistent drive for this user')) {
    New-PSDrive -Name $Letter -PSProvider FileSystem -Root $unc -Persist -Scope Global -ErrorAction Stop
}
