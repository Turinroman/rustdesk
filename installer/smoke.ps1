param([string]$Arch)
$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot
$installer = Join-Path $root 'out\TrackDesk-setup.exe'
$source = Join-Path $root "payload\$Arch"
$log = Join-Path $env:RUNNER_TEMP "setup-$Arch.log"
$process = Start-Process $installer -ArgumentList "/LOG=`"$log`"" -PassThru
$child = $null
try {
    for ($i=0; $i -lt 100; $i++) {
        Start-Sleep -Milliseconds 500
        if ($process.HasExited) { throw "Setup exited before opening wizard: $($process.ExitCode)" }
        $candidate = Get-CimInstance Win32_Process -Filter "Name='TrackDesk.exe'" |
            Where-Object { $_.CommandLine -match '\s--install(\s|$)' -and $_.ExecutablePath -like '*\TrackDesk\TrackDesk.exe' } |
            Select-Object -First 1
        if (!$candidate) { continue }
        $child = Get-Process -Id $candidate.ProcessId -ErrorAction SilentlyContinue
        if ($child -and $child.MainWindowHandle -ne 0) { break }
    }
    if (!$child -or $child.MainWindowHandle -eq 0) { throw 'No interactive setup window' }
    $actual = Split-Path $candidate.ExecutablePath
    Write-Host "Native $Arch installer UI: $($child.MainWindowTitle)"
    $files = @(Get-ChildItem $source -File -Recurse)
    foreach ($f in $files) {
        $rel = [IO.Path]::GetRelativePath($source,$f.FullName)
        if ((Get-FileHash $f.FullName).Hash -ne (Get-FileHash (Join-Path $actual $rel)).Hash) { throw "Mismatch $rel" }
    }
    if ((Test-Path "$actual\sciter.dll") -ne ($Arch -eq 'x86')) { throw 'Mixed architectures' }
    if ((Test-Path "$actual\trackdesk_core.dll") -ne ($Arch -eq 'x64')) { throw 'Missing or mixed core' }
    Write-Host "Verified $($files.Count) files for $Arch"
    [void]$child.CloseMainWindow()
    if (!$child.WaitForExit(15000)) { throw 'Closing native installer timed out' }
    if (!$process.WaitForExit(30000) -or $process.ExitCode -ne 0) { throw 'Setup did not exit cleanly' }
    if (Test-Path "$actual\TrackDesk.exe") { throw 'Temporary application left behind' }
} catch {
    if (Test-Path $log) { Get-Content $log -Tail 16 }
    throw
} finally {
    if ($child -and !$child.HasExited) { $child.Kill() }
    if (!$process.HasExited) { $process.Kill() }
}
