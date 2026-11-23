# Linked Chest Surveillance

Moniteur en forme de lampe qui surveille l'évolution d'un contenu lu sur le réseau de circuit.

- Contenu qui **augmente** → émet `signal-green = 1`
- Contenu qui **diminue** → émet `signal-red = 1`
- Contenu **stable** → aucune sortie

## Câblage avec les coffres liés (fang-fang / LinkedChestAndPipe)

Le coffre lié (`linked-container`) n'a **pas** de connecteur de circuit. Le mod fang-fang
expose le stock partagé via un combinateur **`share-network-output`** :

1. Placer un coffre lié.
2. Placer un `share-network-output`, y configurer le ou les items à surveiller.
3. Câbler `share-network-output` → **Moniteur de contenu** (fil rouge ou vert).

Le moniteur somme tous les signaux d'items/fluides lus et compare au relevé précédent.

Le moniteur fonctionne aussi avec n'importe quelle autre source de circuit (dépendance à
LinkedChestAndPipe optionnelle).

## Réglage

`Intervalle de comparaison (ticks)` — fréquence de comparaison (défaut 60 = 1 s).
