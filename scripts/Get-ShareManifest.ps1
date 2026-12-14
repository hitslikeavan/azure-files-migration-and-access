#requires -Version 5.1
# Hash only an approved, quiescent directory. Refuse reparse points rather than following them.
[CmdletBinding()]
param([Parameter(Mandatory)][string]$Root)
$ErrorActionPreference='Stop'
$base=Get-Item -LiteralPath $Root -Force
if (!$base.PSIsContainer -or $base.PSProvider.Name -ne 'FileSystem') { throw 'Expected a filesystem directory.' }
$prefix=$base.FullName.TrimEnd('\','/') + [IO.Path]::DirectorySeparatorChar
function Read-Directory([IO.DirectoryInfo]$Folder) {
    if ($Folder.Attributes -band [IO.FileAttributes]::ReparsePoint) { throw 'Reparse point. Review scope.' }
    foreach ($f in (Get-ChildItem -LiteralPath $Folder.FullName -Force)) {
        if ($f.Attributes -band [IO.FileAttributes]::ReparsePoint) { throw 'Reparse point. Review scope.' }
        if ($f.PSIsContainer) { Read-Directory $f; continue }
        $digest=(Get-FileHash -LiteralPath $f.FullName -Algorithm SHA256).Hash
        $again=Get-Item -LiteralPath $f.FullName -Force
        if ($f.Length -ne $again.Length -or $f.LastWriteTimeUtc -ne $again.LastWriteTimeUtc -or !$digest) {
            throw 'Content changed during capture. Repeat from a consistent snapshot.'
        }
        [pscustomobject]@{RelativePath=$f.FullName.Substring($prefix.Length).Replace('\','/');Bytes=$f.Length;SHA256=$digest}
    }
}
# Buffer so a failed read cannot produce a partial manifest.
$complete = @(Read-Directory $base)
if (!$complete.Count) { throw 'No files found.' }
$complete
