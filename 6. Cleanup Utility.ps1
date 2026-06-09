# ============================
# Admin Check
# ============================
if (-not ([Security.Principal.WindowsIdentity]::GetCurrent().Groups -match "S-1-5-32-544")) {
    Add-Type -AssemblyName System.Windows.Forms
    [System.Windows.Forms.MessageBox]::Show(
        "Please run this script as Administrator.",
        "Administrator Required"
    )
    exit
}

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

# ============================
# Safe Delete Helper
# ============================
function SafeDelete($Path) {
    if (Test-Path $Path) {
        try { Remove-Item $Path -Recurse -Force -ErrorAction SilentlyContinue } catch {}
    }
}

# ============================
# Option Builder (FIXED TEXT)
# ============================
function Add-Option {
    param (
        [System.Windows.Forms.FlowLayoutPanel]$Parent,
        [string]$Title,
        [string]$Description,
        [bool]$Checked = $false
    )

    $panel = New-Object System.Windows.Forms.Panel
    $panel.Width = 640
    $panel.AutoSize = $true
    $panel.AutoSizeMode = "GrowAndShrink"
    $panel.Margin = "3,6,3,6"

    $chk = New-Object System.Windows.Forms.CheckBox
    $chk.Location = New-Object System.Drawing.Point(5, 5)
    $chk.Checked = $Checked
    $chk.Width = 20
    $panel.Controls.Add($chk)

    $lblTitle = New-Object System.Windows.Forms.Label
    $lblTitle.Text = $Title
    $lblTitle.Font = New-Object System.Drawing.Font("Segoe UI", 9, [System.Drawing.FontStyle]::Bold)
    $lblTitle.Location = New-Object System.Drawing.Point(30, 5)
    $lblTitle.AutoSize = $true
    $lblTitle.MaximumSize = New-Object System.Drawing.Size(600, 0)
    $panel.Controls.Add($lblTitle)

    $lblDesc = New-Object System.Windows.Forms.Label
    $lblDesc.Text = $Description
    $lblDesc.Location = New-Object System.Drawing.Point(30, 25)
    $lblDesc.AutoSize = $true
    $lblDesc.MaximumSize = New-Object System.Drawing.Size(600, 0)
    $panel.Controls.Add($lblDesc)

    $Parent.Controls.Add($panel)
    return $chk
}

# ============================
# Main Form
# ============================
$form = New-Object System.Windows.Forms.Form
$form.Text = "Ultimate System Cleanup Tool"
$form.Size = New-Object System.Drawing.Size(720,650)
$form.StartPosition = "CenterScreen"

$mainPanel = New-Object System.Windows.Forms.FlowLayoutPanel
$mainPanel.Dock = "Fill"
$mainPanel.AutoScroll = $true
$mainPanel.FlowDirection = "TopDown"
$mainPanel.WrapContents = $false
$form.Controls.Add($mainPanel)

# ============================
# Group Helper
# ============================
function New-Group($title) {
    $grp = New-Object System.Windows.Forms.GroupBox
    $grp.Text = $title
    $grp.Width = 680
    $grp.AutoSize = $true
    $grp.AutoSizeMode = "GrowAndShrink"

    $panel = New-Object System.Windows.Forms.FlowLayoutPanel
    $panel.Dock = "Fill"
    $panel.AutoSize = $true
    $panel.FlowDirection = "TopDown"
    $panel.WrapContents = $false

    $grp.Controls.Add($panel)
    $mainPanel.Controls.Add($grp)
    return $panel
}

# ============================
# SAFE
# ============================
$safe = New-Group "Safe Cleanup (Recommended)"

$chkTemp = Add-Option $safe `
    "Temporary Files" `
    "Deletes system and user temporary files used by installers and applications." `
    $true

$chkRecycle = Add-Option $safe `
    "Recycle Bin" `
    "Permanently deletes files currently stored in the Recycle Bin." `
    $true

$chkThumb = Add-Option $safe `
    "Thumbnail Cache" `
    "Clears cached image thumbnails. Windows will automatically rebuild them when needed." `
    $true

$chkWER = Add-Option $safe `
    "Windows Error Reporting" `
    "Removes stored crash reports and error logs created by applications." `
    $true

$chkDelivery = Add-Option $safe `
    "Delivery Optimization Cache" `
    "Deletes leftover Windows Update delivery optimization cache files." `
    $true

# ============================
# ADVANCED
# ============================
$adv = New-Group "Advanced Cleanup"

$chkShader = Add-Option $adv `
    "GPU Shader Cache" `
    "Clears DirectX and GPU shader caches. First launch of games or apps may stutter briefly."

$chkUpdate = Add-Option $adv `
    "Windows Update Downloads" `
    "Deletes cached Windows Update installation files that are no longer needed."

$chkLogs = Add-Option $adv `
    "Windows Setup & Upgrade Logs" `
    "Removes Windows setup, upgrade, and installation log files."

$chkEvent = Add-Option $adv `
    "Event Viewer Logs [ADVANCED]" `
    "Clears all Windows Event Viewer logs. This removes system troubleshooting history."

$chkDiskCleanup = Add-Option $adv `
    "Disk Cleanup Utility" `
    "Runs the built-in Windows Disk Cleanup utility across all system drives."

# ============================
# OPTIONAL
# ============================
$opt = New-Group "Optional / Privacy Cleanup (Read Descriptions)"

$chkInternet = Add-Option $opt `
    "Internet Cache" `
    "Clears browser and system internet cache. You may be logged out of websites and services."

$chkDefender = Add-Option $opt `
    "Windows Defender History [OPTIONAL]" `
    "Clears Windows Defender scan history. No performance improvement."

$chkOldWin = Add-Option $opt `
    "Windows.old Folder [PERMANENT]" `
    "Deletes the previous Windows installation. You will not be able to roll back."

# ============================
# RUN BUTTON
# ============================
$btnRun = New-Object System.Windows.Forms.Button
$btnRun.Text = "Run Selected Cleanup Tasks"
$btnRun.Width = 320
$btnRun.Height = 42
$btnRun.Margin = "10,15,10,15"
$mainPanel.Controls.Add($btnRun)

# ============================
# EXECUTION WITH PROGRESS BAR AND DISK SPACE
# ============================
$btnRun.Add_Click({

    # Measure disk space before
    $drive = Get-PSDrive C
    $spaceBefore = $drive.Free
    $usedBefore = $drive.Used

    # Collect all checkboxes into a list for dynamic progress
    $allChecks = @($chkTemp, $chkRecycle, $chkThumb, $chkWER, $chkDelivery, $chkShader, $chkUpdate, $chkLogs, $chkEvent, $chkDiskCleanup, $chkInternet, $chkDefender, $chkOldWin)
    $selectedChecks = $allChecks | Where-Object { $_.Checked }

    $totalSteps = $selectedChecks.Count
    if ($totalSteps -eq 0) { $totalSteps = 1 }

    # ============================
    # Add Progress Bar
    # ============================
    $progress = New-Object System.Windows.Forms.ProgressBar
    $progress.Width = 640
    $progress.Height = 25
    $progress.Minimum = 0
    $progress.Maximum = $totalSteps
    $progress.Value = 0
    $progress.Style = "Continuous"
    $mainPanel.Controls.Add($progress)
    $progress.Refresh()

    # Status label
    $lblStatus = New-Object System.Windows.Forms.Label
    $lblStatus.Text = "Starting cleanup..."
    $lblStatus.AutoSize = $true
    $lblStatus.Font = New-Object System.Drawing.Font("Segoe UI", 9)
    $mainPanel.Controls.Add($lblStatus)
    $lblStatus.Refresh()

    # Helper to show action and increment progress
    function Show-Action($text) {
        $lblStatus.Text = $text
        $progress.Value += 1
        $lblStatus.Refresh()
        $progress.Refresh()
        Start-Sleep -Milliseconds 400
    }

    # ============================
    # SAFE
    # ============================
    if ($chkTemp.Checked) { Show-Action "Deleting Temporary Files..."; SafeDelete "$env:TEMP\*"; SafeDelete "C:\Windows\Temp\*" }
    if ($chkRecycle.Checked) { Show-Action "Clearing Recycle Bin..."; try { Clear-RecycleBin -Force -ErrorAction SilentlyContinue } catch {} }
    if ($chkThumb.Checked) { Show-Action "Clearing Thumbnail Cache..."; SafeDelete "$env:LOCALAPPDATA\Microsoft\Windows\Explorer\thumbcache*" }
    if ($chkWER.Checked) { Show-Action "Deleting Windows Error Reporting Files..."; SafeDelete "C:\ProgramData\Microsoft\Windows\WER\*" }
    if ($chkDelivery.Checked) { Show-Action "Clearing Delivery Optimization Cache..."; SafeDelete "C:\Windows\SoftwareDistribution\DeliveryOptimization\*" }

    # ============================
    # ADVANCED
    # ============================
    if ($chkShader.Checked) { Show-Action "Clearing GPU Shader Cache..."; SafeDelete "$env:LOCALAPPDATA\NVIDIA\DXCache\*"; SafeDelete "$env:LOCALAPPDATA\NVIDIA\GLCache\*"; SafeDelete "$env:LOCALAPPDATA\D3DSCache\*" }
    if ($chkUpdate.Checked) { Show-Action "Deleting Windows Update Downloads..."; SafeDelete "C:\Windows\SoftwareDistribution\Download\*" }
    if ($chkLogs.Checked) { Show-Action "Removing Setup & Upgrade Logs..."; SafeDelete "C:\Windows\Logs\CBS\*"; SafeDelete "C:\Windows\Panther\*" }
    if ($chkEvent.Checked) { Show-Action "Clearing Event Viewer Logs..."; try { wevtutil el | ForEach-Object { wevtutil cl "$_" } } catch {} }
    if ($chkDiskCleanup.Checked) { Show-Action "Running Disk Cleanup Utility..."; Start-Process "cleanmgr.exe" -ArgumentList "/verylowdisk" -WindowStyle Hidden }

    # ============================
    # OPTIONAL
    # ============================
    if ($chkInternet.Checked) { Show-Action "Clearing Internet Cache..."; SafeDelete "$env:LOCALAPPDATA\Microsoft\Windows\INetCache\*" }
    if ($chkDefender.Checked) { Show-Action "Clearing Windows Defender History..."; SafeDelete "C:\ProgramData\Microsoft\Windows Defender\Scans\History\*" }
    if ($chkOldWin.Checked) { Show-Action "Deleting Windows.old Folder..."; SafeDelete "C:\Windows.old" }

    # Measure disk space after
    $drive = Get-PSDrive C
    $spaceAfter = $drive.Free
    $totalBefore = [math]::Round(($usedBefore + $spaceBefore)/1GB, 2)
    $totalAfter  = [math]::Round(($usedBefore + $spaceAfter)/1GB, 2)
    $freed       = [math]::Round(($spaceAfter - $spaceBefore)/1GB, 2)

    [System.Windows.Forms.MessageBox]::Show((
    "Cleanup completed successfully.`n`nDisk Space Before: {0:N2} GB`nDisk Space After: {1:N2} GB`nFreed: {2:N2} GB" -f $totalBefore, $totalAfter, $freed
), "Finished")


    # Update status label
    $lblStatus.Text = "Cleanup completed successfully."
})

$form.ShowDialog()
