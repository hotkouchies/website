<#
  Converts a phone video (often HEVC/H.265, which many browsers can't play) into a web-friendly
  H.264 MP4 using Windows' built-in video converter (no downloads needed). Optionally trims it,
  and saves a JPEG still of the first frame to use as the poster image.

  Run from the HotKouchies folder, e.g.:
    powershell -ExecutionPolicy Bypass -File tools/convert-video.ps1 -Source "VID_20261205_091120.mp4" -Out "v2\assets\video\hero.mp4" -Start 0 -Stop 2.6 -Poster "v2\assets\photos\hero-poster.jpg"

  The site crops the video to fit (CSS object-fit: cover keeps the center), so no cropping is done here.
#>
param(
  [Parameter(Mandatory = $true)][string]$Source,
  [Parameter(Mandatory = $true)][string]$Out,
  [double]$Start = 0,
  [double]$Stop = 0,            # 0 = to the end
  [int]$Bitrate = 3000000,      # bits per second
  [string]$Poster = "",         # optional JPEG still from the converted video
  [double]$PosterAt = 0         # seconds into the converted video for that still (default: first frame)
)
$ErrorActionPreference = "Stop"
$root = Split-Path $PSScriptRoot -Parent
function Resolve-ProjectPath($p) { if ([IO.Path]::IsPathRooted($p)) { $p } else { Join-Path $root $p } }
$srcPath = (Resolve-Path (Resolve-ProjectPath $Source)).Path
$outPath = [IO.Path]::GetFullPath((Resolve-ProjectPath $Out))
New-Item -ItemType Directory -Force (Split-Path $outPath) | Out-Null

# --- WinRT plumbing for PowerShell 5.1 (turns Windows async calls into waitable .NET tasks) ---
Add-Type -AssemblyName System.Runtime.WindowsRuntime
$asTaskOp = [System.WindowsRuntimeSystemExtensions].GetMethods() | Where-Object { $_.Name -eq 'AsTask' -and $_.GetParameters().Count -eq 1 -and $_.GetParameters()[0].ParameterType.Name -eq 'IAsyncOperation`1' } | Select-Object -First 1
$asTaskProg = [System.WindowsRuntimeSystemExtensions].GetMethods() | Where-Object { $_.Name -eq 'AsTask' -and $_.GetParameters().Count -eq 1 -and $_.GetParameters()[0].ParameterType.Name -eq 'IAsyncActionWithProgress`1' } | Select-Object -First 1
function Await($op, [Type]$type) { $t = $asTaskOp.MakeGenericMethod($type).Invoke($null, @($op)); $t.Wait(-1) | Out-Null; $t.Result }
function AwaitProgress($op) { $t = $asTaskProg.MakeGenericMethod([double]).Invoke($null, @($op)); $t.Wait(-1) | Out-Null }
[Windows.Storage.StorageFile, Windows.Storage, ContentType = WindowsRuntime] | Out-Null
[Windows.Storage.StorageFolder, Windows.Storage, ContentType = WindowsRuntime] | Out-Null
[Windows.Media.Transcoding.MediaTranscoder, Windows.Media.Transcoding, ContentType = WindowsRuntime] | Out-Null
[Windows.Media.MediaProperties.MediaEncodingProfile, Windows.Media.MediaProperties, ContentType = WindowsRuntime] | Out-Null
[Windows.Media.Editing.MediaComposition, Windows.Media.Editing, ContentType = WindowsRuntime] | Out-Null

$srcFile = Await ([Windows.Storage.StorageFile]::GetFileFromPathAsync($srcPath)) ([Windows.Storage.StorageFile])
$folder = Await ([Windows.Storage.StorageFolder]::GetFolderFromPathAsync((Split-Path $outPath))) ([Windows.Storage.StorageFolder])
$dstFile = Await ($folder.CreateFileAsync((Split-Path $outPath -Leaf), [Windows.Storage.CreationCollisionOption]::ReplaceExisting)) ([Windows.Storage.StorageFile])

# Read the source's size/orientation so the output keeps the same shape
$props = Await ($srcFile.Properties.GetVideoPropertiesAsync()) ([Windows.Storage.FileProperties.VideoProperties])
$w = [int]$props.Width; $h = [int]$props.Height
if ($props.Orientation -in @([Windows.Storage.FileProperties.VideoOrientation]::Rotate90, [Windows.Storage.FileProperties.VideoOrientation]::Rotate270)) { $w, $h = $h, $w }
"Source: $($props.Width)x$($props.Height), orientation $($props.Orientation), duration $($props.Duration)"

$profile = [Windows.Media.MediaProperties.MediaEncodingProfile]::CreateMp4([Windows.Media.MediaProperties.VideoEncodingQuality]::HD720p)
$profile.Video.Width = [uint32]$w
$profile.Video.Height = [uint32]$h
$profile.Video.Bitrate = [uint32]$Bitrate
$profile.Video.FrameRate.Numerator = 30
$profile.Video.FrameRate.Denominator = 1
$profile.Audio = $null   # background video: no sound

# Windows' video-editing engine: honors the phone's rotation and trims precisely
$clip = Await ([Windows.Media.Editing.MediaClip]::CreateFromFileAsync($srcFile)) ([Windows.Media.Editing.MediaClip])
if ($Start -gt 0) { $clip.TrimTimeFromStart = [TimeSpan]::FromSeconds($Start) }
if ($Stop -gt 0) { $clip.TrimTimeFromEnd = [TimeSpan]::FromSeconds([Math]::Max(0, $props.Duration.TotalSeconds - $Stop)) }
$comp = New-Object Windows.Media.Editing.MediaComposition
# PowerShell 5.1 can't call methods on this WinRT list directly; go through the .NET interface
[System.Collections.Generic.ICollection[Windows.Media.Editing.MediaClip]].GetMethod("Add").Invoke($comp.Clips, @($clip)) | Out-Null

$asTaskOpProg = [System.WindowsRuntimeSystemExtensions].GetMethods() | Where-Object { $_.Name -eq 'AsTask' -and $_.GetParameters().Count -eq 1 -and $_.GetParameters()[0].ParameterType.Name -eq 'IAsyncOperationWithProgress`2' } | Select-Object -First 1
$render = $comp.RenderToFileAsync($dstFile, [Windows.Media.Editing.MediaTrimmingPreference]::Precise, $profile)
$task = $asTaskOpProg.MakeGenericMethod([Windows.Media.Transcoding.TranscodeFailureReason], [double]).Invoke($null, @($render))
$task.Wait(-1) | Out-Null
if ($task.Result -ne [Windows.Media.Transcoding.TranscodeFailureReason]::None) { throw "Windows couldn't convert this video: $($task.Result)" }
"Saved $outPath ($([Math]::Round((Get-Item $outPath).Length / 1KB)) KB, ${w}x$h, $([Math]::Round($comp.Duration.TotalSeconds, 2)) s)"

if ($Poster) {
  $posterPath = [IO.Path]::GetFullPath((Resolve-ProjectPath $Poster))
  New-Item -ItemType Directory -Force (Split-Path $posterPath) | Out-Null
  # Grab the frame from the finished H.264 file (grabbing straight from a phone's HEVC file can come out garbled)
  $outClip = Await ([Windows.Media.Editing.MediaClip]::CreateFromFileAsync($dstFile)) ([Windows.Media.Editing.MediaClip])
  $outComp = New-Object Windows.Media.Editing.MediaComposition
  [System.Collections.Generic.ICollection[Windows.Media.Editing.MediaClip]].GetMethod("Add").Invoke($outComp.Clips, @($outClip)) | Out-Null
  $thumb = Await ($outComp.GetThumbnailAsync([TimeSpan]::FromSeconds([Math]::Max(0.02, $PosterAt)), $w, $h, [Windows.Media.Editing.VideoFramePrecision]::NearestFrame)) ([Windows.Graphics.Imaging.ImageStream])
  $netStream = [System.IO.WindowsRuntimeStreamExtensions]::AsStreamForRead($thumb)
  Add-Type -AssemblyName System.Drawing
  $img = [System.Drawing.Image]::FromStream($netStream)
  $codec = [System.Drawing.Imaging.ImageCodecInfo]::GetImageEncoders() | Where-Object { $_.MimeType -eq "image/jpeg" }
  $ep = New-Object System.Drawing.Imaging.EncoderParameters 1
  $ep.Param[0] = New-Object System.Drawing.Imaging.EncoderParameter ([System.Drawing.Imaging.Encoder]::Quality), ([long]82)
  $img.Save($posterPath, $codec, $ep); $img.Dispose(); $netStream.Dispose()
  "Saved poster $posterPath ($([Math]::Round((Get-Item $posterPath).Length / 1KB)) KB)"
}
