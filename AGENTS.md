# Instructions des agents — Plop-Factorio

Ce fichier fait foi pour tout le dépôt ; `CLAUDE.md` l'importe et n'ajoute rien.

<!-- commun: socle v9 ; profil leger -->
<!-- commun-ecart: .agents/skills/nettoyer-repo/SKILL.md — nettoyage adapté aux outils de compilation du projet -->

<!-- socle:debut v9 -->
## Socle commun Plop (v9)

Bloc recopié à l'identique depuis `../_modele-projet/SOCLE-COMMUN.md` ; ne pas le modifier dans un projet, parce que la synchronisation suivante l'écraserait. Une contradiction entre une règle du projet et le socle se tranche une fois, par l'utilisateur, jamais par l'agent : l'inscrire dans `docs/QUESTIONS.md`.

### Organisation

- Ranger chaque contenu à son étage : `AGENTS.md` pour les invariants et les renvois, les skills (`.agents/skills/`) pour les procédures, `docs/` pour la connaissance, parce qu'une procédure placée dans `AGENTS.md` est relue à chaque session sans servir.
- Tenir `AGENTS.md` sous 100 lignes hors blocs communs. Écrire une règle « faire X, parce que Y », sans historique ni mesure (datés, ils vont dans l'ADR ou le coffre) ; renvoyer à l'ADR plutôt que la recopier ; ne pas écrire en prose ce qu'un outil vérifie ; réserver l'emphase aux vrais interdits ; avant d'ajouter une règle, chercher laquelle retirer (relecture trimestrielle, skill `maintenir-docs`), parce que les règles s'accumulent sans se périmer seules.
- Une section dont le titre finit par « (Codex uniquement) » ou « (Claude uniquement) » ne s'applique qu'à cet outil, parce que le même `AGENTS.md` sert aux deux.
- La ligne sous le titre d'`AGENTS.md`, par exemple `<!-- commun: socle v9 ; profil complet ; langages rust slint ; modules livrable stockage -->`, déclare les blocs communs ; `Sync-Commun.ps1` les recopie avec `CLAUDE.md`, les skills, la configuration et les outils communs (`tools/commun/`). Ne modifier à la main ni un bloc balisé ni un fichier recopié, parce que la copie suivante l'écraserait. Le profil, `léger` ou `complet`, s'y déclare ; son module fixe ce qui distingue les deux.
- `## Projet` contient `Version : <fichier>`, source unique de la version, et `Agent principal : Claude` ou `Codex`, parce qu'un projet suivi par un seul agent garde une mémoire et des habitudes cohérentes ; l'autre agent n'intervient qu'en relecture ou en secours, jamais en écriture sur la même tâche.

### Lecture et autorités

- Partir de `docs/PROJECT-MEMORY.md`, carte non normative qui porte les routes de lecture, puis lire seulement les index et fiches liés au travail, parce que charger toute la documentation coûte sans éclairer.
- Chaque information a une seule autorité : la modifier là, avec ce qui l'affiche, dans le même changement que le code, et y renvoyer ailleurs, parce que deux copies divergent. Si la mémoire contredit une autorité, l'autorité prévaut.
- Une ADR acceptée fait foi. Le cadrage initial est historique ; ses solutions ne sont pas des décisions. `docs/archive/` ne se lit que sur renvoi explicite.
- La section `## Autorités propres` d'`AGENTS.md` n'ajoute que ses lignes à celles-ci :

| Sujet | Autorité |
|---|---|
| Orientation, état courant, routes de lecture | `docs/PROJECT-MEMORY.md`, non normatif |
| Statuts et critères des tâches | `docs/tasks/INDEX.md` puis la fiche TASK |
| Anomalies | `docs/bugs/INDEX.md`, `docs/bugs/WORKFLOW.md` puis la fiche BUG |
| Décisions acceptées | `docs/adr/INDEX.md` puis la fiche ADR |
| Arbitrages ouverts | `docs/QUESTIONS.md` |
| Écarts assumés | `docs/DETTE.md` |
| Idées hors périmètre | `docs/BACKLOG.md` |
| Version | fichier du champ `Version :` de `## Projet` |
| Leçons transverses | `../_memoire/INDEX.md` |
| Documents historiques | `docs/archive/INDEX.md`, sur renvoi uniquement |

### Décisions, questions et dette

- Ne jamais transformer une hypothèse en décision : ouvrir une question dans `docs/QUESTIONS.md`, attendre l'arbitrage de l'utilisateur pour l'implémentation qui en dépend et poursuivre les travaux indépendants, parce qu'une décision implicite se découvre trop tard.
- Ne pas rediscuter une ADR acceptée sans information nouvelle ou blocage démontré. Réserver une nouvelle ADR aux choix durables et structurants, titre de 8 mots au plus, parce qu'un registre de micro-décisions ne se lit plus.
- Inscrire un défaut conservé volontairement dans `docs/DETTE.md` et une idée hors périmètre dans `docs/BACKLOG.md`, sans l'implémenter d'office ; une étape refaite à la main au moins deux fois y entre comme idée d'outil (`outil :`), parce qu'un script la fera mieux et moins cher.
- Garder `docs/QUESTIONS.md`, `docs/DETTE.md`, `docs/BACKLOG.md` et `docs/bugs/WORKFLOW.md` présents, même vides, parce que l'agent doit toujours savoir où écrire.

### Tâches et anomalies

- Trier chaque demande avant d'agir, parce que la procédure doit coûter moins que le travail. L'utilisateur peut imposer le niveau ; une demande qui nomme une TASK ou un BUG suit sa fiche ; une demande qui franchit en cours de route un critère du niveau supérieur s'arrête et propose le passage.

| Niveau | Exemples | Critères | Procédure |
|---|---|---|---|
| Micro | Libellé, bouton, petit correctif | 1 à 3 fichiers, une couche, rien de durable | `commitologie-legere`, sans plan |
| Standard | Petite fonctionnalité, écran simple | Jusqu'à 8 fichiers environ, approche évidente | `commitologie-legere`, plan validé d'abord |
| Lourd | Refonte d'interface, changement de framework, migration | Plusieurs couches, schéma, décision durable ou irréversible | `creer-tache`, `demarrer-tache`, `orchestrer-tache`, `cloturer-tache` |

- La commitologie légère dispense de fiche, de branche dédiée et d'incrément de version ; un défaut à confirmer, à suivre ou grave passe par `signaler-bug`.
- Un travail : `docs/tasks/TASK-XXX-description.md` ; une anomalie : `docs/bugs/BUG-XXX-description.md` ; une décision : `docs/adr/ADR-XXX-description.md` ; chacune avec sa ligne dans l'`INDEX.md` de son dossier. Identifiants à trois chiffres, séquentiels, jamais réutilisés ; ne renommer ni déplacer aucune fiche, parce que liens et historique Git en dépendent.
- La fiche fait foi pour le statut ; l'index l'affiche et liste en tête les statuts autorisés, que `check_docs.mjs` contrôle.
- `À valider` signifie implémenté, en attente de la validation décrite dans la fiche. `Terminée` et `Clos` exigent tous les critères satisfaits et une preuve datée dans la fiche ; `Corrigé à vérifier` n'est jamais `Clos`. Un défaut conservé passe à `Clos` avec un lien vers son entrée de `docs/DETTE.md`.
- Priorité d'une TASK : Haute, Normale, Basse. Modèle d'une TASK (ligne facultative) : Fort, Standard, Léger, niveaux de `orchestrer-tache`. Gravité d'un BUG : Bloquante, Majeure, Normale, Mineure.
- Créer, démarrer, orchestrer et clôturer une tâche par les skills `creer-tache`, `demarrer-tache`, `orchestrer-tache` et `cloturer-tache`, qui confient identifiant, index, statuts, `Prochaine tâche`, version et `CHANGELOG.md` à `tools/commun/tache.mjs`, parce qu'une mise à jour à la main oublie un document dérivé. Aucun `JOURNAL.md` : la fiche et Git portent l'historique. À la clôture, consigner la consommation de la tâche par `node tools/commun/tache.mjs tokens <id> --ecrire` (total, session principale, lots et modèles si disponibles ; Claude et Codex selon les métadonnées disponibles, « non mesurée » sinon), parce qu'on ne règle pas le dimensionnement des lots sans connaître ce qu'ils coûtent.

### Session de travail

- Ouvrir la session par `node tools/commun/tache.mjs status` (Claude : déjà injecté par le hook de démarrage, ne pas le relancer) et préserver les changements qui ne viennent pas de l'agent, parce qu'ils appartiennent à l'utilisateur.
- Se limiter à la tâche autorisée et à une tranche vérifiable, sans étendre le périmètre ; faire valider une approche non triviale par le mode plan, parce qu'un plan validé évite de défaire du travail.
- Ne toucher `docs/PROJECT-MEMORY.md` que si une route de lecture change, parce que c'est une carte, pas un journal.
- Séparer contrôles réussis, échoués et non exécutés ; ne jamais déclarer terminé ce qui reste à valider.
- Valider manuellement ce qui touche un écran ou un comportement visible : construire, puis demander le test à l'utilisateur en listant écrans, actions et résultats attendus, parce que les tests d'UI automatisés sont fragiles.
- Déléguer à des sous-agents uniquement selon le skill `orchestrer-tache`, donc jamais en Micro ou Standard, parce qu'un sous-agent repart à froid et que son brief et son exploration coûtent plus qu'un petit travail.
- Lancer une tâche dont la fiche porte `XERJ : oui` par `tools/commun/Xerj-Agent.ps1`, le tag étant posé par le skill `xerj`, parce qu'un MCP ne se charge pas en cours de session et que XERJ alourdit chaque tour s'il n'aide pas la tâche.
- Une demande ou une tâche par session, puis `/clear` (Claude) ou une nouvelle session (Codex), parce que chaque appel relit tout le contexte accumulé.
- Lancer les contrôles par `node tools/commun/tache.mjs verif [--complet]`, qui journalise dans `.verif/` et n'affiche qu'un résumé ou la fin d'un échec, plutôt que la commande brute, parce qu'une sortie de build reste dans le contexte et se relit à chaque appel.

### Mémoire commune (coffre)

- Le coffre est le dépôt frère `../_memoire/`, consulté par ce chemin relatif depuis la racine du projet ; c'est la seule exception au principe « recopié, jamais importé ».
- Avant un travail de toolchain, de build, de langage, de livrable ou d'outillage agent, chercher les fiches utiles (`node ../_memoire/outils/index.mjs --cherche <mots>`, sinon `../_memoire/INDEX.md`) et ne lire qu'elles, parce que leurs pièges y sont déjà résolus.
- Consigner dans le coffre, par le skill `capitaliser-lecon`, un blocage qui empêche de poursuivre ou de valider, même non résolu, et toute leçon utile à un autre projet ; une leçon propre au projet reste dans le projet (ADR, DETTE, BUG, PROJECT-MEMORY).
- Le coffre fait foi ; la mémoire automatique de Claude ne garde que des pointeurs, parce qu'elle échappe aux autres outils et aux autres projets.

### Git et version

- Hors commitologie légère, travailler sur une branche `task/XXX-description` ou `bug/XXX-description`, fusionnée localement dans la branche principale après les contrôles, parce que la branche principale doit rester saine.
- Un commit par tâche ou correction (un par lot pour une tâche découpée), sans changement non lié, parce qu'un commit ciblé se relit et se défait seul.
- Conventional Commits : `type(portée): sujet` en français, à l'impératif, sans point final ; le corps référence la TASK ou le BUG.
- Ni push ni réécriture d'historique publié sans demande explicite.
- SemVer : la clôture de toute tâche ou correction qui touche le code incrémente le correctif et complète `CHANGELOG.md` dans le même commit, en y rattachant les lignes `Non publié` des commits légers, parce que chaque état doit rester identifiable.

### Code

- Identifiants et commentaires de code en anglais ; documentation, interface et commits en français.
- Commenter le pourquoi, jamais le quoi ; une doc-comment courte est admise sur une API publique.
- Textes visibles en français, issus d'un catalogue ou des données, jamais concaténés, parce qu'une phrase assemblée casse la grammaire.
- Formatage et lint officiels du langage, zéro avertissement, appliqués par le hook pre-commit commun.
- Ne pas arrêter le programme sur une erreur récupérable ; erreurs typées avec contexte, jamais avalées, journalisées par un logger, parce qu'une erreur muette se diagnostique trop tard.
- Injecter temps, hasard, identifiants et I/O dans le code métier et le garder indépendant de l'UI et des API externes, parce qu'il doit se tester seul et de façon déterministe.
- Tout correctif reçoit un test de non-régression, parce qu'un défaut corrigé sans test revient.
- Justifier toute nouvelle dépendance (besoin, licence, maintenance) dans le commit ou l'ADR ; versionner le verrou ; épingler la version exacte des frameworks UI ; aucune dépendance pour une étape future, parce que chaque dépendance est une dette.

### Environnement et contrôles

- Fournir `tools/lancer-dev.ps1` adapté au projet pour construire et lancer son environnement de développement, parce qu’un point d’entrée commun permet son lancement depuis les outils.

- Tous les projets sont sous Windows : scripts en PowerShell 7 (`pwsh`), outils documentaires communs en Node (`.mjs`), prérequis.
- N'écrire aucun fichier dans `%TEMP%`, `%APPDATA%` ou `%LOCALAPPDATA%` (tests, fixtures, profils de navigateur, journaux, scripts et sorties ponctuels des agents, au lieu du scratchpad ou de `/tmp`) : utiliser `.tmp/` à la racine du dépôt, ignoré par le `.gitignore` commun, un sous-dossier par test supprimé en fin de test, parce que ce qui est écrit hors du dépôt n'est jamais nettoyé et s'accumule.
- Ranger les outils du projet dans `tools/` ; les outils communs sont dans `tools/commun/`, appelés par ce chemin relatif, jamais par chemin absolu, parce que le hook pre-commit et le bac à sable de Codex doivent pouvoir les lancer.
- `## Commandes et contrôles` d'`AGENTS.md` est la seule autorité de la vérification rapide (moins de 2 minutes, avant chaque commit) et du contrôle complet (une fois par tâche, avant fusion) ; `docs/06-CONVENTIONS.md` ne garde que les autres commandes. Un commit purement documentaire est dispensé de la vérification rapide ; le hook contrôle tout de même la documentation.

### Communication

- Répondre de façon concise, sans politesse ni préambule ; après une modification, rendre compte du résultat, des fichiers touchés et des contrôles passés, échoués et non exécutés, en signalant hypothèses et blocages, parce que l'utilisateur décide sur ce compte rendu.
<!-- socle:fin -->

<!-- profil-leger:debut v8 -->
## Profil léger (commun)

Pour un petit projet : une seule phase, peu de couches, des tâches qui tiennent en une session.

- Documents : `AGENTS.md`, `CLAUDE.md`, `docs/PROJECT-MEMORY.md` et les registres du socle ; pas de documents numérotés, parce que finalité, stack, version et commandes tiennent dans `AGENTS.md`.
- La `Prochaine tâche` est une section en tête de `docs/tasks/INDEX.md` : un seul lien vers la prochaine tâche exécutable, ou uniquement « Aucune tâche planifiée. », parce que le profil n'a pas de roadmap.
- Fiches de tâche au gabarit simple, en une session. Une tâche qui exige des lots ou un document numéroté signale que le projet a grandi : proposer à l'utilisateur le passage au profil complet.
<!-- profil-leger:fin -->

## Projet

- Stack et cibles : Lua (API Factorio), `info.json`, locales `.cfg` ; Factorio 2.1, avec ou sans Space Age.
- Version : `info.json` de chaque mod ; pas de version de dépôt, chaque mod évolue seul.
- Agent principal : Codex ; l'autre agent seulement en relecture ou en secours ([ADR-031](../_modele-projet/docs/adr/ADR-031-un-agent-principal-par-projet.md)).
- État : maintenance ; détail dans docs/PROJECT-MEMORY.md.

## Autorités propres

| Sujet | Autorité |
|---|---|
| Pièges et motifs de l'API Factorio 2.x | [docs/factorio-api.md](docs/factorio-api.md) |
| Fonctionnement d'un mod | `README.md` du dossier du mod |
| Modifications d'un mod tiers | `changelog.txt` du dossier du mod |
| Licences | [README.md](README.md#licence), `LICENSE` |

## Commandes et contrôles

Seule autorité de ces deux commandes ; le hook pre-commit commun lance en plus Test-Docs.

- Vérification rapide (moins de 2 minutes, avant chaque commit) : `pwsh -File tools/Test-Mods.ps1`.
- Contrôle complet (une fois par tâche, avant fusion) : `pwsh -File tools/Test-Mods.ps1`, `pwsh -File tools/commun/Test-Docs.ps1 -Path .`, puis chargement des mods touchés dans Factorio 2.1 (nouvelle partie, sans erreur au chargement).

Autres commandes : installer un mod en copiant `<name>_<version>/` dans `%APPDATA%\Factorio\mods\` ; contrôle avant publication : `pwsh -File tools/commun/Test-Publication.ps1 -Path . -History` (lancé aussi par le hook pre-push).

## Livrable

Aucun livrable outillé. Un mod se distribue en zip `<name>_<version>.zip` contenant le seul dossier `<name>_<version>/`, `info.json` directement dedans ; les zips ne sont pas suivis.

## Règles propres au projet

- Déclarer `"factorio_version": "2.1"` dans chaque `info.json`, parce que Factorio ne compare que `major.minor` et refuse un mod `"2.0"` ; à chaque version mineure du jeu, mettre ce champ à jour, incrémenter la version du mod et renommer son dossier (`tools/Test-Mods.ps1` le vérifie).
- Versionner chaque mod dans son `info.json`, nommer son dossier `<name>_<version>` et consigner ses changements dans son `changelog.txt` au format Factorio, plutôt qu'un `CHANGELOG.md` de dépôt, parce que chaque mod est publié et installé seul.
- Préfixer les mods de Plopanol par `Plop-` à la racine (`name` d'`info.json`, dossier, clés `[mod-name]` et `[mod-description]` des locales), parce que le préfixe évite les collisions sur le portail des mods.
- Ranger un mod tiers dans `third-party/<name>_<version>/` sans le renommer, auteur et licence d'origine conservés, hors Git (`.gitignore`), parce que la licence MIT du dépôt ne couvre pas le travail d'autrui ([ADR-001](docs/adr/ADR-001-mods-tiers-non-publies.md)) ; vérifier les dépendances optionnelles (`? Mod`) qu'il utilise sans garde.
- Citer la documentation Factorio par lien, jamais par copie, parce qu'une copie se périme et relève d'une autre licence ([ADR-002](docs/adr/ADR-002-documentation-factorio-par-liens.md)).
- Vérifier un prototype (`prototypes.item[...]`, `prototypes.equipment[...]`) avant de l'utiliser, parce que la configuration de mods varie ([référence API](docs/factorio-api.md)).
