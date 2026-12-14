#requires -Version 5.1
<#
.SYNOPSIS
Find the first unverified layer in an SMB write-access test.
.DESCRIPTION
Read a checklist by default. Live mode checks DNS and TCP for one
specified Azure Files endpoint. It does not request tickets or write data.
#>
[CmdletBinding(DefaultParameterSetName='Csv')]
param(
    [Parameter(ParameterSetName='Csv')]
    [string]$Path = "$PSScriptRoot/../examples/access.csv",
    [Parameter(Mandatory,ParameterSetName='Live')]
    [ValidatePattern('^[a-z0-9]{3,24}$')][string]$StorageAccount
)
$ErrorActionPreference='Stop'
if ($PSCmdlet.ParameterSetName -eq 'Live') {
    $server = "$StorageAccount.file.core.windows.net"
    $null = Resolve-DnsName -Name $server -DnsOnly -ErrorAction Stop
    $open = Test-NetConnection -ComputerName $server -Port 445 -InformationLevel Quiet
    $rows = @([pscustomobject]@{Case='Current session'; DNS='Pass'; Port445=$(if ($open) {'Pass'} else {'Fail'})
        Ticket='Unknown'; ShareWrite='Unknown'; FolderWrite='Unknown'})
} else { $rows = @(Import-Csv -LiteralPath $Path) }
if (!$rows.Count) { throw 'The checklist is empty.' }
$gates = [ordered]@{DNS='Name resolution';Port445='SMB transport';Ticket='Kerberos ticket'
    ShareWrite='Share role';FolderWrite='Folder ACL'}
foreach ($row in $rows) {
    $state='Passed'
    $layer='All checks'
    foreach ($key in $gates.Keys) {
        if ($row.$key -notin 'Pass','Fail','Unknown') { throw "Missing or invalid $key." }
        if ($row.$key -ne 'Pass' -and $state -eq 'Passed') {
            $layer=$gates[$key]
            $state=if ($row.$key -eq 'Fail') {'Blocked'} else {'Verify'}
        }
    }
    [pscustomobject]@{Scenario=$row.Case; Finding=$layer; Status=$state}
}
