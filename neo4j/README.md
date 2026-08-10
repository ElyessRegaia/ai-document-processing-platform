# Neo4j local pour ADWYA

Cette instance Neo4j constitue un index graphe local dérivé de PostgreSQL.
PostgreSQL reste la source de vérité et la recherche sémantique pgvector
existante n'est pas modifiée.

## Premier démarrage

1. Ouvrir `neo4j/.env`.
2. Remplacer `CHANGE_ME_BEFORE_START` par un mot de passe local d'au moins
   huit caractères.
3. Ne pas réutiliser le mot de passe PostgreSQL ni la clé JWT.
4. Lancer depuis la racine du projet :

   ```powershell
   scripts\start-neo4j.cmd
   ```

Docker télécharge automatiquement l'image au premier démarrage. Le
téléchargement peut prendre plusieurs minutes.

L'instance utilise Neo4j Community `5.26`, branche LTS.

## Accès

- Neo4j Browser : <http://localhost:7474>
- URI Bolt : `bolt://localhost:7687`
- Utilisateur : `neo4j`
- Mot de passe : valeur locale de `NEO4J_PASSWORD`

## Commandes utiles

```powershell
scripts\status-neo4j.cmd
scripts\stop-neo4j.cmd
```

`stop-neo4j.cmd` arrête le service sans supprimer les données. Les données et
les journaux sont conservés dans des volumes Docker nommés.

## Initialiser le schéma et synchroniser PostgreSQL

Lorsque Neo4j est sain :

```powershell
scripts\initialize-neo4j.cmd
scripts\sync-knowledge-graph.cmd
```

La synchronisation est idempotente : elle utilise `MERGE` et peut être
relancée sans créer de doublons. PostgreSQL reste la source de vérité. Seuls
les documents dont `statut_validation` vaut `APPROUVE` sont projetés.
