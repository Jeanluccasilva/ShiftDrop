# ShiftDrop v3.2 - Interface radial Liquid Glass compacta
# Correcao exclusiva da interface. O motor de conversao e o worker permanecem externos.
# Concebido, idealizado e desenvolvido por JEAN LUCCA MACHADO DA SILVA.
# Portfolio: https://jeanluccasilva.github.io/pitch-pessoal-main/
# GitHub: https://github.com/Jeanluccasilva
# LinkedIn: https://www.linkedin.com/in/jean-lucca-machado-da-silva-28a39a177/

Set-StrictMode -Version 2.0
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'ShiftDrop-Conversion.ps1')
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
[Windows.Forms.Application]::EnableVisualStyles()

$createdNew = $false
$mutex = New-Object Threading.Mutex($true, 'ShiftDrop_JeanLucca_v32', [ref]$createdNew)
if (-not $createdNew) { exit }

function Start-JobAsync([string]$src, [string]$target) {
    $dir = Join-Path $env:TEMP 'ShiftDropJobs'
    New-Item -ItemType Directory -Path $dir -Force | Out-Null
    $jobFile = Join-Path $dir (([guid]::NewGuid().ToString('N')) + '.json')
    [pscustomobject]@{ Source = $src; Target = $target } |
        ConvertTo-Json -Compress |
        Set-Content -LiteralPath $jobFile -Encoding UTF8
    $worker = Join-Path $PSScriptRoot 'Convert-Worker.ps1'
    $args = '-NoLogo -NoProfile -NonInteractive -ExecutionPolicy Bypass -STA -WindowStyle Hidden -File "{0}" -JobFile "{1}"' -f $worker, $jobFile
    Start-Process powershell.exe -ArgumentList $args -WindowStyle Hidden | Out-Null
}

# ---------- Janela circular ----------
$size = 270
$center = New-Object Drawing.PointF(135, 135)
$outerRadius = 126
$innerRadius = 43
$transparentKey = [Drawing.Color]::Magenta

$form = New-Object Windows.Forms.Form
$form.FormBorderStyle = 'None'
$form.StartPosition = 'Manual'
$form.ClientSize = New-Object Drawing.Size($size, $size)
$form.TopMost = $true
$form.ShowInTaskbar = $false
$form.AllowDrop = $true
$form.BackColor = $transparentKey
$form.TransparencyKey = $transparentKey
$form.KeyPreview = $true

$wheel = New-Object Windows.Forms.Panel
$wheel.Dock = 'Fill'
$wheel.BackColor = $transparentKey
$wheel.AllowDrop = $true
$form.Controls.Add($wheel)

# Mantem o Windows Forms suave e sem cintilacao.
$wheel.GetType().GetProperty('DoubleBuffered', [Reflection.BindingFlags]'Instance,NonPublic').SetValue($wheel, $true, $null)

$script:CurrentFiles = @()
$script:Targets = @()
$script:HoverIndex = -1
$script:MenuArmed = $false
$script:FileLabel = ''
$script:SegmentPaths = @()

function New-DonutSegment([float]$startAngle, [float]$sweepAngle) {
    $path = New-Object Drawing.Drawing2D.GraphicsPath
    $outer = New-Object Drawing.RectangleF(($center.X-$outerRadius), ($center.Y-$outerRadius), ($outerRadius*2), ($outerRadius*2))
    $inner = New-Object Drawing.RectangleF(($center.X-$innerRadius), ($center.Y-$innerRadius), ($innerRadius*2), ($innerRadius*2))
    $path.AddArc($outer, $startAngle, $sweepAngle)
    $path.AddArc($inner, ($startAngle+$sweepAngle), -$sweepAngle)
    $path.CloseFigure()
    return $path
}

# Folga angular cria separadores suaves semelhantes a petalas.
$script:SegmentPaths = @(
    (New-DonutSegment -133 86), # topo
    (New-DonutSegment -43 86),  # direita
    (New-DonutSegment 47 86),   # baixo
    (New-DonutSegment 137 86)   # esquerda
)

# A janela inteira aceita somente a area circular.
$windowPath = New-Object Drawing.Drawing2D.GraphicsPath
$windowPath.AddEllipse(3, 3, 264, 264)
$form.Region = New-Object Drawing.Region($windowPath)
$windowPath.Dispose()

$segmentCenters = @(-90, 0, 90, 180)

function Draw-CenteredText($g, [string]$value, [Drawing.RectangleF]$rect, $font, $brush) {
    $format = New-Object Drawing.StringFormat
    $format.Alignment = [Drawing.StringAlignment]::Center
    $format.LineAlignment = [Drawing.StringAlignment]::Center
    $format.Trimming = [Drawing.StringTrimming]::EllipsisCharacter
    try { $g.DrawString($value, $font, $brush, $rect, $format) }
    finally { $format.Dispose() }
}

$wheel.Add_Paint({
    param($sender, $e)
    $g = $e.Graphics
    $g.SmoothingMode = [Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $g.TextRenderingHint = [Drawing.Text.TextRenderingHint]::ClearTypeGridFit

    $shadowPen = New-Object Drawing.Pen([Drawing.Color]::FromArgb(36, 68, 112, 150), 6)
    $rimPen = New-Object Drawing.Pen([Drawing.Color]::FromArgb(225, 238, 250, 255), 2)
    $separatorPen = New-Object Drawing.Pen([Drawing.Color]::FromArgb(135, 132, 184, 218), 1.5)
    $normalBrush = New-Object Drawing.SolidBrush([Drawing.Color]::FromArgb(255, 232, 245, 252))
    $normalBrush2 = New-Object Drawing.SolidBrush([Drawing.Color]::FromArgb(255, 220, 240, 250))
    $hoverBrush = New-Object Drawing.SolidBrush([Drawing.Color]::FromArgb(255, 250, 253, 255))
    $disabledBrush = New-Object Drawing.SolidBrush([Drawing.Color]::FromArgb(255, 205, 224, 236))
    $labelBrush = New-Object Drawing.SolidBrush([Drawing.Color]::FromArgb(255, 39, 73, 96))
    $hubBrush = New-Object Drawing.SolidBrush([Drawing.Color]::FromArgb(255, 235, 248, 255))
    $hubRing = New-Object Drawing.Pen([Drawing.Color]::FromArgb(175, 108, 174, 216), 2)
    $hubGlow = New-Object Drawing.Pen([Drawing.Color]::FromArgb(110, 208, 239, 255), 4)
    $font = New-Object Drawing.Font('Segoe UI Semibold', 9.5, [Drawing.FontStyle]::Bold)
    $smallFont = New-Object Drawing.Font('Segoe UI Semibold', 6.8, [Drawing.FontStyle]::Bold)

    try {
        $g.DrawEllipse($shadowPen, 7, 7, 256, 256)
        for ($i=0; $i -lt 4; $i++) {
            if ($i -ge $script:Targets.Count) { $brush = $disabledBrush }
            elseif ($i -eq $script:HoverIndex) { $brush = $hoverBrush }
            elseif (($i % 2) -eq 0) { $brush = $normalBrush }
            else { $brush = $normalBrush2 }
            $g.FillPath($brush, $script:SegmentPaths[$i])
            $g.DrawPath($separatorPen, $script:SegmentPaths[$i])

            if ($i -lt $script:Targets.Count) {
                $angle = $segmentCenters[$i] * [Math]::PI / 180
                $tx = $center.X + 86 * [Math]::Cos($angle) - 37
                $ty = $center.Y + 86 * [Math]::Sin($angle) - 15
                Draw-CenteredText $g ([string]$script:Targets[$i]) (New-Object Drawing.RectangleF($tx,$ty,74,30)) $font $labelBrush
            }
        }

        # Aro externo duplo e centro branco-azulado com aparencia Liquid Glass.
        $g.DrawEllipse($rimPen, 8, 8, 254, 254)
        $g.DrawEllipse($hubGlow, 88, 88, 94, 94)
        $g.FillEllipse($hubBrush, 92, 92, 86, 86)
        $g.DrawEllipse($hubRing, 92, 92, 86, 86)

        $centerText = if ($script:FileLabel) { $script:FileLabel } else { 'CTRL + ARRASTAR' }
        Draw-CenteredText $g $centerText (New-Object Drawing.RectangleF(99,109,72,52)) $smallFont $labelBrush
    }
    finally {
        $shadowPen.Dispose(); $rimPen.Dispose(); $separatorPen.Dispose()
        $normalBrush.Dispose(); $normalBrush2.Dispose(); $hoverBrush.Dispose(); $disabledBrush.Dispose()
        $labelBrush.Dispose(); $hubBrush.Dispose(); $hubRing.Dispose(); $hubGlow.Dispose()
        $font.Dispose(); $smallFont.Dispose()
    }
})

function Hit-Segment([Drawing.Point]$point) {
    for ($i=0; $i -lt $script:SegmentPaths.Count; $i++) {
        if ($script:SegmentPaths[$i].IsVisible($point)) { return $i }
    }
    return -1
}

function Load-DraggedFiles($data) {
    if (-not $data.GetDataPresent([Windows.Forms.DataFormats]::FileDrop)) { return $false }
    $files = @($data.GetData([Windows.Forms.DataFormats]::FileDrop))
    if ($files.Count -eq 0) { return $false }
    $targets = @(Get-Targets $files[0])
    if ($targets.Count -eq 0) { return $false }
    $script:CurrentFiles = $files
    $script:Targets = @($targets | Select-Object -First 4)
    $script:FileLabel = if ($files.Count -gt 1) { "$($files.Count) ARQUIVOS" } else { [IO.Path]::GetFileNameWithoutExtension($files[0]) }
    if ($script:FileLabel.Length -gt 16) { $script:FileLabel = $script:FileLabel.Substring(0,13) + '...' }
    $wheel.Invalidate()
    return $true
}

$dragEnter = {
    param($sender, $e)
    if (Load-DraggedFiles $e.Data) { $e.Effect = [Windows.Forms.DragDropEffects]::Copy }
    else { $e.Effect = [Windows.Forms.DragDropEffects]::None }
}
$dragOver = {
    param($sender, $e)
    $clientPoint = $wheel.PointToClient((New-Object Drawing.Point($e.X,$e.Y)))
    $index = Hit-Segment $clientPoint
    if ($index -ne $script:HoverIndex) { $script:HoverIndex = $index; $wheel.Invalidate() }
    if ($index -ge 0 -and $index -lt $script:Targets.Count) { $e.Effect = [Windows.Forms.DragDropEffects]::Copy }
    else { $e.Effect = [Windows.Forms.DragDropEffects]::None }
}
$dragLeave = { $script:HoverIndex = -1; $wheel.Invalidate() }
$dragDrop = {
    param($sender, $e)
    $clientPoint = $wheel.PointToClient((New-Object Drawing.Point($e.X,$e.Y)))
    $index = Hit-Segment $clientPoint
    $files = @($e.Data.GetData([Windows.Forms.DataFormats]::FileDrop))
    if ($index -ge 0 -and $index -lt $script:Targets.Count) {
        $target = [string]$script:Targets[$index]
        $form.Hide(); $script:MenuArmed = $false
        foreach ($file in $files) {
            if ($target -in @(Get-Targets $file)) { Start-JobAsync $file $target }
        }
        $notify.ShowBalloonTip(1500, 'ShiftDrop: convertendo', "Convertendo para $target em segundo plano.", 'Info')
    } else { $form.Hide() }
    $script:HoverIndex = -1; $script:CurrentFiles=@(); $script:Targets=@(); $script:FileLabel=''
}

$form.Add_DragEnter($dragEnter); $wheel.Add_DragEnter($dragEnter)
$form.Add_DragOver($dragOver);   $wheel.Add_DragOver($dragOver)
$form.Add_DragLeave($dragLeave); $wheel.Add_DragLeave($dragLeave)
$form.Add_DragDrop($dragDrop);   $wheel.Add_DragDrop($dragDrop)
$form.Add_KeyDown({ if ($_.KeyCode -eq [Windows.Forms.Keys]::Escape) { $form.Hide() } })

function Show-Menu {
    $p = [Windows.Forms.Cursor]::Position
    $a = [Windows.Forms.Screen]::FromPoint($p).WorkingArea
    $x = [Math]::Max($a.Left, [Math]::Min($p.X-135, $a.Right-$size))
    $y = [Math]::Max($a.Top, [Math]::Min($p.Y-135, $a.Bottom-$size))
    $form.Location = New-Object Drawing.Point($x,$y)
    $script:Targets=@(); $script:FileLabel=''; $script:HoverIndex=-1
    $form.Show(); $form.BringToFront(); $form.TopMost=$true; $wheel.Invalidate()
}

$notify = New-Object Windows.Forms.NotifyIcon
$notify.Icon = [Drawing.SystemIcons]::Application
$notify.Text = 'ShiftDrop Local v3.2'
$notify.Visible = $true
$menu = New-Object Windows.Forms.ContextMenuStrip
$exit = $menu.Items.Add('Encerrar ShiftDrop')
$exit.Add_Click({ $notify.Visible=$false; $notify.Dispose(); [Windows.Forms.Application]::Exit() })
$notify.ContextMenuStrip = $menu

# Ctrl sozinho nao abre. Requer Ctrl + botao esquerdo durante o arraste.
$timer = New-Object Windows.Forms.Timer
$timer.Interval = 25
$timer.Add_Tick({
    $ctrl = ([Windows.Forms.Control]::ModifierKeys -band [Windows.Forms.Keys]::Control) -ne 0
    $left = ([Windows.Forms.Control]::MouseButtons -band [Windows.Forms.MouseButtons]::Left) -ne 0
    if ($ctrl -and $left) {
        if (-not $script:MenuArmed) { $script:MenuArmed=$true; Show-Menu }
    } elseif ($script:MenuArmed) {
        $script:MenuArmed=$false
        if ($form.Visible) { $form.Hide() }
    }
})
$timer.Start()
$notify.ShowBalloonTip(2200, 'ShiftDrop v3.2', 'Pronto. Arraste um arquivo e mantenha Ctrl.', 'Info')

try { [Windows.Forms.Application]::Run() }
finally {
    $timer.Stop(); $timer.Dispose()
    foreach ($path in $script:SegmentPaths) { $path.Dispose() }
    $notify.Visible=$false; $notify.Dispose()
    if ($createdNew) { try {$mutex.ReleaseMutex()} catch {}; $mutex.Dispose() }
}
