<#
.SYNOPSIS
Vérifie les recettes en barils de l'Usine complète dans un export Factorio --dump-data.
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)]
    [string]$DumpPath
)

$ErrorActionPreference = 'Stop'
$recipes = (Get-Content -LiteralPath $DumpPath -Raw | ConvertFrom-Json -AsHashtable)['recipe']
$expectedProducts = @{
    'plop-uc-plastic-bar-barrel' = 'plastic-bar'
    'plop-uc-fluid-sulfuric-acid-barrel' = 'sulfuric-acid-barrel'
    'plop-uc-fluid-heavy-oil-barrel' = 'heavy-oil-barrel'
}
if ('heavy-oil' -notin $recipes['plop-uc-fluid-heavy-oil'].results.name) {
    throw "Produit attendu absent de la recette plop-uc-fluid-heavy-oil."
}
foreach ($name in $expectedProducts.Keys) {
    if ($expectedProducts[$name] -notin $recipes[$name].results.name) {
        throw "Produit attendu absent de la recette $name."
    }
}

$barrelRecipes = @($recipes.Keys -like 'plop-uc-*-barrel')
foreach ($name in $barrelRecipes) {
    if ('barrel' -in $recipes[$name].results.name) {
        throw "La recette $name restitue un baril vide."
    }
}

Write-Host "$($barrelRecipes.Count) recettes en barils vérifiées."
