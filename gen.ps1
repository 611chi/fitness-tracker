Add-Type -AssemblyName System.Drawing

$projectDir = "C:\Users\24805\fitness-tracker"

function DrawIcon($g, $size) {
    # Background gradient: dark slate
    $brush = New-Object System.Drawing.Drawing2D.LinearGradientBrush(
        [System.Drawing.PointF]::new(0, 0),
        [System.Drawing.PointF]::new($size, $size),
        [System.Drawing.Color]::FromArgb(255, 15, 23, 42),   # #0f172a
        [System.Drawing.Color]::FromArgb(255, 30, 41, 59)     # #1e293b
    )
    $g.FillEllipse($brush, 0, 0, $size-1, $size-1)
    $brush.Dispose()

    $s = $size / 512.0

    # Barbell bar (cyan)
    $barX = [int](80 * $s)
    $barY = [int](236 * $s)
    $barW = [int](352 * $s)
    $barH = [int](40 * $s)
    $barR = [int](20 * $s)
    $cyan = [System.Drawing.Color]::FromArgb(255, 34, 211, 238)  # #22d3ee

    $pen = $null
    $brush2 = New-Object System.Drawing.SolidBrush($cyan)
    $g.FillRectangle($brush2, $barX, $barY, $barW, $barH)
    $brush2.Dispose()

    # Left plates (purple)
    $plateW = [int](48 * $s)
    $plateH = [int](176 * $s)
    $plateY = [int](168 * $s)
    $purple = [System.Drawing.Color]::FromArgb(255, 167, 139, 250)  # #a78bfa

    $brush3 = New-Object System.Drawing.SolidBrush($purple)
    $g.FillRectangle($brush3, [int](52 * $s), $plateY, $plateW, $plateH)
    $g.FillRectangle($brush3, [int]((512 - 52 - 48) * $s), $plateY, $plateW, $plateH)
    $brush3.Dispose()
}

function DrawSplash($g, $w, $h) {
    # Solid dark background
    $brush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 15, 23, 42))
    $g.FillRectangle($brush, 0, 0, $w, $h)
    $brush.Dispose()

    # Centered icon
    $iconSize = [Math]::Min([Math]::Min([int]($w * 0.35), [int]($h * 0.25)), 200)
    $iconX = [int](($w - $iconSize) / 2)
    $iconY = [int](($h - $iconSize) / 2) - [int]($iconSize * 0.05)

    $state = $g.Save()
    $g.TranslateTransform($iconX, $iconY)

    # Mini icon
    $s = $iconSize / 512.0
    $cyan = [System.Drawing.Color]::FromArgb(255, 34, 211, 238)
    $purple = [System.Drawing.Color]::FromArgb(255, 167, 139, 250)

    # Barbell bar
    $brush2 = New-Object System.Drawing.SolidBrush($cyan)
    $g.FillRectangle($brush2, [int](80 * $s), [int](236 * $s), [int](352 * $s), [int](40 * $s))
    $brush2.Dispose()

    # Plates
    $brush3 = New-Object System.Drawing.SolidBrush($purple)
    $g.FillRectangle($brush3, [int](52 * $s), [int](168 * $s), [int](48 * $s), [int](176 * $s))
    $g.FillRectangle($brush3, [int]((512 - 52 - 48) * $s), [int](168 * $s), [int](48 * $s), [int](176 * $s))
    $brush3.Dispose()

    $g.Restore($state)

    # App name text
    $fontSize = [int]($iconSize * 0.13)
    $font = New-Object System.Drawing.Font("Segoe UI", $fontSize, [System.Drawing.FontStyle]::Bold)
    $textBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 241, 245, 249))
    $text = "健身记录"
    $sf = New-Object System.Drawing.StringFormat
    $sf.Alignment = [System.Drawing.StringAlignment]::Center
    $textY = $iconY + $iconSize + [int]($iconSize * 0.12)
    $g.DrawString($text, $font, $textBrush, [System.Drawing.RectangleF]::new(0, $textY, $w, $fontSize * 2), $sf)
    $font.Dispose()
    $textBrush.Dispose()
    $sf.Dispose()
}

function SavePng($w, $h, $filename, $drawFn) {
    $bmp = New-Object System.Drawing.Bitmap($w, $h)
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
    & $drawFn $g $w $h
    $g.Dispose()
    $path = Join-Path $projectDir $filename
    $bmp.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
    $bmp.Dispose()
    Write-Host "  OK: $filename ($w x $h)"
}

Write-Host "Generating icons and splash screens..."
Write-Host ""

# 1. Apple Touch Icon
Write-Host "[Icon] Apple Touch Icon:"
SavePng 180 180 "icon-180.png" { param($g,$w,$h) DrawIcon $g $w }

# 2. Splash screens
Write-Host ""
Write-Host "[Splash] Launch screens:"
$splashes = @(
    @{w=1290; h=2796; f="splash-1290x2796.png"},
    @{w=1179; h=2556; f="splash-1179x2556.png"},
    @{w=1170; h=2532; f="splash-1170x2532.png"},
    @{w=1284; h=2778; f="splash-1284x2778.png"},
    @{w=1125; h=2436; f="splash-1125x2436.png"},
    @{w=1242; h=2688; f="splash-1242x2688.png"},
    @{w=828;  h=1792; f="splash-828x1792.png"},
    @{w=750;  h=1334; f="splash-750x1334.png"}
)

foreach ($s in $splashes) {
    SavePng $s.w $s.h $s.f { param($g,$w,$h) DrawSplash $g $w $h }
}

Write-Host ""
Write-Host "Done! Generated 9 files total."
