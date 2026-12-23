param([ValidateSet('clean','upgrade')][string]$Scenario)
$ErrorActionPreference = 'Stop'
if ($env:GITHUB_ACTIONS -ne 'true' -or $env:RUNNER_ENVIRONMENT -ne 'github-hosted') { throw 'Disposable CI VM required' }
$dir = "$env:ProgramFiles\TrackDesk"
$exe = "$dir\TrackDesk.exe"
$key = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\TrackDesk'
if ((Test-Path $dir) -or (Test-Path $key) -or (Get-Service TrackDesk -ErrorAction Ignore)) { throw 'Not a clean environment' }
$setup = "$PWD\setup\TrackDesk-setup.exe"
if ((Get-FileHash $setup).Hash -ne '7b6797ce11d1335ee305c3c53090a10e8c015009f9de128e5351cc465c727a10') { throw 'Wrong setup' }
function Isolate($path) {
    foreach ($direction in 'Inbound','Outbound') {
        New-NetFirewallRule -DisplayName "QA isolation $direction $path" -Direction $direction -Program $path -Action Block -Profile Any | Out-Null
    }
}
if (Get-NetFirewallProfile | Where-Object Enabled -ne True) { throw 'Firewall not enabled' }
Isolate $exe
Isolate "$PWD\previous\TrackDesk.exe"
Isolate "$PWD\candidate\TrackDesk.exe"
function CheckFiles($from,$to) {
    $files = @(Get-ChildItem $from -File -Recurse)
    if ($files.Count -ne 93) { throw 'Unexpected payload' }
    foreach ($f in $files) {
        $rel = [IO.Path]::GetRelativePath($from, $f.FullName)
        if ((Get-FileHash $f.FullName).Hash -ne (Get-FileHash (Join-Path $to $rel)).Hash) { throw "Mismatch $rel" }
    }
    Write-Host "Verified $($files.Count) files at $to"
}
function InstallPackage($source,$version) {
    $p = Start-Process "$source\TrackDesk.exe" -ArgumentList '--silent-install' -PassThru
    if (!$p.WaitForExit(120000) -or $p.ExitCode -ne 0) { throw "Install failed $version exit $($p.ExitCode)" }
    for ($i=0; $i -lt 45; $i++) {
        $reg = Get-ItemProperty $key -ErrorAction Ignore
        $svc = Get-Service TrackDesk -ErrorAction Ignore
        if ($reg.DisplayVersion -eq $version -and $svc.Status -eq 'Running') { break }
        Start-Sleep 1
    }
    Write-Host "Installed $($reg.DisplayVersion) service $($svc.Status)"
    if ($reg.DisplayVersion -ne $version -or $svc.Status -ne 'Running' -or $reg.UninstallString -notmatch 'TrackDesk.exe') { throw 'Registration or service failed' }
    CheckFiles $source $dir
    $links = @(Get-ChildItem "$env:ProgramData\Microsoft\Windows\Start Menu\Programs", "$env:PUBLIC\Desktop", ([Environment]::GetFolderPath('Desktop')) -Filter TrackDesk.lnk -Recurse -ErrorAction Ignore)
    $ws = New-Object -ComObject WScript.Shell
    foreach ($l in $links) {
        if ($ws.CreateShortcut($l.FullName).TargetPath -ne $exe) { throw 'Invalid shortcut target' }
        Write-Host "Shortcut OK $($l.FullName)"
    }
    if ($links.Count -lt 2) { throw 'Missing shortcuts' }
    $p = Start-Process $exe -ArgumentList '--version' -PassThru
    if (!$p.WaitForExit(20000) -or $p.ExitCode -ne 0) { throw 'Installed binary failed' }
    Write-Host "PASS $version installed"
}
try {
    if ($Scenario -eq 'upgrade') { InstallPackage "$PWD\previous" '1.5.3' }
    $launcher = Start-Process $setup -ArgumentList '/VERYSILENT','/NORESTART' -PassThru
    for ($i=0; $i -lt 60; $i++) {
        Start-Sleep -Milliseconds 500
        $child = Get-CimInstance Win32_Process -Filter "Name='TrackDesk.exe'" | Where-Object { $_.CommandLine -match '\s--install(\s|$)' -and $_.ExecutablePath -like "$env:TEMP\*\TrackDesk\TrackDesk.exe" } | Select-Object -First 1
        if ($child) {
            $ui = Get-Process -Id $child.ProcessId
            if ($ui.MainWindowHandle -ne 0) { break }
        }
    }
    if (!$ui -or !$ui.MainWindowHandle) { throw 'Native wizard not found' }
    $payload = Split-Path $child.ExecutablePath
    CheckFiles "$PWD\expected" $payload
    Copy-Item $payload "$PWD\candidate" -Recurse
    [void]$ui.CloseMainWindow()
    if (!$launcher.WaitForExit(30000) -or $launcher.ExitCode -ne 0) { throw 'Launcher cleanup failed' }
    InstallPackage "$PWD\candidate" '1.5.4'
    Write-Host "PASS $Scenario on Windows x64"
} finally {
    Stop-Service TrackDesk -ErrorAction SilentlyContinue
}
