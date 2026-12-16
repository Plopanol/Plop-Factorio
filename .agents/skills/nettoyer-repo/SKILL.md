---
name: nettoyer-repo
description: Inventorie ou nettoie les sorties de compilation, caches régénérables et logs locaux désignés du dépôt.
---

# Nettoyer le dépôt

Script : `tools/Nettoyer-Repo.ps1`, limité à la racine Git courante. Sans option, il affiche les candidats et leur taille sans rien modifier ; `-Execute` supprime.

Cibles :

- `.tmp` (fichiers temporaires des tests et des agents) ; aucune sortie de compilation, les mods Lua ne se compilent pas : y ajouter une cible si un outil de construction apparaît.

Hors périmètre : `livrable/`, `third-party/`, dossiers des mods, `.verif/`.

Options :

- `-Execute` : supprime les candidats validés.

Garde-fous : chaque candidat doit rester dans le dépôt, être ignoré par Git, ne contenir aucun fichier suivi, aucun lien, aucune jonction ni aucun dépôt imbriqué ; les vérifications sont refaites avant la suppression. Un refus ou une erreur donne un code de sortie 1.

## Utilisation et maintenance

1. Avant chaque nettoyage, vérifier que les cibles du script correspondent aux langages, aux commandes de compilation et aux chemins de sortie actuels. Si le projet a changé, adapter ensemble le script et le skill local, puis vérifier les nouveaux chemins avec les mêmes garde-fous.
2. Depuis la racine Git, lancer `pwsh -File tools/Nettoyer-Repo.ps1` avec les options de conservation demandées. Examiner l'inventaire et signaler les candidats écartés ou les erreurs.
3. Si la demande autorise la suppression, relancer avec les mêmes options et `-Execute`. Indiquer ce qui a été supprimé, conservé ou laissé en place à cause d'une erreur.
