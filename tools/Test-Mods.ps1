<#
.SYNOPSIS
Contrôle les info.json des mods du dépôt.

.DESCRIPTION
Pour chaque mod (dossier Plop-* à la racine, dossiers de third-party/) :
  - info.json présent et JSON valide ;
  - dossier nommé <name>_<version> ;
  - factorio_version égal à la version cible ;
  - à la racine, name préfixé par Plop-.
Usage : pwsh -File tools/Test-Mods.ps1 [-Path .] [-FactorioVersion 2.1]
Codes de sortie : 0 conforme, 1 écart, 2 erreur.
#>
[CmdletBinding()]
param(
    [string]$Path = '.',
    [string]$FactorioVersion = '2.1'
)

try { [Console]::OutputEncoding = [Text.UTF8Encoding]::new() } catch { }
$ErrorActionPreference = 'Stop'

try {
    $root = (Resolve-Path -LiteralPath $Path).Path
    $mods = @()
    $mods += Get-ChildItem -LiteralPath $root -Directory -Filter 'Plop-*' | ForEach-Object { @{ Dir = $_; Own = $true } }
    $thirdParty = Join-Path $root 'third-party'
    if (Test-Path -LiteralPath $thirdParty) {
        $mods += Get-ChildItem -LiteralPath $thirdParty -Directory | ForEach-Object { @{ Dir = $_; Own = $false } }
    }
} catch {
    Write-Host "erreur : $($_.Exception.Message)"
    exit 2
}

if ($mods.Count -eq 0) {
    Write-Host 'erreur : aucun mod trouvé'
    exit 2
}

$problems = 0
foreach ($mod in $mods) {
    $dir = $mod.Dir
    $label = [IO.Path]::GetRelativePath($root, $dir.FullName).Replace('\', '/')
    $infoPath = Join-Path $dir.FullName 'info.json'
    if (-not (Test-Path -LiteralPath $infoPath)) {
        Write-Host "écart : $label : info.json absent"
        $problems++
        continue
    }
    try {
        $info = Get-Content -LiteralPath $infoPath -Raw -Encoding utf8 | ConvertFrom-Json
    } catch {
        Write-Host "écart : $label : info.json invalide ($($_.Exception.Message))"
        $problems++
        continue
    }
    $issues = @()
    if (-not $info.name -or -not $info.version) {
        $issues += 'name ou version manquant'
    } elseif ($dir.Name -cne "$($info.name)_$($info.version)") {
        $issues += "dossier attendu $($info.name)_$($info.version)"
    }
    if ($info.factorio_version -ne $FactorioVersion) {
        $issues += "factorio_version $($info.factorio_version), attendu $FactorioVersion"
    }
    if ($mod.Own -and $info.name -cnotlike 'Plop-*') {
        $issues += 'name sans préfixe Plop-'
    }
    if ($issues.Count -gt 0) {
        foreach ($i in $issues) { Write-Host "écart : $label : $i" }
        $problems++
    } else {
        Write-Host "conforme : $label"
    }
}

if ($problems -gt 0) { exit 1 }
exit 0
