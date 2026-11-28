param([Parameter(Mandatory=$true)][string]$AppRoot, [switch]$ServerOnly)
$ErrorActionPreference = 'Stop'
$port = 49731
$url = "http://127.0.0.1:$port/"
$scriptPath = $MyInvocation.MyCommand.Path
if ($ServerOnly) {
    $listener = [Net.Sockets.TcpListener]::new([Net.IPAddress]::Loopback, $port)
    $listener.Start()
    $root = [IO.Path]::GetFullPath($AppRoot).TrimEnd('\') + '\'
    while ($true) {
        $connection = $listener.AcceptTcpClient()
        $reader = $null
        try {
            $stream = $connection.GetStream()
            $reader = [IO.StreamReader]::new($stream, [Text.Encoding]::ASCII, $false, 1024, $true)
            $requestLine = $reader.ReadLine()
            while (($header = $reader.ReadLine()) -ne $null -and $header -ne '') { }
            $requestParts = $requestLine -split ' '
            $path = if ($requestParts.Length -gt 1) { ($requestParts[1] -split '\?', 2)[0] } else { '/' }
            if ($requestParts[0] -eq 'DELETE' -and $path -eq '/__shutdown__') {
                $body = [Text.Encoding]::UTF8.GetBytes('Stopped')
                $headers = [Text.Encoding]::ASCII.GetBytes("HTTP/1.1 200 OK`r`nContent-Length: $($body.Length)`r`nConnection: close`r`n`r`n")
                $stream.Write($headers, 0, $headers.Length)
                $stream.Write($body, 0, $body.Length)
                $stream.Flush()
                break
            }
            $relative = [Uri]::UnescapeDataString($path.TrimStart('/'))
            if ([string]::IsNullOrWhiteSpace($relative)) { $relative = 'index.html' }
            $file = [IO.Path]::GetFullPath((Join-Path $root $relative))
            if (-not $file.StartsWith($root, [StringComparison]::OrdinalIgnoreCase) -or -not (Test-Path -LiteralPath $file -PathType Leaf)) {
                $status = '404 Not Found'
                $contentType = 'text/plain; charset=utf-8'
                $bytes = [Text.Encoding]::UTF8.GetBytes('Not found')
            } else {
                $status = '200 OK'
                $contentType = switch ([IO.Path]::GetExtension($file).ToLowerInvariant()) {
                    '.html' { 'text/html; charset=utf-8' }
                    '.webmanifest' { 'application/manifest+json' }
                    '.js' { 'text/javascript; charset=utf-8' }
                    '.png' { 'image/png' }
                    default { 'application/octet-stream' }
                }
                $bytes = [IO.File]::ReadAllBytes($file)
            }
            $headers = [Text.Encoding]::ASCII.GetBytes("HTTP/1.1 $status`r`nContent-Type: $contentType`r`nContent-Length: $($bytes.Length)`r`nCache-Control: no-cache`r`nConnection: close`r`n`r`n")
            $stream.Write($headers, 0, $headers.Length)
            $stream.Write($bytes, 0, $bytes.Length)
            $stream.Flush()
        } catch {
        } finally {
            if ($reader) { $reader.Dispose() }
            $connection.Close()
        }
    }
    $listener.Stop()
    exit
}

$client = New-Object Net.Sockets.TcpClient
try {
    $task = $client.ConnectAsync('127.0.0.1', $port)
    if (-not $task.Wait(250)) {
        $serverArgs = '-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File "' + $scriptPath + '" -AppRoot "' + $AppRoot + '" -ServerOnly'
        Start-Process -FilePath (Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe') -ArgumentList $serverArgs -WindowStyle Hidden
        for ($i = 0; $i -lt 40; $i++) {
            Start-Sleep -Milliseconds 100
            try {
                $client = New-Object Net.Sockets.TcpClient
                $task = $client.ConnectAsync('127.0.0.1', $port)
                if ($task.Wait(100)) { break }
                $client.Close()
            } catch { }
        }
    }
} finally { $client.Close() }

$edgePaths = @(
    (Join-Path $env:ProgramFiles 'Microsoft\Edge\Application\msedge.exe'),
    (Join-Path ${env:ProgramFiles(x86)} 'Microsoft\Edge\Application\msedge.exe'),
    (Join-Path $env:LOCALAPPDATA 'Microsoft\Edge\Application\msedge.exe')
)
$edge = $edgePaths | Where-Object { $_ -and (Test-Path -LiteralPath $_) } | Select-Object -First 1
if (-not $edge) {
    Write-Error 'Microsoft Edge was not found. Install Edge, then open Plus Minus again.'
    exit 1
}
Start-Process -FilePath $edge -ArgumentList @('--app=' + $url)
