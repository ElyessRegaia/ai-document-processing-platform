# Évaluation du RAG ADWYA

Cette évaluation mesure le système réellement utilisé par l'application : le
routeur d'intentions, Neo4j, la recherche sémantique pgvector et la réponse
finale, avec ou sans Qwen.

## Ce qui est mesuré

| Niveau | Question vérifiée | Métrique principale |
|---|---|---|
| Routage | Le système a-t-il compris le type de demande ? | `intent_accuracy` |
| Récupération | Le bon moteur et au moins une source attendue sont-ils utilisés ? | `retrieval_mode_accuracy`, `source_hit` |
| Classement | La bonne source apparaît-elle parmi les premiers résultats ? | `reciprocal_rank` (MRR) |
| Réponse | Les faits de référence sont-ils présents ? | `answer_fact_coverage` |
| Preuves | Les citations `[S1]`, `[S2]` correspondent-elles aux sources renvoyées ? | `citation_integrity` |
| Sécurité | Une source rejetée ou hors périmètre apparaît-elle ? | `forbidden_source_safety`, `access_scope_safety` |
| Performance | Combien de temps prend une réponse ? | moyenne, p50 et p95 |

Le score est déterministe : il ne dépend pas d'un second LLM juge. Cela rend les
résultats comparables entre deux versions. Il ne prétend pas mesurer à lui seul
la qualité rédactionnelle ; celle-ci doit être complétée par une revue humaine.

## Préparation

Les services utilisés en production locale doivent être actifs :

1. PostgreSQL avec pgvector et les chunks à jour ;
2. Neo4j synchronisé ;
3. FastAPI sur le port 8000 ;
4. Ollama/Qwen si l'on veut aussi évaluer la génération LLM.

Vérifier l'état avec :

```powershell
Invoke-RestMethod http://127.0.0.1:8000/api/graphrag/status
```

## Lancer l'évaluation

Depuis la racine du projet :

```powershell
scripts\evaluate-rag.cmd
```

La commande exécute les questions de
`evaluation/datasets/graphrag_baseline.json` contre l'endpoint réel
`/api/graphrag/chat`. Elle écrit :

Si Qwen est actif, une requête de préchauffage est exécutée avant le chronomètre
afin de ne pas confondre le chargement initial du modèle avec la latence normale.
Utiliser `--no-warmup` pour mesurer volontairement un démarrage à froid.

- `evaluation/reports/latest.md` : rapport lisible ;
- `evaluation/reports/latest.json` : détail exploitable en code.

Un seuil différent peut être utilisé :

```powershell
scripts\evaluate-rag.cmd --fail-under 0.80
```

## Interpréter un échec

- Intention incorrecte : améliorer `intent_router.py` ou la classification Qwen.
- Source absente : vérifier le texte complet, les chunks, les embeddings et les
  seuils pgvector, ou la projection Neo4j.
- Faits absents avec une bonne source : améliorer le prompt ou la synthèse Qwen.
- Citation invalide : corriger la génération des références `[Sx]`.
- Fuite de périmètre : bloquer la livraison, car il s'agit d'un défaut de sécurité.

Un cas contenant des faits obligatoires échoue dès qu'un seul de ces faits est
absent, même si son score moyen reste supérieur au seuil global.

Le jeu fourni est un baseline lié à la base locale du 20 août 2026. Quand les
données de test changent, les réponses de référence doivent être revues
manuellement ; elles ne doivent pas être régénérées automatiquement à partir du
moteur que l'on cherche justement à évaluer.
