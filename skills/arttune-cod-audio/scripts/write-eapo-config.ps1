# Sets the 16ch (Art Tune +) tune preset and headphone EQ in Equalizer APO config.txt.
# Needs admin. Run elevated, e.g.:
#   Start-Process "$env:WINDIR\System32\WindowsPowerShell\v1.0\powershell.exe" -Verb RunAs -Wait -ArgumentList `
#     '-NoProfile -ExecutionPolicy Bypass -File "<this>.ps1" -Tune "ArtTuneDB\library\MW4\V1\MW4_V1_16ch_TheaterClear-UltraLoGun_HRIR-KU100.txt" -Eq "ArtTuneDB\library\MW4\V1\eq\MW4_V1_HyperX_Cloud_II.txt" -Log "<scratchpad>\writeconfig.log"'
# Paths are relative to C:\Program Files\EqualizerAPO\config. Optional -EqSource copies a local EQ file to -Eq first.
param(
    [Parameter(Mandatory)][string]$Tune,
    [Parameter(Mandatory)][string]$Eq,
    [string]$EqSource,
    [string]$Log = "$env:TEMP\arttune-writeconfig.log"
)
$ErrorActionPreference = 'Stop'
Start-Transcript -Path $Log -Force | Out-Null
try {
    $root = 'C:\Program Files\EqualizerAPO\config'
    if ($EqSource) { Copy-Item -LiteralPath $EqSource -Destination (Join-Path $root $Eq) -Force }
    foreach ($rel in $Tune, $Eq) { if (-not (Test-Path -LiteralPath (Join-Path $root $rel) -PathType Leaf)) { throw "Soubor neexistuje: $rel" } }

    $cfg = Join-Path $root 'config.txt'
    Copy-Item $cfg "$cfg.pred-claude.bak" -Force
    $lines = [System.Collections.Generic.List[string]](Get-Content $cfg)
    $in16 = $false; $n = 0
    for ($i = 0; $i -lt $lines.Count; $i++) {
        if ($lines[$i] -like 'Device: Art Tune + *') { $in16 = $true; continue }
        if (-not $in16) { continue }
        if ($lines[$i] -like 'Device:*') { break }
        # 1st library include = tune, 2nd = EQ; boost.txt is left alone
        if ($lines[$i] -match '^Include:\s*ArtTuneDB\\library\\') {
            $n++
            if ($n -eq 1) { $lines[$i] = "Include: $Tune" }
            elseif ($n -eq 2) { $lines[$i] = "Include: $Eq"; break }
        }
    }
    if ($n -lt 2) { throw "V sekci Art Tune + jsem nenašel dva řádky 'Include: ArtTuneDB\library\...' (nalezeno $n)." }
    Set-Content -Path $cfg -Value $lines -Encoding UTF8
    'RESULT=OK'
} catch { "RESULT=FAIL $_" }
Stop-Transcript | Out-Null
