# make-icons.ps1 — regenerates icon-192.png and icon-512.png for the BattCalc PWA.
# Run from anywhere:  powershell -ExecutionPolicy Bypass -File .\make-icons.ps1
Add-Type -AssemblyName System.Drawing

$OutDir = 'C:\usr\BattCalcApp'

# Lightning-bolt outline in a 0..100 box (approximation of the Material "flash" glyph).
$Bolt = @( @(54,8), @(17,54), @(46,54), @(42,88), @(83,42), @(54,42) )

function New-Icon([int]$size, [string]$path) {
    $bmp = [System.Drawing.Bitmap]::new($size, $size)
    $g   = [System.Drawing.Graphics]::FromImage($bmp)
    $g.SmoothingMode     = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $g.PixelOffsetMode   = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality

    # Full-bleed dark background so the icon also works as a maskable icon.
    $g.Clear([System.Drawing.ColorTranslator]::FromHtml('#060e1a'))

    $accent = [System.Drawing.ColorTranslator]::FromHtml('#00e5a0')
    $cx = $size / 2.0

    # Two soft accent glow discs behind the bolt.
    foreach ($pair in @(@(0.30, 38), @(0.46, 22))) {
        $r = $size * $pair[0]
        $b = [System.Drawing.SolidBrush]::new([System.Drawing.Color]::FromArgb([int]$pair[1], $accent.R, $accent.G, $accent.B))
        $g.FillEllipse($b, [single]($cx - $r), [single]($cx - $r), [single](2 * $r), [single](2 * $r))
        $b.Dispose()
    }

    # Fit the 0..100 bolt box into the centre ~58% of the canvas (stays inside the maskable safe zone).
    $box = $size * 0.58
    $off = ($size - $box) / 2.0
    $pts = foreach ($p in $Bolt) {
        [System.Drawing.PointF]::new([single]($off + $p[0] / 100.0 * $box), [single]($off + $p[1] / 100.0 * $box))
    }
    $pts = [System.Drawing.PointF[]]$pts

    $fill = [System.Drawing.SolidBrush]::new($accent)
    $g.FillPolygon($fill, $pts)
    $pen = [System.Drawing.Pen]::new([System.Drawing.Color]::FromArgb(210, 224, 240, 255), [single]($size * 0.007))
    $pen.LineJoin = [System.Drawing.Drawing2D.LineJoin]::Round
    $g.DrawPolygon($pen, $pts)

    $fill.Dispose(); $pen.Dispose(); $g.Dispose()
    $bmp.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
    $bmp.Dispose()
    Write-Host "wrote $path  ($size x $size)"
}

New-Icon 192 (Join-Path $OutDir 'icon-192.png')
New-Icon 512 (Join-Path $OutDir 'icon-512.png')
