# Servidor local do Alpha Sistema (somente neste computador)
$ErrorActionPreference = 'Stop'
$raiz = [IO.Path]::GetFullPath($PSScriptRoot).TrimEnd('\') + '\'
$url = 'http://localhost:8080/'
$tipos = @{ '.html'='text/html; charset=utf-8'; '.js'='text/javascript; charset=utf-8'; '.css'='text/css; charset=utf-8'
  '.json'='application/json; charset=utf-8'; '.svg'='image/svg+xml'; '.png'='image/png'; '.ico'='image/x-icon'; '.xml'='application/xml'
  '.webp'='image/webp'; '.jpg'='image/jpeg'; '.jpeg'='image/jpeg'; '.gif'='image/gif'; '.woff2'='font/woff2'
  '.mp4'='video/mp4'; '.webm'='video/webm' }

$servidor = New-Object Net.HttpListener
$servidor.Prefixes.Add($url)
try { $servidor.Start() } catch {
  Write-Host "Nao foi possivel abrir a porta 8080: $_"
  Read-Host 'Pressione Enter para sair'
  exit 1
}
Write-Host "Alpha Sistema rodando em $url"
Write-Host 'Feche esta janela para parar.'
Start-Process $url

while ($servidor.IsListening) {
  $ctx = $servidor.GetContext()
  try {
    $rel = [Uri]::UnescapeDataString($ctx.Request.Url.AbsolutePath).TrimStart('/')
    if ($rel -eq '') { $rel = 'index.html' }
    $arq = [IO.Path]::GetFullPath((Join-Path $raiz $rel))
    $ext = [IO.Path]::GetExtension($arq).ToLower()
    # so entrega arquivos do site, dentro desta pasta
    if ($arq.StartsWith($raiz, [StringComparison]::OrdinalIgnoreCase) -and $tipos.ContainsKey($ext) -and (Test-Path -LiteralPath $arq -PathType Leaf)) {
      $bytes = [IO.File]::ReadAllBytes($arq)
      $ctx.Response.ContentType = $tipos[$ext]
      $ctx.Response.Headers.Add('Cache-Control', 'no-store')
      $ctx.Response.ContentLength64 = $bytes.Length
      $ctx.Response.OutputStream.Write($bytes, 0, $bytes.Length)
    } else {
      $ctx.Response.StatusCode = 404
    }
  } catch { } finally {
    try { $ctx.Response.Close() } catch { }
  }
}
