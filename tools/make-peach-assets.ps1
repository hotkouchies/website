<#
  Builds every logo file the site uses from the client's high-res peach badge
  (photo-originals\peach-logo-hires.png, a round badge on a white square):

    v2/assets/brand/peach-badge-full.png  round badge, transparent corners, full size (print, social)
    v2/assets/brand/peach-badge.png       same, 800 px (hero)
    v2/assets/brand/logo-base.png         header logo with the peach + sparkles removed (they animate on top)
    v2/assets/brand/logo-peach.png        just the peach (with leaves and stem)
    v2/assets/brand/logo-spark-l.png      left sparkle
    v2/assets/brand/logo-spark-r.png      right sparkle
    v2/assets/brand/icon-*.png            peach-on-brown-disc icon: browser tab, phone home screen
    v2/assets/brand/icon-anim.png + icon-anim-peach.png   button icon layers

  and prints the CSS positions (percent of the logo) for css/styles.css.

  Run from the HotKouchies folder:
    powershell -ExecutionPolicy Bypass -File tools/make-peach-assets.ps1
#>
param([string]$Source = "photo-originals\peach-logo-hires.png")
$ErrorActionPreference = "Stop"
Add-Type -AssemblyName System.Drawing
$root = Split-Path $PSScriptRoot -Parent
$outDir = Join-Path $root "v2\assets\brand"
New-Item -ItemType Directory -Force $outDir | Out-Null

# ---------- read pixels ----------
$src0 = New-Object System.Drawing.Bitmap (Join-Path $root $Source)
$W = $src0.Width; $H = $src0.Height
$src = New-Object System.Drawing.Bitmap $W, $H, ([System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
$g = [System.Drawing.Graphics]::FromImage($src); $g.DrawImage($src0, 0, 0, $W, $H); $g.Dispose(); $src0.Dispose()
function Get-Bytes($bmp) {
  $d = $bmp.LockBits((New-Object System.Drawing.Rectangle 0, 0, $bmp.Width, $bmp.Height), 'ReadOnly', ([System.Drawing.Imaging.PixelFormat]::Format32bppArgb))
  $b = New-Object byte[] ($d.Stride * $bmp.Height); [System.Runtime.InteropServices.Marshal]::Copy($d.Scan0, $b, 0, $b.Length); $bmp.UnlockBits($d); , @($b, $d.Stride)
}
function Set-Bytes($bmp, $b) {
  $d = $bmp.LockBits((New-Object System.Drawing.Rectangle 0, 0, $bmp.Width, $bmp.Height), 'WriteOnly', ([System.Drawing.Imaging.PixelFormat]::Format32bppArgb))
  [System.Runtime.InteropServices.Marshal]::Copy($b, 0, $d.Scan0, $b.Length); $bmp.UnlockBits($d)
}
$r = Get-Bytes $src; $px = $r[0]; $stride = $r[1]

# ---------- 1. find the circle (everything that isn't the white background) ----------
$minX = $W; $minY = $H; $maxX = 0; $maxY = 0
for ($y = 0; $y -lt $H; $y += 2) { for ($x = 0; $x -lt $W; $x += 2) {
  $i = $y * $stride + $x * 4
  if (($px[$i] -lt 235) -or ($px[$i + 1] -lt 235) -or ($px[$i + 2] -lt 235)) { if ($x -lt $minX) { $minX = $x }; if ($x -gt $maxX) { $maxX = $x }; if ($y -lt $minY) { $minY = $y }; if ($y -gt $maxY) { $maxY = $y } } } }
$cx = ($minX + $maxX) / 2; $cy = ($minY + $maxY) / 2; $rad = [Math]::Min($maxX - $minX, $maxY - $minY) / 2 + 1
"Circle: center ($([int]$cx),$([int]$cy)) radius $([int]$rad)"

# Background brown = most common dark color inside the circle
$counts = @{}
for ($y = [int]($cy - $rad * .6); $y -lt $cy + $rad * .6; $y += 7) { for ($x = [int]($cx - $rad * .6); $x -lt $cx + $rad * .6; $x += 7) {
  $i = $y * $stride + $x * 4; if (($px[$i] + $px[$i + 1] + $px[$i + 2]) -lt 150) { $k = "{0},{1},{2}" -f ($px[$i + 2] -band 0xF8), ($px[$i + 1] -band 0xF8), ($px[$i] -band 0xF8); $counts[$k] = 1 + [int]$counts[$k] } } }
$bgKey = ($counts.GetEnumerator() | Sort-Object Value -Descending | Select-Object -First 1).Key
$bg = $bgKey.Split(",") | ForEach-Object { [int]$_ + 4 }   # R,G,B
"Background brown: rgb($($bg -join ','))"

# Transparent corners: keep only the circle, with a soft 1.5 px edge
$badge = $src.Clone(); $rb = Get-Bytes $badge; $bb = $rb[0]
for ($y = 0; $y -lt $H; $y++) { for ($x = 0; $x -lt $W; $x++) {
  $dist = [Math]::Sqrt(($x - $cx) * ($x - $cx) + ($y - $cy) * ($y - $cy))
  $a = [Math]::Max(0, [Math]::Min(1, ($rad - $dist) / 1.5))
  $bb[$y * $rb[1] + $x * 4 + 3] = [byte](255 * $a) } }
Set-Bytes $badge $bb

# ---------- 2. masks for the peach and the two sparkles ----------
function Dist-Bg($i) { $dr = $px[$i + 2] - $bg[0]; $dg = $px[$i + 1] - $bg[1]; $db = $px[$i] - $bg[2]; [Math]::Sqrt($dr * $dr + $dg * $dg + $db * $db) }
function Is-Orange($i) { ($px[$i + 2] - $px[$i]) -gt 60 -and ($px[$i + 2] - $px[$i + 1]) -gt 22 -and $px[$i + 2] -gt 90 }   # peach, stem, sparkles: R well above G and B (cream lettering is not)
function Is-Leaf($i) { ($px[$i + 1] - $px[$i]) -gt 20 -and $px[$i + 1] -ge ($px[$i + 2] - 8) -and $px[$i + 2] -lt 190 }  # green leaves, not cream text
function Build-Mask($x0, $x1, $y0, $y1, [scriptblock]$keep) {
  $m = @{}; $bx0 = $W; $by0 = $H; $bx1 = 0; $by1 = 0
  for ($y = $y0; $y -le $y1; $y++) { for ($x = $x0; $x -le $x1; $x++) {
    $i = $y * $stride + $x * 4
    if (& $keep $i $x $y) { $a = [Math]::Max(0, [Math]::Min(1, ((Dist-Bg $i) - 18) / 55)); if ($a -gt 0) { $m["$x,$y"] = $a; if ($x -lt $bx0) { $bx0 = $x }; if ($x -gt $bx1) { $bx1 = $x }; if ($y -lt $by0) { $by0 = $y }; if ($y -gt $by1) { $by1 = $y } } } } }
  , @($m, (New-Object System.Drawing.Rectangle ($bx0 - 2), ($by0 - 2), ($bx1 - $bx0 + 5), ($by1 - $by0 + 5)))
}
$inner = $rad * 0.80
$peach = Build-Mask ([int]($cx - $rad * .45)) ([int]($cx + $rad * .45)) ([int]($cy - $rad * .55)) ([int]($cy + $rad * .52)) { param($i, $x, $y) (Is-Orange $i) -or (Is-Leaf $i) }
$sparkL = Build-Mask ([int]($cx - $inner)) ([int]($cx - $rad * .50)) ([int]($cy - $rad * .40)) ([int]($cy + $rad * .10)) { param($i, $x, $y) Is-Orange $i }
$sparkR = Build-Mask ([int]($cx + $rad * .50)) ([int]($cx + $inner)) ([int]($cy - $rad * .40)) ([int]($cy + $rad * .10)) { param($i, $x, $y) Is-Orange $i }
"Peach box:  $($peach[1])"; "Sparkle L:  $($sparkL[1])"; "Sparkle R:  $($sparkR[1])"

# ---------- 3. header logo layers ----------
$box = New-Object System.Drawing.Rectangle ([int]($cx - $rad)), ([int]($cy - $rad)), ([int](2 * $rad)), ([int](2 * $rad))
# Base: badge with peach + sparkles painted over in the background brown
$base = $badge.Clone(); $rbase = Get-Bytes $base; $bsb = $rbase[0]
foreach ($m in @($peach[0], $sparkL[0], $sparkR[0])) { foreach ($k in $m.Keys) {
  $p = $k.Split(","); $i = [int]$p[1] * $rbase[1] + [int]$p[0] * 4; $a = [Math]::Min(1, $m[$k] * 1.6)
  $bsb[$i] = [byte]($bsb[$i] * (1 - $a) + $bg[2] * $a); $bsb[$i + 1] = [byte]($bsb[$i + 1] * (1 - $a) + $bg[1] * $a); $bsb[$i + 2] = [byte]($bsb[$i + 2] * (1 - $a) + $bg[0] * $a) } }
Set-Bytes $base $bsb

function Save-Scaled($bmp, $srcRect, $outW, $outH, $name, $bgColor) {
  $o = New-Object System.Drawing.Bitmap $outW, $outH, ([System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
  $gg = [System.Drawing.Graphics]::FromImage($o); $gg.InterpolationMode = 'HighQualityBicubic'; $gg.SmoothingMode = 'HighQuality'; $gg.PixelOffsetMode = 'HighQuality'
  if ($bgColor) { $gg.Clear($bgColor) }
  $gg.DrawImage($bmp, (New-Object System.Drawing.Rectangle 0, 0, $outW, $outH), $srcRect, [System.Drawing.GraphicsUnit]::Pixel); $gg.Dispose()
  $o.Save((Join-Path $outDir $name), [System.Drawing.Imaging.ImageFormat]::Png); $o.Dispose()
}
# A layer = the original pixels, with alpha from its mask
function Make-Layer($mask) {
  $rect = $mask[1]; $l = New-Object System.Drawing.Bitmap $rect.Width, $rect.Height, ([System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
  $rl = Get-Bytes $l; $lb = $rl[0]
  foreach ($k in $mask[0].Keys) { $p = $k.Split(","); $x = [int]$p[0] - $rect.X; $y = [int]$p[1] - $rect.Y; $si = [int]$p[1] * $stride + [int]$p[0] * 4; $di = $y * $rl[1] + $x * 4
    $lb[$di] = $px[$si]; $lb[$di + 1] = $px[$si + 1]; $lb[$di + 2] = $px[$si + 2]; $lb[$di + 3] = [byte](255 * $mask[0][$k]) }
  Set-Bytes $l $lb; $l
}
$HEAD = 360                       # header logo files are drawn at 360 px (shown at ~110 px, sharp on retina)
$s = $HEAD / $box.Width
Save-Scaled $badge $box $W $H "peach-badge-full.png" $null
Save-Scaled $badge $box 800 800 "peach-badge.png" $null
Save-Scaled $base $box $HEAD $HEAD "logo-base.png" $null
$layers = @(@("logo-peach.png", $peach), @("logo-spark-l.png", $sparkL), @("logo-spark-r.png", $sparkR))
foreach ($L in $layers) {
  $bmp = Make-Layer $L[1]; $rect = $L[1][1]
  Save-Scaled $bmp (New-Object System.Drawing.Rectangle 0, 0, $rect.Width, $rect.Height) ([int]($rect.Width * $s * 2)) ([int]($rect.Height * $s * 2)) $L[0] $null   # 2x so it stays crisp when it grows
  $bmp.Dispose()
}
function Pct($v, $t) { [Math]::Round(100 * $v / $t, 3) }
""
"CSS positions (percent of the logo box):"
foreach ($L in $layers) { $rect = $L[1][1]; "  {0,-17} left {1}%; top {2}%; width {3}%;" -f $L[0], (Pct ($rect.X - $box.X) $box.Width), (Pct ($rect.Y - $box.Y) $box.Height), (Pct $rect.Width $box.Width) }

# ---------- 4. icons: the peach on a brown disc with the badge's orange ring ----------
$peachBmp = Make-Layer $peach; $pr = $peach[1]
$ringColor = [System.Drawing.Color]::FromArgb(229, 124, 34)
$bgColor = [System.Drawing.Color]::FromArgb($bg[0], $bg[1], $bg[2])
function Make-Icon($size, $withPeach, $squareBg) {
  $o = New-Object System.Drawing.Bitmap $size, $size, ([System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
  $gg = [System.Drawing.Graphics]::FromImage($o); $gg.InterpolationMode = 'HighQualityBicubic'; $gg.SmoothingMode = 'AntiAlias'; $gg.PixelOffsetMode = 'HighQuality'
  if ($squareBg) { $gg.Clear($squareBg) }
  $pad = $(if ($squareBg) { $size * 0.08 } else { 0.5 })
  $d = $size - 2 * $pad
  $gg.FillEllipse((New-Object System.Drawing.SolidBrush $bgColor), [float]$pad, [float]$pad, [float]$d, [float]$d)
  $ringW = [Math]::Max(1, $size * 0.035)
  $gg.DrawEllipse((New-Object System.Drawing.Pen $ringColor, ([float]$ringW)), [float]($pad + $ringW * 1.6), [float]($pad + $ringW * 1.6), [float]($d - $ringW * 3.2), [float]($d - $ringW * 3.2))
  if ($withPeach) {
    $ph = $d * 0.66; $pw = $ph * $pr.Width / $pr.Height
    $gg.DrawImage($peachBmp, (New-Object System.Drawing.RectangleF ([float]($size / 2 - $pw / 2)), ([float]($size / 2 - $ph / 2 + $d * 0.01)), ([float]$pw), ([float]$ph)), (New-Object System.Drawing.RectangleF 0, 0, $pr.Width, $pr.Height), [System.Drawing.GraphicsUnit]::Pixel)
  }
  $gg.Dispose(); $o
}
foreach ($sz in 32, 192, 512) { $ic = Make-Icon $sz $true $null; $ic.Save((Join-Path $outDir "icon-$sz.png"), [System.Drawing.Imaging.ImageFormat]::Png); $ic.Dispose() }
$ic = Make-Icon 180 $true ([System.Drawing.Color]::FromArgb(245, 234, 215)); $ic.Save((Join-Path $outDir "icon-180.png"), [System.Drawing.Imaging.ImageFormat]::Png); $ic.Dispose()
# Button icon: disc (base) + peach (animated layer), drawn at 128 px
$ic = Make-Icon 128 $false $null; $ic.Save((Join-Path $outDir "icon-anim.png"), [System.Drawing.Imaging.ImageFormat]::Png); $ic.Dispose()
$ph = (128 - 1) * 0.66; $pw = $ph * $pr.Width / $pr.Height
Save-Scaled $peachBmp (New-Object System.Drawing.Rectangle 0, 0, $pr.Width, $pr.Height) ([int]($pw * 2)) ([int]($ph * 2)) "icon-anim-peach.png" $null
"  icon-anim-peach   left $(Pct (64 - $pw / 2) 128)%; top $(Pct (64 - $ph / 2 + 127 * 0.01) 128)%; width $(Pct $pw 128)%;"
$peachBmp.Dispose(); $badge.Dispose(); $base.Dispose(); $src.Dispose()
""
Get-ChildItem $outDir -Filter "*.png" | Where-Object { $_.Name -match '^(peach-|logo-|icon-)' } | ForEach-Object { "{0,-24} {1,6} KB" -f $_.Name, [Math]::Round($_.Length / 1KB) }
