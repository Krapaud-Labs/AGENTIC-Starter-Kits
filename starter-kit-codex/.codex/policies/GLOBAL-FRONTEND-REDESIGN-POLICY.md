# Politique de refonte frontend globale

Cette politique s'applique lorsqu'une demande concerne plusieurs pages, un dashboard complet, une navigation entière ou une refonte visuelle transversale.

## Un seul lot produit

- Le Coordinateur crée un seul Goal, un seul work item, une seule branche et une seule PR pour toute la refonte.
- Il inventorie toutes les routes, états, rôles et composants concernés avant de répartir le travail.
- Il ne transforme pas chaque écran en mini-audit indépendant et ne demande pas de validation intermédiaire déjà couverte par le périmètre accepté.

## Délégation parallèle contrôlée

- `frontend` possède le socle visuel, les tokens, les layouts et les composants partagés.
- Lorsque les pages sont indépendantes, le Coordinateur active plusieurs agents frontend avec des lots non recouvrants, par exemple viewer, admin et pages secondaires.
- Aucun agent secondaire ne modifie le socle partagé sans contrat explicite avec `frontend`.
- `qa`, `auditeur`, `accessibilite`, `performance` et `image-generation` ne sont activés qu'avec un livrable distinct et au moment prévu par le pipeline.
- Tous les agents reçoivent le même SHA de référence, un résumé court et un chemin de rapport unique.

## Cadence obligatoire

1. Inventaire global et carte de composition.
2. Socle partagé et direction visuelle.
3. Implémentation parallèle des lots indépendants.
4. Contrôles ciblés rapides uniquement.
5. Une revue desktop globale sur toutes les pages.
6. Un seul lot de corrections desktop, limité à deux cycles maximum.
7. Une seule passe responsive, accessibilité et navigateur à la fin.
8. Livraison GitFlow et fermeture des sessions devenues inutiles.

Les audits exhaustifs, captures comparatives et contrôles multi-viewport sont interdits pendant les étapes 2 et 3, sauf risque critique ou demande explicite. Une anomalie mineure est regroupée dans le prochain lot et ne déclenche pas une nouvelle revue globale.

## Limites anti-boucle

- Chaque phase possède une action, une preuve et une sortie attendue.
- Après deux cycles de correction identiques, le Coordinateur change d'approche et poursuit les lots indépendants.
- Un audit qui ne produit aucune nouvelle preuve est rejeté et ne peut pas relancer le même audit.
- Le temps passé, le nombre de cycles et les pages couvertes sont enregistrés dans le work item.
- Le Goal reste actif tant que le lot n'est pas livré, mais il ne peut pas répéter une phase déjà validée sans changement de SHA ou de périmètre.

## État runtime minimal

Le work item doit contenir `redesign_scope`, `page_batches`, `shared_foundation_status`, `desktop_status`, `responsive_status`, `audit_cycle` et `max_audit_cycles=2`. Le passage à la QA finale exige `shared_foundation_status=verified`, `desktop_status=verified` et un `docker_source_sha` égal au SHA livré.
