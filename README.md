# ADWYA HR GED · Document Intelligence Platform

Plateforme interne de gestion électronique des documents RH combinant une
application Angular, une API métier Spring Boot et un moteur d’intelligence
documentaire Python.

> Numériser, comprendre, classer, valider et retrouver les documents RH dans un
> environnement local, traçable et contrôlé par les droits d’accès.

## Vue d’ensemble

```mermaid
flowchart LR
    U[Utilisateur RH] --> A[Angular 19<br/>Port 4200]
    A --> S[Spring Boot<br/>Port 8082]
    S --> P[(PostgreSQL + pgvector)]
    S --> F[FastAPI IA<br/>Port 8000]
    F --> T[Tesseract OCR]
    F --> E[multilingual-e5-small]
    F --> N[(Neo4j<br/>Port 7687)]
    F --> Q[Ollama · Qwen3 4B]
```

| Composant | Responsabilité |
|---|---|
| Angular | Interface RH, import, validation, recherche et assistant |
| Spring Boot | Authentification JWT, permissions, GED et persistance métier |
| FastAPI | OCR, classification, extraction, matching, recherche et GraphRAG |
| PostgreSQL + pgvector | Données métier, texte intégral, chunks et embeddings |
| Neo4j | Graphe employés → dossiers → documents → types |
| Ollama / Qwen | Compréhension et synthèse locale des réponses sourcées |

## Fonctionnalités

- gestion des utilisateurs, employés et dossiers administratifs ;
- import DOCX, PDF et images, avec extraction OCR français/anglais ;
- classification documentaire et extraction dynamique des champs ;
- rapprochement par matricule, puis par nom et prénom ;
- validation humaine obligatoire avant classement définitif ;
- stockage local des fichiers et du texte intégral ;
- recherche sémantique avec `intfloat/multilingual-e5-small` et pgvector ;
- graphe de connaissances Neo4j synchronisé depuis PostgreSQL ;
- assistant GraphRAG hybride avec réponses sourcées et contrôle du périmètre ;
- clarification conversationnelle lorsque la demande est incomplète ;
- notifications, journalisation et permissions par rôle ;
- évaluation reproductible du RAG avec rapport JSON et Markdown.

## Pipeline IA

```text
Document
  → lecture numérique ou OCR
  → nettoyage du texte
  → classification
  → extraction des champs
  → matching employé
  → validation humaine
  → stockage + indexation pgvector
  → projection Neo4j
  → recherche sémantique / GraphRAG
```

L’IA formule une proposition ; la décision de classement reste toujours sous le
contrôle d’un utilisateur RH autorisé.

## Prérequis

- Python 3.11 ;
- Java 17 ;
- Node.js et npm ;
- PostgreSQL avec l’extension pgvector ;
- Docker Desktop pour Neo4j 5.26 ;
- Tesseract OCR avec les langues `fra` et `eng` ;
- Ollama avec `qwen3:4b-instruct` ;
- modèle local `intfloat/multilingual-e5-small`.

## Installation

### 1. Configuration locale

```cmd
copy scripts\set-local-env.example.cmd scripts\set-local-env.cmd
copy neo4j\.env.example neo4j\.env
```

Renseigner les mots de passe et la clé JWT uniquement dans ces fichiers locaux.
Ils sont ignorés par Git et ne doivent jamais être versionnés.

Le référentiel du personnel doit être placé dans :

```text
storage/referentiels/personnel.xlsx
```

### 2. Python

```cmd
py -3.11 -m venv .venv
.venv\Scripts\activate
python -m pip install -r requirements.txt
python scripts\download_embedding_model.py
```

### 3. Frontend

```cmd
npm install
npm run build
```

### 4. Base graphique

```cmd
scripts\start-neo4j.cmd
scripts\initialize-neo4j.cmd
```

La projection PostgreSQL → Neo4j est ensuite synchronisée automatiquement au
démarrage et périodiquement.

## Démarrage

Ouvrir Docker Desktop et Ollama, puis lancer :

```cmd
scripts\start-all.cmd
```

Ou utiliser trois terminaux séparés :

```cmd
scripts\start-ai.cmd
scripts\start-backend.cmd
scripts\start-frontend.cmd
```

| Service | Adresse |
|---|---|
| Application | http://localhost:4200 |
| API Spring Boot | http://localhost:8082 |
| API FastAPI | http://127.0.0.1:8000 |
| Documentation FastAPI | http://127.0.0.1:8000/docs |
| Neo4j Browser | http://localhost:7474 |

## Tests et évaluation

```cmd
python -m pytest -v
mvnw.cmd test
npm run build
```

Évaluation end-to-end du GraphRAG :

```cmd
scripts\evaluate-rag.cmd
```

Le baseline actuel contient 17 scénarios couvrant le routage, Neo4j, pgvector,
les connaissances, le dialogue et la sécurité. Les rapports sont écrits dans
`evaluation/reports/`.

## Structure principale

```text
ai_pipeline/
├── classification/       # règles et classifieur
├── extraction/           # lecture, nettoyage, extracteurs et OCR
├── matching/             # rapprochement des employés
├── validation/           # décision et scores de validation
├── search/               # chunks, embeddings et pgvector
├── graph/                # projection PostgreSQL → Neo4j
├── graphrag/             # routage, retrieval et Qwen
└── evaluation/           # métriques et runner RAG

backend/                   # API FastAPI
src/app/                   # application Angular
src/main/java/             # backend Spring Boot
src/main/resources/db/     # migrations Flyway
neo4j/                     # Docker Compose et schéma Neo4j
scripts/                   # démarrage, synchronisation et évaluation
tests/                     # tests Python
```

## Sécurité

- aucune clé JWT ni aucun mot de passe ne doit être commité ;
- Spring Boot applique l’authentification et les permissions ;
- l’assistant reçoit uniquement les identifiants de dossiers autorisés ;
- seuls les documents approuvés sont indexés et utilisés comme sources ;
- les réponses GraphRAG conservent leurs références `[S1]`, `[S2]` ;
- une validation humaine reste nécessaire pour toute décision documentaire.

## Documentation

- [Guide de démarrage](GUIDE_DEMARRAGE.md)
- [Architecture et synchronisation Neo4j](GUIDE_GRAPHE_NEO4J.md)
- [Évaluation du RAG](RAG_EVALUATION.md)

## État de validation

- 85 tests Python réussis ;
- build Angular validé ;
- baseline GraphRAG : 17/17 scénarios réussis ;
- OCR Tesseract, pgvector, Neo4j et Qwen vérifiés en environnement local.

---

Projet de fin d’études orienté Data Science, AI Engineering et Document
Intelligence appliqués à la GED RH.
