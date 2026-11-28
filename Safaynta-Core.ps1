# Safaynta Computer - Core (shared by GUI and Web)
# Safe by design: every action is logged, nothing is deleted permanently
# except temp files and (optional) Recycle Bin.

$ErrorActionPreference = 'SilentlyContinue'

$script:LogDir = "$env:USERPROFILE\Desktop\Safaynta-Computer"
$script:LogFile = Join-Path $script:LogDir 'Safaynta-Log.txt'
New-Item -ItemType Directory -Force -Path $script:LogDir | Out-Null

function Write-SLog {
    param([string]$Message)
    $line = '[{0}] {1}' -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $Message
    Add-Content -Encoding UTF8 -Path $script:LogFile -Value $line
    return $line
}

function Test-Admin {
    $p = [Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
    return $p.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}

function Get-DiskInfo {
    $out = @()
    foreach ($d in @('C','E')) {
        $drive = Get-PSDrive -Name $d -ErrorAction SilentlyContinue
        if ($drive -and $drive.Used -ne $null -and $drive.Free -ne $null) {
            $freeGB  = [math]::Round($drive.Free / 1GB, 1)
            $usedGB  = [math]::Round($drive.Used / 1GB, 1)
            $out += "Drive $d : banaan $freeGB GB (waxaa la isticmaalay $usedGB GB)"
        }
    }
    if ($out.Count -eq 0) { $out += 'Drives not found.' }
    return $out
}

function Remove-UserTemp {
    param([int]$OlderThanHours = 24)
    $targets = @($env:TEMP, "$env:LOCALAPPDATA\Temp")
    $cutoff  = (Get-Date).AddHours(-$OlderThanHours)
    $n = 0
    foreach ($t in $targets) {
        if (-not (Test-Path $t)) { continue }
        Get-ChildItem -Path $t -Force -ErrorAction SilentlyContinue |
            Where-Object { $_.LastWriteTime -lt $cutoff } |
            ForEach-Object {
                try { Remove-Item -LiteralPath $_.FullName -Recurse -Force -ErrorAction Stop; $n++ }
                catch { } # locked (in use) -> skip
            }
    }
    $msg = "Nadiifiyay temp files: $n shay ($OlderThanHours saac oo ka da' weyn)"
    Write-SLog $msg
    return @($msg)
}

function Remove-WindowsTemp {
    $t = 'C:\Windows\Temp'
    if (-not (Test-Admin)) { return @('FIIRO: Admin ma leh - ku fur "Run as administrator" si Windows Temp loo nadiifiyo') }
    if (-not (Test-Path $t)) { return @('C:\Windows\Temp ma jiro') }
    $cutoff = (Get-Date).AddHours(-24)
    $n = 0
    Get-ChildItem -Path $t -Force -ErrorAction SilentlyContinue |
        Where-Object { $_.LastWriteTime -lt $cutoff } |
        ForEach-Object {
            try { Remove-Item -LiteralPath $_.FullName -Recurse -Force -ErrorAction Stop; $n++ }
            catch { }
        }
    $msg = "Windows Temp: $n shay ayaa la nadiifiyay"
    Write-SLog $msg
    return @($msg)
}

function Clear-RB {
    $out = @()
    foreach ($d in @('C','E')) {
        try { Clear-RecycleBin -DriveLetter $d -Force -ErrorAction Stop; $out += "Recycle Bin ($d): la nadiifiyay" }
        catch { $out += "Recycle Bin ($d): lama nadiifin (fayl ayaa la isticmaalayaa?)" }
    }
    Write-SLog ($out -join ' | ')
    return $out
}

function Get-EmptyFolders {
    $roots = @("$env:USERPROFILE\Desktop", "$env:USERPROFILE\Documents", "$env:USERPROFILE\Downloads")
    $out = @()
    foreach ($r in $roots) {
        if (-not (Test-Path $r)) { continue }
        Get-ChildItem -Path $r -Directory -Recurse -Depth 3 -ErrorAction SilentlyContinue |
            Where-Object { -not (Get-ChildItem -LiteralPath $_.FullName -Force -ErrorAction SilentlyContinue) } |
            ForEach-Object { $out += $_.FullName }
    }
    if ($out.Count -eq 0) { $out += '(Empty folders lama helin)' }
    return $out
}

function Move-EmptyToBackup {
    $dest = "$env:USERPROFILE\Desktop\Empty-Junk"
    New-Item -ItemType Directory -Force -Path $dest | Out-Null
    $empties = Get-EmptyFolders | Where-Object { $_ -ne '(Empty folders lama helin)' }
    $moved = 0
    foreach ($e in $empties) {
        $base   = Split-Path $e -Leaf
        $target = Join-Path $dest $base
        if (Test-Path $target) { $target = "$target-$(Get-Random -Maximum 999)" }
        try { Move-Item -LiteralPath $e -Destination $target -ErrorAction Stop; $moved++ } catch { }
    }
    $msg = "Empty folders waxaa loo guuriyay Empty-Junk: $moved"
    Write-SLog $msg
    return @($msg, "Halka: $dest")
}

function Get-DupNames {
    $roots = @("$env:USERPROFILE\Desktop", "$env:USERPROFILE\Documents")
    $names = @{}
    foreach ($r in $roots) {
        if (-not (Test-Path $r)) { continue }
        Get-ChildItem -Path $r -Force -ErrorAction SilentlyContinue | ForEach-Object {
            if (-not $names.ContainsKey($_.Name)) { $names[$_.Name] = @() }
            $names[$_.Name] += $_.FullName
        }
    }
    $out = @()
    foreach ($k in ($names.Keys | Sort-Object)) {
        if ($names[$k].Count -gt 1) { $out += "$k  ==>  " + ($names[$k] -join ' ; ') }
    }
    if ($out.Count -eq 0) { $out += '(Nuqullo (isku magac) lama helin)' }
    return $out
}

function Get-BigFiles {
    param([int]$MinMB = 100)
    $roots = @("$env:USERPROFILE\Desktop", "$env:USERPROFILE\Documents", "$env:USERPROFILE\Downloads")
    $min = $MinMB * 1MB
    $out = @()
    foreach ($r in $roots) {
        if (-not (Test-Path $r)) { continue }
        Get-ChildItem -Path $r -Recurse -File -ErrorAction SilentlyContinue |
            Where-Object { $_.Length -gt $min } |
            Sort-Object Length -Descending | Select-Object -First 8 |
            ForEach-Object { $out += ('{0,7:N0} MB  {1}' -f ($_.Length / 1MB), $_.FullName) }
    }
    if ($out.Count -eq 0) { $out += "(Fayl > $MinMB MB lama helin)" }
    return $out
}

function Fix-LocalShellFolders {
    $base = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer'
    $map = @(
        @{ Sub = 'User Shell Folders'; Val = 'Desktop';                              Value = "$env:USERPROFILE\Desktop" }
        @{ Sub = 'User Shell Folders'; Val = 'Personal';                             Value = "$env:USERPROFILE\Documents" }
        @{ Sub = 'User Shell Folders'; Val = 'My Pictures';                          Value = "$env:USERPROFILE\Pictures" }
        @{ Sub = 'User Shell Folders'; Val = '{F42EE2D3-909F-4907-8871-4C22FC0BF756}'; Value = "$env:USERPROFILE\Documents" }
        @{ Sub = 'User Shell Folders'; Val = '{0DDD015D-B06C-45D5-8C4C-F59713854639}'; Value = "$env:USERPROFILE\Pictures" }
        @{ Sub = 'Shell Folders';      Val = 'Desktop';                              Value = "$env:USERPROFILE\Desktop" }
        @{ Sub = 'Shell Folders';      Val = 'Personal';                             Value = "$env:USERPROFILE\Documents" }
        @{ Sub = 'Shell Folders';      Val = 'My Pictures';                          Value = "$env:USERPROFILE\Pictures" }
    )
    foreach ($m in $map) {
        $key = "$base\$($m.Sub)"
        try { Set-ItemProperty -Path $key -Name $m.Val -Value $m.Value -ErrorAction Stop } catch {
            New-Item -Path $key -Force | Out-Null
            Set-ItemProperty -Path $key -Name $m.Val -Value $m.Value -ErrorAction Stop
        }
    }
    $msg = 'Desktop/Documents/Pictures waxaa dib loogu celiyay LOCAL (registry)'
    Write-SLog $msg
    return @($msg, 'FIIRO: bax oo soo gal (logoff/on) si ay u qabato')
}