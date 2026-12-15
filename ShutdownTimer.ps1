# Shutdown Timer - Dark Joker Pro
# Keep joker-banner.png beside this script. The timer state survives closing/reopening the app.

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
[System.Windows.Forms.Application]::EnableVisualStyles()

$scriptDir = $PSScriptRoot
$statePath = Join-Path $scriptDir "shutdown-state.json"
$imagePath = Join-Path $scriptDir "joker-banner.png"
$shutdownExe = Join-Path $env:WINDIR "System32\shutdown.exe"

# Dark Joker palette
$bg      = [Drawing.Color]::FromArgb(15,17,23)
$panel   = [Drawing.Color]::FromArgb(25,29,38)
$field   = [Drawing.Color]::FromArgb(33,38,49)
$white   = [Drawing.Color]::FromArgb(238,240,244)
$muted   = [Drawing.Color]::FromArgb(151,160,175)
$green   = [Drawing.Color]::FromArgb(91,190,112)
$red     = [Drawing.Color]::FromArgb(220,76,87)
$purple  = [Drawing.Color]::FromArgb(177,91,204)

function Save-State($endTime, $value, $unitName) {
    [ordered]@{
        EndTime = $endTime.ToString("o")
        Duration = $value
        Unit = $unitName
    } | ConvertTo-Json | Set-Content -LiteralPath $statePath -Encoding UTF8
}
function Read-State {
    if (!(Test-Path -LiteralPath $statePath)) { return $null }
    try {
        $s = Get-Content -LiteralPath $statePath -Raw | ConvertFrom-Json
        return [pscustomobject]@{ EndTime = [DateTimeOffset]::Parse($s.EndTime); Duration = [int]$s.Duration; Unit = [string]$s.Unit }
    } catch {
        Remove-Item -LiteralPath $statePath -Force -ErrorAction SilentlyContinue
        return $null
    }
}
function Clear-State {
    Remove-Item -LiteralPath $statePath -Force -ErrorAction SilentlyContinue
}
function Format-Remaining([TimeSpan]$span) {
    if ($span.TotalSeconds -lt 0) { $span = [TimeSpan]::Zero }
    if ($span.TotalDays -ge 1) {
        return ("{0}d {1:00}:{2:00}:{3:00}" -f [int]$span.TotalDays,$span.Hours,$span.Minutes,$span.Seconds)
    }
    return ("{0:00}:{1:00}:{2:00}" -f [int]$span.TotalHours,$span.Minutes,$span.Seconds)
}

$form = New-Object Windows.Forms.Form
$form.Text = "Shutdown Timer - Dark Joker Pro"
$form.ClientSize = New-Object Drawing.Size(620,820)
$form.StartPosition = "CenterScreen"
$form.BackColor = $bg
$form.ForeColor = $white
$form.Font = New-Object Drawing.Font("Segoe UI",10)
$form.FormBorderStyle = [Windows.Forms.FormBorderStyle]::FixedSingle
$form.MaximizeBox = $false
$form.TopMost = $true

$banner = New-Object Windows.Forms.PictureBox
$banner.Location = New-Object Drawing.Point(20,20)
$banner.Size = New-Object Drawing.Size(580,265)
$banner.SizeMode = [Windows.Forms.PictureBoxSizeMode]::StretchImage
$banner.BackColor = $panel
if (Test-Path $imagePath) { try { $banner.Image = [Drawing.Image]::FromFile($imagePath) } catch {} }
$form.Controls.Add($banner)

$title = New-Object Windows.Forms.Label
$title.Text = "SHUTDOWN TIMER"
$title.Location = New-Object Drawing.Point(35,300)
$title.Size = New-Object Drawing.Size(550,42)
$title.Font = New-Object Drawing.Font("Segoe UI Semibold",23,[Drawing.FontStyle]::Bold)
$title.ForeColor = $white
$form.Controls.Add($title)

$subtitle = New-Object Windows.Forms.Label
$subtitle.Text = "A little chaos. Perfect timing."
$subtitle.Location = New-Object Drawing.Point(37,343)
$subtitle.Size = New-Object Drawing.Size(550,25)
$subtitle.ForeColor = $muted
$form.Controls.Add($subtitle)

$card = New-Object Windows.Forms.Panel
$card.Location = New-Object Drawing.Point(20,385)
$card.Size = New-Object Drawing.Size(580,315)
$card.BackColor = $panel
$form.Controls.Add($card)

function Add-Label($parent,$textValue,$x,$y,$w,$h,$font,$color,$align) {
    $l = New-Object Windows.Forms.Label
    $l.Text = $textValue
    $l.Location = New-Object Drawing.Point($x,$y)
    $l.Size = New-Object Drawing.Size($w,$h)
    $l.Font = $font
    $l.ForeColor = $color
    if ($align) { $l.TextAlign = $align }
    $parent.Controls.Add($l)
    return $l
}

$caption = Add-Label $card "TIME REMAINING" 15 14 550 25 (New-Object Drawing.Font("Segoe UI Semibold",10,[Drawing.FontStyle]::Bold)) $muted ([Drawing.ContentAlignment]::MiddleCenter)
$remaining = Add-Label $card "--:--:--" 15 42 550 65 (New-Object Drawing.Font("Consolas",29,[Drawing.FontStyle]::Bold)) $purple ([Drawing.ContentAlignment]::MiddleCenter)
$endLabel = Add-Label $card "SHUTDOWN AT  --" 15 108 550 25 (New-Object Drawing.Font("Segoe UI Semibold",10,[Drawing.FontStyle]::Bold)) $muted ([Drawing.ContentAlignment]::MiddleCenter)
$status = Add-Label $card "STATUS  |  READY" 15 140 550 25 (New-Object Drawing.Font("Segoe UI Semibold",10,[Drawing.FontStyle]::Bold)) $green ([Drawing.ContentAlignment]::MiddleCenter)
$null = Add-Label $card "SET SHUTDOWN AFTER" 25 181 520 22 (New-Object Drawing.Font("Segoe UI Semibold",9,[Drawing.FontStyle]::Bold)) $muted $null

$number = New-Object Windows.Forms.TextBox
$number.Location = New-Object Drawing.Point(25,210)
$number.Size = New-Object Drawing.Size(300,34)
$number.Text = "1"
$number.Font = New-Object Drawing.Font("Segoe UI",12)
$number.BackColor = $field
$number.ForeColor = $white
$number.BorderStyle = [Windows.Forms.BorderStyle]::FixedSingle
$card.Controls.Add($number)

$unit = New-Object Windows.Forms.ComboBox
$unit.Location = New-Object Drawing.Point(340,210)
$unit.Size = New-Object Drawing.Size(215,34)
$unit.Font = New-Object Drawing.Font("Segoe UI",11)
$unit.DropDownStyle = [Windows.Forms.ComboBoxStyle]::DropDownList
[void]$unit.Items.Add("Seconds")
[void]$unit.Items.Add("Minutes")
[void]$unit.Items.Add("Hours")
$unit.SelectedIndex = 2
$card.Controls.Add($unit)

$start = New-Object Windows.Forms.Button
$start.Text = "START SHUTDOWN"
$start.Location = New-Object Drawing.Point(25,258)
$start.Size = New-Object Drawing.Size(530,42)
$start.FlatStyle = [Windows.Forms.FlatStyle]::Flat
$start.FlatAppearance.BorderSize = 0
$start.BackColor = $green
$start.ForeColor = [Drawing.Color]::FromArgb(10,20,13)
$start.Font = New-Object Drawing.Font("Segoe UI Semibold",10,[Drawing.FontStyle]::Bold)
$start.Cursor = [Windows.Forms.Cursors]::Hand
$card.Controls.Add($start)

$cancel = New-Object Windows.Forms.Button
$cancel.Text = "CANCEL SHUTDOWN  /  EDIT TIME"
$cancel.Location = New-Object Drawing.Point(20,718)
$cancel.Size = New-Object Drawing.Size(580,48)
$cancel.FlatStyle = [Windows.Forms.FlatStyle]::Flat
$cancel.FlatAppearance.BorderSize = 1
$cancel.FlatAppearance.BorderColor = $red
$cancel.BackColor = $bg
$cancel.ForeColor = $red
$cancel.Font = New-Object Drawing.Font("Segoe UI Semibold",10,[Drawing.FontStyle]::Bold)
$cancel.Cursor = [Windows.Forms.Cursors]::Hand
$form.Controls.Add($cancel)

$footer = Add-Label $form "DARK JOKER EDITION   |   WINDOWS SHUTDOWN" 20 775 580 22 (New-Object Drawing.Font("Segoe UI",8)) $muted ([Drawing.ContentAlignment]::MiddleCenter)

$script:activeEnd = $null
$clock = New-Object Windows.Forms.Timer
$clock.Interval = 1000

function Update-Countdown {
    if ($null -eq $script:activeEnd) { return }
    $left = $script:activeEnd - [DateTimeOffset]::Now
    if ($left.TotalSeconds -le 0) {
        $remaining.Text = "00:00:00"
        $status.Text = "STATUS  |  SHUTDOWN TIME REACHED"
        $status.ForeColor = $red
        $clock.Stop()
        return
    }
    $remaining.Text = Format-Remaining $left
}
function Show-Active([DateTimeOffset]$endTime) {
    $script:activeEnd = $endTime
    $number.Enabled = $false
    $unit.Enabled = $false
    $start.Enabled = $false
    $start.BackColor = $field
    $start.ForeColor = $muted
    $cancel.Enabled = $true
    $endLabel.Text = "SHUTDOWN AT  " + $endTime.LocalDateTime.ToString("dd MMM yyyy  |  hh:mm:ss tt")
    $status.Text = "STATUS  |  SHUTDOWN SCHEDULED"
    $status.ForeColor = $green
    $clock.Start()
    Update-Countdown
}
function Show-Ready {
    $clock.Stop()
    $script:activeEnd = $null
    $remaining.Text = "--:--:--"
    $endLabel.Text = "SHUTDOWN AT  --"
    $status.Text = "STATUS  |  READY"
    $status.ForeColor = $green
    $number.Enabled = $true
    $unit.Enabled = $true
    $start.Enabled = $true
    $start.BackColor = $green
    $start.ForeColor = [Drawing.Color]::FromArgb(10,20,13)
    $cancel.Enabled = $false
}

$clock.Add_Tick({ Update-Countdown })

$start.Add_Click({
    $value = 0
    if (-not [int]::TryParse($number.Text.Trim(),[ref]$value) -or $value -le 0) {
        [Windows.Forms.MessageBox]::Show("Enter a whole number greater than zero.","Invalid duration") | Out-Null
        $number.Focus()
        return
    }
    [long]$seconds = 0
    switch ([string]$unit.SelectedItem) {
        "Seconds" { $seconds = [long]$value }
        "Minutes" { $seconds = [long]$value * 60 }
        "Hours"   { $seconds = [long]$value * 3600 }
    }
    if ($seconds -gt 2147483) {
        [Windows.Forms.MessageBox]::Show("Please choose a shorter duration.","Duration too long") | Out-Null
        return
    }
    $end = [DateTimeOffset]::Now.AddSeconds($seconds)
    & $shutdownExe /s /t ([int]$seconds)
    if ($LASTEXITCODE -eq 0) {
        Save-State $end $value ([string]$unit.SelectedItem)
        Show-Active $end
    } else {
        $status.Text = "STATUS  |  SCHEDULING FAILED"
        $status.ForeColor = $red
        [Windows.Forms.MessageBox]::Show("Windows could not schedule the shutdown.","Error") | Out-Null
    }
})

$cancel.Add_Click({
    & $shutdownExe /a
    Clear-State
    Show-Ready
    if ($LASTEXITCODE -eq 0) {
        $status.Text = "STATUS  |  CANCELLED - EDIT THE TIME"
        $status.ForeColor = $green
    } else {
        $status.Text = "STATUS  |  NO ACTIVE SHUTDOWN"
        $status.ForeColor = $muted
    }
})

# On startup, restore the saved deadline and calculate the real remaining time.
$saved = Read-State
if ($null -ne $saved) {
    $left = ($saved.EndTime - [DateTimeOffset]::Now).TotalSeconds
    if ($left -gt 0 -and $left -le 2147483) {
        Show-Active $saved.EndTime
    } else {
        Clear-State
        Show-Ready
        $status.Text = "STATUS  |  PREVIOUS TIMER EXPIRED"
        $status.ForeColor = $muted
    }
} else {
    Show-Ready
}

$form.Add_FormClosed({
    # Closing the app intentionally leaves the Windows shutdown scheduled.
    # Keep the JSON state so reopening the app can restore the countdown.
    $clock.Stop()
    if ($banner.Image) { $banner.Image.Dispose() }
})

[void]$form.ShowDialog()
