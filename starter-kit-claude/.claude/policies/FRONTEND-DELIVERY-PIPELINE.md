# Pipeline de livraison frontend

Cette politique est obligatoire pour toute refonte, redesign ou amélioration visuelle.

## Ordre imposé

1. Le Coordinateur crée ou reprend un Goal, puis affecte réellement `frontend` comme responsable de l'implémentation visuelle.
2. `frontend` établit la composition cible, les tokens, les layouts, les composants réutilisables et les responsabilités avant le code.
3. `frontend` réalise d'abord la refonte desktop complète des pages du lot, sur une branche et un SHA identifiés.
4. Le Coordinateur reconstruit l'environnement Docker ou le serveur local depuis ce SHA. Une image ou un serveur provenant d'un autre SHA est invalide comme preuve.
5. `frontend` effectue une seule vérification visuelle desktop groupée sur toutes les pages, états et références du lot.
6. Les écarts desktop sont corrigés dans un lot groupé. Aucun audit responsive ou exhaustif n'est lancé avant que la passe desktop soit `PASS`.
7. Après le `PASS` desktop, `qa` réalise la passe responsive finale. `auditeur` relit le même SHA et les mêmes preuves.
8. Le Coordinateur rattache chaque preuve au SHA, au build, aux pages et aux viewports observés, puis livre selon le Git Flow.

## Interdictions

- Le Coordinateur ne réalise pas lui-même le travail frontend si `frontend` est disponible.
- `qa` et `auditeur` ne relancent pas un audit complet après chaque correction mineure.
- Un résultat responsive ne peut pas approuver un desktop non conforme.
- Une capture réalisée sur une image Docker antérieure ne peut pas fermer une porte.
- Une refonte ne peut pas être déclarée terminée sur la seule base d'un lint ou d'un test fonctionnel.

## État runtime requis

Le work item indique `frontend_phase` parmi `composition`, `desktop-implementation`, `desktop-verification`, `responsive-final` et `delivery`. Le passage à `responsive-final` est refusé tant que `desktop_status` n'est pas `verified` et que `docker_source_sha` ne correspond pas au SHA observé.
