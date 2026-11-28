# Read-only overview of the ArtIsWar audio stack. Safe to run anytime, no admin needed.
$ErrorActionPreference = 'SilentlyContinue'
$eapoClsid = 'EC1CC9CE-FAED-4822-828A-82A81A6F018F'
$root = 'C:\Program Files\EqualizerAPO\config'

function Format-WaveFormat($b) {
    if (-not $b -or $b.Length -lt 24) { return '-' }
    $o = 8
    $ch = [BitConverter]::ToUInt16($b, $o + 2)
    $sr = [BitConverter]::ToUInt32($b, $o + 4)
    $bits = if ($b.Length -ge $o + 20) { [BitConverter]::ToUInt16($b, $o + 18) } else { [BitConverter]::ToUInt16($b, $o + 14) }
    "${ch}ch ${bits}bit ${sr}Hz"
}

"=== Boot: $((Get-CimInstance Win32_OperatingSystem).LastBootUpTime)"
"=== Installed"
"  Equalizer APO : $(Test-Path 'C:\Program Files\EqualizerAPO\EqualizerAPO.dll')"
"  Voicemeeter   : $(Test-Path 'C:\Program Files (x86)\VB\Voicemeeter\voicemeeter_x64.exe')  running=$([bool](Get-Process voicemeeter* ))"
"  Sonar (GG)    : running=$([bool](Get-Process SteelSeriesSonar* ))"

"=== Endpoints (state 1=active; PnP Unknown=disabled)"
$pnp = @{}; Get-PnpDevice -Class AudioEndpoint | ForEach-Object { $pnp[$_.FriendlyName] = $_.Status }
foreach ($k in 'Render', 'Capture') {
    Get-ChildItem "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\MMDevices\Audio\$k" | ForEach-Object {
        $st = (Get-ItemProperty $_.PSPath).DeviceState -band 0xF
        if ($st -notin 1, 2) { return }
        $p = Get-ItemProperty "$($_.PSPath)\Properties"
        $n = $p.'{a45c254e-df1c-4efd-8020-67d146a850e0},2'
        $dev = $p.'{b3f8fa53-0004-438e-9003-51a46e139bfc},6'
        # show Art Tune devices + every real device; skip Voicemeeter/Sonar/NVIDIA virtual clutter
        if ($n -notmatch 'Art Tune|Normal Audio' -and "$n $dev" -match 'Voicemeeter|Sonar|Virtual Mix|NVIDIA Virtual') { return }
        $fx = Get-ItemProperty "$($_.PSPath)\FxProperties"
        $eapo = if ($fx -and ($fx.PSObject.Properties | Where-Object { "$($_.Value)" -match $eapoClsid })) { 'yes' } else { '-' }
        $ps = $pnp["$n ($dev)"]
        "  {0,-7} {1,-26} {2,-32} {3,-18} EAPO={4} PnP={5}" -f $k, $n, $dev, (Format-WaveFormat $p.'{f19f064d-082c-4e27-bc73-6882a1bb8e4c},0'), $eapo, $ps
    }
}

"=== Library"
if (Test-Path "$root\ArtTuneDB\library\version.txt") { "  version: $(Get-Content "$root\ArtTuneDB\library\version.txt" -TotalCount 1)" }
Get-ChildItem "$root\ArtTuneDB\library" -Directory | Where-Object Name -notin 'jsfx', 'vst', 'measurements' | ForEach-Object {
    "  $($_.Name): " + ((Get-ChildItem $_.FullName -Directory | Select-Object -ExpandProperty Name) -join ', ')
}

"=== config.txt (16ch section) + include check"
if (Test-Path "$root\config.txt") {
    $in16 = $false
    foreach ($l in Get-Content "$root\config.txt") {
        if ($l -like 'Device: Art Tune + *') { $in16 = $true }
        if (-not $in16) { continue }
        $mark = ''
        if ($l -match '^Include:\s*(.+)$') { $mark = if (Test-Path -LiteralPath (Join-Path $root $Matches[1].Trim()) -PathType Leaf) { '   [OK]' } else { '   [CHYBI SOUBOR]' } }
        "  $l$mark"
    }
    if (Test-Path "$root\ArtTuneDB\boost.txt") { "  boost.txt: " + ((Get-Content "$root\ArtTuneDB\boost.txt" | Where-Object { $_ -match '^Preamp' }) -join ' ') }
} else { '  config.txt neexistuje' }
