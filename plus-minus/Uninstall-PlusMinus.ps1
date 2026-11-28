$installDir = Join-Path $env:LOCALAPPDATA 'Programs\PlusMinus'
$startMenuShortcut = Join-Path $env:APPDATA 'Microsoft\Windows\Start Menu\Programs\Plus Minus.lnk'
$uninstallerShortcut = Join-Path $env:APPDATA 'Microsoft\Windows\Start Menu\Programs\Uninstall Plus Minus.lnk'
$desktopShortcut = Join-Path ([Environment]::GetFolderPath('Desktop')) 'Plus Minus.lnk'
try {
    $client = [Net.Sockets.TcpClient]::new()
    $client.Connect('127.0.0.1', 49731)
    $request = [Text.Encoding]::ASCII.GetBytes("DELETE /__shutdown__ HTTP/1.1`r`nHost: 127.0.0.1`r`nContent-Length: 0`r`nConnection: close`r`n`r`n")
    $client.GetStream().Write($request, 0, $request.Length)
    $client.Close()
    Start-Sleep -Milliseconds 300
} catch { }
Remove-Item -LiteralPath $startMenuShortcut, $uninstallerShortcut, $desktopShortcut -Force -ErrorAction SilentlyContinue
Remove-Item -LiteralPath $installDir -Recurse -Force -ErrorAction SilentlyContinue
Write-Host 'Plus Minus has been removed.'
