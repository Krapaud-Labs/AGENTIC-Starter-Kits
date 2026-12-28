# Historique des versions

Chronologie des versions publiées et des versions préparées dans le dépôt. Les tags Git servent de référence pour les versions publiées; `CHANGELOG.md` conserve le détail de chaque release.

| Version | Date | Évolution |
|---|---|---|
| 2.1.24 | 2026-12-28 | Répare les points d'entrée shared absents ou obsolètes même quand le script de réparation est copié dans le projet; protège les liens hors registre et teste Codex/Claude. |
| 2.1.23 | 2026-12-27 | Rend les clôtures idempotentes avec preuve CI sur le SHA livré, garde les annulations hors des reprises actives et fiabilise les synchronisations shared versionnées pour Codex et Claude. |
| 2.1.22 | 2026-12-20 | Corrige les lanceurs symboliques du kit partagé pour résoudre l’installation active, avec régression Codex/Claude. |
| 2.1.21 | 2026-12-20 | Corrige la racine Git et le mode exécutable de l’auto-réparation runtime Codex/Claude, avec validation SessionStart. |
| 2.1.20 | 2026-12-20 | Ajoute le secours Git borné pour vérifier et synchroniser le kit lorsque les transports HTTP échouent, avec tests Codex/Claude. |
| 2.1.19 | 2026-12-20 | Répare les points d'entrée shared via leur cible régulière, valide strictement les liens actifs et teste Codex/Claude. |
| 2.1.18 | 2026-12-19 | Sépare les routes GitHub et la vérification des Goals, et empêche les rattachements non prouvés ou les Goals en double. |
| 2.1.17 | 2026-12-19 | Rend la livraison automatique du manifeste réentrante, réutilise uniquement les branches sûres et préserve les worktrees actifs. |
| 2.1.16 | 2026-12-18 | Renforce la récupération navigateur Codex/Claude, les solutions de repli selon la preuve et les tests de panne. |
| 2.1.15 | 2026-12-18 | Utilise le kit local après échec réseau, tente GitHub CLI en secours et espace les reprises. |
| 2.1.14 | 2026-12-11 | Corrige la lecture des clés runtime historiques dupliquées et ajoute des tests de garde Codex/Claude. |
| 2.1.13 | 2026-12-10 | Corrige les verrous de session Codex/Claude et la synchronisation shared, avec récupération sûre, attente bornée et diagnostics du propriétaire. |
| 2.1.12 | 2026-12-06 | Persiste les demandes utilisateur et les preuves visuelles; limite conception, responsive et audits aux besoins réels de la carte pour accélérer les features sans perdre les contrôles finaux. |
| 2.1.11 | 2026-12-04 | Clarifie les règles de promotion et de CI, aligne le suivi Kanban entre GitHub Projects et Trello, corrige les guides et restaure un historique complet depuis les tags publiés. |
| 2.1.10 | 2026-12-04 | Borne la synchronisation à 30 secondes et arrête proprement ses descendants; exécute tous les contrats shell dans la CI et réaligne les tests et le guide Langfuse. |
| 2.1.9 | 2026-12-04 | Corrige le registre TSV, l’approbation du bootstrap, le provisionnement central de Python et le chargement à la demande des outils de tâche, avec scénarios de non-régression dans la CI. |
| 2.1.8 | 2026-12-04 | Automatise le démarrage contrôlé et le contrôle de disponibilité de Langfuse. |
| 2.1.7 | 2026-12-04 | Ajoute la configuration Langfuse après installation sans réinitialiser le projet. |
| 2.1.6 | 2026-12-04 | Ajoute le choix Langfuse désactivé, local ou VPS à l'installation shared, avec configuration sans secret et politique de preuve. |
| 2.1.5 | 2026-12-03 | Parallélise les demandes intermédiaires indépendantes et conserve le Goal principal actif. |
| 2.1.4 | 2026-12-03 | Verrouille les questionnaires interactifs jusqu'à réponse et empêche leur disparition après un message intermédiaire. |
| 2.1.3 | 2026-12-03 | Rend les échecs de synchronisation causaux et vérifiables au lieu de produire des marqueurs `failed` incomplets. |
| 2.1.2 | 2026-12-01 | Impose Playwright exclusivement pour les preuves visuelles et ajoute les contrôles Codex/Claude associés. |
| 2.1.1 | 2026-11-30 | Synchronisation shared automatiquement retentée après échec temporaire, avec fallback local contrôlé et comportement identique Codex/Claude. |
| 2.1.0 | 2026-11-29 | Version majeure d orchestration rapide avec quatre phases, routage proportionné, budgets et anti-boucles renforcés. |
| 2.0.37 | 2026-11-29 | Ajoute le routage d orchestration proportionné avec mode initialisation rapide et audit explicite. |
| 2.0.36 | 2026-11-29 | Ajoute le mode de refonte frontend globale avec lots parallèles, cycles bornés et audit final unique. |
| 2.0.35 | 2026-11-29 | Impose le pipeline frontend desktop puis responsive et la preuve Docker sur le SHA livré. |
| 2.0.34 | 2026-11-27 | Empêche les boucles de démarrage liées à une synchronisation lente ou répétée. |
| 2.0.33 | 2026-11-27 | Corrige la sauvegarde récursive `rsync`, sécurise le verrou shared et corrige la cible imbriquée Claude. |
| 2.0.32 | 2026-11-26 | Fiabilise la persistance, la validation et la reprise idempotente des questions interactives Codex et Claude. |
| 2.0.31 | 2026-11-24 | Ajoute la récupération bornée des outils et du navigateur, les alternatives vérifiables et la poursuite des tâches indépendantes. |
| 2.0.30 | 2026-11-24 | Renforce la séparation exécutable des rôles spécialistes, exige la correspondance thread/identifiant et ajoute les tests de non-substitution. |
| 2.0.29 | 2026-11-24 | Centralise l'autonomie continue, le routage spécialiste et la classification stricte des blocages. |
| 2.0.28 | 2026-11-24 | Renforce l'auto-réparation runtime, préserve les liens shared et isole les traces de session par projet. |
| 2.0.27 | 2026-11-24 | Clarifie l'installation shared, le registre commun, les cahiers externes, les mises à jour et le dépannage. |
| 2.0.26 | 2026-11-24 | Étend les demandes interactives persistantes à tous les agents et tous les types de décisions utilisateur. |
| 2.0.25 | 2026-11-24 | Corrige la persistance des questions interactives dans le projet courant et teste la reprise par identifiant. |
| 2.0.24 | 2026-11-24 | Rend le questionnaire interactif d'initialisation persistant et obligatoire dans Codex et Claude. |
| 2.0.23 | 2026-11-24 | Renforce tous les agents avec une politique commune et un test de parité modèles, skills, contrats et documentation. |
| 2.0.22 | 2026-11-24 | Corrige et renforce l'agent SEO, GEO et E-E-A-T, ses modèles, politiques, inventaires et contrats. |
| 2.0.21 | 2026-11-24 | Ajoute le spécialiste SEO, GEO et E-E-A-T et son routage vérifiable. |
| 2.0.20 | 2026-11-24 | Renforce le frontend premium, les refontes sur composition indépendante, l'architecture réutilisable et la cadence d'audit finale. |
| 2.0.19 | 2026-11-19 | Supprime les branches de travail après fusion vérifiée dans dev ou develop. |
| 2.0.18 | 2026-11-19 | Isole les conversations, Goals, branches et rapports par scope persistant. |
| 2.0.17 | 2026-11-19 | Récupère les verrous de démarrage périmés et distingue les processus actifs. |
| 2.0.16 | 2026-11-19 | Ajoute l agent juriste, son routage, ses sources et ses garde-fous de décision humaine. |
| 2.0.15 | 2026-11-18 | Livre systématiquement `.workspace.toml` avec le travail en cours et réaligne le contrat d entrée Codex. |
| 2.0.14 | 2026-11-18 | Sérialise les sessions et protège le registre shared contre les collisions concurrentes. |
| 2.0.13 | 2026-11-18 | Rend les corrections courantes rapides et reporte les audits lourds à la fin ou sur demande explicite. |
| 2.0.12 | 2026-11-18 | Réduit les contrôles réseau et les recalculs SHA coûteux au démarrage tout en conservant une vérification forcée disponible. |
| 2.0.11 | 2026-11-14 | Réduit le contexte des Goals et évite la réinjection des historiques complets. |
| 2.0.10 | 2026-11-14 | Traite l épuisement du budget natif comme un arrêt technique du Goal et non comme un blocage projet. |
| 2.0.9 | 2026-11-07 | Harmonise tous les agents spécialistes et impose des audits proportionnels regroupés en fin de carte ou réservés au mode audit. |
| 2.0.8 | 2026-11-07 | Ajoute les modes d'exécution et limite les audits exhaustifs aux cartes d'audit, demandes explicites ou risques critiques. |
| 2.0.7 | 2026-11-07 | Sépare les contrôles de régression indispensables des audits complets, regroupés en fin d'implémentation ou sur demande. |
| 2.0.6 | 2026-11-07 | Corrige les faux blocages GitHub et la détection de branche d intégration. |
| 2.0.5 | 2026-11-07 | Renforce la détection Docker multi-contexte et distingue CLI, daemon, socket et stack. |
| 2.0.4 | 2026-11-06 | Autorise la reprise d initialisation sur un runtime terminé sans Goal actif. |
| 2.0.3 | 2026-11-06 | Corrige l extraction du mode shared dans le diagnostic Codex. |
| 2.0.2 | 2026-11-06 | Corrige la résolution de la racine Git depuis un kit shared lié symboliquement. |
| 2.0.1 | 2026-11-06 | Corrige l affichage du mode shared dans le diagnostic Codex et aligne les manifestes. |
| 2.0.0 | 2026-11-06 | Première fondation Agentic 2.0 : migration, runtime, orchestration spécialisée et portes de release. |
| 1.18.3 | 2026-11-06 | Regroupe les audits lourds responsive, visuels, navigateur, accessibilité et performance en fin d implémentation; Conserve uniquement les contrôles rapides de non-régression pendant le développement; Ajoute des exceptions explicites pour une demande utilisateur, un risque critique ou une preuve nécessaire au choix technique |
| 1.18.2 | 2026-11-06 | Renforce la sécurité, l anonymisation et la validation des rapports produits par les deux kits. |
| 1.18.1 | 2026-11-06 | Rend la cadence GitFlow et l'unicité de la PR par carte vérifiables par script et scénarios CI. |
| 1.18.0 | 2026-11-06 | Rend les budgets Goal et les contrôles de contexte exécutables, avec scénarios négatifs et audit strict. |
| 1.17.9 | 2026-11-06 | Ajoute la politique et le vérificateur du registre central des outils avec contrôle de parité Codex/Claude dans la CI. |
| 1.17.8 | 2026-11-06 | Renforce le correcteur local des rapports, la déduplication, la pagination, l outbox atomique et les tests Codex/Claude. |
| 1.17.7 | 2026-11-06 | Rend la synchronisation shared transactionnelle avec verrou, phases, rollback complet, préservation des fichiers consommateurs et tests dédiés. |
| 1.17.6 | 2026-11-06 | Ajoute les scénarios comportementaux d initialisation et de reprise Codex/Claude, corrige le budget runtime initial et persiste la réconciliation du Goal natif. |
| 1.17.5 | 2026-11-05 | Réduit la surproduction documentaire par une politique canonique, un audit de structure et l archivage des rapports temporaires. |
| 1.17.4 | 2026-11-04 | Évite le blocage lorsque le Goal natif existe mais que le runtime le déclare temporairement indisponible. |
| 1.17.3 | 2026-11-04 | Force la relecture complète des instructions et du runtime après toute mise à jour du kit. |
| 1.17.2 | 2026-11-04 | Rend la synchronisation résiliente aux échecs DNS et distingue les canaux et causes de blocage. |
| 1.17.1 | 2026-11-04 | Répare le runtime incomplet et le deadlock de reprise lorsque le statut Goal natif manque. |
| 1.17.0 | 2026-10-25 | Regroupe les lots spécialisés, limite les relances et interdit les micro-audits sans changement d'état. |
| 1.16.99 | 2026-10-25 | Simplifie les tableaux à trois colonnes stables : Backlog, In progress et Done. |
| 1.16.98 | 2026-10-25 | Interdit les cartes GitHub Project terminées en brouillon et impose la conversion des brouillons suivis en Issues réelles. |
| 1.16.97 | 2026-10-25 | Rend automatique la transition terminale après preuve complète et interdit les confirmations intermédiaires artificielles. |
| 1.16.96 | 2026-10-24 | Ajoute un parcours de reprise rapide pour les projets existants, avec inventaire borné et audits détaillés reportés dans des cartes dédiées. |
| 1.16.95 | 2026-10-24 | Ajoute les modèles de cahier universel, vierge, de reconstitution et de changement Post-MVP ainsi que le registre de rangement et déduplication. |
| 1.16.94 | 2026-10-23 | Conserve les éléments natifs de GitHub Projects et applique le français uniquement au contenu géré par le kit. |
| 1.16.93 | 2026-10-23 | Unifie les règles Trello et GitHub Projects dans une politique commune avec adaptation des statuts, labels, tâches, commentaires, synchronisation et livraison. |
| 1.16.92 | 2026-10-23 | Rend le cahier initial du MVP immuable et crée une demande de changement séparée pour toute évolution postérieure. |
| 1.16.91 | 2026-10-23 | Archive automatiquement le cahier dans un dossier projet versionné et dédupliqué, hors des répertoires locaux ignorés. |
| 1.16.90 | 2026-10-23 | Autorise la reconstitution documentaire explicite d un cahier absent sans contourner la validation ni démarrer l implémentation. |
| 1.16.89 | 2026-10-22 | Répare le deadlock du runtime absent par bootstrap automatique et idempotent avant la validation de session. |
| 1.16.88 | 2026-10-22 | Corrige le routage des commandes de récupération dans les hooks Codex et Claude, avec régression sur les formes d événements supportées. |
| 1.16.87 | 2026-10-22 | Preuves de connecteurs externes vérifiables, récentes et relues, avec rejet des attestations fictives et sensibles. |
| 1.16.86 | 2026-10-21 | Registre pending idempotent et récupération fiable des rapports de sous-agents absents. |
| 1.16.85 | 2026-10-21 | Délégation spécialiste vérifiable au démarrage avec affectations par rôle et refus des chevauchements. |
| 1.16.84 | 2026-10-21 | Reprise du Goal natif avec fallback local lorsqu’une action autonome reste disponible, sans masquer les blocages externes. |
| 1.16.83 | 2026-10-21 | Élimine le deadlock des hooks en autorisant uniquement les commandes de récupération sûres, avec scénarios Codex/Claude. |
| 1.16.82 | 2026-10-21 | Canonisation automatique et idempotente de `RUNTIME-STATE.md` au démarrage, avec test Codex/Claude. |
| 1.16.81 | 2026-10-21 | Auto-correction locale des problèmes connus et rapport anonymisé de correction. |
| 1.16.80 | 2026-10-21 | Correcteur automatique contrôlé des rapports avec playbooks, tests et historique de correction. |
| 1.16.79 | 2026-10-21 | Corrige la boucle de reprise lorsque l'état utilisateur est résiduel sans demande en attente. |
| 1.16.78 | 2026-10-21 | Rend les kit reports exploitables avec cause, action, prochaine action, preuve et état du Goal; Conserve l’anonymisation des chemins, secrets et tokens |
| 1.16.77 | 2026-10-21 | Aligne le manifeste global `VERSION` avec les manifests Codex et Claude; Empêche le synchroniseur de considérer une version ancienne comme déjà à jour |
| 1.16.74 | 2026-10-20 | Fiabilisation des erreurs distantes, de la déduplication et de l'historique des rapports. |
| 1.16.73 | 2026-10-20 | Correction du chemin outbox et test réel de génération et déduplication des rapports. |
| 1.16.72 | 2026-10-20 | Lecture des rapports depuis tous les projets et rejeu automatique de l'outbox locale. |
| 1.16.71 | 2026-10-20 | Preuve de session renforcée avec mode de vérification et empreintes du manifeste et du kit. |
| 1.16.70 | 2026-10-20 | Garde anti-boucle par agent, contexte neuf après échec et arrêt des relances identiques. |
| 1.16.69 | 2026-10-20 | Audit des volumes de contexte et budgets exécutables des Goals, avec tests et politique de métriques. |
| 1.16.68 | 2026-10-20 | Manifeste d'empreintes du contexte généré automatiquement au démarrage et ignoré par Git. |
| 1.16.67 | 2026-10-20 | Optimisation du contexte agentique par chargement ciblé, cache d'empreintes et audit automatisé. |
| 1.16.66 | 2026-10-19 | Réconciliation contrôlée du Goal et du runtime avant reprise, avec voie blanche anti-deadlock et preuve d’état. |
| 1.16.65 | 2026-10-19 | Preuve d’exécution obligatoire des agents, détection des chevauchements et refus des rapports incomplets. |
| 1.16.64 | 2026-10-19 | Contrats spécialisés exécutables, routage par domaine, relecteurs obligatoires et tests de parité Codex/Claude. |
| 1.16.63 | 2026-10-19 | Recherche prioritaire dans le registre partagé, questionnaire unique avant installation interactive et arrêt anti-boucle des hooks en attente de réponse. |
| 1.16.62 | 2026-10-19 | Ajoute l état waiting-for-user avec questionnaire unique et reprise après réponse. |
| 1.16.61 | 2026-10-18 | Livraison automatique de `.workspace.toml` par worktree isolé, branche dédiée et PR vers `dev`. |
| 1.16.60 | 2026-10-18 | API gh facultative, fallback curl public et mises à jour accessibles aux utilisateurs sans privilège créateur. |
| 1.16.59 | 2026-10-18 | Réseau distant indisponible traité comme limite récupérable lorsque le kit local est cohérent. |
| 1.16.58 | 2026-10-18 | Synchronisation partagée autorisée par une exception de hook strictement exacte et reprise automatique après mise à jour détectée. |
| 1.16.57 | 2026-10-18 | Fallback automatique vers un registre temporaire lorsque le registre partagé est inaccessible en écriture. |
| 1.16.56 | 2026-10-18 | Bootstrap des outils rendu autonome et testé sans variable `config` héritée de la session. |
| 1.16.55 | 2026-10-18 | Réamorçage automatique de la porte SessionStart depuis PreToolUse, avec refus explicite uniquement si le bootstrap échoue réellement. |
| 1.16.54 | 2026-10-18 | Mode `shared` rendu unique dans l’installateur, les distributions et toute la documentation active. |
| 1.16.53 | 2026-10-18 | Suspension obligatoire lors d'une mise à jour détectée, sauvegarde runtime, livraison vers `dev`, vérification distante et reprise de `next_action`. |
| 1.16.52 | 2026-10-18 | Mode `shared` rendu obligatoire comme unique installation supportée, avec registre central et mises à jour unifiées. |
| 1.16.51 | 2026-10-18 | Installation automatique et idempotente des outils manquants dans le registre partagé, avec revalidation avant blocage. |
| 1.16.50 | 2026-10-17 | Bootstrap obligatoire de branche dédiée, refus des branches mélangées et branche/PR unique par feature ou carte GitHub Project. |
| 1.16.49 | 2026-10-17 | Garde universelle des délégations avec identifiants réels et preuves d'affectation.; Cahiers des charges centralisés hors des dépôts dans le dossier Projets.; Archive automatique des cahiers des charges par projet lors de l'installation.; Agent image-generation, routage obligatoire, réalisme, cohérence de thème, provenance, accessibilité et contrôle des artefacts.; Mode shared avec kit global unique et contexte local par projet. |
| 1.16.48 | 2026-10-17 | centralise les cahiers des charges hors des dépôts dans `Projets/Cahier-des-Charges/<nom-du-projet>`; détecte automatiquement le dossier parent `Projets` pour les projets directs ou imbriqués |
| 1.16.47 | 2026-10-17 | crée à l'installation une archive `Cahier-des-Charges/<nom-du-projet>/cahier-des-charges.md`; demande le nom du projet en mode interactif et utilise le dossier cible en mode automatisé |
| 1.16.46 | 2026-10-17 | ajoute l'agent spécialisé `image-generation` pour les médias réalistes et cohérents avec le projet; impose le routage, la provenance, le contrôle des artefacts, l'accessibilité et la validation d'intégration des images |
| 1.16.45 | 2026-10-17 | ajoute le mode `shared` avec une installation globale unique du kit; conserve le contexte et l’état propres à chaque projet via des liens ciblés |
| 1.16.44 | 2026-10-17 | Registre central des outils CLI, npm et Python, installation idempotente et environnement partagé. |
| 1.16.43 | 2026-10-17 | Contrôle lint obligatoire par fichier ouvert ou modifié. |
| 1.16.42 | 2026-10-17 | GitHub Projects devient le système de suivi principal. |
| 1.16.41 | 2026-10-15 | Modèle runtime initial valide et statut Goal natif explicite. |
| 1.16.40 | 2026-10-15 | Normalisation de la source officielle du kit. |
| 1.16.39 | 2026-10-15 | Synchronisation robuste des fichiers protégés et marqueurs alignés. |
| 1.16.38 | 2026-10-15 | Bootstrap automatique de RUNTIME-STATE et test de projet vierge. |
| 1.16.37 | 2026-10-14 | Routage spécialisé obligatoire avant toute feature, correction ou livraison. |
| 1.16.36 | 2026-10-11 | Validation stricte des cartes Trello avant et après création. |
| 1.16.35 | 2026-10-11 | Consolidation des audits et revalidation finale unique. |
| 1.16.34 | 2026-10-10 | Structure standardisée et vérifiée des commentaires Trello. |
| 1.16.33 | 2026-10-10 | Réconciliation sûre entre Goal natif actif et runtime bloqué. |
| 1.16.32 | 2026-10-10 | Refus des blocages globaux pour les actions encore réalisables. |
| 1.16.31 | 2026-10-09 | Garde anti-boucle exécutable après deux blocages identiques. |
| 1.16.30 | 2026-10-08 | Activation réelle des agents spécialisés à chaque Goal et chaque reprise. |
| 1.16.29 | 2026-10-08 | Exécution autonome des gates internes jusqu'à la PR vers dev. |
| 1.16.28 | 2026-10-08 | Garde de reprise native des Goals et refus des fausses reprises locales. |
| 1.16.27 | 2026-10-08 | Stabilisation des hooks de cycle de vie, résolution de racine fiable et test de régression. |
| 1.16.26 | 2026-10-08 | Synchronisation basée sur l’API GitHub authentifiée pour éviter les versions distantes périmées. |
| 1.16.25 | 2026-10-08 | Distinction des preuves publique, préproduction et opérateur, avec routage DevOps obligatoire. |
| 1.16.24 | 2026-10-08 | Limitation des blocages humains aux décisions réellement irréversibles ou critiques. |
| 1.16.23 | 2026-10-08 | Réduction des blocages humains abusifs et poursuite des portes indépendantes après délégation explicite. |
| 1.16.22 | 2026-10-08 | Régénération autonome des fixtures QA locales et du storage state après recréation de base. |
| 1.16.21 | 2026-10-08 | Routage QA renforcé avec alternatives locales et fixtures lorsqu’aucune cible authentifiée n’est disponible. |
| 1.16.20 | 2026-10-08 | Correction de la détection des limitations sandbox dans le diagnostic GitHub. |
| 1.16.19 | 2026-10-08 | Diagnostic GitHub renforcé avec distinction sandbox, accès renforcé et indisponibilité externe réelle. |
| 1.16.18 | 2026-10-08 | Correction des promesses de reprise automatique sans mécanisme de surveillance prouvé. |
| 1.16.17 | 2026-10-08 | Normalisation et validation stricte du statut natif `blocked`, avec preuve et cause séparées. |
| 1.16.16 | 2026-10-08 | Refus des faux blocages lorsque les portes audit ou livraison sont récupérables, avec exécution obligatoire de la prochaine action. |
| 1.16.15 | 2026-10-08 | Le mode external ne bloque plus une synchronisation du kit avec des gates produit historiques. |
| 1.16.14 | 2026-10-08 | Synchronisation basée sur l’archive de la branche main lorsque les tags de release ne sont pas disponibles. |
| 1.16.13 | 2026-10-08 | Correction du deadlock des hooks : les actions de récupération restent autorisées en état `blocked` ou `needs-review`. |
| 1.16.12 | 2026-10-08 | Correction du synchroniseur Codex, des chemins `.codex` et de l’installation de `AGENTS.md` à la racine du projet. |
| 1.16.11 | 2026-10-08 | Finalisation du durcissement des hooks avec journaux bornés, verrous, timeout de clôture, rapports agents et tests de parité. |
| 1.16.10 | 2026-10-08 | Renforcement complet des hooks et des clôtures, avec validation runtime, preuves agents, déduplication et contrôles sensibles. |
| 1.16.9 | 2026-10-08 | Audit et renforcement des hooks, validation runtime avant outil, déduplication des événements et détection sensible étendue. |
| 1.16.8 | 2026-10-08 | Démarrage automatique et vérification du daemon Docker local avant tout blocage, avec garde-fou et tests par variante. |
| 1.16.7 | 2026-10-07 | Garde exécutable contre les PR intermédiaires et doublons, avec tests de cadence et exception de déploiement explicite. |
| 1.16.6 | 2026-10-07 | Relecture directe obligatoire des checklists Trello après écriture, validée par un test réel du connecteur. |
| 1.16.5 | 2026-10-07 | Parité des hooks d'initialisation Codex et Claude renforcée par un contrôle de gouvernance commun. |
| 1.16.4 | 2026-10-07 | Séparation stricte entre scénarios externes simulés et preuves réelles, avec préflight obligatoire en mode `--require-real`. |
| 1.16.3 | 2026-10-07 | Correction de la cohérence de version lors de l'initialisation et validation dynamique des points d'entrée. |
| 1.16.2 | 2026-10-07 | Ouverture autonome de la PR d'onboarding lorsque la branche et les contrôles sont prêts, sans confirmation redondante, avec suivi obligatoire dans le même Goal. |
| 1.16.1 | 2026-10-06 | Revue obligatoire des hooks à l'installation et après mise à jour. |
| 1.16.0 | 2026-10-06 | Ajout des hooks PermissionRequest et PostToolUse pour bloquer les actions sensibles et journaliser les preuves. |
| 1.15.1 | 2026-10-06 | Correction du hook SessionStart pour les projets avant création du runtime. |
| 1.15.0 | 2026-10-06 | Hooks de cycle de vie pour automatiser le chargement de session, le contrôle avant outil, le suivi des sous-agents et la clôture. |
| 1.14.13 | 2026-10-06 | Garde-fou d'authentification et de facturation pour rester sur l'abonnement utilisateur par défaut. |
| 1.14.12 | 2026-10-05 | Synchronisation sûre excluant les sauvegardes locales des projets. |
| 1.14.11 | 2026-10-05 | Ajout du validateur global du contrat agentic, exécuté à l'initialisation et vérifiant les politiques, l'état runtime, les garde-fous et la preuve de délégation. |
| 1.14.10 | 2026-10-05 | Validation du point d'entrée racine pendant l'initialisation et blocage des fichiers AGENTS/CLAUDE incomplets. |
| 1.14.9 | 2026-10-05 | Contrat de démarrage autonome dans AGENTS.md et CLAUDE.md pour les chats VS Code, avec Goal et agents spécialisés obligatoires dès le premier tour. |
| 1.14.8 | 2026-10-05 | Porte spécialisée visuelle avec frontend, QA et auditeur obligatoires avant modification. |
| 1.14.7 | 2026-10-04 | Contrat explicite de l'agent principal comme Coordinateur et blocage des substitutions silencieuses de rôles spécialisés. |
| 1.14.6 | 2026-10-04 | Preuve d'exécution réelle des agents spécialisés et interdiction de substituer le Coordinateur au Frontend, QA ou Auditeur. |
| 1.14.5 | 2026-10-04 | Porte de readiness produit, distinction baseline/MVP, audit des parcours visibles et interdiction d'implémenter lors d'une simple demande d'aperçu. |
| 1.14.4 | 2026-10-04 | Porte Git Flow avant modification, couverture des branches feat/feature et blocage précoce de index.lock. |
| 1.14.3 | 2026-10-04 | Sélection multi-version de Python 3.11+ pour rendre les outils TOML réellement réutilisables. |
| 1.14.2 | 2026-10-04 | Preuve observable obligatoire de délégation et validation exécutable des champs native Goal dans l'état de session. |
| 1.14.1 | 2026-10-04 | Enforcement exécutable de l'état du Goal natif dans le runtime et dans start-goal.sh, avec tests de refus et fallback prouvé. |
| 1.14.0 | 2026-10-04 | Contrat native-first des Goals, refus d'exécution sans Goal natif actif lorsque l'API est disponible, et test de non-régression associé. |
| 1.13.9 | 2026-10-04 | Installation réelle de AGENTS.md et test de non-régression de l'initialisation Codex. |
| 1.13.8 | 2026-10-04 | Preflight réel worktrees/verrou Git et distinction stricte des intégrations externes non exécutées. |
| 1.13.7 | 2026-10-04 | Contrôle complet de couverture et de synchronisation Trello avant clôture d'initialisation. |
| 1.13.6 | 2026-10-04 | Isolation Git des agents parallèles et traitement sûr de `.git/index.lock`. |
| 1.13.5 | 2026-10-04 | Pool d'agents persistant, réutilisation des threads et fermeture différée jusqu'à la livraison. |
| 1.13.4 | 2026-10-04 | Refonte multi-écrans organisée en phases design, implémentation et audit final. |
| 1.13.3 | 2026-10-03 | Validation artistique comparative et refus des refontes visuellement négligeables. |
| 1.13.2 | 2026-10-03 | Vérification technique de la création et de l'affectation des agents parallèles. |
| 1.13.1 | 2026-10-03 | Transition atomique des phases et blocage de l'implémentation avant conception approuvée. |
| 1.13.0 | 2026-10-03 | Contrat universel de récupération et interdiction des arrêts prématurés pour toute action. |
| 1.12.99 | 2026-10-03 | Design-gate incomplet traité en rework avec délégation obligatoire avant tout blocage. |
| 1.12.98 | 2026-10-03 | Réparation de l'initialisation, de la synchronisation des fichiers obligatoires et des URLs du dépôt canonique. |
| 1.12.97 | 2026-10-03 | Blocage des tâches hors rôle et preuve d’exécution attribuée à l’agent réel. |
| 1.12.96 | 2026-10-03 | Délégation obligatoire de chaque tâche à l’agent spécialisé concerné. |
| 1.12.95 | 2026-10-03 | Clôture de Goal conditionnée à la fusion et à la relecture de la branche d’intégration. |
| 1.12.94 | 2026-10-03 | Renforcement du blocage des push directs et vérification du hook GitFlow. |
| 1.12.93 | 2026-10-03 | Identité explicite du bot pour créer les tags automatiquement sur le runner GitHub. |
| 1.12.92 | 2026-10-03 | Publication automatique des Releases depuis main et création idempotente des tags SemVer. |
| 1.12.91 | 2026-10-03 | Décision de délégation obligatoire pour tout Goal de travail. |
| 1.12.90 | 2026-10-03 | Routage obligatoire des cartes Review vers l’auditeur. |
| 1.12.89 | 2026-10-03 | Audit des seuils de délégation et suppression d’une contradiction inter-agents. |
| 1.12.88 | 2026-10-03 | Audit de cohérence versionnée et blocage des versions périmées ou dupliquées. |
| 1.12.87 | 2026-10-03 | Création et affectation des agents obligatoires avant tout Goal délégué. |
| 1.12.86 | 2026-10-03 | Goal séquentiel maintenu jusqu’à la fin de toutes les cartes autorisées. |
| 1.12.85 | 2026-10-03 | Porte stricte de clôture et de reprise de l’initialisation. |
| 1.12.84 | 2026-10-03 | Scénario dynamique complet d’initialisation d’un projet existant. |
| 1.12.83 | 2026-10-03 | Contrats spécialisés et preuves obligatoires pour tous les agents. |
| 1.12.82 | 2026-10-02 | Contrôle visuel item par item des menus et preuves de correction frontend. |
| 1.12.81 | 2026-10-02 | Garde d’index consommateur empêchant le suivi accidentel des dossiers locaux du kit. |
| 1.12.80 | 2026-10-02 | Adaptateurs externes simulés dans la CI sandbox. |
| 1.12.79 | 2026-10-02 | Initialisation et hooks testés dans des dépôts Git temporaires isolés. |
| 1.12.78 | 2026-10-02 | Correction du lint Markdown détectée par la CI sandbox. |
| 1.12.77 | 2026-10-02 | CI déclenchée et vérifiée sur les PR vers dev. |
| 1.12.76 | 2026-10-02 | Matrice complète de scénarios et contrôle de couverture CI. |
| 1.12.75 | 2026-10-02 | Scénarios sandbox isolés exécutés dans la CI avant livraison. |
| 1.12.74 | 2026-10-02 | Labels obligatoires préparés avant toute création de carte. |
| 1.12.73 | 2026-10-02 | Suppression des confirmations redondantes lors de la création d'une carte demandée. |
| 1.12.72 | 2026-10-01 | Porte obligatoire de délégation des agents dans chaque Goal multi-lots. |
| 1.12.71 | 2026-10-01 | Vérification stricte de l'ordre des cartes avant lancement. |
| 1.12.70 | 2026-10-01 | Gestion et fermeture vérifiée des sessions navigateur après les lots terminés. |
| 1.12.69 | 2026-09-30 | Fusion autonome des PR vers la branche d'intégration dans un flux autorisé. |
| 1.12.68 | 2026-09-30 | PR vers dev obligatoire avant clôture de l'onboarding. |
| 1.12.67 | 2026-09-30 | Audit final complet de chaque carte avant clôture de l'initialisation Trello. |
| 1.12.66 | 2026-09-30 | Connecteur Trello lecture-écriture prioritaire, navigateur en complément contrôlé. |
| 1.12.65 | 2026-09-30 | Stratégie hybride connecteur Trello puis navigateur. |
| 1.12.64 | 2026-09-30 | Relecture obligatoire après chaque création de carte. |
| 1.12.63 | 2026-09-30 | Décomposition détaillée obligatoire au-delà des cartes macro. |
| 1.12.62 | 2026-09-30 | Navigateur généraliste partagé pour Trello, GitHub, VPS et Dokploy. |
| 1.12.61 | 2026-09-30 | Priorité au navigateur existant et à sa session Trello authentifiée. |
| 1.12.60 | 2026-09-30 | Création obligatoire des étiquettes Trello et contrôle de rattachement. |
| 1.12.59 | 2026-09-30 | Fallback Trello, initialisation du contexte et détection Python renforcée. |
| 1.12.58 | 2026-09-30 | Protection Git immédiate avant installation du kit. |
| 1.12.57 | 2026-09-30 | Porte de démarrage complète et Goal obligatoire pour l'initialisation.; Repli API GitHub contre les réponses Raw obsolètes. |
| 1.12.55 | 2026-09-29 | Neutralisation du cache CDN lors de la vérification distante. |
| 1.12.54 | 2026-09-29 | Fallback officiel pour les projets sans manifeste de source du kit. |
| 1.12.53 | 2026-09-29 | Vérification du kit distant à chaque démarrage de session. |
| 1.12.52 | 2026-09-29 | Nouveau Goal et work item obligatoires après un onboarding terminé. |
| 1.12.51 | 2026-09-29 | Boucle d'amélioration continue et apprentissage documenté après incident. |
| 1.12.50 | 2026-09-29 | Vérification et installation gratuite réutilisable des outils de test. |
| 1.12.49 | 2026-09-29 | Historique versionné complet et contrôle de cohérence associé. |
| 1.12.48 | 2026-09-28 | PR de checkpoint vers `dev` autorisée sur demande explicite pour déployer et revalider. |
| 1.12.47 | 2026-09-28 | Reprise automatique après preuve négative, échec ou déploiement absent. |
| 1.12.46 | 2026-09-28 | Suppression des confirmations Trello redondantes. |
| 1.12.45 | 2026-09-28 | Refus des checks et blocages hors périmètre projet. |
| 1.12.44 | 2026-09-28 | Choix de cadence CI `pull-request-only` ou `every-push`. |
| 1.12.43 | 2026-09-28 | PR interdite avant la fin complète d’une carte. |
| 1.12.42 | 2026-09-28 | Préparation automatique des sessions et inventaire des outils installés. |
| 1.12.41 | 2026-09-28 | Initialisation exécutable des Goals avec `start-goal.sh`. |
| 1.12.40 | 2026-09-28 | Impose la création ou l’activation de plusieurs agents dès deux lots indépendants lorsque le parallélisme apporte un gain réel; Impose la matrice agent, périmètre, fichiers, dépendances et preuves avant le démarrage; Exige une justification dans le Goal lorsqu’une exécution séquentielle est conservée malgré des lots techniquement indépendants; Ajoute un test de cohérence pour empêcher le retour d’une règle seulement facultative |
| 1.12.38 | 2026-09-28 | Rend le français obligatoire pour tous les contenus rédigés dans Trello; Autorise uniquement les éléments techniques incompressibles dans leur forme originale; Impose la relecture du contenu réellement affiché après chaque enregistrement |
| 1.12.36 | 2026-09-28 | Ouvre une seule PR vers `dev` ou `develop` quand une carte est prête à intégrer; Met à jour la PR existante au lieu de créer une PR par commit, check ou correction; Réserve une PR unique de promotion vers `main` par lot cohérent et version |
| 1.12.34 | 2026-09-27 | Préfère les runners auto-hébergés pour les contrôles GitHub Actions afin d'éviter les coûts de runners facturables; Vérifie leur disponibilité, leur autorisation, leur label et leurs outils avant exécution |
| 1.12.32 | 2026-09-27 | Vérifie les chemins, environnements, IDE, scripts locaux, intégrations, identité et authentification avant de déclarer un outil indisponible; Interdit de conclure à une absence sur un simple échec lié au `PATH` |
| 1.12.30 | 2026-09-27 | Invalide les étiquettes sans nom explicite; Autorise le navigateur comme solution de secours lorsque le connecteur ne permet pas le renommage; Impose une relecture visuelle du nom dans Trello; Impact de release : `patch` |
| 1.12.28 | 2026-09-27 | Termine l'onboarding après collecte des réponses, avec `.gitignore`, branche `dev`, commit et push vérifié; Reporte la question de lancement du développement après cette livraison uniquement; Impact de release : `patch` |
| 1.12.27 | 2026-09-27 | Rend obligatoire la remise en conformité directe d'un tableau existant avec les normes du kit; Impose la préservation de l'historique utile, la correction sans doublons et la relecture complète après migration; Impact de release : `patch` |
| 1.12.24 | 2026-09-27 | Autorise l'installation provisoire d'outils gratuits manquants pour exécuter les tests; Impose la journalisation de la version et du résultat ainsi que le nettoyage si l'outil n'est pas une dépendance projet; Impact de release : `patch` |
| 1.12.22 | 2026-09-27 | Remplace les tirets manuels par les puces natives Trello et impose le français, une idée par puce, une ponctuation complète et une relecture visuelle; Impose la mention des preuves vérifiées et des éléments non vérifiés ou bloqués; Impact de release : `patch` |
| 1.12.21 | 2026-09-27 | Implique des lignes alignées à gauche, chacune commençant par `-`, sans titre, gras, ligne vide, deux-points ou caractère ouvrant un menu; Impose la relecture du contenu complet après sauvegarde; Impact de release : `patch` |
| 1.12.20 | 2026-09-27 | Interdit les deux-points et les caractères connus pour ouvrir des menus dans les commentaires Trello; Maintient la relecture complète après publication et la correction des commentaires historiques incomplets; Impact de release : `patch` |
| 1.12.19 | 2026-09-27 | Impose la relecture des commentaires précédents avant toute nouvelle mise à jour; Exige la correction des preuves partielles, vides ou tronquées avant de poursuivre; Impact de release : `patch` |
| 1.12.18 | 2026-09-27 | Interdit toute activation de service payant, runner supérieur, quota supplémentaire ou moyen de paiement sans accord explicite; Privilégie les outils locaux, open source, gratuits et les runners GitHub Actions standards; Bloque toute tentative de contournement d'un quota ou d'une facturation; Impact de release : `patch` |
| 1.12.17 | 2026-09-27 | Rend obligatoire une dernière case de checklist pour mettre à jour et relire les README, docs, changelog et notes de release applicables; Interdit de passer la carte à `Done` avant la preuve de cette dernière case; Impact de release : `patch` |
| 1.12.16 | 2026-09-27 | Impose la saisie en texte brut et la fermeture des menus d'autocomplétion avant validation d'un commentaire; Impose la relecture du commentaire publié dans l'activité avant de considérer la preuve comme valide; Impact de release : `patch` |
| 1.12.15 | 2026-09-27 | Ajoute un garde avant push qui bloque les références aux outils internes dans les fichiers suivis du projet; Vérifie que la détection bloque une fuite et accepte un livrable neutre; Impact de release : `patch` |
| 1.12.14 | 2026-09-27 | Interdit l'exposition des noms, fichiers et mécanismes internes du kit dans les livrables projet; Ajoute la politique de séparation aux kits Codex et Claude; Impact de release : `patch` |
| 1.12.13 | 2026-09-27 | Bloque l'implémentation tant que `docs/design/design-readiness.md` n'est pas approuvé et complet; Ajoute le contrôle preflight du statut, des cases ouvertes et des marqueurs de conception; Ajoute le template et l'initialisation du manifeste de readiness pour Codex et Claude; Impact de release : `patch` |
| 1.12.12 | 2026-09-27 | Ajoute une numérotation stable `MVP-001` ou `POST-MVP-001` fondée sur les dépendances; Documente l'ordre d'exécution, les groupes parallèles et les décisions de périmètre; Ajoute les files `MVP - À développer` et `Post-MVP - À développer` uniquement lorsque les deux phases existent; Impact de release : `patch` |
| 1.12.11 | 2026-09-26 | Crée un Goal dès le début de toute demande explicite de finalisation d'une carte Trello, même avec une seule case ouverte; Réserve le nombre de checks au choix de parallélisation et non à l'activation du Goal; Impact de release : `patch` |
| 1.12.10 | 2026-09-26 | Réévalue les checks ouverts et les agents disponibles à chaque relecture du Goal; Attribue immédiatement chaque check autonome à un agent disponible ou crée/active un agent compétent; Trace l'attribution, le périmètre, la preuve attendue et l'heure de début; Impact de release : `patch` |
| 1.12.8 | 2026-09-26 | Ajoute une cible comparative de rendu Framer-like à 99 % sur la qualité perçue; Renforce les contrôles de composition, motion, interactions, responsive et micro-détails; Maintient les exigences d'accessibilité, de performance, de provenance et de maintenabilité; Impact de release : `patch` |
| 1.12.7 | 2026-09-26 | Autorise plusieurs agents sur une même carte lorsque les lots sont indépendants et partitionnés; Autorise plusieurs agents du même rôle sur des cartes, fichiers, parcours ou lots distincts; Ajoute un agent intégrateur chargé de l'assemblage, des conflits, des tests et des preuves finales; Impact de release : `patch` |
| 1.12.6 | 2026-09-26 | Encourage la génération d'images réalistes et spécifiques lorsque le produit en a besoin; Ajoute les contrôles de provenance, artefacts, responsive, performance, accessibilité et crédibilité; Renforce les livrables et interdictions de l'agent frontend Codex et Claude; Impact de release : `patch` |
| 1.12.5 | 2026-09-26 | Ajoute l'état `waiting` pour les CI, intégrations temporaires indisponibles et commandes réessayables; Interdit de transformer automatiquement ces attentes en `blocked` ou en pause native du Goal; Ajoute un test vérifiant qu'un checkpoint `waiting` conserve la reprise possible; Impact de release : `patch` |
| 1.12.4 | 2026-09-26 | Interdit les mises à jour groupées après plusieurs transitions ou preuves; Impose une synchronisation et une relecture immédiates après chaque événement significatif; Documente le checkpoint local et le rejeu ordonné en cas d'indisponibilité Trello; Impact de release : `patch` |
| 1.12.3 | 2026-09-26 | Adapte le nombre de colonnes de travail au nombre de personnes actives; Conserve les colonnes de gouvernance stables et limite les colonnes de travail à quatre; Impact de release : `patch` |
| 1.12.2 | 2026-09-26 | Ajoute la sélection automatique de la prochaine carte éligible après clôture vérifiée d'une carte lors d'une autorisation de lot; Ignore explicitement les cartes bloquées, dépendantes, `time-gated`, en revue ou déjà terminées; Impact de release : `patch` |
| 1.12.1 | 2026-09-26 | Corrige la cible de synchronisation pour éviter la création de `.codex/.codex`; Corrige l’écriture de la version dans `.workspace.toml`; Impact de release : `patch` |
| 1.12.0 | 2026-09-26 | Goal automatique pour les cartes Trello multi-étapes. |
| 1.11.0 | 2026-09-26 | Application complète du cahier des charges agentique. |
| 1.10.0 | 2026-09-26 | Runtime distribué, idempotence, budgets et reprises. |
| 1.9.0 | 2026-09-26 | Continuité de session fondée sur les objectifs persistants. |
| 1.8.2 | 2026-09-26 | Actions réversibles sans confirmation redondante et garde avant réponse. |
| 1.8.1 | 2026-09-26 | Autorise immédiatement les actions réversibles explicitement demandées par l'utilisateur, notamment la création d'une carte Trello et du work item associé; Interdit de demander une confirmation supplémentaire pour une action déjà demandée; Ajoute des contrôles de cohérence pour maintenir cette règle dans les kits Codex et Claude; Impact de release : `patch` |
| 1.8.0 | 2026-09-25 | Registres d’obligations et portes de qualité exécutables. |
| 1.7.0 | 2026-09-25 | Contrat central, huit portes et gouvernance Trello exécutable. |
| 1.6.3 | 2026-09-25 | Autonomie après cadrage et intégrité des branches. |
| 1.6.2 | 2026-09-24 | Synchronisation séquentielle des checklists Trello. |
| 1.6.1 | 2026-09-24 | Démarrage obligatoire des cartes Trello. |
| 1.6.0 | 2026-09-24 | Système visuel Trello. |
| 1.5.0 | 2026-09-24 | Contrat documentaire et synchronisation documentaire. |
| 1.4.0 | 2026-09-24 | Classification des demandes exceptionnelles S1 à S4. |
| 1.2.2 | 2026-09-23 | Restauration automatique après synchronisation échouée. |
| 1.2.1 | 2026-09-23 | Sécurité des workflows, timeouts, concurrence et actions épinglées. |
| 1.2.0 | 2026-09-23 | Carte documentaire et diagnostics locaux. |
| 1.1.9 | 2026-09-23 | Réorganise le guide d installation avec une progression numérotée cohérente; Met à jour le README principal vers la version réelle du kit; Complète les README des distributions native et external; Documente les fichiers suivis, les données protégées, les mises à jour et le GitFlow |
| 1.1.8 | 2026-09-23 | Ajoute une validation pre-push dédiée au mode external; Évite les contrôles de profil et les artefacts générés incompatibles avec un kit local ignoré; Conserve la détection des secrets, du suivi Git interdit et des workflows invalides |
| 1.1.7 | 2026-09-23 | Rend le rapport de cadrage obligatoire comme première réponse du mode initialisation; Interdit les résumés de configuration avant la vérification explicite du cahier des charges; Distingue strictement les statuts absent, pending et accepted |
| 1.1.6 | 2026-09-23 | Rend l origine et le statut du cahier des charges explicites à chaque initialisation; Signale les fichiers réellement lus, les fichiers manquants et l action suivante; Interdit de présenter un cahier existant comme reçu dans le chat sans preuve |
| 1.1.5 | 2026-09-23 | Corrige la mise à jour forcée d un kit déjà installé; Préserve les données projet tout en actualisant réellement KIT.toml et les fichiers universels |
| 1.1.4 | 2026-09-23 | Remplace la navigation de dossiers par un sélecteur clavier sans dépendance obligatoire; Sépare clairement l entrée dans un dossier et la sélection du projet; Ajoute le retour parent avec Backspace ou la flèche gauche |
| 1.1.3 | 2026-09-23 | Ajoute la synchronisation locale automatique du kit externe; Protège le cahier des charges, l état projet, les décisions et les work items lors des mises à jour; Crée une sauvegarde avant chaque remplacement du moteur du kit |
| 1.1.2 | 2026-09-23 | Autonomie continue, reprises CI et traitement des dettes. |
| 1.1.1 | 2026-09-23 | Améliore l’assistant interactif de sélection du mode; Corrige les exemples manuels d’installation Codex et Claude; Clarifie les parcours native et external dans les README |
| 1.1.0 | 2026-09-23 | Ajoute les distributions `native` et `external`; Ajoute le manifeste `.workspace.toml` et le workflow de mise à jour externe; Conserve les fichiers d’orchestration localement sans les publier dans le dépôt projet en mode external |
| 1.0.28 | 2026-09-23 | Corrige le workflow de mise à jour pour récupérer son script officiel malgré l’ignorance de `.codex/` et `.claude/`; Rend la détection et la mise à jour automatique utilisables dans les projets importateurs |
| 1.0.27 | 2026-09-23 | Renforce la synchronisation Trello après chaque livraison et la relecture des checklists; Distingue les tâches terminées, les décisions humaines requises et les blocages réels; Rend la validation navigateur obligatoire pour les changements frontend; Ajoute le routage universel des demandes hors cahier des charges initial |
| 1.0.26 | 2026-09-22 | Corrige la condition de secret du workflow de publication GitHub |
| 1.0.25 | 2026-09-22 | Fixe le déclenchement et la publication idempotente des Releases GitHub; Maintient la synchronisation documentaire et le contrôle de version |
| 1.0.24 | 2026-09-22 | Renforcement de l’autonomie continue pendant l’attente et la reprise des CI; Ajout de la règle de traitement par lots des dettes historiques du périmètre; Clarification des corrections réversibles qui ne nécessitent pas de demander « Continue » |
| 1.0.23 | 2026-09-22 | Renforcement de l’autonomie continue pendant l’attente et la reprise des CI; Ajout de la règle de traitement par lots des dettes historiques du périmètre; Clarification des corrections réversibles qui ne nécessitent pas de demander « Continue » |
| 1.0.22 | 2026-09-22 | Renforcement de l’autonomie continue pendant l’attente et la reprise des CI; Ajout de la règle de traitement par lots des dettes historiques du périmètre; Clarification des corrections réversibles qui ne nécessitent pas de demander « Continue » |
| 1.0.14 | 2026-09-21 | Renforcement de l’autonomie continue pendant l’attente et la reprise des CI; Ajout de la règle de traitement par lots des dettes historiques du périmètre; Clarification des corrections réversibles qui ne nécessitent pas de demander « Continue » |
| 1.0.13 | 2026-09-21 | Renforcement de l’autonomie continue pendant l’attente et la reprise des CI; Ajout de la règle de traitement par lots des dettes historiques du périmètre; Clarification des corrections réversibles qui ne nécessitent pas de demander « Continue » |
| 1.0.12 | 2026-09-21 | Renforcement de l’autonomie continue pendant l’attente et la reprise des CI; Ajout de la règle de traitement par lots des dettes historiques du périmètre; Clarification des corrections réversibles qui ne nécessitent pas de demander « Continue » |
| 1.0.11 | 2026-09-21 | Renforcement de l’autonomie continue pendant l’attente et la reprise des CI; Ajout de la règle de traitement par lots des dettes historiques du périmètre; Clarification des corrections réversibles qui ne nécessitent pas de demander « Continue » |
| 1.0.10 | 2026-09-21 | Renforcement de l’autonomie continue pendant l’attente et la reprise des CI; Ajout de la règle de traitement par lots des dettes historiques du périmètre; Clarification des corrections réversibles qui ne nécessitent pas de demander « Continue » |
| 1.0.9 | 2026-09-21 | Renforcement de l’autonomie continue pendant l’attente et la reprise des CI; Ajout de la règle de traitement par lots des dettes historiques du périmètre; Clarification des corrections réversibles qui ne nécessitent pas de demander « Continue » |
| 1.0.8 | 2026-09-21 | Renforcement de l’autonomie continue pendant l’attente et la reprise des CI; Ajout de la règle de traitement par lots des dettes historiques du périmètre; Clarification des corrections réversibles qui ne nécessitent pas de demander « Continue » |
| 1.0.7 | 2026-09-21 | Lint Markdown bloquant. |
| 1.0.6 | 2026-09-21 | Contrôles CI des README et de la cohérence des versions. |
| 1.0.5 | 2026-09-21 | Correction de l’inventaire des agents. |
| 1.0.4 | 2026-09-21 | Inventaire fonctionnel, spécialistes, coûts et Trello. |
| 1.0.3 | 2026-09-21 | Synchronisation des versions et profils Claude. |
| 1.0.2 | 2026-09-21 | Correction de gouvernance Claude. |
| 1.0.1 | 2026-09-21 | Première correction documentaire et stabilisation initiale. |
| 1.0.0 | 2026-09-21 | Ajout de dix agents spécialistes optionnels pour le produit, la QA, le DevOps, la performance, la recherche UX, l’accessibilité, les données, la documentation, les releases et la conformité; Ajout de la gouvernance d’activation et de supervision des agents spécialistes; Ajout du suivi interne des coûts et du routage des modèles par risque; Le Coordinateur lit désormais la gouvernance des spécialistes avant toute délégation |
| 0.1.0 | 2026-09-17 | Première version publiée des starter kits Codex et Claude Code; Gouvernance, Gitflow, conception, journal qualité, contrôles CI et option Trello |
