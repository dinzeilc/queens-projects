$ErrorActionPreference = 'Stop'
$source = Split-Path -Parent $MyInvocation.MyCommand.Path
$installDir = Join-Path $env:LOCALAPPDATA 'Programs\PlusMinus'
$startMenuDir = Join-Path $env:APPDATA 'Microsoft\Windows\Start Menu\Programs'
$desktopPath = [Environment]::GetFolderPath('Desktop')

New-Item -ItemType Directory -Path $installDir -Force | Out-Null
New-Item -ItemType Directory -Path $startMenuDir -Force | Out-Null
foreach ($name in @('VERSION', 'index.html', 'manifest.webmanifest', 'service-worker.js', 'app-server.ps1', 'Uninstall-PlusMinus.ps1', 'plus-minus.ico', 'plus-minus-192.png', 'plus-minus-512.png')) {
    Copy-Item -LiteralPath (Join-Path $source $name) -Destination (Join-Path $installDir $name) -Force
}

$shell = New-Object -ComObject WScript.Shell
$target = Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe'
$args = '-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File "' + (Join-Path $installDir 'app-server.ps1') + '" -AppRoot "' + $installDir + '"'
foreach ($shortcutPath in @((Join-Path $desktopPath 'Plus Minus.lnk'), (Join-Path $startMenuDir 'Plus Minus.lnk'))) {
    $shortcut = $shell.CreateShortcut($shortcutPath)
    $shortcut.TargetPath = $target
    $shortcut.Arguments = $args
    $shortcut.WorkingDirectory = $installDir
    $shortcut.IconLocation = (Join-Path $installDir 'plus-minus.ico')
    $shortcut.Description = 'Quick mental math practice'
    $shortcut.Save()
}
$uninstaller = $shell.CreateShortcut((Join-Path $startMenuDir 'Uninstall Plus Minus.lnk'))
$uninstaller.TargetPath = $target
$uninstaller.Arguments = '-NoProfile -ExecutionPolicy Bypass -File "' + (Join-Path $installDir 'Uninstall-PlusMinus.ps1') + '"'
$uninstaller.WorkingDirectory = $installDir
$uninstaller.Description = 'Remove Plus Minus from this computer'
$uninstaller.Save()
Write-Host 'Plus Minus is installed. Open it from the desktop or Start menu.'
