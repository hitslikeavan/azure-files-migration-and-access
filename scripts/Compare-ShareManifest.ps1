#requires -Version 5.1
# Compare point-in-time manifests. Reject ambiguous duplicates and blank hashes.
[CmdletBinding()]
param([string]$Source="$PSScriptRoot/../examples/source.csv",
      [string]$Target="$PSScriptRoot/../examples/target.csv")
$ErrorActionPreference='Stop'
function Read-Inventory([string]$Path) {
    $items=@{}
    foreach ($file in (Import-Csv -LiteralPath $Path)) {
        $key=([string]$file.RelativePath).Replace('\','/')
        if ([string]::IsNullOrWhiteSpace($key) -or $key -match '(^/|(^|/)\.\.(/|$)|:)' -or
            $items.ContainsKey($key) -or $file.SHA256 -notmatch '^[a-f0-9]{64}$' -or
            $file.Bytes -notmatch '^\d+$') { throw 'Ambiguous or invalid manifest.' }
        $items[$key]=$file
    }
    if (!$items.Count) { throw 'Empty inventory. Check collection scope.' }
    return $items
}
$a=Read-Inventory $Source
$b=Read-Inventory $Target
foreach ($key in (@($a.Keys)+@($b.Keys) | Sort-Object -Unique)) {
    $result = if (!$a.ContainsKey($key)) {'TargetOnly'}
        elseif (!$b.ContainsKey($key)) {'Missing'}
        elseif ($a[$key].Bytes -ne $b[$key].Bytes -or $a[$key].SHA256 -ne $b[$key].SHA256) {'Diverged'}
        else {'Match'}
    [pscustomobject]@{RelativePath=$key;Status=$result}
}
