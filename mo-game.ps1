# Opens the game at http://localhost:8765 so the browser remembers the microphone permission.
# Only serves files that sit directly in this folder. Close this window to stop.
param([switch]$NoBrowser)
$port = 8765
$root = $PSScriptRoot
$types = @{ '.html'='text/html; charset=utf-8'; '.js'='text/javascript'; '.css'='text/css'; '.png'='image/png'; '.ttf'='font/ttf' }
$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add("http://localhost:$port/")
try { $listener.Start() } catch {
  # already running (e.g. opened twice): just open the browser
  if (-not $NoBrowser) { Start-Process "http://localhost:$port/" }
  exit
}
if (-not $NoBrowser) { Start-Process "http://localhost:$port/" }
Write-Host "May game is running at http://localhost:$port/  -  close this window to stop."
while ($listener.IsListening) {
  $ctx = $listener.GetContext()
  $name = [System.IO.Path]::GetFileName([System.Uri]::UnescapeDataString($ctx.Request.Url.AbsolutePath))
  if (-not $name) { $name = 'index.html' }
  $file = Join-Path $root $name
  $ext = [System.IO.Path]::GetExtension($name).ToLower()
  if ((Test-Path -LiteralPath $file -PathType Leaf) -and $types.ContainsKey($ext)) {
    $bytes = [System.IO.File]::ReadAllBytes($file)
    $ctx.Response.ContentType = $types[$ext]
    $ctx.Response.ContentLength64 = $bytes.Length
    $ctx.Response.OutputStream.Write($bytes, 0, $bytes.Length)
  } else {
    $ctx.Response.StatusCode = 404
  }
  $ctx.Response.Close()
}
