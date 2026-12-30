#Requires -Version 5.1
[CmdletBinding()]
param(
    [string]$Version = "0.89.0",
    [switch]$ApplyOnly,
    [switch]$ApplyMcp,
    [switch]$AutoStart,
    [int]$MaxImageDim = 1120
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$RepoDir = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
$Utf8NoBom = [System.Text.UTF8Encoding]::new($false)

function Install-FromGitHubRelease {
    $tag = "cua-driver-rs-v$Version"
    $releaseBase = "https://github.com/trycua/cua/releases/download/$tag"
    $rawBase = "https://raw.githubusercontent.com/trycua/cua/$tag/libs/cua-driver/scripts"
    $tmpDir = Join-Path ([System.IO.Path]::GetTempPath()) ("cua-driver-l1-" + [Guid]::NewGuid().ToString("N"))
    New-Item -ItemType Directory -Path $tmpDir -Force | Out-Null

    try {
        Write-Host "==> Downloading installer scripts from GitHub $tag (bypassing cua.ai)..."
        $installPs1 = Join-Path $tmpDir "install.ps1"
        $commonPsm1 = Join-Path $tmpDir "_install-common.psm1"
        Invoke-WebRequest -Uri "$releaseBase/install.ps1" -OutFile $installPs1 -UseBasicParsing
        try {
            Invoke-WebRequest -Uri "$releaseBase/_install-common.psm1" -OutFile $commonPsm1 -UseBasicParsing
        } catch {
            Invoke-WebRequest -Uri "$rawBase/_install-common.psm1" -OutFile $commonPsm1 -UseBasicParsing
        }

        Write-Host "==> Running official Windows installer for $Version..."
        $installArgs = @{
            Release   = $Version
            NoConnect = $true
            NoTest    = $true
        }
        if (-not $AutoStart) {
            $installArgs.NoAutoStart = $true
        }
        & $installPs1 @installArgs
    } finally {
        Remove-Item -LiteralPath $tmpDir -Recurse -Force -ErrorAction SilentlyContinue
    }
}

function Apply-Config {
    $src = Join-Path $RepoDir "config\cua-driver.config.json"
    $dstDir = Join-Path $HOME ".cua-driver"
    $dst = Join-Path $dstDir "config.json"
    New-Item -ItemType Directory -Path $dstDir -Force | Out-Null
    $content = [System.IO.File]::ReadAllText($src, $Utf8NoBom)
    [System.IO.File]::WriteAllText($dst, $content, $Utf8NoBom)
    Write-Host "==> Applied $dst"
}

function Apply-McpConfig {
    $src = Join-Path $RepoDir "config\mcp-cua-driver.windows.json"
    $dst = Join-Path $HOME ".gemini\config\mcp_config.json"
    $dstDir = Split-Path -Parent $dst
    New-Item -ItemType Directory -Path $dstDir -Force | Out-Null

    $block = Get-Content -LiteralPath $src -Raw -Encoding UTF8 | ConvertFrom-Json
    $entry = $block.'cua-driver'
    $entry.command = $entry.command.Replace('${LOCALAPPDATA}', $env:LOCALAPPDATA)

    $data = [ordered]@{ mcpServers = [ordered]@{} }
    if (Test-Path -LiteralPath $dst) {
        $existing = Get-Content -LiteralPath $dst -Raw -Encoding UTF8 | ConvertFrom-Json
        if ($existing.PSObject.Properties['mcpServers'] -and $existing.mcpServers) {
            foreach ($prop in $existing.mcpServers.PSObject.Properties) {
                $data.mcpServers[$prop.Name] = $prop.Value
            }
        }
    }
    $data.mcpServers['cua-driver'] = $entry

    $json = ($data | ConvertTo-Json -Depth 10) + "`n"
    $tmp = "$dst.tmp"
    [System.IO.File]::WriteAllText($tmp, $json, $Utf8NoBom)
    Move-Item -LiteralPath $tmp -Destination $dst -Force
    Write-Host "==> Merged cua-driver Packed MCP into $dst"
}

function Apply-RuntimeTuning {
    $bin = Join-Path $env:LOCALAPPDATA "Programs\Cua\cua-driver\bin\cua-driver.exe"
    if (-not (Test-Path -LiteralPath $bin)) {
        Write-Warning "$bin not found; skipping runtime tuning"
        return
    }
    Write-Host "==> Installed version: $(& $bin --version 2>&1)"
    $prevEap = $ErrorActionPreference
    $ErrorActionPreference = "Continue"
    try {
        $payload = "{`"max_image_dimension`":$MaxImageDim}"
        $payload | & $bin call set_config *> $null
        if ($LASTEXITCODE -eq 0) {
            Write-Host "==> Applied runtime max_image_dimension=$MaxImageDim"
        } else {
            Write-Host "INFO: Daemon not running (persistent config in ~/.cua-driver/config.json will take effect on next start)"
        }
    } finally {
        $ErrorActionPreference = $prevEap
    }
}

if (-not $ApplyOnly) {
    Install-FromGitHubRelease
}

Apply-Config

if ($ApplyMcp) {
    Apply-McpConfig
}

Apply-RuntimeTuning
Write-Host "==> Done."
