Describe 'Share triage and cutover' {
    It 'stops before identity when TCP fails' {
        $r = & "$PSScriptRoot/../scripts/Test-SharePath.ps1"
        if ($r[0].Finding -ne 'SMB transport' -or $r[0].Status -ne 'Blocked') { throw 'Wrong gate' }
    }
    It 'distinguishes the share role from a child ACL' {
        $r = & "$PSScriptRoot/../scripts/Test-SharePath.ps1"
        if ($r[2].Finding -ne 'Share role' -or $r[3].Finding -ne 'Folder ACL' -or $r[4].Status -ne 'Passed') { throw 'Wrong layer' }
    }
    It 'flags equal-size edits and both missing directions' {
        $r=& "$PSScriptRoot/../scripts/Compare-ShareManifest.ps1"
        if (($r.Status -join ',') -ne 'TargetOnly,Diverged,Missing,Match') { throw 'Compare failed' }
    }
    It 'round trips a lab manifest' {
        $r=@(& "$PSScriptRoot/../scripts/Get-ShareManifest.ps1" -Root "$PSScriptRoot/../examples")
        if ($r.Count -lt 3 -or $r[0].SHA256.Length -ne 64) { throw 'Hash failure' }
    }
}
