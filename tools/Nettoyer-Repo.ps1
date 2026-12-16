#Requires -Version 7.0
<#
.SYNOPSIS
Inventorie les sorties régénérables du dépôt ; ne supprime qu'avec -Execute.
.DESCRIPTION
Mods Factorio en Lua sans étape de compilation : aucune cible ; third-party/ et livrable/ sont conservés.
Chaque candidat doit rester dans le dépôt, être ignoré par Git, ne contenir aucun
fichier suivi, lien, jonction ni dépôt imbriqué. Les dossiers listés dans $protege,
à un ou deux niveaux sous un candidat, sont conservés. Les vérifications
sont refaites juste avant chaque suppression. Code de sortie 1 en cas de refus ou d'erreur.
#>
[CmdletBinding()]
param([switch]$Execute)

$ErrorActionPreference = 'Stop'

$cibles = @('.tmp')
$protege = @()
# Deeper "data" folders belong to build tools (Flutter assets, crate outputs), not to the user.
$profondeurProtection = 2

$root = [IO.Path]::GetFullPath((Split-Path -Parent $PSScriptRoot))
$prefix = $root + [IO.Path]::DirectorySeparatorChar
$gitRoot = & git -C $root rev-parse --show-toplevel
if ($LASTEXITCODE -ne 0 -or [IO.Path]::GetFullPath($gitRoot) -ne $root) {
    [Console]::Error.WriteLine('Le script doit être dans tools/ à la racine du dépôt Git.')
    exit 1
}
if ((Get-Item -LiteralPath $root -Force).Attributes -band [IO.FileAttributes]::ReparsePoint) {
    [Console]::Error.WriteLine("La racine du dépôt est un lien : $root")
    exit 1
}

function Get-Relatif([string]$Path) {
    [IO.Path]::GetRelativePath($root, $Path).Replace('\', '/')
}

function Assert-DansDepot([string]$Path) {
    $absolu = [IO.Path]::GetFullPath($Path)
    if (-not $absolu.StartsWith($prefix, [StringComparison]::OrdinalIgnoreCase)) {
        throw "Chemin hors du dépôt : $Path"
    }
    $ancetre = $absolu
    while ($ancetre -ne $root) {
        if ((Get-Item -LiteralPath $ancetre -Force).Attributes -band [IO.FileAttributes]::ReparsePoint) {
            throw "Lien ou jonction : $(Get-Relatif $ancetre)"
        }
        $ancetre = Split-Path -Parent $ancetre
    }
    $absolu
}

function Assert-IgnoreNonSuivi([string]$Path) {
    $relatif = Get-Relatif $Path
    $suivis = @(& git -C $root -c core.quotePath=false ls-files --stage -- ":(literal)$relatif")
    if ($LASTEXITCODE -ne 0) { throw "Lecture de l'index impossible : $relatif" }
    if ($suivis.Count -gt 0) { throw "Contient des fichiers suivis ou un sous-module : $relatif" }
    $motif = if (Test-Path -LiteralPath $Path -PathType Container) { "$relatif/" } else { $relatif }
    & git -C $root check-ignore -q -- $motif
    if ($LASTEXITCODE -ne 0) { throw "Non ignoré par Git : $relatif" }
    # An ignored directory hides its children from Git, but a negated rule could re-include some.
    $nonIgnores = @(& git -C $root ls-files --others --exclude-standard -- ":(literal)$relatif")
    if ($LASTEXITCODE -ne 0) { throw "Lecture des fichiers non suivis impossible : $relatif" }
    if ($nonIgnores.Count -gt 0) { throw "Contient des fichiers non ignorés : $relatif" }
}

# Walks the tree once: rejects links and nested repositories, measures size, finds protected folders.
function Read-Arbre([string]$Path) {
    $absolu = Assert-DansDepot $Path
    Assert-IgnoreNonSuivi $absolu
    $racine = Get-Item -LiteralPath $absolu -Force
    if (-not $racine.PSIsContainer) {
        return [pscustomobject]@{ Octets = $racine.Length; Proteges = @() }
    }
    [long]$octets = 0
    $proteges = [Collections.Generic.List[string]]::new()
    $pile = [Collections.Generic.Stack[object]]::new()
    $pile.Push(@($racine, 0))
    while ($pile.Count -gt 0) {
        $dossier, $niveau = $pile.Pop()
        foreach ($entree in $dossier.EnumerateFileSystemInfos('*', [IO.SearchOption]::TopDirectoryOnly)) {
            if ($entree.Attributes -band [IO.FileAttributes]::ReparsePoint) {
                throw "Lien ou jonction : $(Get-Relatif $entree.FullName)"
            }
            if ($entree.Name -eq '.git') { throw "Dépôt imbriqué : $(Get-Relatif $entree.FullName)" }
            if ($entree -is [IO.DirectoryInfo]) {
                if ($niveau -lt $profondeurProtection -and $entree.Name -in $protege) {
                    $proteges.Add($entree.FullName)
                    continue
                }
                $pile.Push(@($entree, ($niveau + 1)))
            } else {
                $octets += $entree.Length
            }
        }
    }
    [pscustomobject]@{ Octets = $octets; Proteges = $proteges.ToArray() }
}

# Splits a candidate around protected folders so their siblings can still be removed.
function Get-Candidats([string]$Path, [string[]]$Proteges) {
    $dedans = @($Proteges | Where-Object { $_.StartsWith($Path + [IO.Path]::DirectorySeparatorChar, [StringComparison]::OrdinalIgnoreCase) })
    if ($dedans.Count -eq 0) { return $Path }
    foreach ($enfant in Get-ChildItem -LiteralPath $Path -Force) {
        if ($enfant.FullName -in $dedans) {
            Write-Host "Données conservées : $(Get-Relatif $enfant.FullName)"
        } elseif ($enfant.PSIsContainer) {
            Get-Candidats $enfant.FullName $dedans
        } else {
            $enfant.FullName
        }
    }
}

$liste = [Collections.Generic.List[string]]::new()
$liste.AddRange([string[]]$cibles)

$erreurs = 0
[long]$total = 0
foreach ($relatif in $liste) {
    $chemin = Join-Path $root $relatif
    if (-not (Test-Path -LiteralPath $chemin)) { continue }
    try {
        Write-Host "Analyse : $relatif"
        $arbre = Read-Arbre $chemin
        foreach ($candidat in @(Get-Candidats ([IO.Path]::GetFullPath($chemin)) $arbre.Proteges)) {
            $mesure = if ($arbre.Proteges.Count -eq 0) { $arbre } else { Read-Arbre $candidat }
            $libelle = Get-Relatif $candidat
            if ($Execute) {
                $verifie = Read-Arbre $candidat
                if ($verifie.Proteges.Count -gt 0) { throw "Données apparues depuis l'inventaire : $libelle" }
                Remove-Item -LiteralPath (Assert-DansDepot $candidat) -Recurse -Force
                Write-Output ('Supprimé : {0} ({1:N0} octets)' -f $libelle, $verifie.Octets)
                $total += $verifie.Octets
            } else {
                Write-Output ('Candidat : {0} ({1:N0} octets)' -f $libelle, $mesure.Octets)
                $total += $mesure.Octets
            }
        }
    } catch {
        [Console]::Error.WriteLine("Conservé : $relatif — $($_.Exception.Message)")
        $erreurs++
    }
}

$verbe = if ($Execute) { 'supprimés' } else { 'candidats ; relancer avec -Execute pour supprimer' }
Write-Output ('Total : {0:N0} octets ({1:N2} Gio) {2}. Refus ou erreurs : {3}.' -f $total, ($total / 1GB), $verbe, $erreurs)
if ($erreurs -gt 0) { exit 1 }
exit 0
