<#
.SYNOPSIS
  Syncs GLOBAL_RULES.md and personal skills from this repo to Antigravity,
  Claude Code, and Codex user-level config directories.
#>
[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$repoRoot = $PSScriptRoot
$rulesSource = Join-Path $repoRoot 'GLOBAL_RULES.md'

if (-not (Test-Path $rulesSource)) {
    throw "Missing source file: $rulesSource"
}

$ruleTargets = @(
    @{ Name = 'Antigravity (Gemini)'; Path = Join-Path $HOME '.gemini\GEMINI.md' }
    @{ Name = 'Claude Code';          Path = Join-Path $HOME '.claude\CLAUDE.md' }
    @{ Name = 'Codex';                Path = Join-Path $HOME '.codex\AGENTS.md' }
)

$usedCopyFallback = $false

# Create a symlink. Windows PowerShell 5.1's New-Item needs an elevated shell even
# with Developer Mode on, but `cmd /c mklink` honors Developer Mode and works unelevated.
function New-RulesSymlink {
    param([string]$Path, [string]$Target)
    try {
        New-Item -ItemType SymbolicLink -Path $Path -Target $Target -ErrorAction Stop | Out-Null
        return $true
    } catch {
        $null = cmd /c mklink "`"$Path`"" "`"$Target`"" 2>&1
        return ($LASTEXITCODE -eq 0)
    }
}

foreach ($target in $ruleTargets) {
    $dest = $target.Path
    $parent = Split-Path -Parent $dest
    if (-not (Test-Path $parent)) {
        New-Item -ItemType Directory -Path $parent -Force | Out-Null
    }

    $existing = Get-Item -LiteralPath $dest -Force -ErrorAction SilentlyContinue
    if ($existing -and $existing.LinkType -eq 'SymbolicLink' -and ($existing.Target -contains $rulesSource)) {
        Write-Host "[ok] $($target.Name): $dest (already symlinked)"
        continue
    }

    if ($existing) {
        Remove-Item -LiteralPath $dest -Force
    }

    if (New-RulesSymlink -Path $dest -Target $rulesSource) {
        Write-Host "[symlink] $($target.Name): $dest -> $rulesSource"
    } else {
        Copy-Item -LiteralPath $rulesSource -Destination $dest -Force
        $usedCopyFallback = $true
        Write-Host "[copy] $($target.Name): $dest <- $rulesSource"
    }
}

# Sync any personal skill folders (skills/<name>/SKILL.md)
$skillsRoot = Join-Path $repoRoot 'skills'
$skillDirs = if (Test-Path $skillsRoot) {
    Get-ChildItem -LiteralPath $skillsRoot -Directory | Where-Object {
        Test-Path (Join-Path $_.FullName 'SKILL.md')
    }
} else {
    @()
}

if ($skillDirs.Count -gt 0) {
    $skillTargetRoots = @(
        @{ Name = 'Antigravity'; Path = Join-Path $HOME '.gemini\config\skills' }
        @{ Name = 'Claude Code'; Path = Join-Path $HOME '.claude\skills' }
        @{ Name = 'Codex';       Path = Join-Path $HOME '.agents\skills' }
    )

    foreach ($skill in $skillDirs) {
        foreach ($root in $skillTargetRoots) {
            if (-not (Test-Path $root.Path)) {
                New-Item -ItemType Directory -Path $root.Path -Force | Out-Null
            }
            $dest = Join-Path $root.Path $skill.Name
            $existing = Get-Item -LiteralPath $dest -Force -ErrorAction SilentlyContinue
            if ($existing -and $existing.LinkType -eq 'Junction' -and ($existing.Target -contains $skill.FullName)) {
                Write-Host "[ok] Skill '$($skill.Name)' ($($root.Name)): already linked"
                continue
            }
            if ($existing) {
                Remove-Item -LiteralPath $dest -Recurse -Force
            }
            try {
                New-Item -ItemType Junction -Path $dest -Target $skill.FullName -ErrorAction Stop | Out-Null
                Write-Host "[junction] Skill '$($skill.Name)' ($($root.Name)): $dest -> $($skill.FullName)"
            } catch {
                Copy-Item -LiteralPath $skill.FullName -Destination $dest -Recurse -Force
                $usedCopyFallback = $true
                Write-Host "[copy] Skill '$($skill.Name)' ($($root.Name)): $dest <- $($skill.FullName)"
            }
        }
    }
}

if ($usedCopyFallback) {
    Write-Host ""
    Write-Host "Note: Symlinks weren't permitted, so files were copied instead."
    Write-Host "For live symlinks, either re-run this script from an elevated (Administrator) shell,"
    Write-Host "or enable Windows Developer Mode (Settings > System > For developers) so it works unelevated."
    Write-Host "Until then, re-run .\sync.ps1 after editing GLOBAL_RULES.md."
}
