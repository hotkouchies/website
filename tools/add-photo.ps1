<#
  Turns a big photo (like a Higgsfield PNG) into a web-ready JPEG for the site.

  Menu photo (goes to v2/assets/menu/<name>.jpg — the name must match "photo" in v2/js/menu.js):
    powershell -ExecutionPolicy Bypass -File tools/add-photo.ps1 -Source "photo-originals\blue-balls.png" -Name blue-balls

  Other site photo (goes to v2/assets/photos/<name>.jpg):
    powershell -ExecutionPolicy Bypass -File tools/add-photo.ps1 -Source "photo-originals\catering-box-of-six.png" -Name catering-box -Folder photos -Width 1600
#>
param(
  [Parameter(Mandatory = $true)][string]$Source,
  [Parameter(Mandatory = $true)][string]$Name,
  [ValidateSet("menu", "photos", "merch")][string]$Folder = "menu",
  [int]$Width = 1200,
  [int]$Quality = 82
)

Add-Type -AssemblyName System.Drawing

$projectRoot = Split-Path $PSScriptRoot -Parent
$sourcePath = if ([IO.Path]::IsPathRooted($Source)) { $Source } else { Join-Path $projectRoot $Source }
if (-not (Test-Path $sourcePath)) { throw "Can't find source photo: $sourcePath" }

$outDir = Join-Path $projectRoot "v2\assets\$Folder"
New-Item -ItemType Directory -Force $outDir | Out-Null
$outPath = Join-Path $outDir ($Name.ToLower() + ".jpg")

$img = [System.Drawing.Image]::FromFile((Resolve-Path $sourcePath))
try {
  $w = [Math]::Min($Width, $img.Width)
  $h = [int][Math]::Round($img.Height * $w / $img.Width)
  $bmp = New-Object System.Drawing.Bitmap $w, $h
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
  $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::HighQuality
  $g.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
  $g.DrawImage($img, 0, 0, $w, $h)
  $g.Dispose()

  $codec = [System.Drawing.Imaging.ImageCodecInfo]::GetImageEncoders() | Where-Object { $_.MimeType -eq "image/jpeg" }
  $params = New-Object System.Drawing.Imaging.EncoderParameters 1
  $params.Param[0] = New-Object System.Drawing.Imaging.EncoderParameter ([System.Drawing.Imaging.Encoder]::Quality), ([long]$Quality)
  $bmp.Save($outPath, $codec, $params)
  $bmp.Dispose()
} finally {
  $img.Dispose()
}

$kb = [Math]::Round((Get-Item $outPath).Length / 1KB)
Write-Host "Saved $outPath ($w x $h, $kb KB)"
