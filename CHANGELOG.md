## Unreleased

- Clarifie l'autorisation continue des éditions réversibles demandées et réserve les questions utilisateur aux décisions réellement humaines, sans prétendre contourner les permissions natives de Codex ou Claude Code.
- Répare les points d'entrée shared absents et résout la release active depuis `.workspace.toml` même si le script de réparation a été copié dans le projet; le validateur suit la même résolution pour Codex et Claude.
- Active la release versionnée avant de réparer et valider le point d'entrée pendant la synchronisation, tout en conservant le rollback transactionnel en cas d'échec.

## 2.1.24 - 2026-12-28

- Corrige le démarrage shared quand le script de réparation est copié dans le projet et que le point d'entrée est absent ou symbolique; résout la release depuis `.workspace.toml`, restaure uniquement les liens gérés et ajoute une régression Codex/Claude.

## 2.1.23 - 2026-12-27

- Rend la finalisation des Goals annulés idempotente et distincte d'une livraison; les hooks ne réactivent pas un Goal explicitement annulé.
- Conserve le diagnostic du garde dans les réponses Stop et ne supprime plus un verrou runtime ambigu.
- Vérifie les obligations du work item courant jusqu'à la clôture, y compris quand son statut de carte est déjà terminé.
- Résout séparément la racine du kit, du projet et du worktree pour le démarrage, les obligations et les contrôles de push.
- Ajoute des scénarios Codex et Claude pour annulation, clôture, sélection du work item, reprise et verrous.
- Refuse une clôture si la CI n’est pas reliée par une preuve au SHA réellement poussé; réconcilie l’annulation sans réactiver le Goal natif.
- Résout le synchroniseur shared depuis son fichier cible et refuse une archive dont `VERSION` ou `KIT.toml` diffère de la version distante vérifiée.
- Crée et vérifie le dossier réel de la release shared, conserve l’ancien chemin comme lien de compatibilité, sauvegarde les cibles préexistantes et garde les runtimes locaux dans le projet consommateur. Les chemins relatifs historiques sont résolus depuis le projet.

## 2.1.22 - 2026-12-20

- Corrige la résolution du chemin physique des scripts de réparation lorsqu'ils sont invoqués via un lien symbolique depuis une installation shared Codex ou Claude.
- Répare le point d'entrée de projet géré sans le remplacer par un fichier local et ajoute une régression des deux orchestrateurs.

## 2.1.21 - 2026-12-20

- Corrige la résolution de la racine Git dans l’auto-réparation runtime Codex et Claude pour éviter la concaténation de chemins.
- Rend les scripts auto-repair exécutables afin que SessionStart lance réellement la réparation du runtime.
- Ajoute une régression couvrant le contexte Git, les permissions de script et les deux orchestrateurs.

## 2.1.20 - 2026-12-20

- Ajoute un secours par fetch Git limité dans le temps pour lire la version distante et récupérer le kit lorsque raw.githubusercontent.com, GitHub CLI ou l’archive HTTP échouent.
- Vérifie que la version du commit récupéré correspond à celle déjà contrôlée avant d’appliquer les fichiers.
- Conserve le kit local en cas d’échec et nettoie les répertoires temporaires; couvre les chemins de contrôle et d’archive pour Codex et Claude.

## 2.1.19 - 2026-12-20

- Remplace l'édition in-place risquée des points d'entrée partagés par une réparation atomique de leur cible régulière.
- Répare les liens symboliques managed qui pointent vers une ancienne version et préserve tout lien externe au registre partagé.
- Rend les validateurs Codex et Claude stricts sur la cible active et sur l'unique marqueur de version.
- Ajoute des scénarios isolés pour le lien shared périmé, le marqueur périmé et le point d'entrée régulier.

## 2.1.18 - 2026-12-19

- Sépare explicitement la vérification d'accès à la source du kit, aux Issues GitHub, aux Projects, aux PR et au push.
- Exige une relecture vérifiée d'une Issue avant d'annoncer qu'un Goal lui est rattaché; garde une référence locale en attente sans dupliquer l'Issue.
- Vérifie le Goal natif dans son scope avant création; l'absence d'une entrée runtime seule ne permet pas de créer un Goal supplémentaire.
- Ajoute des tests de contrat pour ces indépendances et garde-fous.

## 2.1.17 - 2026-12-19

- Rend la livraison automatique de `.workspace.toml` réentrante quand la branche locale `chore/kit-update-<version>` subsiste après une tentative échouée.
- Réutilise uniquement une branche existante dont l'historique et le diff correspondent au changement de manifeste attendu; sinon, crée une branche de récupération sans toucher au worktree occupé.
- Détecte une PR déjà ouverte pour éviter de la créer une seconde fois.
- Ajoute des tests d'intégration avec dépôt Git distant temporaire pour les branches réutilisables et occupées.

## 2.1.16 - 2026-12-18

- Rend la récupération du contrôle navigateur concrète et commune à Codex et Claude, avec distinction entre navigateur installé, Playwright, capacité réellement exposée, session et permissions.
- Répare ou réattache uniquement la session et l'onglet ciblés, puis effectue une vérification bornée sans fermer la session utilisateur ni interrompre la conversation.
- Choisit Playwright, un connecteur ou une API selon la preuve attendue et interdit de présenter une voie alternative comme contrôle de Chrome utilisateur.
- Ajoute des scénarios de non-régression pour l'intégration absente, l'onglet périmé, la preuve Playwright et l'arrêt des tentatives répétitives.

## 2.1.15 - 2026-12-18

- Corrige le repli local Codex et Claude lorsque la vérification distante échoue avant le lancement du synchroniseur.
- Ajoute un secours par GitHub CLI si l’accès à `raw.githubusercontent.com` échoue, ainsi qu’une temporisation des nouvelles tentatives après un échec réseau.
- Ajoute des scénarios exécutables de démarrage hors ligne, de reprise via GitHub CLI et de repli sans boucle.

- Aligne les Skills Trello et GitHub Projects sur un contrat commun, avec quatre statuts cohérents, labels nommés, contenu français et une seule PR finale par carte.
- Ajoute un validateur de manifestes et de relevés distants livré dans Codex et Claude, avec des tests contre les champs manquants, les états incohérents et les preuves périmées.
- Rend le contrôle pré-push conscient des étapes : les portes locales restent strictes, tandis que les portes d’intégration et de livraison restent en attente jusqu’aux preuves de PR, de CI et de fusion.

## 2.1.14 - 2026-12-11

- Corrige la lecture des runtimes historiques à clés répétées dans les gardes et validateurs; la dernière valeur est lue sans pipeline `sed | head` susceptible de s'arrêter sur `SIGPIPE`.
- Ajoute des scénarios Codex et Claude couvrant les anciennes entrées mixtes et les valeurs canoniques les plus récentes.

## 2.1.13 - 2026-12-10

- Corrige la libération des verrous de démarrage Codex et Claude, qui restaient bloqués par leur fichier PID.
- Récupère les verrous périmés en vérifiant le processus propriétaire, sans supprimer les verrous actifs ou ambigus.
- Place le verrou de synchronisation hors du dossier remplacé par `rsync --delete` et ajoute un délai borné avec diagnostic exploitable.

## 2.1.12 - 2026-12-06

- Stabilise les questionnaires interactifs avec une clé persistante, l'affichage complet des choix, le réaffichage idempotent et la preuve de livraison en secours texte.
- Conserve le statut réel du Goal natif sans le déclarer actif à partir d'un identifiant local; le fallback est explicite et respecte une pause réellement demandée.
- Autorise uniquement les lectures indépendantes sûres pendant l'attente utilisateur et maintient les mutations dépendantes sous verrou.
- Lie les preuves Playwright au SHA servi, au build, à la route, au viewport et à la capture réelle; refuse les preuves périmées et distingue le rendu synthétique de l'authentification réelle.
- Réserve le dossier de conception complet à l'initialisation et aux cartes dédiées; les features cadrées ne rouvrent que les décisions touchées.
- Réalise les refontes multi-écrans depuis un brief visuel unique, avec implémentation groupée et une revue Playwright finale.
- Empêche le preflight de bloquer les features en cours sur une readiness globale sans rapport avec le work item.
- Regroupe les contrôles responsive en fin de lot et limite les revalidations aux routes et états touchés.

## 2.1.11 - 2026-12-04

- Aligne les consignes de promotion Git pour réserver `main` à une demande explicite et interdire toute fusion avant la fin réussie de la CI requise.
- Unifie les statuts à quatre étapes pour GitHub Projects et Trello, avec les noms natifs GitHub préservés et les listes Trello en français.
- Réécrit les guides d'installation et de contribution, clarifie les limites de compatibilité et restaure un historique de versions dédupliqué à partir des tags.
- Met à jour la carte documentaire et les contrats de clôture pour le gestionnaire de suivi sélectionné.

## 2.1.10 - 2026-12-04

- Limite à 30 secondes par défaut la synchronisation du kit au démarrage, l’exécute dans un groupe de processus isolé et arrête aussi ses descendants avant le fallback local.
- Intègre toute la suite des tests shell dans un seul runner CI afin qu’aucun contrat existant ne soit omis.
- Corrige les tests qui vérifiaient des formulations historiques au lieu des contrats actuels.
- Complète le guide d’installation avec le rôle des clés Langfuse et leur stockage local.

## 2.1.9 - 2026-12-04

- Corrige les manifestes d’outils TSV et valide désormais leur structure réelle.
- Aligne le bootstrap Codex et Claude pour exiger un accord interactif persisté avant installation.
- Sépare les prérequis de session des outils de tâche pour éviter les installations et blocages inutiles au démarrage.
- Installe Python 3.12 et uv dans le registre partagé après accord, puis vérifie la version dans les scripts.
- Refuse une initialisation avant toute mutation si Python 3.11+ reste absent.
- Ajoute des scénarios isolés pour le consentement, le provisionnement partagé et l’absence de modifications partielles.
- Ajoute les tests du registre central à la CI et corrige les consignes Git source qui pointaient vers `develop`.
- Supprime les puces dupliquées de la section 2.1.3.

## 2.1.8 - 2026-12-04

- Automatise le démarrage contrôlé et la vérification de disponibilité de Langfuse local ou VPS.
- Ne télécharge aucun compose distant et ne crée aucun secret automatiquement.

## 2.1.7 - 2026-12-04

- Ajoute une commande de configuration Langfuse pour les projets déjà installés, sans réinitialisation.
- Ajoute les scénarios de bascule local, VPS et désactivation avec conservation des secrets locaux.

## 2.1.6 - 2026-12-04

- Ajoute le choix d'observabilité Langfuse désactivée, locale ou VPS à l'installation shared.
- Génère une configuration non secrète et un exemple de variables sans exposer de clé.
- Documente le déploiement Docker local, le VPS HTTPS, la rétention et la preuve de réception d'une trace.
- Ajoute la politique Langfuse dans les distributions Codex et Claude.

## 2.1.5 - 2026-12-03

- Parallélise les demandes intermédiaires indépendantes sans suspendre le Goal principal.
- Sérialise uniquement le lot en conflit et reprend automatiquement l action principale.
- Ajoute un test CI dédié à cette orchestration.
- Ajoute une récupération manuelle `workflow_dispatch` lorsque GitHub ne crée pas automatiquement le run PR.

## 2.1.4 - 2026-12-03

- Empêche un message intermédiaire de faire disparaître un questionnaire interactif non résolu.
- Rend le code `waiting-for-user` obligatoire après l'émission et conserve la question dans le runtime.
- Ajoute un test de verrou interactif pour Codex et Claude.

## 2.1.3 - 2026-12-03

- Rend les échecs de synchronisation traçables avec une cause, une phase, un code de sortie, des horodatages et une sortie non vide.
- Conserve un diagnostic structuré lors du fallback local au lieu d'un simple marqueur `failed`.

## 2.1.2 - 2026-12-01

- Impose Playwright exclusivement pour les captures, comparaisons et preuves de rendu visuel.
- Interdit de considérer une inspection manuelle du navigateur comme preuve, sauf demande explicite.
- Ajoute une politique visuelle dédiée, son chargement par les agents frontend, QA et coordinateur, ainsi qu'un test de non-régression.

## 2.1.1 - 2026-11-30

- Réessaie automatiquement la synchronisation shared après un échec temporaire au lieu de bloquer définitivement le projet.
- Augmente le délai de synchronisation de démarrage et conserve un délai de reprise contrôlé.
- Applique le même comportement de mise à jour automatique à Codex et Claude.
- Ajoute la validation syntaxique des deux portes de démarrage.

## 2.1.0 - 2026-11-29

- Introduit le contrat de construction rapide en quatre phases `discover`, `build`, `verify`, `deliver`.
- Réutilise les empreintes, Goals, rapports et décisions déjà validés au lieu de recommencer les analyses.
- Borne explicitement les passes, spécialistes, cycles de correction, audits et PR.
- Renforce les modes `intake-fast`, `feature`, `global-feature` et `audit`.
- Ajoute un test de scénario dédié à l orchestration 2.1.

## 2.0.37 - 2026-11-29

- Ajoute les modes `intake-fast`, `quick-fix`, `feature`, `global-feature` et `audit`.
- Empêche une demande courante de déclencher automatiquement un audit exhaustif.
- Borne les inventaires, cycles de correction et audits complets par work item.
- Ajoute un test de scénario commun Codex et Claude pour le routage proportionné.

## 2.0.36 - 2026-11-29

- Ajoute un mode de refonte frontend globale pour traiter plusieurs dashboards comme une seule feature.
- Autorise plusieurs agents frontend sur des lots non recouvrants après construction du socle partagé.
- Borne les corrections à deux cycles et interdit les audits répétés sans changement d état.
- Ajoute un scénario de test Codex et Claude pour empêcher les audits page par page pendant l implémentation.

## 2.0.35 - 2026-11-29

- Ajoute un pipeline frontend obligatoire avec refonte desktop avant QA responsive.
- Exige une délégation réelle à frontend et une reconstruction Docker depuis le SHA observé.
- Regroupe l audit visuel final et ajoute un test de non-régression Codex et Claude.

## 2.0.34 - 2026-11-27

- Ajout d'un délai maximal de synchronisation au démarrage.
- Basculement automatique vers le kit local en cas de synchronisation lente ou échouée.
- Ajout d'un coupe-circuit par session pour éviter les relances en boucle.
- Ajout d'un test de non-régression Codex et Claude.

## 2.0.33 - 2026-11-27

- Corrige le deadlock `rsync` causé par une sauvegarde placée dans le dossier source du kit.
- Place la sauvegarde dans un répertoire temporaire externe et libère le verrou après chaque issue.
- Corrige la synchronisation Claude afin d'éviter une cible `.claude/.claude` imbriquée.
- Ajoute un test d'isolation des sauvegardes Codex et Claude.

## 2.0.32 - 2026-11-26

- Fiabilise les questions interactives persistantes dans Codex et Claude.
- Persiste les questions et choix avant affichage, valide les réponses et refuse les doublons.
- Rend la reprise après interruption et la résolution idempotente.
- Ajoute un scénario de test avec choix invalides, reprise et caractères spéciaux.

## 2.0.31 - 2026-11-24

- Renforce la récupération autonome des outils et du navigateur.
- Impose une correction immédiate, une alternative vérifiable et une limite de deux échecs identiques.
- Empêche l'indisponibilité du navigateur de bloquer les tâches indépendantes.
- Ajoute les tests de non-boucle et met à jour la documentation Codex et Claude.

## 2.0.30 - 2026-11-24

- Renforce la séparation des rôles dans Codex et Claude avec le registre officiel obligatoire.
- Refuse les substitutions du Coordinateur, les rôles inconnus et les threads incohérents.
- Exige un rapport attendu pour chaque agent additionnel déclaré.
- Ajoute des tests de non-régression sur la délégation réelle.

## 2.0.29 - 2026-11-24

- Centralise la continuation autonome et la classification des blocages.
- Interdit l'attente d'un message « continue » lorsqu'une action est autorisée.
- Rend obligatoire le routage spécialiste, les alternatives et l'enchaînement des cartes GitHub Projects et Trello.
- Ajoute les tests de parité de la politique d'autonomie.

## 2.0.28 - 2026-11-24

- Ajoute une auto-réparation runtime commune à Codex et Claude.
- Bootstrappe, normalise et valide automatiquement un état absent ou incohérent.
- Préserve les liens symboliques shared des fichiers d'entrée.
- Conserve les traces de validation dans le projet consommateur.
- Ajoute les scénarios de régression correspondants.

## 2.0.27 - 2026-11-24

- Ajoute un guide complet pour l'installation shared uniquement.
- Documente le registre commun, les cahiers externes, les projets existants et les mises à jour.
- Supprime des README la procédure obsolète de copie locale manuelle.

## 2.0.26 - 2026-11-24

- Étend l'interface interactive à toute demande adressée à l'utilisateur par n'importe quel agent.
- Interdit les demandes libres dans le chat pour les décisions, validations, accès, blocages ou informations manquantes.
- Renforce la continuité afin qu'aucun agent ne puisse suspendre ou clôturer un Goal sans demande structurée persistée.

## 2.0.25 - 2026-11-24

- Corrige le chemin de persistance des questionnaires pour écrire dans le `.codex` ou `.claude` du projet courant.
- Aligne les scripts de création et de résolution des réponses Codex et Claude.
- Ajoute la preuve comportementale qu'une question ne peut pas être perdue entre deux messages.

## 2.0.24 - 2026-11-24

- Rend l'interface interactive structurée obligatoire pour les questions d'initialisation.
- Persiste chaque questionnaire avec un identifiant, bloque la suite et reprend automatiquement après résolution.
- Ajoute le script Claude manquant, la politique commune et le test de scénario Codex/Claude.

## 2.0.23 - 2026-11-24

- Ajoute une politique commune obligatoire à tous les agents Codex et Claude.
- Vérifie automatiquement la cohérence des modèles, skills, contrats et politiques de chaque agent.
- Renforce les frontières de rôle, les preuves, la gestion des blocages et la cadence des audits.
- Ajoute un test de parité complet entre les deux distributions.

## 2.0.22 - 2026-11-24

- Corrige le profil modèle et les compétences de l'agent SEO pour utiliser uniquement des profils et skills réellement présents.
- Ajoute une politique complète SEO, GEO et E-E-A-T avec périmètre, preuves, sources, revalidation et interdictions anti-fabrication.
- Enregistre l'agent dans les inventaires et contrats spécialistes Codex et Claude.
- Ajoute un test dédié qui vérifie le profil, les skills, la politique et le routage SEO.

## 2.0.21 - 2026-11-24

- Ajoute l'agent spécialisé SEO, GEO et E-E-A-T pour les contenus publics et les interfaces trouvables et crédibles.
- Route automatiquement les demandes de référencement, moteurs génératifs, auteur et confiance vers ce spécialiste.
- Impose des sources vérifiées et interdit les promesses de classement, faux signaux d'autorité et données structurées trompeuses.

## 2.0.20 - 2026-11-24

- Renforce l'agent frontend avec une politique obligatoire de refonte sur composition indépendante.
- Impose une architecture modulaire, réutilisable et vérifiable au lieu de composants monolithiques ou de retouches superficielles.
- Regroupe les audits navigateur, responsive et accessibilité en passe finale pour accélérer l'implémentation sans réduire la preuve de livraison.
- Ajoute un test de parité du contrat frontend Codex et Claude.

## 2.0.19 - 2026-11-19

- Supprime automatiquement les branches de travail locales et distantes après fusion vérifiée dans dev ou develop.
- Protège les branches principales et refuse le nettoyage si la branche n est pas réellement fusionnée ou si le worktree est sale.

## 2.0.18 - 2026-11-19

- Isole les conversations par scope persistant lié au Goal, à la branche et au work item.
- Empêche une conversation de réutiliser silencieusement l état d une autre branche.
- Ajoute un manifeste de session et un test d isolation Codex/Claude.

## 2.0.17 - 2026-11-19

- Récupère les verrous de démarrage abandonnés après interruption ou processus disparu.
- Évite de confondre une initialisation concurrente réelle avec un verrou périmé.

## 2.0.16 - 2026-11-19

- Ajoute l agent juriste pour les recherches juridiques sourcées et la qualification prudente des obligations.
- Route automatiquement les demandes juridiques applicables sans confondre recherche documentaire et avis d avocat.

## 2.0.15 - 2026-11-18

- Rend obligatoire la livraison de `.workspace.toml` lorsqu il est modifié ou en attente dans le lot courant.
- Aligne le contrat d entrée Codex sur la version publiée.

## 2.0.14 - 2026-11-18

- Sérialise le bootstrap de session par projet pour éviter les reprises concurrentes entre fenêtres.
- Protège le registre d'outils partagé contre les écritures concurrentes et ajoute un test de concurrence.

## 2.0.13 - 2026-11-18

- Rend le mode `quick-fix` prioritaire pour les corrections et modifications courantes.
- Diffère les audits lourds, responsive exhaustif et relectures indépendantes à la passe finale ou à une demande explicite.
- Clarifie le routage des agents pour éviter les audits longs pendant l'implémentation.

## 2.0.12 - 2026-11-18

- Réduit le coût local des contrôles de session grâce à un cache distant court et au réemploi du hash du kit lorsque sa version n’a pas changé.
- Conserve la vérification forcée avec `AGENTIC_KIT_CHECK_FORCE=1` et la validation complète après toute mise à jour.

- Étend les contrôles de credentials externes par familles de noms de variables exportées et aligne les hooks PermissionRequest sur les actions détectées, sans lire ni afficher leurs valeurs; documente l’opt-in et ses limites, et réaligne les gates executable/sandbox sur le comportement du hook.

- Bloque la génération de workflows hébergés pour une visibilité privée ou inconnue sans approbation explicite et preuve d’une limite d’usage, avec un délai maximal par job borné.
- Documente les champs d’attestation locale et précise qu’un timeout par job ne garantit pas un plafond de facturation mensuel.
- Désactive l’installation du workflow updater par défaut; dispatch manuel et calendrier explicite exigent tous deux les attestations de visibilité/facturation requises, et seul `--updates pr` planifie les exécutions. Les workflows préexistants ne sont ni supprimés ni migrés automatiquement.
- Limite les permissions du CI généré à `contents: read` et annule les exécutions obsolètes par workflow et référence.

- Aligne l’onboarding sur le gestionnaire choisi dans le profil : suivi local, GitHub Projects ou Trello, avec leurs capacités documentées.
- Normalise les statuts de travail à `Todo`, `In Progress` et `Done` dans les parcours GitHub Projects.
- Garde les tableaux Trello à trois colonnes et suit membres et phases dans les métadonnées de carte.

- Harmonise les statuts de suivi sur `Todo`, `In Progress` et `Done`; les états exceptionnels restent des étiquettes ou métadonnées.
- Fait primer le gestionnaire configuré et les limites spécifiques de tâche, et précise les checkpoints de relecture distante.
- Définit les runners GitHub standards comme choix par défaut et encadre l’usage explicite des runners auto-hébergés.
- Clarifie la priorité des substitutions de risque des modèles, la frontière d’interaction orchestrateur/scripts et la langue française des documents.

## 2.0.11 - 2026-11-14

- Réduit le contexte initial des Goals au work item, au manifeste, au runtime et aux preuves concernées.
- Interdit la réinjection complète de l historique et des anciens rapports.
- Génère automatiquement le manifeste de contexte au démarrage du Goal.

## 2.0.10 - 2026-11-14

- Distingue `budgetLimited` d'un blocage réel du projet.
- Préserve les preuves et indique la création d'un nouveau Goal comme prochaine action.
- Autorise la validation du runtime avec `native_goal_status: budget-limited`.

## 2.0.9 - 2026-11-07

- Harmonise tous les agents spécialistes avec les modes `quick-fix`, `feature` et `audit`.
- Réserve les audits exhaustifs aux cartes d audit, à la validation finale, aux risques critiques ou aux demandes explicites.
- Exige pour chaque affectation un mode, un périmètre, un livrable et une preuve rattachée au SHA observé.
- Empêche les relectures répétées sans changement d état ou de preuve.

## 2.0.8 - 2026-11-07

- Ajoute les modes `quick-fix`, `feature` et `audit`.
- Rend l'audit exhaustif, la relecture indépendante et la validation responsive globale conditionnels.
- Allège les livrables obligatoires des agents frontend et auditeur pendant l'implémentation.

## 2.0.7 - 2026-11-07

- Sépare les contrôles rapides de régression des audits complets.
- Regroupe les audits visuels, responsive, accessibilité, navigateur et indépendants en fin d'implémentation ou sur demande explicite.
- Empêche les relectures exhaustives répétées après chaque modification.
## 2.0.6 - 2026-11-07

- Corrige les faux blocages GitHub lorsque `gh api` fonctionne mais que `curl` échoue.
- Corrige la détection de branche d intégration du contrôle de frontière projet.

## 2.0.5 - 2026-11-07

- Renforce la détection Docker multi-contexte et son diagnostic.
- Évite de déclarer Docker indisponible lorsque Docker Desktop est accessible dans un autre contexte.

## 2.0.4 - 2026-11-06

- Autorise la reprise d initialisation sur un runtime terminé sans Goal actif.

## 2.0.3 - 2026-11-06

- Corrige l extraction du mode shared dans le diagnostic Codex.

## 2.0.2 - 2026-11-06

- Corrige la résolution de la racine Git dans le diagnostic shared.

## 2.0.1 - 2026-11-06

- Corrige le diagnostic du mode d'installation partagé Codex.
- Aligne les versions, manifestes et README sur 2.0.1.

## 2.0.0 - 2026-11-06

- Regroupe les audits lourds responsive, visuels, navigateur, accessibilité et performance en fin d implémentation.
- Conserve uniquement les contrôles rapides de non-régression pendant le développement.
- Ajoute des exceptions explicites pour une demande utilisateur, un risque critique ou une preuve nécessaire au choix technique.

## 1.18.2 - 2026-11-06

- Ajoute une validation de sécurité commune des rapports pour Codex et Claude.
- Expurge tokens, secrets, clés, chemins personnels et adresses e-mail avant publication.
- Couvre les entrées valides, les données sensibles et les formats invalides par des tests dédiés.

## 1.18.1 - 2026-11-06

- Ajoute un garde GitFlow testable pour imposer une branche dédiée, une seule PR finale par carte et la cible `dev` ou `develop`.
- Refuse les PR dupliquées, les branches protégées et les pushes directs vers `main` ou `master`.
- Ajoute les scénarios négatifs et l'exécution CI de cette vérification.

## 1.18.0 - 2026-11-06

- Rend les contrôles de budget Goal et de contexte agentique exécutables dans la CI.
- Ajoute les scénarios négatifs de dépassement des minutes, étapes, tokens, reprises et agents.
- Ajoute le mode strict de l audit de contexte.

## 1.17.9 - 2026-11-06

- Ajoute un registre central documenté et vérifiable pour les outils Codex et Claude.
- Contrôle la parité des manifestes, les doublons et les commandes déclarées dans la CI.
- Rend l emplacement et les règles d installation des outils explicites.

## 1.17.8 - 2026-11-06

- Renforce le correcteur local des rapports avec une résolution de chemin fiable dans Codex et Claude.
- Évite les faux blocages pour les rapports déjà résolus ou dupliqués.
- Étend la pagination, refuse les erreurs distantes silencieuses et rend l écriture de l outbox atomique.
- Ajoute les tests de reprise du correcteur local.

## 1.17.7 - 2026-11-06

- Rend la synchronisation shared transactionnelle avec verrou exclusif, phases d opération et rollback complet.
- Préserve les fichiers du projet consommateur, notamment `AGENTS.md`, et restaure le manifeste en cas d échec.
- Ajoute les contrôles de transaction aux scénarios de test.

## 1.17.6 - 2026-11-06

- Ajoute un scénario comportemental d initialisation idempotente et de reprise du Goal pour Codex et Claude.
- Corrige l initialisation du budget runtime et la persistance du statut natif lors de la réconciliation.
- Vérifie la préservation des fichiers existants et exécute le scénario dans la CI.

## 1.17.5 - 2026-11-05

- Ajoute une politique de documentation canonique pour limiter les fichiers redondants.
- Ajoute un audit de structure qui détecte artefacts, collisions de numérotation et croissance des preuves.
- Impose la consolidation des audits et l archivage des rapports temporaires dans les kits Codex et Claude.

## 1.17.4 - 2026-11-04

- Préserve un Goal natif actif lorsqu'un identifiant réel existe malgré un statut runtime `unavailable`.
- Reconstruit automatiquement `next_action` lorsqu'elle est absente.
- Ajoute une régression contre le deadlock de reprise observé dans Skkup.

## 1.17.3 - 2026-11-04

- Impose automatiquement la relecture complète du kit après chaque mise à jour.
- Signale au hook SessionStart les fichiers et politiques à recharger avant toute reprise.
- Conserve la suspension du travail projet jusqu'à validation du nouveau contexte.

## 1.17.2 - 2026-11-04

- Rend la synchronisation tolérante à l'indisponibilité DNS de raw.githubusercontent.com en testant ensuite l'API GitHub via gh.
- Distingue l'absence de canal de version vérifiable de l'impossibilité de télécharger l'archive.
- Ajoute le canal utilisé et une prochaine action explicite sans déclarer GitHub indisponible à tort.

## 1.17.1 - 2026-11-04

- Répare la récupération lorsque `native_goal_status` manque dans `RUNTIME-STATE.md`.
- Infère le statut natif depuis `goal_status` et accepte les deux noms de condition de blocage.
- Ajoute les tests de régression Codex et Claude contre ce deadlock.

## 1.17.0 - 2026-10-25

- Regroupe l'exécution d'une carte en une passe spécialisée, une correction groupée et une revalidation finale.
- Limite les relances identiques et interdit les micro-audits sans changement d'état.
- Ajoute la politique d'efficacité commune aux kits Codex et Claude avec test de non-régression.

## 1.16.99 - 2026-10-25

- Simplifie les gestionnaires de projet à trois colonnes uniquement : `Backlog`, `In progress` et `Done`, sans colonnes artificielles par phase ou par personne.

## 1.16.98 - 2026-10-25

- Interdit les cartes GitHub Project terminées en brouillon et convertit les brouillons suivis en Issues réelles lors de l'audit.

## 1.16.97 - 2026-10-25

- Rend automatique la transition vers l état terminal lorsque la Definition of Done est prouvée, sans confirmation intermédiaire ni remise artificielle de la livraison en attente.

## 1.16.96 - 2026-10-24

- Ajoute un parcours accéléré et borné pour l'initialisation des projets existants afin d'éviter les audits documentaires interminables.

## 1.16.95 - 2026-10-24

- Ajoute des modèles complets de cahier universel, vierge, de reconstitution et de changement Post-MVP, ainsi qu'un registre officiel pour éviter les doublons de cahiers dans les projets.

## 1.16.94 - 2026-10-23

- Conserve les champs, statuts, vues, couleurs et paramètres natifs de GitHub Projects et limite la règle française au contenu créé ou édité par le kit.

## 1.16.93 - 2026-10-23

- Unifie les règles Trello et GitHub Projects dans une politique commune couvrant statuts, labels, tâches, commentaires, synchronisation, délégation et clôture.

## 1.16.92 - 2026-10-23

- Protège le cahier initial du MVP par empreinte persistante et transforme toute modification ultérieure en demande de changement séparée, sans réécrire l historique.

## 1.16.91 - 2026-10-23

- Archive automatiquement chaque cahier accepté ou reconstitué dans `docs/project-management/cahier-des-charges/<projet>/`, avec déduplication par empreinte pour le préserver hors de `.codex/` et `.claude/`.

## 1.16.90 - 2026-10-23

- Autorise la reconstitution documentaire explicite d un cahier des charges absent, avec statut provisoire, sources, hypothèses et inconnues, sans autoriser l implémentation avant validation.

## 1.16.89 - 2026-10-22

- Recrée automatiquement et de façon idempotente `RUNTIME-STATE.md` depuis le modèle lorsqu il est absent, avant toute validation de session, et autorise explicitement ce bootstrap dans les hooks Codex et Claude.

## 1.16.88 - 2026-10-22

- Corrige l extraction des commandes des hooks PreToolUse pour accepter les formes `command`, `cmd`, `arguments.command`, `arguments.cmd` et `tool_input`, afin que les voies de récupération autorisées ne soient plus bloquées par le format de l événement.

## 1.16.87 - 2026-10-22

- Rend les preuves de connecteurs externes vérifiables et récentes, avec référence distante, SHA complet, relecture confirmée et méthode d'observation obligatoire.
- Refuse les manifestes contenant des valeurs factices, expirées ou des champs sensibles.
- Ajoute les scénarios négatifs du préflight réel pour les preuves simulées et sans relecture.

## 1.16.86 - 2026-10-21

- Enregistre les rapports de sous-agents absents dans un registre pending idempotent.
- Résout automatiquement l’entrée pending lors de la validation du rapport retrouvé.
- Ajoute un scénario Codex/Claude couvrant l’arrêt sans rapport puis la récupération sans relance en boucle.

## 1.16.85 - 2026-10-21

- Rend les affectations spécialistes vérifiables au démarrage d’un Goal.
- Refuse une délégation qui ne fournit pas un dossier réel d’affectations par rôle ou qui recouvre les périmètres.
- Renforce les scénarios d’exécution Codex et Claude pour couvrir les identifiants absents et les chevauchements.

## 1.16.84 - 2026-10-21

- Renforce la reprise du Goal natif lorsqu’un blocage natif conserve une action locale autonome.
- Distingue désormais un blocage récupérable d’une dépendance externe ou d’une décision humaine réellement bloquante.
- Ajoute un scénario Codex/Claude vérifiant le fallback local puis le maintien du blocage externe.

## 1.16.83 - 2026-10-21

- Autorise explicitement les commandes de récupération sûres avant la porte de session.
- Élimine le deadlock où l’initialisation, la réconciliation ou la résolution d’une réponse utilisateur était bloquée par le hook lui-même.
- Ajoute les scénarios Codex et Claude couvrant l’amorçage, la reprise, la résolution d’input et le refus d’une commande de livraison.

## 1.16.82 - 2026-10-21

- Canonise automatiquement `RUNTIME-STATE.md` au démarrage des kits Codex et Claude.
- Déduplique les clés runtime en conservant la dernière valeur, valide le schéma et évite les sauvegardes inutiles lorsque l’état est déjà canonique.
- Ajoute un test d’intégration commun aux deux variantes pour vérifier la migration et son idempotence.

## 1.16.81 - 2026-10-21

- Ajoute l’auto-correction locale des états runtime connus avant l’envoi d’un rapport.
- Le projet consommateur envoie désormais la preuve de correction, pas seulement le blocage initial.

## 1.16.80 - 2026-10-21

- Ajoute un correcteur central limité à des playbooks sûrs pour traiter automatiquement les rapports connus.
- Ajoute la validation et l’historisation du résultat de correction sans modification directe de `main`.

## 1.16.79 - 2026-10-21

- Autorise la reprise lorsque l'état `waiting-for-user` est résiduel sans demande en attente.
- Rend la résolution neutre `none` idempotente et empêche la boucle du hook sur une réponse déjà résolue.

## 1.16.78 - 2026-10-21

- Rend les kit reports exploitables avec cause, action, prochaine action, preuve et état du Goal.
- Conserve l’anonymisation des chemins, secrets et tokens.

## 1.16.77 - 2026-10-21

- Aligne le manifeste global `VERSION` avec les manifests Codex et Claude.
- Empêche le synchroniseur de considérer une version ancienne comme déjà à jour.

## 1.16.76 - 2026-10-21

- Corrige le calcul de racine Git du synchroniseur partagé.
- Évite les chemins concaténés lors de l'installation ou de la mise à jour d'un projet.

## 1.16.75 - 2026-10-21

- Borne l'initialisation à 15 minutes et 20 actions.
- Sépare explicitement cadrage, documentation, cartes et audits détaillés.
- Ajoute une garde exécutable de budget d'initialisation.
- Empêche les boucles de rapports spécialistes et les états runtime ambigus.

## 1.16.74 - 2026-10-20

- Rend les erreurs GitHub de lecture explicites au lieu de les confondre avec l'absence de rapports.
- Étend la recherche de doublons et ignore les rapports déjà résolus dans le blocage de démarrage.
- Protège l'écriture concurrente de l'historique des rapports.

## 1.16.73 - 2026-10-20

- Corrige le calcul de racine de l'outbox des rapports kit.
- Vérifie réellement la génération, l'anonymisation et la déduplication des rapports.

## 1.16.72 - 2026-10-20

- Relit désormais les rapports kit depuis tous les projets, pas seulement le dépôt du kit.
- Rejoue automatiquement l'outbox locale après reconnexion de GitHub.
- Ajoute les tests de présence des scripts de lecture et d'envoi.

## 1.16.71 - 2026-10-20

- Renforce la preuve de validation à chaque démarrage de conversation.
- Distingue vérification distante, mise à jour distante et fallback local contrôlé.
- Enregistre les empreintes du manifeste et du kit dans la preuve de session.

## 1.16.70 - 2026-10-20

- Ajoute une garde par agent contre les boucles de blocage répétées.
- Impose un contexte neuf et un périmètre réduit après un échec spécialiste.
- Ajoute la couverture sandbox de l'arrêt après deux tentatives identiques.

## 1.16.69 - 2026-10-20

- Ajoute un audit automatisé des volumes de contexte et des doublons de chargement.
- Ajoute des budgets exécutables pour la durée, les étapes, les tokens, les reprises et les agents d'un Goal.
- Ajoute les tests sandbox associés et documente la politique de métriques et de reprises.

## 1.16.68 - 2026-10-20

- Automatise le manifeste local d'empreintes du contexte à chaque démarrage de session.
- Ignore ce manifeste pour éviter les artefacts et les commits inutiles.
- Ajoute les tests de bootstrap du manifeste pour Codex et Claude.

## 1.16.67 - 2026-10-20

- Ajoute un chargement du contexte par niveaux afin d'éviter les relectures intégrales répétées.
- Ajoute un audit automatisé de l'efficacité du contexte et des délégations.
- Conserve les preuves, portes et règles de sécurité pendant l'optimisation.

## 1.16.66 - 2026-10-19

- ajoute `reconcile-runtime.sh` pour réparer les divergences Goal/runtime
- autorise uniquement cette commande de réconciliation avant la porte de cohérence
- ajoute un scénario sandbox de reprise après runtime bloqué et Goal actif

## 1.16.65 - 2026-10-19

- exige un périmètre, un livrable et une preuve par affectation
- refuse les chevauchements de lots avant lancement
- vérifie le rapport réel de chaque agent à son arrêt
- bloque les rapports sans rôle, identifiant, statut, preuve ou prochaine action

## 1.16.64 - 2026-10-19

- ajoute une matrice de contrats spécialisés par domaine
- vérifie au préflight la parité entre agents déclarés et contrats
- impose domaine, déclencheur, livrable et relecteur pour chaque agent
- ajoute un scénario sandbox de cohérence Codex et Claude

## 1.16.63 - 2026-10-19

- recherche prioritaire des outils dans le registre partagé
- questionnaire unique avant toute installation interactive d un outil manquant
- suspension explicite en `waiting-for-user` et refus des relances automatiques répétitives
- reprise du bootstrap après réponse et revalidation du chemin et de la version installée

## 1.16.62 - 2026-10-19

- ajoute l état waiting-for-user pour suspendre les blocages nécessitant une décision
- évite les boucles de reprise et persiste le questionnaire utilisateur

## 1.16.61 - 2026-10-18

- livre automatiquement `.workspace.toml` dans un worktree isolé basé sur `dev`
- crée la branche et la PR de mise à jour sans mélanger le travail produit en cours
- conserve le projet courant intact pendant la livraison du manifeste

## 1.16.60 - 2026-10-18

- rend l’API `gh` facultative pour les utilisateurs non authentifiés
- conserve `curl` public comme source de mise à jour du dépôt
- évite qu’un échec d’authentification GitHub bloque une mise à jour publique

## 1.16.59 - 2026-10-18

- traite l’indisponibilité réseau comme une limitation récupérable
- poursuit avec le kit local validé lorsque GitHub ou raw.githubusercontent.com est inaccessible
- supprime le blocage résiduel après une mise à jour déjà appliquée localement

## 1.16.58 - 2026-10-18

- autorise uniquement la commande exacte du synchroniseur pendant la réinitialisation de la porte
- synchronise automatiquement le kit partagé lorsqu’une mise à jour est détectée
- supprime le deadlock qui bloquait le synchroniseur derrière son propre hook

## 1.16.57 - 2026-10-18

- ajoute un registre temporaire de secours quand le registre partagé n’est pas inscriptible
- évite que le bootstrap bloque sur une permission locale avant de pouvoir diagnostiquer
- ajoute un test de fallback du registre des outils

## 1.16.56 - 2026-10-18

- corrige le bootstrap `ensure-tools.sh` sans dépendance à une variable `config` externe
- ajoute un test sans variable d’environnement `config`

## 1.16.55 - 2026-10-18

- réamorce automatiquement la porte kit depuis `PreToolUse` lorsque `SessionStart` n’a pas été rejoué
- supprime le deadlock après rechargement ou mise à jour du kit
- conserve le refus si le bootstrap échoue réellement et expose la cause observable

## 1.16.54 - 2026-10-18

- supprime les références aux modes d’installation obsolètes
- rend `shared` unique dans l’installateur, les distributions et la documentation
- renomme la distribution supportée en `distributions/shared`

## 1.16.53 - 2026-10-18

- suspend le work item dès qu'une mise à jour du kit est détectée
- sauvegarde l'état runtime et reprend `next_action` après livraison vérifiée vers `dev`
- ajoute les scripts de pause et de reprise pour Codex et Claude
- ajoute les tests sandbox du bootstrap versionné

## 1.16.52 - 2026-10-18

- rend le mode `shared` obligatoire comme unique mode d'installation
- supprime les divergences entre installations `native`, `external` et `shared`
- centralise les mises à jour dans un registre unique par orchestrateur
- conserve les documents et l'état propres à chaque projet

## 1.16.51 - 2026-10-18

- installe automatiquement les outils déclarés absents dans le registre partagé
- réutilise le préfixe npm et l’environnement Python centraux pour les projets suivants
- revalide le chemin et la version après installation avant de déclarer un outil indisponible
- ajoute le manifeste de test isolé pour vérifier ce comportement sans installation externe

## 1.16.50 - 2026-10-18

- ajoute un bootstrap obligatoire de branche dédiée avant toute modification
- refuse la reprise silencieuse d'une branche de travail potentiellement mélangée
- impose une branche unique par feature ou carte GitHub Project et une seule PR finale vers `dev` ou `develop`
- conserve le Goal actif jusqu'à la fusion et la vérification réelle de la branche d'intégration
- ajoute les tests de syntaxe et de présence des garde-fous GitFlow pour Codex et Claude

## 1.16.49 - 2026-10-17

- rend les identifiants réels et les affectations de spécialistes obligatoires avant tout lot
- refuse les délégations annoncées sans threads et preuves d'affectation vérifiables

## 1.16.48 - 2026-10-17

- centralise les cahiers des charges hors des dépôts dans `Projets/Cahier-des-Charges/<nom-du-projet>`
- détecte automatiquement le dossier parent `Projets` pour les projets directs ou imbriqués

## 1.16.47 - 2026-10-17

- crée à l'installation une archive `Cahier-des-Charges/<nom-du-projet>/cahier-des-charges.md`
- demande le nom du projet en mode interactif et utilise le dossier cible en mode automatisé

## 1.16.46 - 2026-10-17

- ajoute l'agent spécialisé `image-generation` pour les médias réalistes et cohérents avec le projet
- impose le routage, la provenance, le contrôle des artefacts, l'accessibilité et la validation d'intégration des images

## 1.16.45 - 2026-10-17

- ajoute le mode `shared` avec une installation globale unique du kit
- conserve le contexte et l’état propres à chaque projet via des liens ciblés

## 1.16.44 - 2026-10-17

- centralise les outils CLI, npm et Python dans un emplacement utilisateur unique
- ajoute un registre de versions et des installations idempotentes réutilisables par les projets
- branche les contrôles projet sur l’environnement d’outils partagé

## 1.16.43 - 2026-10-17

- impose le contrôle lint après ouverture ou modification d’un fichier
- oblige la correction et la revalidation des erreurs lint avant toute poursuite

## 1.16.42 - 2026-10-17

- ajoute GitHub Projects comme suivi principal des projets
- transfère cartes, labels, checklists, statuts et preuves vers Issues et Projects
- conserve Trello comme compatibilité optionnelle uniquement

## 1.16.41 - 2026-10-15

- rend l’état runtime initial immédiatement valide pour le validateur de session
- marque explicitement le Goal natif comme indisponible avant sa création orchestrée

## 1.16.40 - 2026-10-15

- normalise l’ancienne URL du dépôt vers `Krapaud-Labs/AGENTIC-Starter-Kits`
- évite qu’une synchronisation récupère une archive obsolète

## 1.16.39 - 2026-10-15

- rend la synchronisation tolérante aux fichiers locaux exclus des archives
- aligne les marqueurs de version des points d’entrée Codex et Claude

## 1.16.38 - 2026-10-15

- initialise automatiquement `RUNTIME-STATE.md` lors du démarrage et de l'initialisation
- ajoute un scénario de projet vierge pour empêcher les blocages de bootstrap

## 1.16.37 - 2026-10-14

- renforce le déclenchement Goal et le routage pour toute demande de feature ou correction
- interdit au Coordinateur de modifier avant la preuve des agents spécialisés requis

## 1.16.36 - 2026-10-11

- ajoute un manifeste obligatoire avant chaque carte Trello
- bloque la carte suivante tant que la carte créée n'est pas relue et conforme

## 1.16.35 - 2026-10-11

- consolide les audits visuels, fonctionnels et responsive en une passe globale
- interdit les micro-audits répétés sans nouvelle preuve
- impose une matrice partagée et une revalidation finale unique

## 1.16.34 - 2026-10-10

- normalise la structure des commentaires Trello avec six informations ordonnées
- impose les puces natives et la relecture visuelle après publication

## 1.16.33 - 2026-10-10

- détecte le conflit entre Goal natif actif et runtime local bloqué
- interdit une reprise aveugle sans réévaluation ni nouvelle action

## 1.16.32 - 2026-10-10

- interdit les blocages globaux lorsqu'une action autonome ou déléguable reste possible
- transforme les portes récupérables en travail actif ou `needs-review` ciblé

## 1.16.31 - 2026-10-09

- ajoute un garde exécutable contre la répétition d'un même blocage
- exige un changement d'approche après deux tours identiques

## 1.16.30 - 2026-10-08

- exige la réactivation des agents spécialisés à chaque reprise de Goal
- interdit de réutiliser une preuve historique comme preuve de la passe courante
- exige une affectation et un rapport daté pour chaque spécialiste requis

## 1.16.29 - 2026-10-08

- considère la conception, l'audit et la qualité comme des étapes internes jusqu'à `dev`
- interdit les demandes d'approbation intermédiaires dans un flux déjà autorisé
- réserve `needs-review` aux décisions réellement sensibles ou hors périmètre

## 1.16.28 - 2026-10-08

- ajoute un garde de reprise native des Goals
- refuse de présenter un Goal `blocked` ou `paused` comme actif
- affiche l'action exacte `/goal resume` quand l'interface doit réactiver le Goal
- teste les états actif, bloqué et indisponible dans Codex et Claude

## 1.16.27 - 2026-10-08

- corrige la résolution de racine des hooks de clôture
- élimine l'utilisation d'une variable `root` non initialisée
- ajoute une régression automatisée pour le runtime et le hook Stop

## 1.16.26 - 2026-10-08

- privilégie l’API GitHub authentifiée pour détecter la version du kit
- évite les mises à jour manquées dues au cache de `raw.githubusercontent.com`

## 1.16.25 - 2026-10-08

- distingue l'accès public aux endpoints de l'accès VPS/Dokploy opérateur
- active DevOps avant toute conclusion d'absence d'accès
- empêche une porte préproduction de bloquer les livrables indépendants

## 1.16.24 - 2026-10-08

- limite `needs-review` à la porte réellement dépendante
- applique les décisions readiness réversibles après délégation explicite
- poursuit les tâches indépendantes sans blocage global

## 1.16.23 - 2026-10-08

- évite les blocages globaux pour les décisions readiness réversibles
- applique les défauts documentés après une délégation explicite de l'utilisateur
- poursuit les portes indépendantes pendant un `needs-review` ciblé

## 1.16.22 - 2026-10-08

- régénère automatiquement les fixtures QA locales et leur storage state périmé
- interdit de bloquer lorsque seul le mot de passe d’un compte fixture local manque

## 1.16.21 - 2026-10-08

- oblige l'activation de l'agent QA sans credentials externes
- impose la cible locale, les fixtures isolées et la séparation des preuves locales et préproduction

## 1.16.20 - 2026-10-08

- corrige la détection portable des erreurs réseau de la sandbox
- valide le diagnostic GitHub sur macOS et Linux

## 1.16.19 - 2026-10-08

- distingue un blocage réseau de la sandbox d’une indisponibilité réelle de GitHub
- ajoute un diagnostic `gh`, authentification, curl et alternatives IDE/navigateur

## 1.16.18 - 2026-10-08

- interdit de promettre une reprise automatique sans moniteur réellement actif
- distingue le blocage externe d’une attente surveillable et exige le déclencheur de reprise

## 1.16.17 - 2026-10-08

- accepte un Goal natif `blocked` uniquement avec identifiant, preuve et cause séparés
- rejette les statuts mélangés comme `blocked (preuve)`
- ajoute les scénarios de validation Codex et Claude

## 1.16.16 - 2026-10-08

- refuse un état `blocked` lorsque `audit-gate` ou `delivery-gate` reste récupérable
- force l’exécution de `next_action` avant toute conclusion de reprise
- ajoute le contrôle exécutable et les tests de scénario des reprises incomplètes

## 1.16.15 - 2026-10-08

- empêche les Goals produit historiques de bloquer une mise à jour externe du kit
- sépare la validation du kit importé de la validation des obligations produit

## 1.16.14 - 2026-10-08

- corrige le synchroniseur pour utiliser l’archive réelle de `main` au lieu d’un tag de release potentiellement absent

## 1.16.13 - 2026-10-08

- autorise les actions de récupération lorsque le runtime est `blocked` ou `needs-review`
- empêche le hook de bloquer sa propre réparation
- ajoute les tests de reprise du runtime incohérent

## 1.16.12 - 2026-10-08

- corrige le script de synchronisation Codex pour utiliser les chemins réels du kit
- copie `AGENTS.md` à la racine du projet importateur
- vérifie correctement les fichiers obligatoires après mise à jour

## 1.16.11 - 2026-10-08

- ajoute des timeouts de clôture, rotation et verrouillage des journaux de hooks
- vérifie le chemin de rapport d’un sous-agent avant sa clôture
- ajoute les contrôles de parité et les tests de concurrence de journalisation

## 1.16.10 - 2026-10-08

- audite et renforce les hooks avant outil, permission, post-outil et arrêt
- bloque les états runtime incohérents et les clôtures sans preuves d’agents
- refuse les événements invalides, déduplique les preuves et étend la détection des actions sensibles

## 1.16.9 - 2026-10-08

- renforce les hooks avant outil et permission avec validation d’état runtime et détection des actions sensibles
- refuse les événements JSON invalides et déduplique les preuves PostToolUse
- ajoute les scénarios de non-régression des hooks Codex et Claude

## 1.16.8 - 2026-10-08

- ajoute le démarrage automatique et vérifié du daemon Docker local avant classement en blocage
- interdit de transformer une commande réessayable ou un service local arrêté en blocage immédiat
- couvre la découverte, le démarrage et la preuve de disponibilité dans les deux variantes du kit

## 1.16.7 - 2026-10-07

- ajoute un garde-fou exécutable contre les PR de progression et les doublons
- conserve l'exception explicite de PR de déploiement
- ajoute les scénarios automatisés de cadence

## 1.16.6 - 2026-10-07

- impose une relecture dédiée des checklists Trello après chaque écriture
- corrige le cas réel où la lecture d’une carte ne restituait pas les checklists pourtant créées
- ajoute le contrôle de gouvernance et le scénario de non-régression correspondants

## 1.16.5 - 2026-10-07

- aligne la transparence d'initialisation Claude sur Codex avec la porte d'approbation des hooks
- ajoute un contrôle de parité qui échoue si une variante omet cette porte

## 1.16.4 - 2026-10-07

- distingue explicitement les parcours externes simulés des preuves réelles dans le préflight d'intégration
- ajoute l'option `--require-real` qui échoue si Trello, les agents ou le navigateur n'ont pas fourni de preuve
- interdit de considérer une simple autorisation comme une exécution réelle

## 1.16.3 - 2026-10-07

- rend le validateur de point d'entrée dynamique selon la version du kit
- corrige les templates Codex et Claude qui conservaient une version obsolète après une mise à jour
- ajoute la non-régression de cohérence entre template, point d'entrée et manifeste

## 1.16.2 - 2026-10-07

- interdit de demander une confirmation pour ouvrir la PR d'onboarding lorsque la livraison est autorisée et que les prérequis sont vérifiés
- impose l'ouverture, la relecture et le suivi de la PR dans le même Goal jusqu'à la fusion ou un blocage réel
- ajoute un scénario de non-régression couvrant une branche publiée avec `audit-gate` et `delivery-gate` ouverts

## 1.16.1 - 2026-10-06

- rend obligatoire l'information et la revue des hooks à la première initialisation
- rappelle la réapprobation après chaque mise à jour du kit
- ajoute les contrôles de non-régression sur ces messages de confiance

## 1.16.0 - 2026-10-06

- ajoute PermissionRequest pour bloquer API payantes, branches protégées et commandes destructives
- ajoute PostToolUse pour journaliser les preuves d'outils
- renforce la couverture des tests de cycle de vie et de non-régression

## 1.15.1 - 2026-10-06

- corrige le hook SessionStart lorsque le runtime n'est pas encore initialisé
- conserve un contexte exploitable pendant l'initialisation au lieu d'échouer silencieusement

## 1.15.0 - 2026-10-06

- ajoute les hooks de cycle de vie pour Codex et Claude
- recharge automatiquement le contrat, le runtime et le Goal à chaque session
- bloque les outils d'écriture si le Goal ou la prochaine action ne sont pas initialisés
- enregistre les démarrages et fins de sous-agents
- empêche la clôture avant validation du garde de réponse

## 1.14.13 - 2026-10-06

- ajoute un garde-fou de mode de facturation sans clé API par défaut
- distingue explicitement l'abonnement Codex ou Claude des API Agents et SDK facturées
- bloque l'initialisation si une clé API est détectée sans autorisation explicite

## 1.14.12 - 2026-10-05

- exclut les sauvegardes locales lors de la synchronisation du kit
- empêche `rsync --delete` d'inspecter ou modifier l'historique local des projets

## 1.14.11 - 2026-10-05

- ajoute un validateur global du contrat agentic pour Codex et Claude
- bloque l'initialisation si les politiques, l'état runtime ou les garde-fous exécutables manquent
- vérifie la preuve du rôle Coordinateur et de la délégation réelle avant le démarrage
- ajoute le contrôle de contrat aux scénarios de validation du kit

## 1.14.10 - 2026-10-05

- vérifie le point d'entrée racine pendant l'initialisation
- bloque l'installation si AGENTS.md ou CLAUDE.md ne contient pas le contrat versionné
- empêche un chat VS Code de démarrer avec un point d'entrée incomplet
- ajoute les marqueurs et contrôles d'intégrité du bootstrap

## 1.14.9 - 2026-10-05

- renforce le point d'entrée racine pour les chats VS Code
- impose dès le premier tour le rôle Coordinateur, le Goal et la lecture des contrats
- bloque explicitement les tâches spécialisées sans agents réels
- ajoute un test des instructions réellement chargées par le chat

## 1.14.8 - 2026-10-05

- ajoute une porte exécutable de plan spécialisé avant toute tâche visuelle
- exige frontend, QA et auditeur pour un redesign ou audit responsive
- interdit de remplacer la création réelle d'agents par une simple annonce

## 1.14.7 - 2026-10-04

- définit explicitement l agent principal comme Coordinateur
- interdit au Coordinateur de devenir implicitement Frontend, Backend, QA ou Auditeur
- bloque un lot spécialisé si aucun agent réel ne peut être créé
- ajoute les tests de contrat du rôle principal

## 1.14.6 - 2026-10-04

- impose un identifiant réel d'agent et un rapport produit par l'agent spécialisé
- interdit au Coordinateur de présenter ses propres contrôles comme une délégation Frontend, QA ou Auditeur
- renforce le parcours obligatoire Frontend, QA responsive et Auditeur pour les refontes visuelles

## 1.14.5 - 2026-10-04

- ajoute une porte de readiness produit pour distinguer baseline, prototype et MVP
- interdit de déclarer un MVP complet avec une simple page de titre ou une API seule
- interdit l'implémentation produit lorsqu'un aperçu est demandé sans autorisation de développement
- exige la couverture des parcours MVP et de leurs états avant clôture

## 1.14.4 - 2026-10-04

- ajoute une porte Git Flow avant la première modification
- bloque les branches protégées, les noms invalides et `index.lock`
- accepte explicitement les préfixes `feat/` et `feature/`
- ajoute les scénarios de branche et de verrou Git

## 1.14.3 - 2026-10-04

- sélectionne automatiquement le premier Python compatible 3.11 ou supérieur
- évite l'échec de `tomllib` quand `python3` pointe vers Python 3.9
- ajoute une vérification réelle du lint avec l'interpréteur compatible

## 1.14.2 - 2026-10-04

- rend la preuve observable des agents obligatoire pour une délégation active
- valide les champs du Goal natif dans `validate-session-state.sh`
- ajoute les scénarios de refus d'un état runtime incomplet

## 1.14.1 - 2026-10-04

- rend l'état, l'identifiant et la preuve du Goal natif obligatoires dans l'état runtime
- bloque `start-goal.sh` sans Goal natif actif ou preuve explicite d'indisponibilité
- ajoute les scénarios de régression du garde-fou native-first

## 1.14.0 - 2026-10-04

- impose la création ou l'activation du Goal natif avant toute action
- interdit de présenter `start-goal.sh` comme une création native
- consigne explicitement le secours local lorsque l'API native est indisponible
- ajoute un test de non-régression du contrat native-first pour Codex et Claude

## 1.13.9 - 2026-10-04

- Corrige l'installation de `AGENTS.md` à la racine des projets Codex.
- Ajoute un test d'initialisation qui vérifie réellement la génération du fichier racine.

## 1.13.8 - 2026-10-04

- Ajoute un preflight d'intégration réel et non destructif pour les worktrees et `.git/index.lock`.
- Rend explicites les tests externes non exécutés faute de connecteur de test autorisé.

## 1.13.7 - 2026-10-04

- Rend obligatoire la matrice de couverture cahier, conception, cartes locales et cartes Trello distantes avant clôture de l'initialisation.
- Interdit de considérer un plan local ou une synchronisation partielle comme une création Trello complète.

## 1.13.6 - 2026-10-04

- Sécurise l'index Git lors du travail parallèle des agents.
- Réserve les opérations Git du checkout partagé à l'agent intégrateur.
- Interdit la suppression aveugle de `.git/index.lock`.

## 1.13.5 - 2026-10-04

- Renforce le pool d'agents et la réutilisation des threads jusqu'à la livraison complète du Goal.
- Interdit de fermer prématurément un agent ou d'annoncer une création sans identifiant réel.
- Gère explicitement la limite de threads avec une alternative séquentielle vérifiée.

## 1.13.4 - 2026-10-04

- Ajoute un mode de refonte par phases pour terminer le design global avant l'implémentation et l'audit final.

## 1.13.3 - 2026-10-03

- Renforce le rôle frontend artistique avec une validation comparative obligatoire avant/après.
- Refuse une refonte visuellement négligeable et la renvoie en `rework`.

## 1.13.2 - 2026-10-03

- Refuse un Goal qui annonce des lots parallèles sans au moins deux agents et affectations distinctes.
- Rend la création effective des agents parallèles vérifiable dès le démarrage du Goal.

## 1.13.1 - 2026-10-03

- Interdit les transitions contradictoires entre conception, audit et implémentation.
- Exige la validation complète du `design-gate` avant tout agent de code ou annonce de phase suivante.

## 1.13.0 - 2026-10-03

- Ajoute un contrat universel de récupération applicable à toute action du Coordinateur.
- Interdit les arrêts sans action suivante, propriétaire, preuve et alternatives vérifiées.
- Force le classement en `rework` ou `in-progress` lorsqu'une tâche reste réalisable.

## 1.12.99 - 2026-10-03

- Interdit de classer un `design-gate` incomplet en `blocked` lorsque les preuves d'implémentation ou de relecture sont encore réalisables.
- Force la création des sous-tâches et la délégation aux agents frontend, QA/navigateur et auditeur avant toute conclusion.
- Ajoute un test de non-régression sur cette distinction `rework` / `blocked`.

## 1.12.98 - 2026-10-03

- Répare l'initialisation et la synchronisation des fichiers obligatoires du runtime, du brief et du profil projet.
- Corrige les URLs de synchronisation et de workflow vers le dépôt canonique `Krapaud-Labs/AGENTIC-Starter-Kits`.
- Empêche la perte silencieuse des fichiers locaux exclus par la synchronisation.

## 1.12.97 - 2026-10-03

- Rend obligatoire le refus de toute tâche hors rôle, hors fichiers autorisés ou relevant d’un autre agent.
- Exige que chaque preuve identifie l’agent ayant réellement produit le livrable.

## 1.12.96 - 2026-10-03

- Interdit au Coordinateur de remplacer un agent spécialisé disponible.
- Exige une affectation réelle par tâche avec livrable et preuve attendue.

## 1.12.95 - 2026-10-03

- Interdit de clôturer un Goal avec une PR seulement ouverte ou une branche d’intégration non relue.
- Exige la fusion effective et la preuve que `origin/dev` ou `origin/develop` contient le commit livré.
- Ajoute un test de non-régression pour une PR verte mais non fusionnée.

## 1.12.94 - 2026-10-03

- Interdit techniquement les push directs vers `dev`, `develop`, `main` et `master`, même avec un profil mal configuré.
- Vérifie que le hook `pre-push` est réellement configuré avant toute validation GitFlow.

## 1.12.93 - 2026-10-03

- Configure l’identité du bot GitHub Actions avant la création automatique des tags de Release.

## 1.12.92 - 2026-10-03

- Déclenche automatiquement la publication d’une Release après une mise à jour de `main` qui modifie la version ou les documents de release.
- Crée le tag SemVer manquant de manière idempotente et rend le lancement manuel compatible avec une version explicite.
- Évite que la section Releases reste vide lorsque personne ne crée le tag à la main.

## 1.12.91 - 2026-10-03

- Rend l’analyse de délégation obligatoire pour tout travail, même sans carte Trello.
- Interdit `none` dans un Goal de modification, audit, test, livraison ou action externe.

## 1.12.90 - 2026-10-03

- Route explicitement les cartes `Review` vers l’auditeur avant toute demande humaine.
- Réserve `needs-review` aux décisions humaines réellement exigées par le cahier ou les critères.
- Ajoute un test de non-régression sur ce routage.

## 1.12.89 - 2026-10-03

- Corrige le seuil contradictoire de délégation entre deux et trois lots indépendants.
- Ajoute un contrôle de gouvernance qui détecte les seuils divergents entre agents, Goals et Trello.

## 1.12.88 - 2026-10-03

- Corrige les incohérences historiques de version et les doublons du changelog détectés par l’audit.
- Rend le contrôle automatique de cohérence des versions obligatoire avant livraison.

## 1.12.87 - 2026-10-03

- Rend la création des agents et leurs affectations obligatoires avant le démarrage d’un Goal multi-lots.
- Supprime l’état permissif `pending-assessment` du démarrage des Goals délégués.
- Ajoute une porte exécutable et un test d’échec lorsqu’une délégation est annoncée sans agents réels.

## 1.12.86 - 2026-10-03

- Empêche la clôture d’un Goal après une seule carte lorsqu’une demande exige d’enchaîner les cartes.
- Maintient le Goal actif entre `Review` et la prochaine carte autonome éligible.
- Ajoute un test de non-régression sur cette clôture prématurée.

## 1.12.85 - 2026-10-03

- Ajoute une porte de clôture stricte pour l’initialisation et la reprise de projet.
- Interdit les déclarations de fin fondées sur un Trello local, une PR non vérifiée ou une action autonome restante.
- Renforce la preuve du Goal, de la relecture Trello et de la livraison vers `dev`.

## 1.12.84 - 2026-10-03

- Ajoute un scénario sandbox dynamique d’initialisation d’un projet existant.
- Vérifie audit, cartes ordonnées, labels, descriptions, checklists, Goal, délégation et relecture Trello simulée.

## 1.12.83 - 2026-10-03

- Ajoute un contrat détaillé de responsabilités, activation, livrables, preuves et sorties pour tous les agents.
- Renforce le Coordinateur afin qu’il lise et applique ce contrat avant toute délégation.

## 1.12.82 - 2026-10-02

- Renforce le contrôle frontend item par item des menus et navigations.
- Interdit de déclarer une correction visuelle sans preuve du rendu réellement observé.

## 1.12.81 - 2026-10-02

- Bloque techniquement le suivi accidentel de `.codex/` et `.claude/` dans les projets consommateurs.
- Ajoute une correction sûre avec `git rm --cached`, sans suppression des fichiers locaux.
- Renforce les règles de frontière entre dépôt source du kit et projets utilisant le kit.

## 1.12.80 - 2026-10-02

- Ajoute des simulations d'adaptateurs Trello, navigateur, GitFlow et délégation dans la CI sandbox.
## 1.12.79 - 2026-10-02

- Étend les scénarios sandbox aux dépôts Git temporaires et aux parcours d'initialisation Codex et Claude.

## 1.12.78 - 2026-10-02

- Corrige les séparations Markdown détectées par la CI sandbox.

## 1.12.77 - 2026-10-02

- Active la CI du kit sur les PR vers `dev` et ajoute ce scénario à la matrice sandbox.

## 1.12.76 - 2026-10-02

- Ajoute une matrice versionnée de scénarios nominaux et une porte CI de couverture minimale.

## 1.12.75 - 2026-10-02

- Ajoute des scénarios sandbox isolés pour tester les Goals, labels, délégations, séquencement et sessions navigateur avant promotion.

## 1.12.74 - 2026-10-02

- Interdit de créer une carte Trello avant la préparation et la vérification de ses étiquettes obligatoires.

## 1.12.73 - 2026-10-02

- Interdit explicitement de demander une confirmation pour une carte Trello déjà demandée par l'utilisateur.

## 1.12.72 - 2026-10-01

- Rend obligatoire l'inscription et l'activation des agents parallèles dans le Goal avant le premier check.

## 1.12.71 - 2026-10-01

- Vérifie l'ordre numérique et les dépendances des cartes avant chaque démarrage.

## 1.12.70 - 2026-10-01

- Ajoute le cycle de vie obligatoire des sessions navigateur et leur fermeture après chaque feature ou lot externe terminé.

## 1.12.69 - 2026-09-30

- Fusionne automatiquement les PR prévues vers `dev` ou `develop` dans un flux déjà autorisé, sans confirmation redondante.

## 1.12.68 - 2026-09-30

- Interdit de déclarer l'onboarding terminé avant la PR vérifiée vers `dev`.

## 1.12.67 - 2026-09-30

- Ajoute un audit final carte par carte obligatoire avant la fin de l'initialisation Trello.

## 1.12.66 - 2026-09-30

- Précise que le connecteur Trello reste en lecture-écriture prioritaire et que le navigateur complète seulement ses manques après vérification.

## 1.12.65 - 2026-09-30

- Implique une stratégie connecteur-premier puis navigateur pour les compléments Trello et la validation visuelle.

## 1.12.64 - 2026-09-30

- Vérifie chaque carte créée avant d'autoriser le passage à la suivante.

## 1.12.63 - 2026-09-30

- Interdit de considérer des cartes macro seules comme une décomposition complète de conception.

## 1.12.62 - 2026-09-30

- Définit le navigateur existant comme navigateur généraliste du projet, et non comme navigateur dédié à Trello.

## 1.12.61 - 2026-09-30

- Réutilise toujours le navigateur Trello déjà ouvert et connecté avant toute nouvelle session.

## 1.12.60 - 2026-09-30

- Rend obligatoire la création et la relecture des étiquettes Trello avant toute carte et toute synchronisation vérifiée.

## 1.12.59 - 2026-09-30

- Utilise automatiquement le navigateur Trello quand l'écriture native n'est pas exposée.
- Initialise les fichiers de contexte manquants et recherche réellement Python 3.11 ou plus récent avant de bloquer.

## 1.12.58 - 2026-09-30

- Met à jour `.gitignore` avant toute autre mutation lors de l'initialisation.

## 1.12.57 - 2026-09-30

- Impose la relecture complète des instructions et la création du Goal dès le démarrage de toute initialisation.

## 1.12.56 - 2026-09-29

- Utilise l API GitHub comme repli contre les réponses Raw obsolètes.

## 1.12.55 - 2026-09-29

- Ajoute un paramètre anti-cache à la vérification distante pour éviter les faux retours de version GitHub Raw.

## 1.12.54 - 2026-09-29

- Utilise la source officielle par défaut lorsque le projet ne possède pas de manifeste `.workspace.toml`.
- Évite les fausses indisponibilités lors de la vérification de session.

## 1.12.53 - 2026-09-29

- Vérifie la version distante du kit au démarrage de chaque session manuelle.
- Impose la prise en compte des nouvelles politiques et scripts avant toute action projet.

## 1.12.52 - 2026-09-29

- Sépare explicitement l'onboarding terminé des audits et développements demandés ensuite.
- Impose un nouveau Goal, un work item et les contrôles complets avant toute PR vers `dev`.

## 1.12.51 - 2026-09-29

- Ajoute une boucle d'amélioration continue après chaque erreur confirmée.
- Impose incident, cause, correction, règle préventive, test de non-régression et preuve.

## 1.12.50 - 2026-09-29

- Ajoute la vérification et l'installation gratuite réutilisable des outils de test et de validation.
- Journalise les chemins et versions dans un état partagé entre projets.

## 1.12.49 - 2026-09-29

- Ajoute `VERSION-HISTORY.md`, l’historique chronologique des versions et améliorations depuis l’origine.
- Ajoute un contrôle CI exigeant la présence de la version courante dans cet historique.

## 1.12.48 - 2026-09-28

- Autorise une PR de déploiement vers `dev` ou `develop` lorsqu'elle est explicitement demandée pour débloquer une revalidation d'environnement.
- Impose le retour sur la branche de travail et la reprise du Goal après ce checkpoint.

## 1.12.47 - 2026-09-28

- Interdit de conclure après une preuve négative comme un `404`, un échec de test ou un déploiement absent.
- Impose diagnostic, correction, déploiement ou alternative, puis revalidation automatique jusqu'à réussite ou blocage réel.

## 1.12.46 - 2026-09-28

- Interdit de redemander une confirmation pour publier un commentaire Trello explicitement demandé lorsque l'intégration est déjà autorisée.
- Maintient la relecture visuelle obligatoire après publication.

## 1.12.45 - 2026-09-28

- Empêche de transformer une suggestion ou un blocage hors périmètre en check Trello ou exigence de Goal.
- Impose la vérification du cahier des charges, des critères, de la conception et des décisions avant toute extension du périmètre.

## 1.12.44 - 2026-09-28

- Ajoute à l'onboarding le choix entre CI sur chaque push et CI uniquement sur les Pull Requests et les branches protégées.
- Configure par défaut le mode `pull-request-only` afin de limiter les exécutions et le coût CI.
- Génère le workflow selon le choix enregistré dans `[delivery].ci_trigger_mode`.

## 1.12.43 - 2026-09-28

- Interdit les Pull Requests tant qu'un check de carte reste ouvert.
- Impose les commits poussés sur la branche dédiée jusqu'à la clôture complète de la carte.

## 1.12.42 - 2026-09-28

- Rend obligatoire la préparation automatique de chaque session avant toute action.
- Impose le chargement du cahier, du profil, des politiques, de l'état runtime et de l'inventaire des outils déjà installés.
- Ajoute un contrôle de non-régression dans les deux kits pour empêcher l'oubli de ces prérequis.

## 1.12.41 - 2026-09-28

### Initialisation executable des Goals

- Ajoute `start-goal.sh` aux kits Codex et Claude pour initialiser l état persistant avant toute action.
- Enregistre l objectif, les preuves attendues, les contraintes, le blocage, la carte, la branche d intégration et la délégation parallèle.
- Ajoute un test de régression couvrant le lancement du Goal et sa traçabilité.

## 1.12.40 - 2026-09-28

### Parallélisation obligatoire des lots indépendants

- Impose la création ou l’activation de plusieurs agents dès deux lots indépendants lorsque le parallélisme apporte un gain réel.
- Impose la matrice agent, périmètre, fichiers, dépendances et preuves avant le démarrage.
- Exige une justification dans le Goal lorsqu’une exécution séquentielle est conservée malgré des lots techniquement indépendants.
- Ajoute un test de cohérence pour empêcher le retour d’une règle seulement facultative.

## 1.12.39 - 2026-09-28

### Goals obligatoires pour les reprises de cartes

- Initialise ou reprend automatiquement un Goal pour toute demande ciblant une carte Trello, même avec une seule case ouverte.
- Supprime les contradictions entre les règles du Coordinateur, de l'orchestration et de la continuité de session.
- Ajoute un test de régression vérifiant cette obligation dans les deux kits.

## 1.12.38 - 2026-09-28

### Langue Trello

- Rend le français obligatoire pour tous les contenus rédigés dans Trello.
- Autorise uniquement les éléments techniques incompressibles dans leur forme originale.
- Impose la relecture du contenu réellement affiché après chaque enregistrement.

## 1.12.37 - 2026-09-28

### Livraison obligatoire des goals

- Maintient un goal actif jusqu'à la preuve du push vers `dev` ou `develop` et de la PR d'intégration relue.
- Ajoute au runtime la branche d'intégration, le commit poussé, l'état de livraison et l'état de la PR.
- Bloque le garde avant réponse si un goal est déclaré terminé sans preuve de livraison complète.
- Ajoute un test de régression pour un goal terminé prématurément.

## 1.12.36 - 2026-09-28

### Cadence des Pull Requests

- Ouvre une seule PR vers `dev` ou `develop` quand une carte est prête à intégrer.
- Met à jour la PR existante au lieu de créer une PR par commit, check ou correction.
- Réserve une PR unique de promotion vers `main` par lot cohérent et version.

## 1.12.35 - 2026-09-27

### Sobriété CI/CD

- Évite les doublons de validation entre `push` et `pull_request` pour un même commit.
- Annule les exécutions obsolètes et limite les matrices aux besoins justifiés.
- Réutilise les preuves lors de la promotion vers `main` lorsque le commit est identique.

## 1.12.34 - 2026-09-27

### Runners auto-hébergés

- Préfère les runners auto-hébergés pour les contrôles GitHub Actions afin d'éviter les coûts de runners facturables.
- Vérifie leur disponibilité, leur autorisation, leur label et leurs outils avant exécution.

## 1.12.33 - 2026-09-27

### Résolution obligatoire des checks bloqués

- Interdit de passer à une autre carte tant qu'un check ouvert n'est pas prouvé ou réellement bloqué.
- Impose un journal de tentatives et un changement concret d'approche après deux tours sans résolution.

## 1.12.32 - 2026-09-27

### Découverte fiable des outils

- Vérifie les chemins, environnements, IDE, scripts locaux, intégrations, identité et authentification avant de déclarer un outil indisponible.
- Interdit de conclure à une absence sur un simple échec lié au `PATH`.

## 1.12.31 - 2026-09-27

### Cadence des commentaires Trello

- Réduit les micro-commentaires pour éviter les cartes qui stagnent.
- Impose des synthèses lors des changements significatifs et une synthèse finale probante.

## 1.12.30 - 2026-09-27

### Nommage obligatoire des étiquettes Trello

- Invalide les étiquettes sans nom explicite.
- Autorise le navigateur comme solution de secours lorsque le connecteur ne permet pas le renommage.
- Impose une relecture visuelle du nom dans Trello.
- Impact de release : `patch`.

## 1.12.29 - 2026-09-27

### Étiquettes Trello obligatoires

- Rend obligatoires les étiquettes de périmètre et de risque applicables dès la création des cartes.
- Impose la relecture des rattachements et bloque les transitions si une étiquette requise manque.
- Impact de release : `patch`.

## 1.12.28 - 2026-09-27

### Livraison automatique de l'onboarding

- Termine l'onboarding après collecte des réponses, avec `.gitignore`, branche `dev`, commit et push vérifié.
- Reporte la question de lancement du développement après cette livraison uniquement.
- Impact de release : `patch`.

## 1.12.27 - 2026-09-27

### Migration des tableaux Trello existants

- Rend obligatoire la remise en conformité directe d'un tableau existant avec les normes du kit.
- Impose la préservation de l'historique utile, la correction sans doublons et la relecture complète après migration.
- Impact de release : `patch`.

## 1.12.26 - 2026-09-27

### Audit obligatoire des projets existants

- Déclenche un audit complet après le choix Trello lors de l'initialisation d'un projet déjà commencé.
- Transforme chaque correction, dette, incohérence ou amélioration en carte ordonnée et classée MVP ou Post-MVP avant toute reprise du développement.
- Impact de release : `patch`.

## 1.12.25 - 2026-09-27

### Anti-boucle des Goals

- Interdit de répéter le même blocage plus de deux tours de Goal.
- Impose une action de déblocage concrète au deuxième tour et documente les alternatives tentées.
- Impact de release : `patch`.

## 1.12.24 - 2026-09-27

### Outils de test manquants

- Autorise l'installation provisoire d'outils gratuits manquants pour exécuter les tests.
- Impose la journalisation de la version et du résultat ainsi que le nettoyage si l'outil n'est pas une dépendance projet.
- Impact de release : `patch`.

## 1.12.23 - 2026-09-27

### Commentaires Trello en phrases

- Remplace les puces et numérotations par une phrase par ligne séparée par un retour à la ligne.
- Maintient la rédaction française, la preuve explicite et la vérification visuelle après sauvegarde.
- Impact de release : `patch`.

## 1.12.22 - 2026-09-27

### Format final des commentaires Trello

- Remplace les tirets manuels par les puces natives Trello et impose le français, une idée par puce, une ponctuation complète et une relecture visuelle.
- Impose la mention des preuves vérifiées et des éléments non vérifiés ou bloqués.
- Impact de release : `patch`.

## 1.12.21 - 2026-09-27

### Format strict des commentaires Trello

- Implique des lignes alignées à gauche, chacune commençant par `-`, sans titre, gras, ligne vide, deux-points ou caractère ouvrant un menu.
- Impose la relecture du contenu complet après sauvegarde.
- Impact de release : `patch`.

## 1.12.20 - 2026-09-27

### Commentaires Trello sans autocomplétion

- Interdit les deux-points et les caractères connus pour ouvrir des menus dans les commentaires Trello.
- Maintient la relecture complète après publication et la correction des commentaires historiques incomplets.
- Impact de release : `patch`.

## 1.12.19 - 2026-09-27

### Relecture historique des commentaires Trello

- Impose la relecture des commentaires précédents avant toute nouvelle mise à jour.
- Exige la correction des preuves partielles, vides ou tronquées avant de poursuivre.
- Impact de release : `patch`.

## 1.12.18 - 2026-09-27

### Outils gratuits uniquement

- Interdit toute activation de service payant, runner supérieur, quota supplémentaire ou moyen de paiement sans accord explicite.
- Privilégie les outils locaux, open source, gratuits et les runners GitHub Actions standards.
- Bloque toute tentative de contournement d'un quota ou d'une facturation.
- Impact de release : `patch`.

## 1.12.17 - 2026-09-27

### Clôture documentaire Trello

- Rend obligatoire une dernière case de checklist pour mettre à jour et relire les README, docs, changelog et notes de release applicables.
- Interdit de passer la carte à `Done` avant la preuve de cette dernière case.
- Impact de release : `patch`.

## 1.12.16 - 2026-09-27

### Preuve Trello fiable

- Impose la saisie en texte brut et la fermeture des menus d'autocomplétion avant validation d'un commentaire.
- Impose la relecture du commentaire publié dans l'activité avant de considérer la preuve comme valide.
- Impact de release : `patch`.

## 1.12.15 - 2026-09-27

### Contrôle automatisé de frontière projet

- Ajoute un garde avant push qui bloque les références aux outils internes dans les fichiers suivis du projet.
- Vérifie que la détection bloque une fuite et accepte un livrable neutre.
- Impact de release : `patch`.

## 1.12.14 - 2026-09-27

### Frontière entre kit et projet

- Interdit l'exposition des noms, fichiers et mécanismes internes du kit dans les livrables projet.
- Ajoute la politique de séparation aux kits Codex et Claude.
- Impact de release : `patch`.

## 1.12.13 - 2026-09-27

### Porte conception avant développement

- Bloque l'implémentation tant que `docs/design/design-readiness.md` n'est pas approuvé et complet.
- Ajoute le contrôle preflight du statut, des cases ouvertes et des marqueurs de conception.
- Ajoute le template et l'initialisation du manifeste de readiness pour Codex et Claude.
- Impact de release : `patch`.

## 1.12.12 - 2026-09-27

### Numérotation et ordre des cartes Trello

- Ajoute une numérotation stable `MVP-001` ou `POST-MVP-001` fondée sur les dépendances.
- Documente l'ordre d'exécution, les groupes parallèles et les décisions de périmètre.
- Ajoute les files `MVP - À développer` et `Post-MVP - À développer` uniquement lorsque les deux phases existent.
- Impact de release : `patch`.

## 1.12.11 - 2026-09-26

### Goal obligatoire pour chaque carte

- Crée un Goal dès le début de toute demande explicite de finalisation d'une carte Trello, même avec une seule case ouverte.
- Réserve le nombre de checks au choix de parallélisation et non à l'activation du Goal.
- Impact de release : `patch`.

## 1.12.10 - 2026-09-26

### Attribution dynamique des checks d'un Goal

- Réévalue les checks ouverts et les agents disponibles à chaque relecture du Goal.
- Attribue immédiatement chaque check autonome à un agent disponible ou crée/active un agent compétent.
- Trace l'attribution, le périmètre, la preuve attendue et l'heure de début.
- Impact de release : `patch`.

## 1.12.9 - 2026-09-26

### Délégation automatique à la création des Goals

- Ajoute au Goal un plan de création ou d'activation d'agents pour les cartes comportant au moins trois tâches indépendantes.
- Exige la partition, les preuves, les dépendances et l'agent intégrateur avant le démarrage parallèle.
- Conserve une branche et une PR finales par carte.
- Impact de release : `patch`.

## 1.12.8 - 2026-09-26

### Cible frontend Framer-like

- Ajoute une cible comparative de rendu Framer-like à 99 % sur la qualité perçue.
- Renforce les contrôles de composition, motion, interactions, responsive et micro-détails.
- Maintient les exigences d'accessibilité, de performance, de provenance et de maintenabilité.
- Impact de release : `patch`.

## 1.12.7 - 2026-09-26

### Parallélisation contrôlée des agents

- Autorise plusieurs agents sur une même carte lorsque les lots sont indépendants et partitionnés.
- Autorise plusieurs agents du même rôle sur des cartes, fichiers, parcours ou lots distincts.
- Ajoute un agent intégrateur chargé de l'assemblage, des conflits, des tests et des preuves finales.
- Impact de release : `patch`.

## 1.12.6 - 2026-09-26

### Contenu visuel frontend premium

- Encourage la génération d'images réalistes et spécifiques lorsque le produit en a besoin.
- Ajoute les contrôles de provenance, artefacts, responsive, performance, accessibilité et crédibilité.
- Renforce les livrables et interdictions de l'agent frontend Codex et Claude.
- Impact de release : `patch`.

## 1.12.5 - 2026-09-26

### Attente récupérable des Goals

- Ajoute l'état `waiting` pour les CI, intégrations temporaires indisponibles et commandes réessayables.
- Interdit de transformer automatiquement ces attentes en `blocked` ou en pause native du Goal.
- Ajoute un test vérifiant qu'un checkpoint `waiting` conserve la reprise possible.
- Impact de release : `patch`.

## 1.12.4 - 2026-09-26

### Synchronisation Trello événementielle

- Interdit les mises à jour groupées après plusieurs transitions ou preuves.
- Impose une synchronisation et une relecture immédiates après chaque événement significatif.
- Documente le checkpoint local et le rejeu ordonné en cas d'indisponibilité Trello.
- Impact de release : `patch`.

## 1.12.3 - 2026-09-26

### Dimensionnement adaptatif des tableaux Trello

- Adapte le nombre de colonnes de travail au nombre de personnes actives.
- Conserve les colonnes de gouvernance stables et limite les colonnes de travail à quatre.
- Impact de release : `patch`.

## 1.12.2 - 2026-09-26

### Enchaînement automatique des cartes Trello

- Ajoute la sélection automatique de la prochaine carte éligible après clôture vérifiée d'une carte lors d'une autorisation de lot.
- Ignore explicitement les cartes bloquées, dépendantes, `time-gated`, en revue ou déjà terminées.
- Impact de release : `patch`.

## 1.12.1 - 2026-09-26

### Correction du synchroniseur external

- Corrige la cible de synchronisation pour éviter la création de `.codex/.codex`.
- Corrige l’écriture de la version dans `.workspace.toml`.
- Impact de release : `patch`.

## 1.12.0 - 2026-09-26

### Goal automatique pour les cartes Trello multi-étapes

- Active automatiquement le contrat Goal pour une demande de finalisation d'une carte comportant au moins deux cases ouvertes.
- Rattache l'objectif au titre, à la checklist, à la Definition of Done, aux preuves et aux contraintes de livraison de la carte.
- Conserve un fonctionnement local explicite lorsque le mécanisme Goal natif n'est pas disponible.
- Impact de release : `minor`.

## 1.11.0 - 2026-09-26

### Application du cahier des charges agentique

- Ajoute la validation explicite de la session, du dernier tour et des échecs d'outils.
- Ajoute `validate-session-state.sh` aux kits Codex et Claude.
- Renforce le garde avant réponse sur les états distribués et les environnements distants.
- Documente l'état d'implémentation et les limites des adaptateurs Agents API/webhooks.
- Impact de release : `minor`.

## 1.10.0 - 2026-09-26

### Continuité de session fondée sur les objectifs

- Ajoute une politique commune de continuité de session aux kits Codex et Claude.
- Documente l'utilisation d'un objectif persistant natif lorsqu'il est disponible, avec résultat attendu, preuves, contraintes, budget et condition de blocage.
- Ajoute les métadonnées d'objectif à `RUNTIME-STATE.md`.
- Interdit de présenter Agent, Work locally, idle ou un tour terminé comme une garantie d'autonomie continue.
- Aligne la clôture sur la vérification réelle des outils et des preuves.
- Ajoute les contrôles runtime pour les actions requises, reprises, budgets, environnements, requêtes en attente et artefacts.
- Documente l'idempotence, la signature et la déduplication des webhooks, la traçabilité et la protection des secrets.
- Impact de release : `minor`.

## 1.9.0 - 2026-09-26

### Continuité de session fondée sur les objectifs

- Ajoute une politique commune de continuité de session aux kits Codex et Claude.
- Documente l'utilisation d'un objectif persistant natif lorsqu'il est disponible, avec résultat attendu, preuves, contraintes, budget et condition de blocage.
- Ajoute les métadonnées d'objectif à `RUNTIME-STATE.md`.
- Interdit de présenter Agent, Work locally, idle ou un tour terminé comme une garantie d'autonomie continue.
- Aligne la clôture sur la vérification réelle des outils et des preuves.
- Impact de release : `minor`.

## 1.8.2 - 2026-09-26

### Exécution agentique sans confirmation redondante

- Autorise immédiatement les actions réversibles explicitement demandées par l'utilisateur, notamment la création d'une carte Trello et du work item associé.
- Interdit de demander une confirmation supplémentaire pour une action déjà demandée.
- Ajoute des contrôles de cohérence pour maintenir cette règle dans les kits Codex et Claude.
- Ajoute un état runtime obligatoire et un garde avant réponse pour empêcher les clôtures prématurées.
- Renforce `checkpoint.sh` et ajoute un test automatisé des états `running` et `complete`.
- Impact de release : `patch`.

## 1.8.0 - 2026-09-25

### Portes de gouvernance exécutables

- Ajoute un registre TSV structuré aux nouveaux work items pour les huit portes du contrat central.
- Bloque le push et la livraison lorsqu une porte reste ouverte ou sans preuve.
- Ajoute des scénarios de non-régression pour les registres incomplets, valides et sans preuve.
- Exécute les tests de gouvernance dans la CI et contrôle la parité Codex et Claude.

## 1.7.0 - 2026-09-25

### Contrat de gouvernance central

- Ajoute un registre d obligations persistant avec responsable, déclencheur, preuve, état et prochaine action.
- Ajoute huit portes obligatoires couvrant intake, conception, périmètre, validation, documentation, intégrations, audit et livraison.
- Aligne les parcours Codex et Claude et ajoute un audit automatisé de cohérence.
- Interdit la clôture tant qu une obligation applicable ne possède pas de preuve ou une justification explicite.

### Synchronisation Trello

- Privilégie les connecteurs Trello déjà disponibles dans la session.
- Interdit de proposer l’installation d’outils de remplacement lorsqu’une intégration connectée existe.
- Ajoute un checkpoint local et la poursuite des tâches indépendantes lorsque Trello est réellement indisponible.

## 1.6.3 - 2026-09-25

### Autonomie après le cadrage

- Conserve les réponses partielles au questionnaire et ne redemande que les décisions réellement manquantes.
- Lance automatiquement l onboarding, la conception et le flux prévu dès que les blocages de cadrage sont levés.
- Interdit de demander « Continue » ou « fais tout » pour déclencher une étape déjà autorisée.

### Intégrité des branches

- Ajoute un contrôle explicite du diff complet par rapport au work item avant commit final et Pull Request.
- Bloque les branches qui mélangent internationalisation, configuration, maintenance ou plusieurs work items.
- Documente la création automatique d’une branche propre depuis la branche d’intégration et le report des seuls commits pertinents.

## 1.6.2 - 2026-09-24

### Synchronisation temps réel Trello

- Impose la validation, le cochage, la relecture et la reprise séquentielle après chaque élément.
- Interdit de cocher plusieurs éléments en différé ou sans preuve.

## 1.6.1 - 2026-09-24

### Démarrage obligatoire des cartes Trello

- Impose le déplacement de la carte active dans `In Progress` avant toute analyse ou modification.
- Ajoute une preuve de relecture de la liste, des labels, de la checklist et de la Definition of Done.
- Bloque le codage si l état Trello et l état local ne correspondent pas.

## 1.6.0 - 2026-09-24

### Gouvernance visuelle Trello

- Ajoute des listes, étiquettes, couleurs et règles de nommage standardisées.
- Rend le rendu du tableau lisible, accessible et vérifiable après synchronisation.
- Interdit les doublons d étiquettes et les descriptions mal formatées.

## 1.5.0 - 2026-09-24

### Documentation technique en anglais

- Rend l anglais obligatoire pour les README, commentaires, docstrings, scripts, CI, work items et rapports techniques, sauf dérogation explicite du profil projet.
- Normalise les séparateurs de sections et les métadonnées TODO et FIXME.
- Impose la synchronisation documentaire après chaque changement significatif.
- Ajoute une validation de cohérence avant commit et Pull Request.

## 1.4.0 - 2026-09-24

### Demandes exceptionnelles

- Ajoute une classification S1 à S4 et rend Trello obligatoire pour les demandes structurantes ou critiques.
- Ajoute un work item, une Definition of Done, un retour arrière et un mode local si Trello est indisponible.

## 1.2.2 - 2026-09-23

### Fiabilité

- Ajoute la restauration automatique du kit précédent après une synchronisation échouée.
- Conserve la sauvegarde et signale explicitement le rollback.

## 1.2.1 - 2026-09-23

### Sécurité et fiabilité

- Ajoute des timeouts et une concurrence contrôlée aux workflows.
- Épingle les actions GitHub de checkout et de configuration Python par SHA.
- Réduit les risques de mises à jour external concurrentes.

## 1.2.0 - 2026-09-23

### Ajouts

- Ajoute la carte de documentation du dépôt.
- Ajoute le diagnostic local Codex et Claude.
- Rend vérifiables le mode, la version, le manifeste, le cahier et les fichiers external suivis par Git.

## 1.1.9 - 2026-09-23

### Documentation

- Réorganise le guide d installation avec une progression numérotée cohérente.
- Met à jour le README principal vers la version réelle du kit.
- Complète les README des distributions native et external.
- Documente les fichiers suivis, les données protégées, les mises à jour et le GitFlow.

## 1.1.8 - 2026-09-23

### Corrections

- Ajoute une validation pre-push dédiée au mode external.
- Évite les contrôles de profil et les artefacts générés incompatibles avec un kit local ignoré.
- Conserve la détection des secrets, du suivi Git interdit et des workflows invalides.

## 1.1.7 - 2026-09-23

### Corrections

- Rend le rapport de cadrage obligatoire comme première réponse du mode initialisation.
- Interdit les résumés de configuration avant la vérification explicite du cahier des charges.
- Distingue strictement les statuts absent, pending et accepted.

## 1.1.6 - 2026-09-23

### Améliorations

- Rend l origine et le statut du cahier des charges explicites à chaque initialisation.
- Signale les fichiers réellement lus, les fichiers manquants et l action suivante.
- Interdit de présenter un cahier existant comme reçu dans le chat sans preuve.

## 1.1.5 - 2026-09-23

### Corrections

- Corrige la mise à jour forcée d un kit déjà installé.
- Préserve les données projet tout en actualisant réellement KIT.toml et les fichiers universels.

## 1.1.4 - 2026-09-23

### Améliorations

- Remplace la navigation de dossiers par un sélecteur clavier sans dépendance obligatoire.
- Sépare clairement l entrée dans un dossier et la sélection du projet.
- Ajoute le retour parent avec Backspace ou la flèche gauche.

## 1.1.3 - 2026-09-23

### Ajouts

- Ajoute la synchronisation locale automatique du kit externe.
- Protège le cahier des charges, l état projet, les décisions et les work items lors des mises à jour.
- Crée une sauvegarde avant chaque remplacement du moteur du kit.

### Historique 1.12.31

- Réduit la cadence des commentaires Trello pour éviter les cartes qui stagnent sous des micro-mises à jour.
- Impose des synthèses uniquement lors d'événements significatifs, avec une synthèse finale probante.
### Historique 1.1.2 - 2026-09-23

### Corrections

- Ajoute le mode initialisation utilisable dans une conversation déjà ouverte.
- Rend la porte du cahier des charges explicitement relançable sans redémarrer la session.

### Historique 1.1.2 - 2026-09-23 (complément 1)

### Corrections

- Améliore l’assistant interactif de sélection du mode.
- Corrige les exemples manuels d’installation Codex et Claude.
- Clarifie les parcours native et external dans les README.

### Historique 1.1.2 - 2026-09-23 (complément 2)

### Ajouts

- Ajoute les distributions `native` et `external`.
- Ajoute le manifeste `.workspace.toml` et le workflow de mise à jour externe.
- Conserve les fichiers d’orchestration localement sans les publier dans le dépôt projet en mode external.

### Historique 1.1.2 - 2026-09-23 (complément 3)

### Corrections

- Corrige le workflow de mise à jour pour récupérer son script officiel malgré l’ignorance de `.codex/` et `.claude/`.
- Rend la détection et la mise à jour automatique utilisables dans les projets importateurs.

### Historique 1.1.2 - 2026-09-23 (complément 4)

### Corrections

- Renforce la synchronisation Trello après chaque livraison et la relecture des checklists.
- Distingue les tâches terminées, les décisions humaines requises et les blocages réels.
- Rend la validation navigateur obligatoire pour les changements frontend.
- Ajoute le routage universel des demandes hors cahier des charges initial.

### Historique 1.1.2 - 2026-09-22 (complément 5)

- Corrige la condition de secret du workflow de publication GitHub.

### Historique 1.1.2 - 2026-09-22 (complément 6)

- Fixe le déclenchement et la publication idempotente des Releases GitHub.
- Maintient la synchronisation documentaire et le contrôle de version.


Ce projet suit le versionnement sémantique. Les changements publiés sont regroupés par version et classés en ajouts, corrections, sécurité, changements incompatibles et dépréciations.

## Non publié

- Clarifie que les versions reflètent les évolutions consommées du kit et non chaque maintenance interne.

- Corrige le déclencheur de tags et rend la publication Release idempotente.

- Corrige les permissions du workflow Release et documente le secret nécessaire à la mise à jour About.

- Ajoute la publication automatique des Releases et la mise à jour de la section About après un tag sur main.

- Ajoute le contrat documentaire premium, les Skills de rédaction et d’audit et la validation automatique des documents.

- Supprime les contextes GitHub Actions optionnels non déclarés et détecte automatiquement dev ou develop.

- Ajoute la création et la mise à jour idempotente du gitignore lors de l’installation.

- Corrige la navigation du sélecteur de dossiers avec choix explicite du dossier courant et retour au parent.

- Ajoute un sélecteur de dossier avec navigation fzf et un fallback Bash sans dépendance obligatoire.

- Améliore l’installateur avec un assistant terminal coloré, des choix guidés et un résumé avant installation.

- Verrouille les Pull Requests automatiques sur dev ou develop et interdit toute promotion automatique vers main.

- Ajout du choix d’activation des mises à jour automatiques lors de l’initialisation Codex ou Claude.

- Complète la politique de sécurité et ajoute un résumé rassurant dans le README principal.

- Réorganisation du README principal pour présenter l’installation et le démarrage avant les détails avancés.

- Suppression du doublon de version dans le README principal et clarification complète de l’installation et des mises à jour automatiques.

- Ajout d’un installateur qui sélectionne automatiquement Codex ou Claude et installe uniquement la variante nécessaire.

- Ajout ou correction : inscrire ici chaque changement visible avant la release.
- Ajout du synchroniseur non destructif et du workflow de Pull Request automatique pour propager les mises à jour du kit dans les projets utilisateurs.

### Historique 1.1.2 - 2026-09-21

### Corrections

- Renforcement de l’autonomie continue pendant l’attente et la reprise des CI.
- Ajout de la règle de traitement par lots des dettes historiques du périmètre.
- Clarification des corrections réversibles qui ne nécessitent pas de demander « Continue ».

## 1.0.7 - 2026-09-21

### Corrections

- Ajout d’un lint Markdown explicite et bloquant pour supprimer les avertissements jaunes avant fusion.
- Ajout de la configuration `.markdownlint.json` adaptée aux README, aux frontmatters Claude et aux tableaux du kit.

## 1.0.6 - 2026-09-21

### Ajouts

- Ajout d’un contrôle CI qui exige les trois README publics pour les changements du kit.
- Ajout d’un contrôle de cohérence entre `VERSION`, `KIT.toml`, les README et le changelog.
- Ajout de l’affichage du tag de version sur les README.

## 1.0.5 - 2026-09-21

### Corrections

- Correction des formulations des README afin d’indiquer explicitement les 16 agents disponibles.

## 1.0.4 - 2026-09-21

### Documentation

- Mise à jour du README principal et des README Codex et Claude avec l’inventaire fonctionnel réel, la gouvernance des spécialistes, les checkpoints, le suivi des coûts et le mode Trello `time-gated`.

## 1.0.3 - 2026-09-21

### Corrections

- Synchronisation des versions affichées dans les README internes des deux kits.
- Ajout des profils de modèles Claude pour les dix agents spécialistes optionnels.

## 1.0.2 - 2026-09-21

### Corrections

- Correction du niveau de titre dans la gouvernance publique du kit Claude.

## 1.0.1 - 2026-09-21

### Ajouts

- Ajout du mode `time-gated` pour suspendre uniquement les cartes Trello dépendantes d’une échéance.
- Ajout de l’obligation de mise à jour détaillée du README pour chaque changement livré.

### Corrections

- Le Coordinateur doit lire la gouvernance des spécialistes avant toute délégation et justifier leur activation.

## 1.0.0 - 2026-09-21

### Ajouts

- Ajout de dix agents spécialistes optionnels pour le produit, la QA, le DevOps, la performance, la recherche UX, l’accessibilité, les données, la documentation, les releases et la conformité.
- Ajout de la gouvernance d’activation et de supervision des agents spécialistes.
- Ajout du suivi interne des coûts et du routage des modèles par risque.

### Corrections

- Le Coordinateur lit désormais la gouvernance des spécialistes avant toute délégation.
- Le preflight accepte les agents optionnels tout en conservant les six agents du noyau obligatoires.

## 0.1.0 - 2026-09-17

### Ajouts

- Première version publiée des starter kits Codex et Claude Code.
- Gouvernance, Gitflow, conception, journal qualité, contrôles CI et option Trello.
## 1.2.3 - 2026-09-24

### Fiabilité des décisions

- Ajoute une politique universelle de recherche Internet actualisée pour Codex et Claude.
- Rend obligatoires les recherches pour les informations évolutives, réglementaires, de sécurité, de compatibilité et de coût.
- Impose la traçabilité des sources, des versions, des dates et des décisions influencées.
- Ajoute un routage explicite des recherches vers les agents concernés.
- Réutilise les recherches valides et interdit l'envoi de secrets ou de données personnelles non anonymisées.
## 1.2.4 - 2026-09-24

### Continuité des cartes

- Ajoute une boucle obligatoire de continuation après chaque livraison partielle, PR, fusion, CI ou synchronisation Trello.
- Interdit de terminer l'intervention lorsqu'une case autonome reste ouverte.
- Impose la reprise immédiate du prochain work item jusqu'à la Definition of Done réelle.
- Distingue explicitement une livraison intermédiaire d'une clôture de carte.
## 1.2.5 - 2026-09-24

### Autonomie continue

- Renforce le contrat d'exécution sans interruption pour toutes les actions autorisées.
- Interdit les demandes intermédiaires de type « Continue » lorsqu'une action autonome reste disponible.
- Ajoute une procédure obligatoire avant toute déclaration de blocage.
- Oblige l'agent à poursuivre les tâches indépendantes lorsqu'une intégration ou une CI est indisponible.
- Interdit les conclusions basées uniquement sur une CI en cours, une PR ouverte ou une erreur corrigeable.
## 1.2.6 - 2026-09-24

### Continuité d'exécution

- Rend l'interdiction de rendre la main avec une action autonome restante visible dans les points d'entrée Codex et Claude.
- Rend les politiques d'autonomie et de clôture obligatoires pour le Coordinateur.
- Traite chaque PR, fusion, CI et rapport intermédiaire comme un checkpoint et non comme une fin de tâche.
- Empêche explicitement la clôture conversationnelle après une simple liste de tâches restantes.
## 1.2.7 - 2026-09-24

### Exécution des cartes

- Ajoute un protocole de session continue pour chaque carte Trello.
- Interdit les annonces de poursuite sans action observable dans le même tour.
- Rend obligatoire la reprise immédiate de la prochaine case ouverte.
- Conditionne la fin de session à la relecture de Trello et à un état final prouvé.
## 1.2.8 - 2026-09-24

### Cohérence documentaire

- Rend obligatoire la synchronisation du code, de la configuration, des README, de la conception, des décisions, des work items, du journal qualité, du changelog, des preuves et de Trello.
- Transforme toute documentation obsolète en anomalie de livraison.
- Renforce l'audit documentaire avant la Definition of Done.
## 1.2.9 - 2026-09-24

### GitFlow des cartes

- Impose une branche unique et une seule PR finale par carte Trello.
- Regroupe les étapes, corrections et validations avec des commits atomiques.
- Interdit les PR intermédiaires par checklist sauf demande explicite ou besoin critique documenté.
## 1.3.0 - 2026-09-24

### Exécution persistante

- Ajoute un contrat d'exécution persistante chargé par les points d'entrée et le Coordinateur.
- Rend obligatoire une action observable avant tout compte rendu.
- Ajoute les états `current_action`, `next_action`, `execution_status` et `last_observable_evidence`.
- Interdit toute conclusion lorsque la session est encore `running` ou `waiting-ci`.
- Rend les interruptions reprenables depuis le dernier checkpoint réel.
## 1.3.1 - 2026-09-24

### Mode d'exécution

- Documente l'utilisation obligatoire du mode Agent avec Work locally pour modifier un projet.
- Distingue explicitement le mode Plan, le mode lecture seule et le mode d'exécution.
- Ajoute la reprise contrôlée depuis `RUNTIME-STATE.md` lorsque le mode d'exécution est interrompu.
