# Guide de démarrage ADWYA

La base graphique Neo4j, sa synchronisation automatique et l'assistant
GraphRAG sont expliqués dans [GUIDE_GRAPHE_NEO4J.md](GUIDE_GRAPHE_NEO4J.md).

Ce projet contient trois applications reliées entre elles :

```text
Angular :4200
    → Spring Boot :8082
        → FastAPI :8000
            → PostgreSQL + pgvector :5432
            → Neo4j :7687
            → Ollama / Qwen :11434
```

## 1. Avant de commencer

Vérifier que PostgreSQL est démarré et que la base `Adwya` existe.

La configuration privée se trouve dans :

```text
scripts\set-local-env.cmd
```

Ce fichier contient notamment le mot de passe PostgreSQL et la clé JWT. Il est
ignoré par Git et ne doit jamais être partagé ou versionné.

Le référentiel des employés doit être présent ici :

```text
storage\referentiels\personnel.xlsx
```

## 2. Lancer tout le projet

Démarrer d'abord le conteneur Neo4j depuis Docker Desktop ou avec :

```cmd
scripts\start-neo4j.cmd
```

Vérifier également que l'application Ollama est ouverte et que le modèle est
présent avec `ollama list` (`qwen3:4b-instruct`).

Ouvrir PowerShell ou CMD dans la racine du projet :

```cmd
cd C:\Users\GIGABYTE\Desktop\stage
```

Puis lancer :

```cmd
scripts\start-all.cmd
```

Cette commande ouvre trois terminaux. Attendre les messages suivants :

### FastAPI

```text
Uvicorn running on http://127.0.0.1:8000
Référentiel chargé
```

### Spring Boot

```text
Tomcat started on port 8082
Started AdwyaBackendApplication
```

### Angular

```text
Local: http://localhost:4200
```

Ouvrir ensuite :

```text
http://localhost:4200
```

## 3. Lancer les serveurs séparément

Ouvrir trois terminaux dans la racine du projet.

Terminal 1 — service Python :

```cmd
scripts\start-ai.cmd
```

Terminal 2 — backend Spring :

```cmd
scripts\start-backend.cmd
```

Terminal 3 — frontend Angular :

```cmd
scripts\start-frontend.cmd
```

L’ordre conseillé est : FastAPI, Spring Boot, puis Angular.

## 4. Analyser un document

1. Ouvrir `http://localhost:4200`.
2. Se connecter avec un compte `SUPER_ADMIN` ou `RH`.
3. Ouvrir la page **Importer des documents**.
4. Sélectionner un ou plusieurs fichiers `.docx`.
5. Cliquer sur **Analyser les documents**.
6. Vérifier la classification proposée, les champs extraits et le matching
   employé.
7. Cliquer sur **Approuver** ou **Refuser** pour prendre la décision finale.

L’IA ne valide jamais automatiquement un document. Même lorsqu’elle obtient
des scores élevés, le résultat reste **En attente de validation RH** jusqu’à
la décision explicite d’un utilisateur autorisé.

Le parcours exécuté est :

```text
Angular
→ POST /api/documents/analyze sur Spring
→ vérification du JWT et du rôle
→ POST /api/analyze sur FastAPI
→ ai_pipeline.pipeline.process_document_with_matching
→ stockage dans le dossier employé proposé
→ résultat affiché dans Angular
→ approbation ou refus persisté dans PostgreSQL
```

L’analyse intelligente accepte actuellement les DOCX numériques. Lorsqu’un
employé est retrouvé avec suffisamment de confiance, le document est enregistré
dans son dossier avec le type final **À classer**. La proposition IA et les
scores sont conservés en base. **Approuver** applique le type et le dossier
proposés ; **Refuser** conserve le document à classer. L’OCR des documents
scannés n’est pas encore implémenté.

## 5. Utilisateurs et employés

Les deux listes ont des rôles différents :

- **Utilisateurs** : comptes applicatifs créés par l’administrateur, avec un
  rôle et un mot de passe. Ils sont stockés dans la table `utilisateurs`.
- **Employés** : tout le personnel RH, initialement importé depuis
  `storage\referentiels\personnel.xlsx`, puis stocké dans la table `employes`.

La page **Employés** permet maintenant de gérer directement les salariés :

1. cliquer sur **+ Nouvel employé** pour créer une fiche ;
2. utiliser l’icône crayon pour modifier une fiche ;
3. changer le statut depuis la liste ;
4. utiliser l’icône corbeille pour supprimer une fiche.

Toutes ces opérations sont enregistrées directement dans PostgreSQL. La page
ne dépend pas d’une synchronisation manuelle avec le fichier Excel.

## 6. Dossiers employés et documents

La page **Dossiers employés** affiche les dossiers administratifs enregistrés
dans la table `dossiers`. Un dossier est créé pour chaque employé existant et
reste ensuite synchronisé avec les créations ou modifications réalisées dans
le CRUD **Employés**.

Pour enregistrer un document :

1. ouvrir **Dossiers employés** ;
2. rechercher l’employé puis cliquer sur **Ouvrir le dossier** ;
3. choisir **Analyse IA** ou **Saisie manuelle** ;
4. sélectionner un fichier PDF, DOCX, PNG, JPG ou JPEG ;
5. en mode IA, cliquer sur **Importer et analyser**, puis approuver ou
   refuser la proposition ;
6. en mode manuel, choisir le type, remplir les champs dynamiques puis cliquer
   sur **Enregistrer et valider**.

Un document ajouté depuis un dossier employé reste toujours attaché à cet
employé, même si l’IA propose un autre rapprochement. La proposition est
affichée comme information, mais elle ne déplace pas le document. La saisie
manuelle est automatiquement validée et ne fait aucun appel au service IA.

À l’inverse, la page globale **Importer des documents** utilise le matching IA.
Après approbation RH, le document est classé dans le dossier proposé par le
matricule ou, en son absence, par le nom et le prénom.

Pour les DOCX, Spring transmet réellement le contenu à FastAPI. Le nom du
fichier n’est pas utilisé comme décision de classification : un document nommé
`blame01.docx` peut donc être reconnu comme une attestation si son texte
correspond à une attestation.

FastAPI retourne le texte complet pour son stockage dans `documents.texte_ocr`.
Un aperçu séparé de 500 caractères reste utilisé dans les écrans d’analyse.

PostgreSQL conserve les métadonnées dans la table `documents`. Le fichier
physique est enregistré sous `storage\dossiers\...` avec un nom technique
unique. Le chemin conservé en base est relatif et portable. L’ouverture, le
téléchargement et la suppression passent toujours par le backend Spring et
nécessitent un JWT valide.

La page **Documents** affiche l’ensemble des documents stockés, y compris ceux
qui attendent une validation. Elle permet de rechercher, filtrer, ouvrir,
télécharger, relancer une analyse et enregistrer la décision RH.

## 7. Recherche sémantique avec pgvector

La recherche utilise `intfloat/multilingual-e5-small` avec Sentence
Transformers. Le texte complet approuvé est découpé en passages, transformé en
vecteurs de 384 dimensions puis enregistré dans PostgreSQL, table
`document_chunks`. La similarité cosinus est calculée par pgvector et accélérée
par un index HNSW.

Télécharger une seule fois le modèle dans le projet :

```cmd
.venv\Scripts\python.exe scripts\download_embedding_model.py
```

Le service FastAPI privilégie automatiquement :

```text
models\multilingual-e5-small
```

Endpoints techniques disponibles dans `http://127.0.0.1:8000/docs` :

```text
POST   /api/search/index
POST   /api/search
GET    /api/search/index/status
DELETE /api/search/index/{document_id}
```

Exemple d'indexation du texte complet :

```json
{
  "document_id": "17",
  "full_text": "Texte complet extrait du document...",
  "file_name": "contrat.docx",
  "dossier_id": "8",
  "employee_id": "42",
  "employee_name": "AMIRA TEST",
  "document_type": "CONTRAT",
  "document_version": 1,
  "metadata": {}
}
```

Exemple de recherche :

```json
{
  "query": "contrats CDI signés récemment",
  "top_k": 10,
  "min_score": 0.7
}
```

La migration Flyway V7 crée ou complète `document_chunks`, vérifie l'extension
`vector` et ajoute l'index HNSW `idx_document_chunks_embedding_hnsw`. Les
vecteurs sont persistants : un redémarrage des serveurs ne vide plus l'index.

### Test graphique dans l'application

1. démarrer FastAPI, Spring et Angular avec `scripts\start-all.cmd` ;
2. se connecter puis ouvrir **Recherche IA** dans la barre latérale ;
3. cliquer sur **Indexer les documents approuvés** ;
4. attendre que les compteurs **Documents indexés** et **Passages
   analysables** soient mis à jour ;
5. saisir une question, par exemple `sanctions liées à une absence
   injustifiée` ;
6. utiliser si nécessaire les filtres de type, matricule et confiance ;
7. ouvrir le document trouvé ou son dossier employé depuis le résultat.

Seuls les documents approuvés qui possèdent un texte complet dans
`documents.texte_ocr` sont indexés. Après une nouvelle approbation RH, Spring
indexe automatiquement le document. Le bouton de réindexation permet de
récupérer les anciens documents déjà approuvés.

## 8. Arrêter les serveurs

Dans chaque terminal, utiliser :

```text
Ctrl+C
```

## 9. Lancer les tests

Tests Python :

```cmd
.venv\Scripts\python.exe -m pytest -v
```

Résultat attendu actuellement :

```text
62 passed
```

Tests Spring Boot :

```cmd
scripts\start-backend.cmd
```

Pour exécuter uniquement les tests Maven :

```cmd
set "MAVEN_USER_HOME=%CD%\.tools\maven-home"
set "JAVA_HOME=%CD%\.tools\jdk17\jdk-17.0.20+8"
set "PATH=%JAVA_HOME%\bin;%PATH%"
mvnw.cmd test
```

Build Angular :

```cmd
npm run build
```
## 10. Fichiers importants

```text
src\main\resources\application.yaml       Configuration Spring
scripts\set-local-env.cmd                 Secrets locaux
src\main\resources\db\migration\          Migrations PostgreSQL
backend\main.py                           API FastAPI
ai_pipeline\pipeline.py                   Orchestrateur du pipeline documentaire
ai_pipeline\extraction\document_reader.py Lecture des documents
ai_pipeline\extraction\text_cleaner.py    Nettoyage du texte
ai_pipeline\extraction\extractors\        Extracteurs par type de document
ai_pipeline\classification\rules.py       Règles de classification
ai_pipeline\classification\classifier.py  Moteur de classification
ai_pipeline\matching\employee_matcher.py  Rapprochement avec les employés
ai_pipeline\validation\validator.py       Préparation de la validation RH
ai_pipeline\graph\auto_sync.py           Synchronisation périodique Neo4j
ai_pipeline\graph\graph_sync_service.py  Projection PostgreSQL vers Neo4j
ai_pipeline\graph\postgres_graph_reader.py Lecture graphique de PostgreSQL
ai_pipeline\search\chunker.py             Découpage du texte en passages
ai_pipeline\search\embedding_service.py   Embeddings multilingual-e5-small
ai_pipeline\search\pgvector_search_engine.py Recherche PostgreSQL + pgvector
ai_pipeline\search\database.py            Connexion SQLAlchemy à PostgreSQL
ai_pipeline\search\schemas.py             Contrats de l'API de recherche
scripts\download_embedding_model.py       Téléchargement local du modèle E5
GUIDE_GRAPHE_NEO4J.md                     Architecture du graphe et exploitation
src\app\pages\personnel\                  Liste des employés Excel/PostgreSQL
src\app\pages\upload\                     Interface d’analyse Angular
```
