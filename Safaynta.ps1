# Safaynta Computer - GUI (window with buttons)
# Run:  Safaynta.bat  (or right-click this -> Run with PowerShell)
$ErrorActionPreference = 'SilentlyContinue'
. "$PSScriptRoot\Safaynta-Core.ps1"

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

$form = New-Object System.Windows.Forms.Form
$form.Text = 'Safaynta Computer - Nadiifinta iyo Kala-saarista'
$form.Size = New-Object System.Drawing.Size(820, 600)
$form.StartPosition = 'CenterScreen'
$form.BackColor = [System.Drawing.Color]::FromArgb(15, 23, 42)

# Title
$lbl = New-Object System.Windows.Forms.Label
$lbl.Text = 'SAFAYNTA COMPUTER' + "`n" + 'Hawl yar, ammaan, oo dhammaan waxay ku qoran yihiin log-ka'
$lbl.ForeColor = [System.Drawing.Color]::FromArgb(56, 189, 248)
$lbl.Font = New-Object System.Drawing.Font('Segoe UI', 12, [System.Drawing.FontStyle]::Bold)
$lbl.AutoSize = $true
$lbl.Location = New-Object System.Drawing.Point(16, 12)
$form.Controls.Add($lbl)

# Output box
$txt = New-Object System.Windows.Forms.TextBox
$txt.Multiline = $true
$txt.ReadOnly = $true
$txt.ScrollBars = 'Vertical'
$txt.BackColor = [System.Drawing.Color]::FromArgb(30, 41, 59)
$txt.ForeColor = [System.Drawing.Color]::White
$txt.Font = New-Object System.Drawing.Font('Consolas', 10)
$txt.Location = New-Object System.Drawing.Point(240, 52)
$txt.Size = New-Object System.Drawing.Size(560, 480)
$form.Controls.Add($txt)

# Status
$lblStatus = New-Object System.Windows.Forms.Label
$admin = if (Test-Admin) { 'ADMIN: HAA' } else { 'ADMIN: MAYA (ku fur Run as administrator Windows Temp wadho)' }
$lblStatus.Text = "Xaalad: diyaar | $admin | Log: Desktop\Safaynta-Computer\Safaynta-Log.txt"
$lblStatus.ForeColor = [System.Drawing.Color]::FromArgb(148, 163, 184)
$lblStatus.AutoSize = $true
$lblStatus.Location = New-Object System.Drawing.Point(16, 548)
$form.Controls.Add($lblStatus)

function Add-Button {
    param([string]$Name, [string]$Text, [scriptblock]$Action)
    $btn = New-Object System.Windows.Forms.Button
    $btn.Text = $Text
    $btn.Width = 212
    $btn.Height = 40
    $btn.FlatStyle = 'Flat'
    $btn.BackColor = [System.Drawing.Color]::FromArgb(37, 99, 235)
    $btn.ForeColor = [System.Drawing.Color]::White
    $btn.Font = New-Object System.Drawing.Font('Segoe UI', 9)
    $y = 52 + ($script:buttonCount * 46)
    $script:buttonCount++
    $btn.Location = New-Object System.Drawing.Point(16, $y)
    $btn.Add_Click({
        $btnRef = $_.Source
        $btnRef.Enabled = $false
        $txt.AppendText("`r`n==== " + $Text + " ====`r`n")
        $result = & $Action
        $txt.AppendText(($result -join "`r`n") + "`r`n")
        $txt.SelectionStart = $txt.TextLength
        $txt.ScrollToCaret()
        $btnRef.Enabled = $true
    })
    $form.Controls.Add($btn)
}

$script:buttonCount = 0
Add-Button 'disk'        '1. Sawirka Disk-ka (space)'            { Get-DiskInfo }
Add-Button 'temp'        '2. Nadiifi Temp-kaaga'                 { Remove-UserTemp }
Add-Button 'wintemp'     '3. Nadiifi Windows Temp (admin)'       { Remove-WindowsTemp }
Add-Button 'rb'          '4. Nadiifi Recycle Bin'                { Clear-RB }
Add-Button 'empty'       '5. Raadi Empty Folders'                { Get-EmptyFolders }
Add-Button 'moveempty'   '6. Empty -> Empty-Junk (ammaan)'       { Move-EmptyToBackup }
Add-Button 'dups'        '7. Raadi Nuqullada (isku magac)'       { Get-DupNames }
Add-Button 'big'         '8. Raadi faylasha waaweyn (>100MB)'    { Get-BigFiles }
Add-Button 'fix'         '9. Desktop/Documents -> LOCAL'         { Fix-LocalShellFolders }
Add-Button 'log'         '10. Fur Diiwaanka (log)'               { Invoke-Item $script:LogFile; @('Log waa la furay') }

[void]$form.ShowDialog()