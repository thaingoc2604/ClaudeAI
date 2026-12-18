<#
.SYNOPSIS
  Cap nhat backup trong claude-config/ tu cau hinh Claude Code hien tai cua may nay.

.DESCRIPTION
  Chi lay nhung thu KHONG phai secret:
    - settings.json: chi giu enabledPlugins, extraKnownMarketplaces, outputStyle
    - ~/.claude/skills, agents, commands, output-styles, CLAUDE.md
    - MCP user scope trong ~/.claude.json: giu ten/lenh/url, xoa gia tri env va headers
  KHONG BAO GIO copy .credentials.json, file .env, token.

.EXAMPLE
  .\scripts\export.ps1
  git add -A; git commit -m "Cap nhat backup Claude"; git push
#>
$ErrorActionPreference = 'Stop'
$repoRoot   = Split-Path -Parent $PSScriptRoot
$configDir  = Join-Path $repoRoot 'claude-config'
$claudeHome = Join-Path $env:USERPROFILE '.claude'
$utf8 = New-Object System.Text.UTF8Encoding($false)

New-Item -ItemType Directory -Force $configDir | Out-Null

# 1. settings.json (whitelist)
$s = Get-Content (Join-Path $claudeHome 'settings.json') -Raw | ConvertFrom-Json
$out = [ordered]@{}
foreach ($k in 'enabledPlugins', 'extraKnownMarketplaces', 'outputStyle') {
    if ($s.PSObject.Properties[$k]) { $out[$k] = $s.$k }
}
[IO.File]::WriteAllText((Join-Path $configDir 'settings.json'), ($out | ConvertTo-Json -Depth 20), $utf8)
Write-Host 'da luu: settings.json (enabledPlugins, extraKnownMarketplaces, outputStyle)'

# 2. Thu muc user-level
foreach ($sub in 'skills', 'agents', 'commands', 'output-styles') {
    $src = Join-Path $claudeHome $sub
    if (-not (Test-Path $src)) { continue }
    $dst = Join-Path $configDir $sub
    New-Item -ItemType Directory -Force $dst | Out-Null
    foreach ($item in Get-ChildItem $src -Directory -ErrorAction SilentlyContinue) {
        $target = Join-Path $dst $item.Name
        if (Test-Path $target) { Remove-Item -Recurse -Force $target }
        Copy-Item -Recurse $item.FullName $target
    }
    foreach ($item in Get-ChildItem $src -File -ErrorAction SilentlyContinue) {
        Copy-Item $item.FullName (Join-Path $dst $item.Name) -Force
    }
    Write-Host "da luu: $sub ($((Get-ChildItem $src).Count) muc)"
}
$md = Join-Path $claudeHome 'CLAUDE.md'
if (Test-Path $md) { Copy-Item $md (Join-Path $configDir 'CLAUDE.md') -Force; Write-Host 'da luu: CLAUDE.md' }

# 3. MCP user scope, an secret
$cj = Join-Path $env:USERPROFILE '.claude.json'
if (Test-Path $cj) {
    $j = Get-Content $cj -Raw | ConvertFrom-Json
    if ($j.mcpServers -and @($j.mcpServers.PSObject.Properties).Count -gt 0) {
        foreach ($srv in $j.mcpServers.PSObject.Properties) {
            foreach ($secretKey in 'env', 'headers') {
                $bag = $srv.Value.$secretKey
                if ($bag) { foreach ($p in $bag.PSObject.Properties) { $p.Value = '<FILL_ME>' } }
            }
        }
        [IO.File]::WriteAllText((Join-Path $configDir 'mcp-servers.redacted.json'), ($j.mcpServers | ConvertTo-Json -Depth 20), $utf8)
        Write-Host 'da luu: mcp-servers.redacted.json (env/headers da xoa gia tri)'
    }
}

Write-Host "`nXong. Kiem tra 'git diff' truoc khi commit, dam bao khong co secret."
