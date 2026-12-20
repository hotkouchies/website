<#
  Splits a steam + blueberry logo into layers for the hover animation:
    v2/assets/brand/<Prefix>.png         - the image WITHOUT the steam (steam is animated separately)
    v2/assets/brand/<Prefix>-steam.png   - just the steam lines
    v2/assets/brand/<Prefix>-berries.png - just the blueberry cluster
  and prints where each layer sits (as % of the image) for css/styles.css.

  Run from the HotKouchies folder:
    Header wordmark: powershell -ExecutionPolicy Bypass -File tools/make-logo-layers.ps1
    Button icon:     powershell -ExecutionPolicy Bypass -File tools/make-logo-layers.ps1 -Source "photo-originals\logo\icon-A.png" -Prefix icon-anim -OutHeight 128
#>
param(
  [string]$Source = "photo-originals\logo\logo-4A-clean-steam.png",
  [string]$Prefix = "wordmark",
  [int]$OutHeight = 360
)
Add-Type -AssemblyName System.Drawing
$root = Split-Path $PSScriptRoot -Parent
$outDir = Join-Path $root "v2\assets\brand"
$src = New-Object System.Drawing.Bitmap (Join-Path $root $Source)
$W = $src.Width; $H = $src.Height

# Read all pixels once (BGRA byte array) - much faster than GetPixel
$rect = New-Object System.Drawing.Rectangle 0, 0, $W, $H
$data = $src.LockBits($rect, 'ReadOnly', ([System.Drawing.Imaging.PixelFormat]::Format32bppArgb))
$stride = $data.Stride
$px = New-Object byte[] ($stride * $H)
[System.Runtime.InteropServices.Marshal]::Copy($data.Scan0, $px, 0, $px.Length)
$src.UnlockBits($data)
function A($x, $y) { $px[$y * $stride + $x * 4 + 3] }
function IsBlue($x, $y) { $i = $y * $stride + $x * 4; ($px[$i + 3] -gt 128) -and ($px[$i] -gt 90) -and ($px[$i] -gt $px[$i + 2] + 50) }

# 1. Whole logo bounding box (visible pixels)
$minX = $W; $minY = $H; $maxX = 0; $maxY = 0
for ($y = 0; $y -lt $H; $y += 2) { for ($x = 0; $x -lt $W; $x += 2) { if ((A $x $y) -gt 20) {
  if ($x -lt $minX) { $minX = $x }; if ($x -gt $maxX) { $maxX = $x }; if ($y -lt $minY) { $minY = $y }; if ($y -gt $maxY) { $maxY = $y } } } }
$crop = New-Object System.Drawing.Rectangle ($minX - 2), ($minY - 2), ($maxX - $minX + 4), ($maxY - $minY + 4)

# 2. Blueberry cluster = bounding box of clearly blue pixels
$bx0 = $W; $by0 = $H; $bx1 = 0; $by1 = 0
for ($y = 0; $y -lt $H; $y += 2) { for ($x = 0; $x -lt $W; $x += 2) { if (IsBlue $x $y) {
  if ($x -lt $bx0) { $bx0 = $x }; if ($x -gt $bx1) { $bx1 = $x }; if ($y -lt $by0) { $by0 = $y }; if ($y -gt $by1) { $by1 = $y } } } }
$padB = [int](($bx1 - $bx0) * 0.06)
$berries = New-Object System.Drawing.Rectangle ($bx0 - $padB), ($by0 - $padB), ($bx1 - $bx0 + 2 * $padB), ($by1 - $by0 + 2 * $padB)

# 3. Steam = the lines at the very top of the logo, above the kolache O.
#    a) Its columns: whatever is visible in the top 40 rows of the logo (only steam reaches that high)
$sx0 = $W; $sx1 = 0
for ($y = $minY; $y -lt $minY + 40; $y++) { for ($x = $minX; $x -le $maxX; $x++) { if ((A $x $y) -gt 20) { if ($x -lt $sx0) { $sx0 = $x }; if ($x -gt $sx1) { $sx1 = $x } } } }
#    b) Widen a bit (the wavy lines swing sideways lower down), then walk down until the first orange pixel,
#       which is the top of the kolache ring. The steam ends just above the ring's dark outline.
$wPad = [int](($sx1 - $sx0) * 0.35); $sx0 -= $wPad; $sx1 += $wPad
function IsOrange($x, $y) { $i = $y * $stride + $x * 4; ($px[$i + 3] -gt 200) -and ($px[$i + 2] -gt 180) -and ($px[$i + 1] -gt 90) -and ($px[$i] -lt 120) }
$sy1 = $minY
for ($y = $minY; $y -lt $H; $y++) {
  $hit = $false
  for ($x = $sx0; $x -le $sx1; $x++) { if (IsOrange $x $y) { $hit = $true; break } }
  if ($hit) { $sy1 = $y - 18; break }
}
#    c) Tighten to the pixels actually found in that band
$tx0 = $W; $tx1 = 0
for ($y = $minY; $y -lt $sy1; $y++) { for ($x = $sx0; $x -le $sx1; $x++) { if ((A $x $y) -gt 20) { if ($x -lt $tx0) { $tx0 = $x }; if ($x -gt $tx1) { $tx1 = $x } } } }
$steam = New-Object System.Drawing.Rectangle ($tx0 - 3), ($minY - 3), ($tx1 - $tx0 + 6), ($sy1 - $minY + 3)

"Source ${W}x${H}; logo box $($crop.Width)x$($crop.Height) at ($($crop.X),$($crop.Y))"
"Berries box: $berries"
"Steam box:   $steam"

$scale = $OutHeight / $crop.Height
$outW = [int][Math]::Round($crop.Width * $scale)
function New-Canvas($w, $h) { $b = New-Object System.Drawing.Bitmap $w, $h, ([System.Drawing.Imaging.PixelFormat]::Format32bppArgb); $g = [System.Drawing.Graphics]::FromImage($b); $g.InterpolationMode = 'HighQualityBicubic'; $g.SmoothingMode = 'HighQuality'; $g.PixelOffsetMode = 'HighQuality'; ,@($b, $g) }

# Base: whole logo, with the steam area cleared
$c = New-Canvas $outW $OutHeight; $b = $c[0]; $g = $c[1]
$g.DrawImage($src, (New-Object System.Drawing.Rectangle 0, 0, $outW, $OutHeight), $crop, [System.Drawing.GraphicsUnit]::Pixel)
$g.CompositingMode = 'SourceCopy'
$clear = New-Object System.Drawing.Rectangle ([int](($steam.X - $crop.X) * $scale)), ([int](($steam.Y - $crop.Y) * $scale)), ([int]($steam.Width * $scale) + 1), ([int]($steam.Height * $scale) + 1)
$g.FillRectangle((New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::Transparent)), $clear)
$g.Dispose(); $b.Save((Join-Path $outDir "$Prefix.png"), [System.Drawing.Imaging.ImageFormat]::Png); $b.Dispose()

# Layers, rendered at 2x the header scale so they stay crisp when popped bigger
foreach ($layer in @(@("$Prefix-steam.png", $steam), @("$Prefix-berries.png", $berries))) {
  $r = $layer[1]; $lw = [int]($r.Width * $scale * 2); $lh = [int]($r.Height * $scale * 2)
  $c = New-Canvas $lw $lh; $b = $c[0]; $g = $c[1]
  $g.DrawImage($src, (New-Object System.Drawing.Rectangle 0, 0, $lw, $lh), $r, [System.Drawing.GraphicsUnit]::Pixel)
  $g.Dispose()
  if ($layer[0] -eq "$Prefix-berries.png") {
    # Keep only the berries (blue/purple and their dark outlines); drop the cream cheese and orange bun around them
    $d = $b.LockBits((New-Object System.Drawing.Rectangle 0, 0, $lw, $lh), 'ReadWrite', ([System.Drawing.Imaging.PixelFormat]::Format32bppArgb))
    $buf = New-Object byte[] ($d.Stride * $lh)
    [System.Runtime.InteropServices.Marshal]::Copy($d.Scan0, $buf, 0, $buf.Length)
    $rx = $lw / 2; $ry = $lh / 2
    for ($i = 0; $i -lt $buf.Length; $i += 4) {
      $bb = $buf[$i]; $gg = $buf[$i + 1]; $rr = $buf[$i + 2]
      $p = $i / 4; $x = ($p % ($d.Stride / 4)); $y = [Math]::Floor($p / ($d.Stride / 4))
      $inOval = ((($x - $rx) / $rx) * (($x - $rx) / $rx) + (($y - $ry) / $ry) * (($y - $ry) / $ry)) -le 1.04
      $keep = $inOval -and (($bb -gt $rr + 12) -or ((($rr + $gg + $bb) / 3) -lt 70))
      if (-not $keep) { $buf[$i + 3] = 0 }
    }
    [System.Runtime.InteropServices.Marshal]::Copy($buf, 0, $d.Scan0, $buf.Length)
    $b.UnlockBits($d)
  }
  $b.Save((Join-Path $outDir $layer[0]), [System.Drawing.Imaging.ImageFormat]::Png); $b.Dispose()
}
$src.Dispose()

function Pct($v, $total) { [Math]::Round(100 * $v / $total, 3) }
""
"$Prefix.png  ${outW}x$OutHeight"
"CSS positions (percent of the logo box):"
"  steam:   left $(Pct ($steam.X - $crop.X) $crop.Width)%; top $(Pct ($steam.Y - $crop.Y) $crop.Height)%; width $(Pct $steam.Width $crop.Width)%;"
"  berries: left $(Pct ($berries.X - $crop.X) $crop.Width)%; top $(Pct ($berries.Y - $crop.Y) $crop.Height)%; width $(Pct $berries.Width $crop.Width)%;"
