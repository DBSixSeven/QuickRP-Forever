# tools/check_locales.ps1
# Verifies all 11 supported locale files define every referenced L.<KEY> / L["KEY"]
# with matching string.format specifiers (%s, %d, %.1f, etc.).
[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$RepoRoot = Split-Path -Parent $PSScriptRoot
$AddonDir = Join-Path $RepoRoot 'QuickRPForever'
$LocalesDir = Join-Path $AddonDir 'Locales'
$EnPath = Join-Path $LocalesDir 'enUS.lua'

if (-not (Test-Path $EnPath)) {
    Write-Host "[FAIL] Missing base locale file: $EnPath" -ForegroundColor Red
    exit 1
}

$keyRegex = '^\s*([A-Z][A-Z0-9_]+)\s*=\s*(.+)$'
# Standard Lua string.format specifiers (excludes RP tokens like %p, %pf, %pl, %pt, %pc, %t, %tf, %tl, %tt, %tc, %tr, %tod)
$specRegex = '%(?:[0-9]+\$)?[-+ #0]*\d*(?:\.\d+)?[diuoxXfFeEgGcsq]'

function Parse-LocaleFile([string]$path) {
    $map = @{}
    $lines = Get-Content -Path $path -Encoding UTF8
    foreach ($line in $lines) {
        if ($line -match $keyRegex) {
            $k = $Matches[1]
            $v = $Matches[2]
            $specs = ([regex]::Matches($v, $specRegex) | ForEach-Object { $_.Value } | Sort-Object) -join ','
            $map[$k] = $specs
        }
    }
    return $map
}

$enMap = Parse-LocaleFile $EnPath
Write-Host "[INFO] Base enUS.lua keys: $($enMap.Count)"

$failures = 0

# 1. Check all other locale files against enUS.lua
$locFiles = Get-ChildItem -Path $LocalesDir -Filter '*.lua' |
    Where-Object { $_.Name -ne 'LocaleCore.lua' -and $_.Name -ne 'enUS.lua' } |
    Sort-Object Name

foreach ($f in $locFiles) {
    $map = Parse-LocaleFile $f.FullName
    $missing = @($enMap.Keys | Where-Object { -not $map.ContainsKey($_) } | Sort-Object)
    $extra = @($map.Keys | Where-Object { -not $enMap.ContainsKey($_) } | Sort-Object)
    $specMismatch = @()

    foreach ($k in $enMap.Keys) {
        if ($map.ContainsKey($k) -and $map[$k] -ne $enMap[$k]) {
            $specMismatch += "$k (en='$($enMap[$k])' vs $($f.BaseName)='$($map[$k])')"
        }
    }

    if ($missing.Count -gt 0 -or $extra.Count -gt 0 -or $specMismatch.Count -gt 0) {
        $failures++
        Write-Host "[FAIL] $($f.Name): missing=$($missing.Count) extra=$($extra.Count) specMismatch=$($specMismatch.Count)" -ForegroundColor Red
        if ($missing.Count -gt 0) { Write-Host "       Missing: $($missing -join ', ')" -ForegroundColor Red }
        if ($extra.Count -gt 0) { Write-Host "       Extra: $($extra -join ', ')" -ForegroundColor Red }
        if ($specMismatch.Count -gt 0) { Write-Host "       SpecMismatch: $($specMismatch -join '; ')" -ForegroundColor Red }
    }
    else {
        Write-Host "[OK] $($f.Name): $($map.Count) keys, format specifiers match" -ForegroundColor Green
    }
}

# 2. Scan runtime Lua files for L.<KEY> and L["KEY"] / L['KEY']
$runtimeFiles = Get-ChildItem -Path $AddonDir -Filter '*.lua' -Recurse |
    Where-Object { $_.FullName -notmatch '[\\/](Libs|Locales)[\\/]' }

$usedKeys = @{}
foreach ($rf in $runtimeFiles) {
    $raw = Get-Content -Path $rf.FullName -Raw -Encoding UTF8
    foreach ($m in [regex]::Matches($raw, '\bL\.([A-Z][A-Z0-9_]+)\b')) {
        $usedKeys[$m.Groups[1].Value] = $true
    }
    foreach ($m in [regex]::Matches($raw, '\bL\[\s*["'']([A-Z][A-Z0-9_]+)["'']\s*\]')) {
        $usedKeys[$m.Groups[1].Value] = $true
    }
}

$undefinedKeys = @($usedKeys.Keys | Where-Object { -not $enMap.ContainsKey($_) } | Sort-Object)
if ($undefinedKeys.Count -gt 0) {
    $failures++
    Write-Host "[FAIL] Undefined locale keys referenced in code: $($undefinedKeys -join ', ')" -ForegroundColor Red
}
else {
    Write-Host "[OK] All $($usedKeys.Count) referenced L.<KEY>/L[...] keys exist in enUS.lua" -ForegroundColor Green
}

if ($failures -gt 0) {
    Write-Host "Locale check FAILED with $failures issue(s)." -ForegroundColor Red
    exit 1
}

Write-Host "Locale check PASSED across $($locFiles.Count + 1) locales." -ForegroundColor Green
exit 0
