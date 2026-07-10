[CmdletBinding()]
param(
    [switch]$DryRun,
    [switch]$BackupExisting
)

$ErrorActionPreference = "Stop"
$RepoRoot = Split-Path -Parent $PSScriptRoot
$Source = Join-Path $RepoRoot "windows\terminal\settings.json"
$PackagesRoot = Join-Path $env:LOCALAPPDATA "Packages"
$TerminalPackage = Get-ChildItem -Path $PackagesRoot -Directory -Filter "Microsoft.WindowsTerminal_*" |
    Sort-Object LastWriteTime -Descending |
    Select-Object -First 1

if (-not $TerminalPackage) {
    throw "Windows Terminal package directory was not found."
}

$Destination = Join-Path $TerminalPackage.FullName "LocalState\settings.json"
$DestinationDirectory = Split-Path -Parent $Destination
$BackupSuffix = Get-Date -Format "yyyyMMdd-HHmmss"

function Write-Action([string]$Message) {
    if ($DryRun) { Write-Host "[dry-run] $Message" } else { Write-Host $Message }
}

if (-not (Test-Path -LiteralPath $DestinationDirectory)) {
    Write-Action "create directory: $DestinationDirectory"
    if (-not $DryRun) { New-Item -ItemType Directory -Path $DestinationDirectory -Force | Out-Null }
}

if (Test-Path -LiteralPath $Destination) {
    $Existing = Get-Item -LiteralPath $Destination -Force
    if ($Existing.LinkType -eq "SymbolicLink" -and $Existing.Target -contains $Source) {
        Write-Action "already linked: $Destination"
        exit 0
    }
    if (-not $BackupExisting) {
        if ($DryRun) {
            Write-Action "conflict, left unchanged: $Destination"
            Write-Host "Re-run with -BackupExisting after reviewing the dry run."
            exit 0
        }
        throw "Destination exists and was left unchanged. Re-run with -BackupExisting after reviewing -DryRun."
    }
    $Backup = "$Destination.backup.$BackupSuffix"
    Write-Action "back up: $Destination -> $Backup"
    if (-not $DryRun) { Move-Item -LiteralPath $Destination -Destination $Backup }
}

Write-Action "link: $Destination -> $Source"
if (-not $DryRun) { New-Item -ItemType SymbolicLink -Path $Destination -Target $Source | Out-Null }
Write-Host "WSL dotfiles must be installed from inside WSL with scripts/install.sh."
