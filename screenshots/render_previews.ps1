$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing

$width = 432
$height = 960
$scale = 2.5
$outputDirectory = Join-Path (Get-Location) 'screenshots'
$background = '#F7F8F6'
$primary = '#006B5B'
$ink = '#1B211E'
$muted = '#555E59'

function ColorOf([string] $value) {
    return [System.Drawing.ColorTranslator]::FromHtml($value)
}

function FillRect($g, [string] $color, [float] $x, [float] $y, [float] $w, [float] $h) {
    $brush = [System.Drawing.SolidBrush]::new((ColorOf $color))
    $g.FillRectangle($brush, $x, $y, $w, $h)
    $brush.Dispose()
}

function FillRound($g, [string] $color, [float] $x, [float] $y, [float] $w, [float] $h, [float] $r) {
    $path = [System.Drawing.Drawing2D.GraphicsPath]::new()
    $d = $r * 2
    $path.AddArc($x, $y, $d, $d, 180, 90)
    $path.AddArc(($x + $w - $d), $y, $d, $d, 270, 90)
    $path.AddArc(($x + $w - $d), ($y + $h - $d), $d, $d, 0, 90)
    $path.AddArc($x, ($y + $h - $d), $d, $d, 90, 90)
    $path.CloseFigure()
    $brush = [System.Drawing.SolidBrush]::new((ColorOf $color))
    $g.FillPath($brush, $path)
    $brush.Dispose()
    $path.Dispose()
}

function StrokeRound($g, [string] $color, [float] $x, [float] $y, [float] $w, [float] $h, [float] $r, [float] $stroke = 1) {
    $path = [System.Drawing.Drawing2D.GraphicsPath]::new()
    $d = $r * 2
    $path.AddArc($x, $y, $d, $d, 180, 90)
    $path.AddArc(($x + $w - $d), $y, $d, $d, 270, 90)
    $path.AddArc(($x + $w - $d), ($y + $h - $d), $d, $d, 0, 90)
    $path.AddArc($x, ($y + $h - $d), $d, $d, 90, 90)
    $path.CloseFigure()
    $pen = [System.Drawing.Pen]::new((ColorOf $color), $stroke)
    $g.DrawPath($pen, $path)
    $pen.Dispose()
    $path.Dispose()
}

function DrawText($g, [string] $text, [float] $x, [float] $y, [float] $size, [string] $color = $script:ink, [bool] $bold = $false, [float] $maxWidth = 400) {
    $style = if ($bold) { [System.Drawing.FontStyle]::Bold } else { [System.Drawing.FontStyle]::Regular }
    $font = [System.Drawing.Font]::new('Segoe UI', $size, $style, [System.Drawing.GraphicsUnit]::Pixel)
    $brush = [System.Drawing.SolidBrush]::new((ColorOf $color))
    $format = [System.Drawing.StringFormat]::new()
    $format.Trimming = [System.Drawing.StringTrimming]::EllipsisCharacter
    $g.DrawString($text, $font, $brush, [System.Drawing.RectangleF]::new($x, $y, $maxWidth, ($size * 2.3)), $format)
    $format.Dispose()
    $brush.Dispose()
    $font.Dispose()
}

function DrawLine($g, [string] $color, [float] $x1, [float] $y1, [float] $x2, [float] $y2, [float] $thickness = 1.7) {
    $pen = [System.Drawing.Pen]::new((ColorOf $color), $thickness)
    $pen.StartCap = [System.Drawing.Drawing2D.LineCap]::Round
    $pen.EndCap = [System.Drawing.Drawing2D.LineCap]::Round
    $g.DrawLine($pen, $x1, $y1, $x2, $y2)
    $pen.Dispose()
}

function DrawCircle($g, [string] $color, [float] $x, [float] $y, [float] $diameter) {
    $brush = [System.Drawing.SolidBrush]::new((ColorOf $color))
    $g.FillEllipse($brush, ($x - $diameter / 2), ($y - $diameter / 2), $diameter, $diameter)
    $brush.Dispose()
}

function DrawOutlineCircle($g, [string] $color, [float] $x, [float] $y, [float] $diameter, [float] $stroke = 1.7) {
    $pen = [System.Drawing.Pen]::new((ColorOf $color), $stroke)
    $g.DrawEllipse($pen, ($x - $diameter / 2), ($y - $diameter / 2), $diameter, $diameter)
    $pen.Dispose()
}

function Draw-StatIcon($g, [string] $name, [float] $x, [float] $y) {
    if ($name -eq 'science') {
        DrawLine $g $script:primary ($x - 4) ($y - 10) ($x + 4) ($y - 10)
        DrawLine $g $script:primary ($x - 3) ($y - 10) ($x - 3) ($y - 2)
        DrawLine $g $script:primary ($x + 3) ($y - 10) ($x + 3) ($y - 2)
        DrawLine $g $script:primary ($x - 3) ($y - 2) ($x - 10) ($y + 8)
        DrawLine $g $script:primary ($x + 3) ($y - 2) ($x + 10) ($y + 8)
        DrawLine $g $script:primary ($x - 10) ($y + 8) ($x + 10) ($y + 8)
        DrawLine $g $script:primary ($x - 6) ($y + 3) ($x + 6) ($y + 3)
    } elseif ($name -eq 'time') {
        DrawOutlineCircle $g $script:primary $x $y 19 1.7
        DrawLine $g $script:primary $x ($y - 5) $x $y 1.7
        DrawLine $g $script:primary $x $y ($x + 5) ($y + 3) 1.7
    } else {
        DrawOutlineCircle $g $script:primary $x $y 19 1.7
        DrawLine $g $script:primary ($x - 5) $y ($x - 1) ($y + 4) 1.8
        DrawLine $g $script:primary ($x - 1) ($y + 4) ($x + 6) ($y - 4) 1.8
    }
}

function New-Canvas {
    $bitmap = [System.Drawing.Bitmap]::new([int]($script:width * $script:scale), [int]($script:height * $script:scale))
    $graphics = [System.Drawing.Graphics]::FromImage($bitmap)
    $graphics.ScaleTransform($script:scale, $script:scale)
    $graphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $graphics.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::ClearTypeGridFit
    FillRect $graphics $script:background 0 0 $script:width $script:height
    return @{ Bitmap = $bitmap; Graphics = $graphics }
}

function Save-Canvas($canvas, [string] $name) {
    $path = Join-Path $script:outputDirectory $name
    $canvas.Bitmap.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
    $canvas.Graphics.Dispose()
    $canvas.Bitmap.Dispose()
}

function Draw-StatusBar($g) {
    DrawText $g '9:41' 23 5 14 $script:ink $true 50
    DrawLine $g $script:ink 366 15 370 10 1.5
    DrawLine $g $script:ink 370 10 374 15 1.5
    DrawLine $g $script:ink 368 17 372 13 1.5
    StrokeRound $g $script:ink 383 8 19 12 2 1.2
    FillRect $g $script:ink 385 10 12 8
    FillRect $g $script:ink 403 11 2 5
}

function Draw-Header($g, [string] $title, [string] $kind = 'plain') {
    Draw-StatusBar $g
    if ($kind -eq 'detail') {
        DrawLine $g '#424A47' 25 59 35 49 2
        DrawLine $g '#424A47' 25 59 35 69 2
        DrawText $g $title 56 43 20 $script:ink $true 220
        DrawLine $g '#424A47' 332 67 345 54 1.8
        DrawLine $g '#424A47' 330 69 334 65 1.8
        DrawLine $g '#424A47' 343 52 347 56 1.8
        DrawLine $g '#424A47' 388 52 404 52 1.5
        DrawLine $g '#424A47' 391 55 393 69 1.5
        DrawLine $g '#424A47' 401 55 399 69 1.5
        DrawLine $g '#424A47' 393 69 399 69 1.5
        DrawLine $g '#424A47' 394 58 394 66 1.2
        DrawLine $g '#424A47' 398 58 398 66 1.2
    } else {
        if ($kind -eq 'dashboard') {
            $mark = [System.Drawing.Image]::FromFile((Join-Path (Get-Location) 'assets/brand/lablog-mark.png'))
            $g.DrawImage($mark, 20, 41, 34, 34)
            $mark.Dispose()
            $titleX = 63
        } else {
            $titleX = 20
        }
        DrawText $g $title $titleX 43 20 $script:ink $true 300
        if ($kind -eq 'dashboard') {
            DrawLine $g '#424A47' 375 51 393 51 1.8
            DrawLine $g '#424A47' 375 59 393 59 1.8
            DrawLine $g '#424A47' 375 67 393 67 1.8
            DrawCircle $g '#424A47' 381 51 4
            DrawCircle $g '#424A47' 388 59 4
            DrawCircle $g '#424A47' 379 67 4
        }
    }
}

function Draw-BottomNav($g, [int] $selected) {
    FillRect $g '#EEF2EF' 0 856 432 80
    $items = @(@{ x = 72; label = 'Home'; icon = 'home' }, @{ x = 216; label = 'Experiments'; icon = 'list' }, @{ x = 360; label = 'Settings'; icon = 'settings' })
    for ($i = 0; $i -lt 3; $i++) {
        $item = $items[$i]
        $fg = if ($i -eq $selected) { '#005F50' } else { '#49514E' }
        if ($i -eq $selected) { FillRound $g '#CCE8DE' ($item.x - 32) 864 64 32 16 }
        switch ($item.icon) {
            'home' {
                DrawLine $g $fg ($item.x - 10) 878 $item.x 870 1.7
                DrawLine $g $fg $item.x 870 ($item.x + 10) 878 1.7
                StrokeRound $g $fg ($item.x - 7) 876 14 13 2 1.5
                DrawLine $g $fg ($item.x - 2) 889 ($item.x - 2) 883 1.5
                DrawLine $g $fg ($item.x + 2) 883 ($item.x + 2) 889 1.5
            }
            'list' {
                foreach ($yy in @(873, 880, 887)) {
                    DrawCircle $g $fg ($item.x - 8) $yy 2
                    DrawLine $g $fg ($item.x - 3) $yy ($item.x + 9) $yy 1.6
                }
            }
            'settings' {
                DrawCircle $g $fg $item.x 880 18
                DrawCircle $g '#EEF2EF' $item.x 880 8
            }
        }
        DrawText $g $item.label ($item.x - 53) 895 12 $fg ($i -eq $selected) 106
    }
    FillRound $g '#252A28' 162 947 108 4 2
}

function Draw-Badge($g, [string] $label, [float] $x, [float] $y, [string] $status) {
    $colors = switch ($status) {
        'ongoing' { @('#FFF1DF', '#9A4F00', 69) }
        'completed' { @('#D9F2E9', '#006B55', 78) }
        default { @('#E9EFF2', '#4E5E67', 54) }
    }
    FillRound $g $colors[0] $x $y $colors[2] 25 12
    DrawText $g $label ($x + 9) ($y + 4) 11 $colors[1] $true ($colors[2] - 15)
}

function Draw-ExperimentCard($g, [string] $title, [string] $subject, [string] $date, [string] $status, [float] $y, [float] $height = 82) {
    FillRound $g '#FFFFFF' 20 $y 392 $height 18
    DrawText $g $title 36 ($y + 14) 15 $script:ink $true 245
    $separator = [string][char]0x00B7
    DrawText $g "$subject  $separator  $date" 36 ($y + 42) 12 $script:muted $false 260
    $w = if ($status -eq 'completed') { 78 } elseif ($status -eq 'ongoing') { 69 } else { 54 }
    Draw-Badge $g ($status.Substring(0,1).ToUpper() + $status.Substring(1)) (396 - $w) ($y + ($height - 25) / 2) $status
}

function Dashboard {
    $c = New-Canvas; $g = $c.Graphics
    Draw-Header $g 'LabLog' 'dashboard'
    DrawText $g 'YOUR ENGINEERING NOTEBOOK' 20 100 12 $script:primary $true 360
    DrawText $g 'Good work starts' 20 123 29 $script:ink $true 390
    DrawText $g 'with a clear record.' 20 156 29 $script:ink $true 390
    FillRound $g $script:primary 20 218 392 52 16
    DrawLine $g '#FFFFFF' 209 234 209 254 2
    DrawLine $g '#FFFFFF' 199 244 219 244 2
    DrawText $g 'New experiment' 224 232 15 '#FFFFFF' $true 150
    $labels = @(@('3', 'Total', 'science'), @('2', 'Ongoing', 'time'), @('1', 'Done', 'check'))
    for ($i = 0; $i -lt 3; $i++) {
        $x = 20 + $i * 134
        FillRound $g '#FFFFFF' $x 288 124 132 18
        Draw-StatIcon $g $labels[$i][2] ($x + 18) 306
        DrawText $g $labels[$i][0] ($x + 13) 330 26 $script:ink $true 70
        DrawText $g $labels[$i][1] ($x + 13) 366 12 $script:muted $false 100
    }
    DrawText $g 'Recently updated' 20 441 20 $script:ink $true 240
    DrawText $g 'See all' 356 445 14 $script:primary $true 60
    Draw-ExperimentCard $g 'Beam Deflection under Load' 'Materials science' 'Nov 30, 2026' 'ongoing' 479 82
    Draw-ExperimentCard $g 'Solar Cell Efficiency' 'Energy systems' 'Nov 28, 2026' 'ongoing' 571 82
    Draw-ExperimentCard $g 'Thermal Insulation Comparison' 'Heat transfer' 'Nov 24, 2026' 'completed' 663 82
    Draw-BottomNav $g 0
    Save-Canvas $c 'dashboard.png'
}

function ExperimentList {
    $c = New-Canvas; $g = $c.Graphics
    Draw-Header $g 'Experiments'
    FillRound $g '#FFFFFF' 16 98 400 56 14
    DrawCircle $g '#58615E' 40 126 14
    DrawCircle $g '#FFFFFF' 40 126 9
    DrawLine $g '#58615E' 45 131 51 137 1.8
    DrawText $g 'Search title or subject' 64 116 14 '#68716D' $false 310
    $chips = @(@('All', 16, 58, $true), @('Draft', 82, 69, $false), @('Ongoing', 159, 86, $false), @('Completed', 253, 102, $false))
    foreach ($chip in $chips) {
        $fill = if ($chip[3]) { '#D8EEE6' } else { $script:background }
        $stroke = if ($chip[3]) { '#D8EEE6' } else { '#C5CECA' }
        $fg = if ($chip[3]) { '#005F50' } else { '#424A47' }
        FillRound $g $fill $chip[1] 166 $chip[2] 34 9
        if (-not $chip[3]) { StrokeRound $g $stroke $chip[1] 166 $chip[2] 34 9 1 }
        DrawText $g $chip[0] ($chip[1] + 12) 174 13 $fg $chip[3] ($chip[2] - 18)
    }
    StrokeRound $g '#767F7B' 16 213 400 62 8 1
    DrawText $g 'Sort by' 31 218 11 $script:muted $false 200
    DrawText $g 'Recently updated' 31 237 14 $script:ink $false 280
    DrawLine $g '#424A47' 389 243 395 249 1.7
    DrawLine $g '#424A47' 395 249 401 243 1.7
    Draw-ExperimentCard $g 'Beam Deflection under Load' 'Materials science' 'Nov 30, 2026' 'ongoing' 285 92
    Draw-ExperimentCard $g 'Solar Cell Efficiency' 'Energy systems' 'Nov 28, 2026' 'ongoing' 387 92
    Draw-ExperimentCard $g 'Thermal Insulation Comparison' 'Heat transfer' 'Nov 24, 2026' 'completed' 489 92
    Draw-ExperimentCard $g 'Water Filtration Rate' 'Environmental engineering' 'Nov 19, 2026' 'draft' 591 92
    Draw-BottomNav $g 1
    Save-Canvas $c 'experiments.png'
}

function ExperimentDetail {
    $c = New-Canvas; $g = $c.Graphics
    Draw-Header $g 'Experiment' 'detail'
    DrawText $g 'MATERIALS SCIENCE' 20 101 12 $script:primary $true 370
    DrawText $g 'Beam Deflection under Load' 20 124 27 $script:ink $true 390
    Draw-Badge $g 'Ongoing' 20 165 'ongoing'
    FillRound $g '#E9EEEB' 96 165 86 25 12
    DrawText $g 'beam test' 106 169 11 '#424A47' $true 68
    FillRound $g '#E9EEEB' 190 165 83 25 12
    DrawText $g 'mechanics' 200 169 11 '#424A47' $true 70
    FillRound $g '#FFFFFF' 20 202 392 80 18
    DrawText $g 'Objective' 36 214 14 $script:ink $true 350
    DrawText $g 'Measure how a simply supported beam deflects' 36 237 13 '#39413E' $false 360
    DrawText $g 'under increasing load.' 36 255 13 '#39413E' $false 350
    FillRound $g '#FFFFFF' 20 291 392 80 18
    DrawText $g 'Hypothesis' 36 303 14 $script:ink $true 350
    DrawText $g 'Deflection will increase proportionally with' 36 326 13 '#39413E' $false 360
    DrawText $g 'the applied load.' 36 344 13 '#39413E' $false 350
    FillRound $g '#FFFFFF' 20 380 392 80 18
    DrawText $g 'Procedure' 36 392 14 $script:ink $true 350
    DrawText $g 'Add calibrated weights in 100 g steps and' 36 415 13 '#39413E' $false 360
    DrawText $g 'record the center deflection.' 36 433 13 '#39413E' $false 350
    FillRound $g '#FFFFFF' 20 469 392 60 18
    DrawText $g 'Created Nov 26, 2026, 10:15 AM' 36 478 12 '#46504C' $false 360
    DrawText $g 'Updated Nov 30, 2026, 2:42 PM' 36 497 12 '#46504C' $false 360
    DrawText $g 'Observation timeline' 20 539 20 $script:ink $true 300
    FillRound $g '#FFFFFF' 20 572 392 100 18
    DrawText $g 'Deflection history' 36 584 14 $script:ink $true 350
    DrawLine $g $script:primary 44 650 145 637 2.5
    DrawLine $g $script:primary 145 637 246 619 2.5
    DrawLine $g $script:primary 246 619 386 594 2.5
    DrawCircle $g $script:primary 44 650 8
    DrawCircle $g $script:primary 145 637 8
    DrawCircle $g $script:primary 246 619 8
    DrawCircle $g $script:primary 386 594 8
    FillRound $g '#FFFFFF' 20 681 392 88 18
    DrawCircle $g $script:primary 39 700 9
    DrawText $g 'Nov 30, 2026, 2:40 PM' 51 691 13 $script:ink $true 320
    DrawText $g 'Load increased to 500 g; beam returned to' 51 715 12 $script:muted $false 340
    DrawText $g 'baseline after unloading.   Deflection: 2.4 mm' 51 734 12 $script:muted $false 340
    FillRound $g '#FFFFFF' 20 779 392 72 18
    DrawCircle $g $script:primary 39 797 9
    DrawText $g 'Nov 29, 2026, 11:20 AM' 51 788 13 $script:ink $true 320
    DrawText $g 'Initial load response | Deflection: 1.2 mm' 51 812 12 $script:muted $false 340
    FillRound $g '#B9E4D5' 268 862 144 56 16
    DrawLine $g '#00382E' 288 880 288 900 2
    DrawLine $g '#00382E' 278 890 298 890 2
    DrawText $g 'Observation' 307 879 14 '#00382E' $true 100
    FillRound $g '#252A28' 162 947 108 4 2
    Save-Canvas $c 'experiment-detail.png'
}

Dashboard
ExperimentList
ExperimentDetail
