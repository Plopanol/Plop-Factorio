# Instructions des agents — Plop-Factorio

Ce fichier fait foi pour tout le dépôt ; `CLAUDE.md` l'importe et n'ajoute rien.

<!-- commun: socle v6 ; profil leger -->

<!-- socle:debut v6 -->
## Socle commun Plop (v6)

Bloc recopié à l'identique depuis `../_modele-projet/SOCLE-COMMUN.md` ; ne pas le modifier dans un projet, parce que la synchronisation suivante l'écraserait. Une contradiction entre une règle du projet et le socle se tranche une fois, par l'utilisateur, jamais par l'agent : l'inscrire dans `docs/QUESTIONS.md`.

### Organisation en trois étages

- Ranger chaque contenu à son étage : `AGENTS.md` pour les invariants et les renvois, les skills (`.agents/skills/`) pour les procédures (démarrer, clôturer, signaler un bug, décider, livrer, capitaliser, maintenir les docs), `docs/` pour la connaissance, parce qu'une procédure placée dans `AGENTS.md` est relue à chaque session sans servir.
- Tenir `AGENTS.md` sous 100 lignes hors blocs communs et y renvoyer aux ADR plutôt que recopier leur contenu, parce qu'une règle recopiée diverge de sa source.
- Écrire une règle sous la forme « faire X, parce que Y », sans historique ni mesure ; dates, incidents et chiffres vont, datés, dans l'ADR ou dans le coffre, parce qu'ils vieillissent et alourdissent la lecture.
- Ne pas écrire en prose une règle qu'un outil vérifie (formateur, linter, hook, script) : citer l'outil ou sa configuration, parce que l'outil fait foi.
- Réserver l'emphase aux deux ou trois vrais interdits du projet, parce qu'une emphase généralisée n'en signale plus aucun.
- Avant d'ajouter une règle, chercher laquelle retirer ; chaque `AGENTS.md` est relu tous les trimestres (skill `maintenir-docs`), parce que les règles s'accumulent sans se périmer seules.
- Une section dont le titre finit par « (Codex uniquement) » ou « (Claude uniquement) » ne s'applique qu'à cet outil, parce que le même `AGENTS.md` sert aux deux.

### Déclaration et profils

- La ligne placée sous le titre d'`AGENTS.md`, par exemple `<!-- commun: socle v6 ; profil complet ; langages rust slint ; modules livrable actifs -->`, déclare les blocs communs ; `Sync-Commun.ps1` les recopie ou les contrôle, avec `CLAUDE.md`, les skills, la configuration commune et les outils communs (`tools/commun/`). Ne pas modifier un bloc balisé à la main, parce que la copie suivante l'écraserait.
- Le profil, `léger` ou `complet`, se déclare sur cette ligne ; son module fixe ce qui distingue les deux. Les registres sont présents dans les deux profils.
- `## Projet` contient obligatoirement le champ `Version : <fichier>`, source unique de la version, parce que livrable, changelog et clôture la lisent au même endroit.

### Lecture et autorités

- Partir de `docs/PROJECT-MEMORY.md`, carte non normative qui porte les routes de lecture, puis lire seulement les index et fiches liés au travail, parce que charger toute la documentation coûte sans éclairer. Aucune liste « à lire avant de coder » ailleurs.
- Chaque information a une seule autorité : la modifier là, avec ce qui l'affiche (index, mémoire), dans le même changement que le code, et y renvoyer ailleurs, parce que deux copies divergent. Si la mémoire contredit une autorité, l'autorité prévaut.
- Une ADR acceptée fait foi. Le cadrage initial est historique ; ses solutions ne sont pas des décisions.
- `docs/archive/` et les documents déclarés historiques ne se lisent que sur renvoi explicite.
- Les lignes ci-dessous valent dans tout projet ; la section `## Autorités propres` d'`AGENTS.md` n'ajoute que les siennes.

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
| Leçons transverses | `../_modele-projet/memory/INDEX.md` |
| Documents historiques | `docs/archive/INDEX.md`, sur renvoi uniquement |

### Décisions, questions et dette

- Ne jamais transformer une hypothèse en décision : ouvrir une question dans `docs/QUESTIONS.md`, attendre l'arbitrage de l'utilisateur pour l'implémentation qui en dépend et poursuivre les travaux indépendants, parce qu'une décision implicite se découvre trop tard.
- Ne pas rediscuter une ADR acceptée sans information nouvelle ou blocage démontré, parce que son arbitrage a déjà eu lieu.
- Réserver une nouvelle ADR aux choix durables et structurants, avec un titre de 8 mots au plus, parce qu'un registre de micro-décisions ne se lit plus.
- Inscrire un défaut conservé volontairement dans `docs/DETTE.md` et une idée hors périmètre dans `docs/BACKLOG.md`, sans l'implémenter d'office.
- Garder `docs/QUESTIONS.md`, `docs/DETTE.md`, `docs/BACKLOG.md` et `docs/bugs/WORKFLOW.md` présents, même vides, parce que l'agent doit toujours savoir où écrire.

### Tâches et anomalies

- Un travail : fiche `docs/tasks/TASK-XXX-description.md` ; une anomalie : `docs/bugs/BUG-XXX-description.md` ; une décision : `docs/adr/ADR-XXX-description.md` ; chacune avec une ligne dans l'`INDEX.md` de son dossier. Identifiants à trois chiffres, séquentiels, jamais réutilisés ni renumérotés ; description courte en minuscules et tirets.
- Ne pas renommer ni déplacer une fiche, hors renommage unique des fiches héritées par script, parce que liens et historique Git en dépendent. Les dossiers `archives/` existants restent en place.
- La fiche fait foi pour le statut ; l'index l'affiche.
- Statuts autorisés :
  - TASK : À cadrer, À faire, En cours, Bloquée, À valider, Terminée, Reportée, Abandonnée.
  - BUG : Signalé, Confirmé, En cours, Bloqué, Corrigé à vérifier, Clos, Doublon, Rejeté.
  - ADR : Proposée, Acceptée, Remplacée par ADR-XXX, Rejetée, Obsolète.
- `À valider` signifie implémenté, en attente de la validation décrite dans la fiche. `Terminée` et `Clos` exigent tous les critères satisfaits et une preuve datée dans la fiche ; `Corrigé à vérifier` n'est jamais `Clos`. Un défaut conservé passe à `Clos` avec un lien vers son entrée de `docs/DETTE.md`.
- Priorité d'une TASK : Haute, Normale, Basse. Gravité d'un BUG : Bloquante, Majeure, Normale, Mineure.
- Clore une tâche en mettant à jour la fiche, son index et la `Prochaine tâche` (skill `cloturer-tache`) ; aucun `JOURNAL.md`, parce que la fiche et Git portent déjà l'historique.
- Sur Windows, la clôture d'une tâche qui a utilisé Gradle inclut l'arrêt des daemons de build selon le skill `cloturer-tache`.

### Session de travail

- Examiner l'état Git au démarrage et préserver les changements qui ne viennent pas de l'agent, parce qu'ils appartiennent à l'utilisateur.
- Se limiter à la tâche autorisée et à une tranche vérifiable, sans étendre le périmètre, parce qu'un changement borné se contrôle et se défait.
- Faire valider une approche non triviale par le mode plan de l'outil, parce qu'un plan validé évite de défaire du travail.
- Ne toucher `docs/PROJECT-MEMORY.md` que si une route de lecture change, parce que c'est une carte, pas un journal.
- Séparer contrôles réussis, échoués et non exécutés ; ne jamais déclarer terminé ce qui reste à valider.
- Valider manuellement ce qui touche un écran ou un comportement visible : construire, puis demander explicitement le test à l'utilisateur en listant écrans, actions et résultats attendus, parce que les tests d'UI automatisés sont fragiles. Pas de test d'UI automatisé par défaut.

### Sous-agents

Pour tout agent qui en délègue un autre, parce qu'un sous-agent repart à froid et relit ce que l'appelant a déjà lu : brief compact (fichiers, décisions prises, contraintes) plutôt que des chemins à explorer ; fan-out limité, sans réexplorer une zone connue ; rapport borné (résultat, fichiers, contrôles, écarts), sans journal ni sortie recopiée ; une session par tranche, arrêtée au prochain point commitable. Avant de déléguer des lots, identifier leurs dépendances et leurs critères de validation, parce qu'un lot délégué sans eux ne peut être ni ordonné ni contrôlé ; fixer explicitement le modèle et l'effort de chaque sous-agent selon la difficulté du lot, parce que la valeur héritée surpaie un lot simple ou sous-dimensionne un lot difficile. Mesures et seuil : `../_modele-projet/memory/agents/cout-sous-agents.md` et `une-session-par-tranche.md`.

### Mémoire commune (coffre)

- Avant un travail de toolchain, de build, de langage, de livrable ou d'outillage agent, lire `../_modele-projet/memory/INDEX.md`, puis seulement les fiches des thèmes concernés, parce que leurs pièges y sont déjà résolus. Le coffre se consulte par ce chemin relatif, depuis la racine du projet ; c'est la seule exception au principe « recopié, jamais importé ».
- Quand un blocage empêche de poursuivre ou de valider le travail, le consigner dans `../_modele-projet/memory/` et mettre à jour `../_modele-projet/memory/INDEX.md` avec le skill `capitaliser-lecon`, même si la résolution reste ouverte, parce que les agents suivants doivent pouvoir reprendre le diagnostic.
- Une leçon utile à un autre projet devient une fiche du coffre (skill `capitaliser-lecon`, commit `docs(memoire): …` dans `_modele-projet`) ; une leçon propre au projet reste dans le projet (ADR, DETTE, BUG, PROJECT-MEMORY).
- Le coffre fait foi ; la mémoire automatique de Claude ne garde que des pointeurs, parce qu'elle échappe aux autres outils et aux autres projets. Une fiche fausse passe au statut `faux`, puis sort de l'index.

### Git et version

- Travailler sur une branche `task/XXX-description` ou `bug/XXX-description`, fusionnée dans la branche principale après les contrôles, parce que la branche principale doit rester saine ; une branche non fusionnée trouvée au démarrage se traite par le skill `demarrer-tache`.
- Chaque tâche ou correction a son propre commit (un par lot pour une tâche découpée), sans autre tâche ni changement non lié, parce qu'un commit petit et ciblé se relit et se défait seul.
- Conventional Commits : `type(portée): sujet` en français, à l'impératif, sans point final ; types usuels `feat`, `fix`, `docs`, `refactor`, `test`, `perf`, `build`, `chore`. Le corps référence la TASK ou le BUG.
- Ni push ni réécriture d'historique publié sans demande explicite.
- Versionner en SemVer ; incrémenter le correctif à la clôture de toute tâche ou correction de bug qui touche le code et mettre à jour `CHANGELOG.md` dans le même commit, parce que chaque état doit rester identifiable.

### Code

- Identifiants et commentaires de code en anglais ; documentation, interface et commits en français.
- Commenter le pourquoi, jamais le quoi ; une doc-comment courte est admise sur une API publique, parce que le code dit déjà ce qu'il fait.
- Textes visibles en français, issus d'un catalogue ou des données, jamais concaténés, parce qu'une phrase assemblée casse la grammaire.
- Formatage et lint officiels du langage, zéro avertissement, appliqués par le hook pre-commit commun ; les commandes sont dans le module de langage.
- Ne pas arrêter le programme sur une erreur récupérable ; erreurs typées avec contexte, jamais avalées, journalisées par un logger, parce qu'une erreur muette se diagnostique trop tard.
- Injecter temps, hasard, identifiants et I/O dans le code métier, parce que les tests doivent être déterministes.
- Garder le cœur métier indépendant de l'UI et des API externes, parce qu'il se teste seul et survit à un changement d'interface.
- Tout correctif reçoit un test de non-régression, parce qu'un défaut corrigé sans test revient.
- Justifier toute nouvelle dépendance (besoin, licence, maintenance) dans le commit ou l'ADR ; versionner le fichier de verrou ; épingler la version exacte des frameworks UI ; n'ajouter aucune dépendance pour une étape future, parce que chaque dépendance est une dette.

### Stockage de l’application

- Ancrer tous les chemins d’écriture fixés par l’application, y compris ses valeurs par défaut et celles de ses bibliothèques, dans son dossier d’installation ou ses sous-dossiers, parce qu’un livrable doit pouvoir être déplacé, sauvegardé ou supprimé avec son état. Cette règle couvre la configuration, les journaux, les données, les caches, les sauvegardes et les fichiers temporaires. Les chemins fixés ou utilisés par défaut ne doivent pointer ni vers `%APPDATA%`, `%LOCALAPPDATA%`, `%USER%` ou `%USERPROFILE%`, ni ailleurs hors du dossier de l’application. Un emplacement externe est autorisé si l’utilisateur le choisit explicitement dans la configuration, l’interface ou les arguments de lancement. Les raccourcis `.lnk` créés dans le dossier Démarrage de Windows à la demande de l’utilisateur sont autorisés, parce qu’ils utilisent le mécanisme de lancement à l’ouverture de session prévu par Windows.

### Environnement et contrôles

- Tous les projets sont sous Windows : scripts en PowerShell 7 (`pwsh`), outils documentaires communs en Node (`.mjs`), qui est un prérequis.
- Ranger les outils du projet dans `tools/`, sauf exception déclarée dans `## Règles propres au projet`. Les outils communs y sont recopiés dans `tools/commun/` et appelés par ce chemin relatif, jamais par chemin absolu, parce que le hook pre-commit et le bac à sable de Codex, limité au dépôt, doivent pouvoir les lancer.
- Déclarer deux commandes dans `## Commandes et contrôles` d'`AGENTS.md`, leur seule autorité : la vérification rapide (moins de 2 minutes, avant chaque commit) et le contrôle complet (une fois par tâche, avant fusion), parce que l'agent doit savoir quoi lancer sans chercher.
- La section `## Commandes et contrôles` de `docs/06-CONVENTIONS.md` ne contient que les autres commandes (lancement, construction, outils), sans répéter ces deux-là, parce qu'une commande n'a qu'une autorité ; en profil léger, tout est dans `AGENTS.md`.
- Un commit qui ne touche que la documentation est dispensé de la vérification rapide du code ; le hook pre-commit commun contrôle tout de même la documentation.

### Communication

- Répondre de façon concise, sans politesse ni préambule ; après une modification, rendre compte du résultat, des fichiers touchés et des contrôles passés, échoués et non exécutés, en signalant hypothèses et blocages, parce que l'utilisateur décide sur ce compte rendu.
<!-- socle:fin -->

<!-- profil-leger:debut v6 -->
## Profil léger (commun)

Pour un petit projet : une seule phase, peu de couches, des tâches qui tiennent en une session.

- Documents : `AGENTS.md`, `CLAUDE.md`, `docs/PROJECT-MEMORY.md` et les registres du socle ; pas de documents numérotés, parce que finalité, stack, version et commandes tiennent dans `AGENTS.md`.
- La `Prochaine tâche` est une section en tête de `docs/tasks/INDEX.md` : un seul lien vers la prochaine tâche exécutable, ou uniquement « Aucune tâche planifiée. », parce que le profil n'a pas de roadmap.
- Fiches de tâche au gabarit simple, en une session. Une tâche qui exige des lots ou un document numéroté signale que le projet a grandi : proposer à l'utilisateur le passage au profil complet.
<!-- profil-leger:fin -->

## Projet

- Finalité : recueil de mods Factorio de Plopanol (`Plop-*`) publié sur GitHub ; mods tiers adaptés localement dans `third-party/`, non publiés ([ADR-001](docs/adr/ADR-001-mods-tiers-non-publies.md)).
- Stack et cibles : Lua (API Factorio), `info.json`, locales `.cfg` ; Factorio 2.1, avec ou sans Space Age.
- Version : `info.json` de chaque mod ; pas de version de dépôt, chaque mod évolue seul.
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
