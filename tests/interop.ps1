# FLV interop with ffmpeg: ffmpeg muxes H.264 (libopenh264, B-frame free) + AAC, tigr_flv
# demuxes and remuxes it, ffmpeg must decode identical frames from both files.
#   powershell -File tests\interop.ps1 -Ffmpeg PATH [-TigrFs DIR]
param(
    [string]$Ffmpeg = $(if ($env:FFMPEG) { $env:FFMPEG } else { 'ffmpeg' }),
    [string]$Daomai = 'daomai',
    [string]$TigrFs = '',
    [string]$TigrWin32 = ''
)
$ErrorActionPreference = 'Continue'
$root = Split-Path -Parent $PSScriptRoot
if (-not $TigrFs) { $TigrFs = Join-Path (Split-Path -Parent $root) 'tigr_fs' }
if (-not $TigrWin32) { $TigrWin32 = Join-Path (Split-Path -Parent $root) 'tigr_win32' }
$work = Join-Path $root 'work\interop'
New-Item -ItemType Directory -Force $work | Out-Null
& $Daomai build "$root\tests\flv_remux.tg" --path $root --path $TigrFs --path $TigrWin32 -o "$work\flv_remux.exe"
if ($LASTEXITCODE -ne 0) { exit 1 }
$fail = 0
foreach ($case in @(@('av', 48000, 2), @('mono', 44100, 1))) {
    $name, $rate, $ch = $case
    $src = "$work\$name.flv"; $out = "$work\$name.remux.flv"
    & $Ffmpeg -hide_banner -loglevel error -y -f lavfi -i testsrc2=size=320x240:rate=30 -f lavfi -i "sine=frequency=440:sample_rate=$rate" `
        -t 3 -c:v libopenh264 -g 30 -b:v 800k -c:a aac -ar $rate -ac $ch $src
    & "$work\flv_remux.exe" $src $out
    if ($LASTEXITCODE -ne 0) { $fail++; continue }
    $a = (& $Ffmpeg -hide_banner -loglevel error -i $src -f framemd5 -) | Where-Object { $_ -notmatch '^#' }
    $b = (& $Ffmpeg -hide_banner -loglevel error -i $out -f framemd5 -) | Where-Object { $_ -notmatch '^#' }
    if ($a.Count -gt 100 -and ($a -join "`n") -eq ($b -join "`n")) { Write-Host "OK   $name ($($a.Count) identical decoded frames)" }
    else { Write-Host "FAIL $name ($($a.Count) vs $($b.Count))"; $fail++ }
}
if ($fail -gt 0) { exit 1 }
