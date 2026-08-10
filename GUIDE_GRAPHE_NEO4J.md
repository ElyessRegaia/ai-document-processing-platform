# Guide du graphe Neo4j — ADWYA

## 1. Pourquoi une base graphique ?

PostgreSQL reste la **base de données principale** de l'application. Elle
conserve les employés, les dossiers, les documents, leur validation et les
passages utilisés par la recherche sémantique.

Neo4j ajoute une autre manière de lire ces mêmes informations : sous forme de
nœuds reliés entre eux. Cette représentation servira au futur assistant
GraphRAG pour répondre à des questions qui nécessitent de parcourir plusieurs
relations, par exemple :

- quels documents approuvés appartiennent au dossier d'un employé ?
- quels types de documents sont présents ou absents dans un dossier ?
- quels employés d'un service possèdent un document d'un type donné ?
- quel passage de quel document est rattaché à quel employé ?

Neo4j ne remplace donc ni PostgreSQL ni la recherche sémantique pgvector.

```text
PostgreSQL = vérité métier et stockage permanent
pgvector   = recherche sémantique dans le contenu des documents
Neo4j      = relations métier et contexte du futur GraphRAG
```

## 2. Schéma du graphe construit

Le graphe contient cinq catégories de nœuds :

- `Employee` : un salarié provenant de la table `employes` ;
- `Dossier` : son dossier administratif provenant de `dossiers` ;
- `Document` : un document RH approuvé ;
- `DocumentType` : le type final validé du document ;
- `Chunk` : un passage de texte indexé dans `document_chunks`.

Les relations sont :

```text
(Employee)-[:HAS_DOSSIER]->(Dossier)
(Dossier)-[:CONTAINS]->(Document)
(Document)-[:CLASSIFIED_AS]->(DocumentType)
(Document)-[:HAS_CHUNK]->(Chunk)
```

Exemple simplifié :

```text
MARIEM ABBASSI
    └── HAS_DOSSIER → Dossier 0074
            └── CONTAINS → contrat_mariem.docx
                    ├── CLASSIFIED_AS → CONTRAT
                    └── HAS_CHUNK → passage 0
```

Chaque nœud porte aussi le label technique `AdwyaGraph`. Il permet de nettoyer
uniquement les données créées par ADWYA sans toucher à d'autres graphes qui
pourraient être ajoutés plus tard dans la même instance Neo4j.

## 3. Règles importantes de synchronisation

La projection respecte les règles métier suivantes :

1. PostgreSQL est toujours lu en lecture seule par le synchroniseur.
2. Seuls les documents dont `statut_validation = 'APPROUVE'` entrent dans le
   graphe.
3. Le dossier et le type **finaux validés** sont utilisés. Une simple
   proposition de l'IA n'est jamais considérée comme une décision RH.
4. Les identifiants PostgreSQL sont conservés dans Neo4j sous la propriété
   `postgresId`.
5. Les opérations Cypher utilisent `MERGE` : relancer la synchronisation ne
   crée pas de doublons.
6. Si un document est refusé, supprimé ou réaffecté dans PostgreSQL, la
   prochaine synchronisation corrige ou retire sa projection Neo4j.
7. Le texte complet et les vecteurs restent dans PostgreSQL. Neo4j conserve
   seulement les identifiants et métadonnées utiles aux relations.

Cette dernière règle évite de dupliquer les embeddings et garantit que la
recherche sémantique actuelle reste indépendante du futur chatbot GraphRAG.

## 4. Synchronisation automatique

Il n'est plus nécessaire d'exécuter manuellement
`scripts\sync-knowledge-graph.cmd` après chaque modification.

Lorsque FastAPI démarre, il lance un planificateur en arrière-plan :

```text
Démarrage de FastAPI
    → première synchronisation Neo4j
    → attente de 5 minutes
    → nouvelle synchronisation
    → répétition tant que FastAPI fonctionne
```

La configuration locale se trouve dans `scripts\set-local-env.cmd` :

```cmd
set "GRAPH_AUTO_SYNC_ENABLED=true"
set "GRAPH_SYNC_ON_STARTUP=true"
set "GRAPH_SYNC_INTERVAL_SECONDS=300"
```

- `GRAPH_AUTO_SYNC_ENABLED` active ou désactive le planificateur ;
- `GRAPH_SYNC_ON_STARTUP` demande une synchronisation dès le démarrage ;
- `GRAPH_SYNC_INTERVAL_SECONDS=300` fixe l'intervalle à cinq minutes.

Un verrou empêche deux synchronisations du même serveur FastAPI de se
chevaucher. Le travail bloquant est exécuté dans un thread séparé : l'analyse
de documents et la recherche sémantique restent disponibles pendant la mise à
jour du graphe.

Si Neo4j est temporairement arrêté, FastAPI ne s'arrête pas. L'erreur est
journalisée et le planificateur réessaie au cycle suivant. Cette propriété est
importante car le moteur documentaire doit pouvoir fonctionner même si la
future fonction GraphRAG n'est pas disponible.

La synchronisation est **quasi immédiate**, pas transactionnelle : avec
l'intervalle actuel, Neo4j peut avoir jusqu'à cinq minutes de retard sur
PostgreSQL. Une transactional outbox pourra être ajoutée plus tard si le projet
exige une mise à jour événementielle garantie après chaque opération métier.

## 5. Démarrage et vérification

Démarrer d'abord Neo4j :

```cmd
scripts\start-neo4j.cmd
```

Puis démarrer le projet :

```cmd
scripts\start-all.cmd
```

Consulter l'état du planificateur :

```text
http://127.0.0.1:8000/api/graph/sync/status
```

Une réponse saine ressemble à ceci :

```json
{
  "enabled": true,
  "sync_on_startup": true,
  "interval_seconds": 300,
  "running": false,
  "successful_runs": 1,
  "last_started_at": "2026-08-06T10:00:00+00:00",
  "last_succeeded_at": "2026-08-06T10:00:02+00:00",
  "last_error": null,
  "last_report": {
    "employees": 774,
    "dossiers": 774,
    "document_types": 6,
    "documents": 15,
    "chunks": 15
  }
}
```

`running: false` est normal : cela signifie que le dernier cycle est terminé.
Les champs importants sont `enabled`, `successful_runs`,
`last_succeeded_at` et `last_error`.

La commande manuelle est conservée comme outil de diagnostic ou de secours :

```cmd
scripts\sync-knowledge-graph.cmd
```

## 6. Vérifier le graphe dans Neo4j Browser

Ouvrir `http://localhost:7474`, puis exécuter :

```cypher
MATCH path = (employee:Employee)-[:HAS_DOSSIER]->(dossier:Dossier)
             -[:CONTAINS]->(document:Document)
RETURN path
LIMIT 50;
```

Pour inclure le type et les passages :

```cypher
MATCH path = (employee:Employee)-[:HAS_DOSSIER]->(dossier:Dossier)
             -[:CONTAINS]->(document:Document)
OPTIONAL MATCH typePath = (document)-[:CLASSIFIED_AS]->(:DocumentType)
OPTIONAL MATCH chunkPath = (document)-[:HAS_CHUNK]->(:Chunk)
RETURN path, typePath, chunkPath
LIMIT 50;
```

Pour compter tous les nœuds ADWYA :

```cypher
MATCH (node:AdwyaGraph)
UNWIND labels(node) AS label
WITH label, count(DISTINCT node) AS total
WHERE label <> 'AdwyaGraph'
RETURN label, total
ORDER BY label;
```

## 7. Assistant GraphRAG maintenant disponible

Le chatbot GraphRAG est accessible dans **Assistant IA → Assistant GraphRAG**
et depuis le mini-chat flottant des autres pages. Son traitement suit ce flux :

1. un routeur transforme la question en intention contrôlée ;
2. Spring calcule les dossiers autorisés pour l'utilisateur connecté ;
3. FastAPI exécute une requête Cypher prédéfinie, une recherche pgvector ou les
   deux selon la question ;
4. les questions générales utilisent un socle vérifié GED/RH/ADWYA/Kilani ;
5. Qwen reformule uniquement les faits récupérés et cite `[S1]`, `[S2]`, etc. ;
6. l'interface affiche les preuves et permet d'ouvrir le document ou le dossier.

Exemples :

```text
Combien d'employés avons-nous ?
Combien d'employés travaillent dans le service PM ?
Quels documents manquent à l'employé 0074 ?
Quels documents sont associés à Mariem Abbassi ?
Qui doit reprendre son poste après une absence injustifiée ?
Qu'est-ce qu'une GED ?
Présente ADWYA et Kilani Groupe.
```

Le LLM n'accède jamais directement aux bases et ne génère pas de Cypher libre.
PostgreSQL reste la source de vérité, Neo4j fournit les relations, pgvector les
passages sémantiques et Qwen uniquement la formulation finale. Si Ollama est
arrêté, une réponse factuelle déterministe reste disponible.
