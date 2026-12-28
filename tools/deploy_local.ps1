# tools/deploy_local.ps1
# Mirrors only runtime addon files from QuickRPForever\ into local WoW AddOns folder(s).
[CmdletBinding()]
param(
    [string[]]$TargetDirs = @(
        'E:\Games\World of Warcraft\_forever_\Interface\AddOns\QuickRPForever'
    )
)

$ErrorActionPreference = 'Stop'
$RepoRoot = Split-Path -Parent $PSScriptRoot
$SourceDir = Join-Path $RepoRoot 'QuickRPForever'

if (-not (Test-Path $SourceDir)) {
    Write-Error "[Deploy] Source addon directory not found: $SourceDir"
    exit 1
}

$ExcludeDirs = @('.git', '.github', 'tools')
$ExcludeFiles = @('.gitignore', '.luarc.json', '.pkgmeta', 'AGENTS.md', '*.ps1', '*.zip')

foreach ($target in $TargetDirs) {
    if (-not (Test-Path $target)) {
        New-Item -ItemType Directory -Path $target -Force | Out-Null
    }

    $args = @(
        $SourceDir,
        $target,
        '/MIR',
        '/XD'
    ) + $ExcludeDirs + @(
        '/XF'
    ) + $ExcludeFiles + @(
        '/NFL', '/NDL', '/NJH', '/NJS', '/NC', '/NS', '/NP'
    )

    & robocopy @args | Out-Null
    if ($LASTEXITCODE -ge 8) {
        Write-Error "[Deploy] robocopy failed for $target with exit code $LASTEXITCODE"
        exit $LASTEXITCODE
    }

    Write-Host "[Deploy] Deployed QuickRPForever to: $target" -ForegroundColor Green
}

exit 0
