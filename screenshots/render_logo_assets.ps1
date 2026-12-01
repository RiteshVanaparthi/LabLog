$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing

function Hex([string] $value) { [System.Drawing.ColorTranslator]::FromHtml($value) }
function RoundPath([float] $size, [float] $radius) {
    $path = [System.Drawing.Drawing2D.GraphicsPath]::new()
    $diameter = $radius * 2
    $path.AddArc(0, 0, $diameter, $diameter, 180, 90)
    $path.AddArc(($size - $diameter), 0, $diameter, $diameter, 270, 90)
    $path.AddArc(($size - $diameter), ($size - $diameter), $diameter, $diameter, 0, 90)
    $path.AddArc(0, ($size - $diameter), $diameter, $diameter, 90, 90)
    $path.CloseFigure()
    return $path
}
function Line($g, [string] $color, [float] $width, [float] $x1, [float] $y1, [float] $x2, [float] $y2) {
    $pen = [System.Drawing.Pen]::new((Hex $color), $width)
    $pen.StartCap = [System.Drawing.Drawing2D.LineCap]::Round
    $pen.EndCap = [System.Drawing.Drawing2D.LineCap]::Round
    $pen.LineJoin = [System.Drawing.Drawing2D.LineJoin]::Round
    $g.DrawLine($pen, $x1, $y1, $x2, $y2)
    $pen.Dispose()
}
function Dot($g, [string] $color, [float] $x, [float] $y, [float] $radius) {
    $brush = [System.Drawing.SolidBrush]::new((Hex $color))
    $g.FillEllipse($brush, ($x - $radius), ($y - $radius), ($radius * 2), ($radius * 2))
    $brush.Dispose()
}

$repo = (Get-Location).Path
$brand = Join-Path $repo 'assets\brand'
$size = 512
$bitmap = [System.Drawing.Bitmap]::new($size, $size, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
$g = [System.Drawing.Graphics]::FromImage($bitmap)
$g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
$g.CompositingQuality = [System.Drawing.Drawing2D.CompositingQuality]::HighQuality
$path = RoundPath 512 112
$background = [System.Drawing.SolidBrush]::new((Hex '#102829'))
$g.FillPath($background, $path)
$background.Dispose()
$path.Dispose()
Line $g '#F3F1E8' 26 126 106 126 390
Line $g '#F3F1E8' 26 126 390 400 390
Line $g '#F3F1E8' 26 218 218 218 390
Line $g '#7FE3C3' 22 255 322 291 267
Line $g '#7FE3C3' 22 291 267 334 301
Line $g '#7FE3C3' 22 334 301 388 205
Dot $g '#F3F1E8' 255 322 12
Dot $g '#F3F1E8' 291 267 12
Dot $g '#F3F1E8' 334 301 12
Dot $g '#7FE3C3' 388 205 18
$bitmap.Save((Join-Path $brand 'lablog-mark.png'), [System.Drawing.Imaging.ImageFormat]::Png)
$g.Dispose()
$bitmap.Dispose()

$densities = @(@{ name = 'mipmap-mdpi'; size = 48 }, @{ name = 'mipmap-hdpi'; size = 72 }, @{ name = 'mipmap-xhdpi'; size = 96 }, @{ name = 'mipmap-xxhdpi'; size = 144 }, @{ name = 'mipmap-xxxhdpi'; size = 192 })
foreach ($density in $densities) {
    $resized = [System.Drawing.Bitmap]::new($density.size, $density.size, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $renderer = [System.Drawing.Graphics]::FromImage($resized)
    $renderer.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::HighQuality
    $renderer.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
    $renderer.DrawImage([System.Drawing.Image]::FromFile((Join-Path $brand 'lablog-mark.png')), 0, 0, $density.size, $density.size)
    $renderer.Dispose()
    $resized.Save((Join-Path $repo "android\app\src\main\res\$($density.name)\ic_launcher.png"), [System.Drawing.Imaging.ImageFormat]::Png)
    $resized.Dispose()
}
