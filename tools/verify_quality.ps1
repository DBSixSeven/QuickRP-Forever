# tools/verify_quality.ps1
# Static quality & compatibility verification for QuickRPForever
[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$RepoRoot = Split-Path -Parent $PSScriptRoot
$AddonDir = Join-Path $RepoRoot 'QuickRPForever'
$TocPath = Join-Path $AddonDir 'QuickRPForever.toc'

$Failures = New-Object System.Collections.Generic.List[string]
$Warnings = New-Object System.Collections.Generic.List[string]

function Add-Failure([string]$msg) {
    $Failures.Add($msg)
    Write-Host "[FAIL] $msg" -ForegroundColor Red
}

function Add-Warning([string]$msg) {
    $Warnings.Add($msg)
    Write-Host "[WARN] $msg" -ForegroundColor Yellow
}

if (-not (Test-Path $TocPath)) {
    Write-Host "[FAIL] Missing TOC file: $TocPath" -ForegroundColor Red
    exit 1
}

$tocLines = Get-Content -Path $TocPath -Encoding UTF8

# 1. Version & Interface metadata
$tocVersion = $null
$tocInterface = $null
foreach ($line in $tocLines) {
    if ($line -match '^##\s*Version:\s*(.+)$') {
        $tocVersion = $Matches[1].Trim()
    }
    elseif ($line -match '^##\s*Interface:\s*(.+)$') {
        $tocInterface = $Matches[1].Trim()
    }
}

if (-not $tocVersion -or $tocVersion -notmatch '^\d+\.\d+\.\d+$') {
    Add-Failure "TOC '## Version:' missing or not in MAJOR.MINOR.PATCH format (found: '$tocVersion')"
}
else {
    Write-Host "[OK] TOC Version: $tocVersion" -ForegroundColor Green
}

if (-not $tocInterface) {
    Add-Failure "TOC '## Interface:' is missing"
}
else {
    Write-Host "[OK] TOC Interface: $tocInterface" -ForegroundColor Green
}

# 2. Verify every file listed in TOC exists & collect runtime Lua files
$missingFiles = 0
$tocLuaFiles = New-Object System.Collections.Generic.List[string]
foreach ($line in $tocLines) {
    $trimmed = $line.Trim()
    if (-not $trimmed -or $trimmed.StartsWith('#')) { continue }
    $fullPath = Join-Path $AddonDir $trimmed
    if (-not (Test-Path $fullPath)) {
        Add-Failure "TOC entry missing on disk: $trimmed"
        $missingFiles++
    }
    elseif ($trimmed -match '\.lua$' -and $trimmed -notmatch '^Libs[\\/]') {
        $tocLuaFiles.Add($fullPath)
    }
}
if ($missingFiles -eq 0) {
    Write-Host "[OK] All TOC file entries exist ($($tocLuaFiles.Count) non-Lib Lua files)" -ForegroundColor Green
}

# 3. Lua block balance, version constant sync, deprecated templates & unsafe globals
function Get-LuaBalance([string]$text) {
    # Strip long comments --[[ ... ]], line comments --..., long strings [[...]], and quoted strings
    $pattern = '(?s)--\[=*\[.*?\]=*\]|--[^\r\n]*|\[=*\[.*?\]=*\]|"(?:\\.|[^"\\])*"|''(?:\\.|[^''\\])*'''
    $stripped = [regex]::Replace($text, $pattern, {
        param($m)
        $val = $m.Value
        return [regex]::Replace($val, '[^\r\n]', ' ')
    })

    $openerMatches = [regex]::Matches($stripped, '\b(function|if|for|while|repeat|do)\b')
    $openCount = 0
    $endCount = ([regex]::Matches($stripped, '\bend\b')).Count
    $untilCount = ([regex]::Matches($stripped, '\buntil\b')).Count

    foreach ($m in $openerMatches) {
        # 'do' immediately following 'for' or 'while' shares its single 'end'
        $openCount++
    }
    # Subtract paired for/while ... do so we count each block once:
    # A better approximation: count 'function', 'if', 'do', 'repeat' only.
    $fnCount = ([regex]::Matches($stripped, '\bfunction\b')).Count
    $ifCount = ([regex]::Matches($stripped, '\bif\b')).Count
    $doCount = ([regex]::Matches($stripped, '\bdo\b')).Count
    $repeatCount = ([regex]::Matches($stripped, '\brepeat\b')).Count

    $expectedEnds = $fnCount + $ifCount + $doCount
    return [pscustomobject]@{
        EndDelta   = $expectedEnds - $endCount
        UntilDelta = $repeatCount - $untilCount
    }
}

$unsafePatterns = @(
    @{ Name = 'InterfaceOptionsCheckButtonTemplate'; Regex = 'InterfaceOptionsCheckButtonTemplate'; Level = 'FAIL' },
    @{ Name = 'InterfaceOptions_*'; Regex = '\bInterfaceOptions_[A-Za-z0-9_]+\b'; Level = 'FAIL' },
    @{ Name = 'SetMinResize/SetMaxResize'; Regex = '\bSet(Min|Max)Resize\b'; Level = 'FAIL' },
    @{ Name = 'bare IsAddOnLoaded'; Regex = '(?<!C_AddOns\.)\bIsAddOnLoaded\b'; Level = 'FAIL' },
    @{ Name = 'bare GuildRoster'; Regex = '(?<!C_GuildInfo\.)\bGuildRoster\b'; Level = 'FAIL' },
    @{ Name = 'bare SendChatMessage call'; Regex = '(?<!C_ChatInfo\.)\bSendChatMessage\s*\('; Level = 'FAIL' },
    @{ Name = 'Blizzard frame direct custom field write (GameTooltip/ChatFrame/UIParent)'; Regex = '\b(GameTooltip|DEFAULT_CHAT_FRAME|UIParent|WorldFrame)\.[A-Za-z_][A-Za-z0-9_]*\s*='; Level = 'FAIL' }
)

$balanceIssues = 0
$apiIssues = 0
$versionConstantsFound = 0

foreach ($file in $tocLuaFiles) {
    $rel = $file.Substring($AddonDir.Length + 1)
    $raw = Get-Content -Path $file -Raw -Encoding UTF8
    $bal = Get-LuaBalance $raw
    if ($bal.EndDelta -ne 0 -or $bal.UntilDelta -ne 0) {
        Add-Failure "Lua block imbalance in ${rel}: endDelta=$($bal.EndDelta), untilDelta=$($bal.UntilDelta)"
        $balanceIssues++
    }

    $lines = $raw -split '\r?\n'
    for ($i = 0; $i -lt $lines.Count; $i++) {
        $line = $lines[$i]
        $trimmed = $line.Trim()
        if ($trimmed.StartsWith('--')) { continue }

        # Version constant check if present
        if ($line -match '^\s*(?:local\s+|NS\.)?VERSION\s*=\s*"([^"]+)"') {
            $versionConstantsFound++
            if ($tocVersion -and $Matches[1] -ne $tocVersion) {
                Add-Failure "Version mismatch in ${rel}:$($i + 1): found '$($Matches[1])', TOC has '$tocVersion'"
            }
        }

        foreach ($p in $unsafePatterns) {
            $checkLine = [regex]::Replace($line, '"(?:\\.|[^"\\])*"|''(?:\\.|[^''\\])*''', '')
            if ($checkLine -match $p.Regex) {
                # Ignore guarded fallback assignments like: local sendChat = (C_ChatInfo and C_ChatInfo.SendChatMessage) or SendChatMessage
                if ($p.Name -eq 'bare SendChatMessage call' -and $line -match 'pcall\s*\(\s*SendChatMessage') {
                    continue
                }
                if ($p.Level -eq 'FAIL') {
                    Add-Failure "[$($p.Name)] ${rel}:$($i + 1): $trimmed"
                    $apiIssues++
                }
                else {
                    Add-Warning "[$($p.Name)] ${rel}:$($i + 1): $trimmed"
                }
            }
        }
    }
}

if ($balanceIssues -eq 0) {
    Write-Host "[OK] Lua block balance clean across $($tocLuaFiles.Count) files" -ForegroundColor Green
}
if ($apiIssues -eq 0) {
    Write-Host "[OK] No deprecated templates, unsafe globals, or direct Blizzard frame writes found" -ForegroundColor Green
}
if ($versionConstantsFound -eq 0) {
    Write-Host "[OK] No separate Lua VERSION constant defined (TOC is single source of truth)" -ForegroundColor Green
}

Write-Host ""
Write-Host "Summary: $($Failures.Count) failure(s), $($Warnings.Count) warning(s)."
if ($Failures.Count -gt 0) {
    exit 1
}
exit 0
