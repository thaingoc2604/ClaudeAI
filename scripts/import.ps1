<#
.SYNOPSIS
  Cai lai moi truong Claude Code tu thu muc claude-config/ trong repo nay.

.DESCRIPTION
  1. Them marketplaces (extraKnownMarketplaces trong claude-config/settings.json)
  2. Cai plugins (enabledPlugins trong claude-config/settings.json)
  3. Copy user skills, CLAUDE.md, agents, commands, output-styles vao ~/.claude
  Khong dung toi secret: token/password/.env phai tu dien lai.

.EXAMPLE
  .\scripts\import.ps1 -DryRun      # chi in ra se lam gi
  .\scripts\import.ps1              # cai that
  .\scripts\import.ps1 -Force       # ghi de skill da co
#>
param(
    [switch]$DryRun,
    [switch]$Force,
    [switch]$SkipPlugins,
    [switch]$SkipSkills,
    [string]$ClaudeExe
)

$ErrorActionPreference = 'Stop'
$repoRoot   = Split-Path -Parent $PSScriptRoot
$configDir  = Join-Path $repoRoot 'claude-config'
$claudeHome = Join-Path $env:USERPROFILE '.claude'

function Write-Step($msg) { Write-Host "`n=== $msg" -ForegroundColor Cyan }

function Find-Claude {
    if ($ClaudeExe) { return $ClaudeExe }
    $cmd = Get-Command claude -ErrorAction SilentlyContinue
    if ($cmd) { return $cmd.Source }
    $candidates = @(
        Get-ChildItem "$env:USERPROFILE\.local\bin\claude.exe" -ErrorAction SilentlyContinue
        Get-ChildItem "$env:LOCALAPPDATA\Claude-Data\*\claude-code\*\*\claude.exe" -ErrorAction SilentlyContinue
    ) | Sort-Object LastWriteTime -Descending
    if ($candidates) { return $candidates[0].FullName }
    throw "Khong tim thay Claude Code CLI. Cai Claude Code hoac truyen -ClaudeExe <duong dan>."
}

function Invoke-Claude([string[]]$cliArgs) {
    $line = "claude " + ($cliArgs -join ' ')
    if ($DryRun) { Write-Host "[dry-run] $line"; return }
    Write-Host "> $line"
    & $script:claude @cliArgs
}

$settings = Get-Content (Join-Path $configDir 'settings.json') -Raw | ConvertFrom-Json

if (-not $SkipPlugins) {
    $script:claude = Find-Claude
    Write-Host "Claude CLI: $script:claude"

    Write-Step 'Marketplaces'
    foreach ($m in $settings.extraKnownMarketplaces.PSObject.Properties) {
        $src = $m.Value.source
        $target = if ($src.repo) { $src.repo } elseif ($src.url) { $src.url } else { $src.path }
        if ($src.source -eq 'directory' -and -not (Test-Path $target)) {
            Write-Warning "Bo qua marketplace local $($m.Name): khong co thu muc $target"
            continue
        }
        Invoke-Claude @('plugin', 'marketplace', 'add', $target)
    }

    Write-Step 'Plugins'
    foreach ($p in $settings.enabledPlugins.PSObject.Properties) {
        if ($p.Value -ne $true) { continue }
        Invoke-Claude @('plugin', 'install', $p.Name)
    }
}

if (-not $SkipSkills) {
    Write-Step 'User skills, agents, commands, output-styles, CLAUDE.md'
    foreach ($sub in 'skills', 'agents', 'commands', 'output-styles') {
        $src = Join-Path $configDir $sub
        if (-not (Test-Path $src)) { continue }
        $dst = Join-Path $claudeHome $sub
        if (-not $DryRun) { New-Item -ItemType Directory -Force $dst | Out-Null }
        foreach ($item in Get-ChildItem $src) {
            $target = Join-Path $dst $item.Name
            if ((Test-Path $target) -and -not $Force) {
                Write-Host "  bo qua (da co, dung -Force de ghi de): $sub/$($item.Name)"
                continue
            }
            if ($DryRun) { Write-Host "[dry-run] copy $sub/$($item.Name) -> $target"; continue }
            if (Test-Path $target) { Remove-Item -Recurse -Force $target }
            Copy-Item -Recurse $item.FullName $target
            Write-Host "  da copy: $sub/$($item.Name)"
        }
    }
    $md = Join-Path $configDir 'CLAUDE.md'
    if (Test-Path $md) {
        $target = Join-Path $claudeHome 'CLAUDE.md'
        if ((Test-Path $target) -and -not $Force) { Write-Host '  bo qua CLAUDE.md (da co, dung -Force)' }
        elseif ($DryRun) { Write-Host "[dry-run] copy CLAUDE.md -> $target" }
        else { Copy-Item $md $target -Force; Write-Host '  da copy: CLAUDE.md' }
    }
}

Write-Step 'Viec con lai phai tu lam'
Write-Host @'
- Mo /mcp trong Claude Code de login OAuth: gitlab, linear, postman, asana.
- github plugin: dat bien moi truong GITHUB_PERSONAL_ACCESS_TOKEN.
- arc-1: chay /plugin configure arc-1@arc-1 (3 muc bat buoc).
- MCP user scope (neu co): xem claude-config/mcp-servers.redacted.json, dien lai secret roi `claude mcp add`.
- Connectors / plugin cua Claude Desktop: bat trong Settings > Connectors (xem README.md).
'@
if (-not $SkipPlugins -and -not $DryRun) {
    Write-Step 'Kiem tra'
    & $script:claude plugin list
}
