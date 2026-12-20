param([string]$Folder = "v2", [int]$Port = 5502)
# Tiny local preview server (no Node/Python needed). Serves one folder at http://localhost:<Port>/
$root = (Join-Path $PSScriptRoot "..\$Folder" | Resolve-Path).Path
$listener = [System.Net.HttpListener]::new()
$listener.Prefixes.Add("http://localhost:$Port/")
$listener.Start()
Write-Host "Serving $root at http://localhost:$Port/"
$types = @{ ".html"="text/html; charset=utf-8"; ".css"="text/css"; ".js"="application/javascript"; ".json"="application/json"; ".svg"="image/svg+xml"; ".png"="image/png"; ".jpg"="image/jpeg"; ".jpeg"="image/jpeg"; ".webp"="image/webp"; ".ico"="image/x-icon"; ".mp4"="video/mp4"; ".webm"="video/webm" }
while ($listener.IsListening) {
  $ctx = $listener.GetContext()
  try {
    $req = $ctx.Request; $res = $ctx.Response
    # Forms only work on the real host; say so instead of pretending a form was received
    if ($req.HttpMethod -notin "GET", "HEAD") { $res.StatusCode = 405; continue }
    $path = [Uri]::UnescapeDataString($req.Url.AbsolutePath.TrimStart("/"))
    if ($path -eq "" -or $path.EndsWith("/")) { $path += "index.html" }
    $file = [IO.Path]::GetFullPath((Join-Path $root $path))
    if (-not $file.StartsWith($root, [StringComparison]::OrdinalIgnoreCase) -or -not (Test-Path -LiteralPath $file -PathType Leaf)) {
      $res.StatusCode = 404
    } else {
      $ext = [IO.Path]::GetExtension($file).ToLower()
      $res.ContentType = $(if ($types[$ext]) { $types[$ext] } else { "application/octet-stream" })
      $res.AddHeader("Cache-Control", "no-store")
      $res.AddHeader("Accept-Ranges", "bytes")
      $bytes = [IO.File]::ReadAllBytes($file)
      $start = 0; $end = $bytes.Length - 1
      # Byte ranges, so videos can seek and loop properly
      if ($req.Headers["Range"] -match '^bytes=(\d*)-(\d*)$') {
        if ($Matches[1] -ne "") { $start = [int64]$Matches[1] }
        if ($Matches[2] -ne "") { $end = [Math]::Min([int64]$Matches[2], $bytes.Length - 1) }
        elseif ($Matches[1] -eq "") { $start = 0 }
        $res.StatusCode = 206
        $res.AddHeader("Content-Range", "bytes $start-$end/$($bytes.Length)")
      }
      $len = $end - $start + 1
      $res.ContentLength64 = $len
      $res.OutputStream.Write($bytes, [int]$start, [int]$len)
    }
  } catch {
    # The browser often drops a connection mid-download (e.g. video seeking); keep serving
  } finally {
    try { $ctx.Response.Close() } catch {}
  }
}
