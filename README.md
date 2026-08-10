# AI Document Processing Platform — ADWYA

Documentation du graphe métier et de sa synchronisation automatique :
[GUIDE_GRAPHE_NEO4J.md](GUIDE_GRAPHE_NEO4J.md).

Plateforme interne de Document Intelligence RH composée de trois applications :

```text
Angular :4200
    → Spring Boot :8082
        → FastAPI IA :8000
        → PostgreSQL :5432
```

La V1 analyse les documents DOCX numériques. La recherche sémantique
persistante utilise multilingual-e5-small et PostgreSQL/pgvector. L’OCR et la
génération de réponses RAG ne sont pas encore actifs.

## Prérequis locaux

- Python 3.11 ;
- Java 17 ;
- PostgreSQL avec l'extension pgvector ;
- Node.js et npm.

## 1. PostgreSQL et configuration locale

Crée une base PostgreSQL nommée `Adwya`, puis copie le modèle de variables :

```cmd
copy scripts\set-local-env.example.cmd scripts\set-local-env.cmd
```

Modifie uniquement `scripts\set-local-env.cmd`. Ce fichier est ignoré par Git.
Renseigne au minimum :

- `DB_PASSWORD` ;
- `JWT_SECRET`, avec une valeur aléatoire d’au moins 32 caractères.

Pour une base vide, active temporairement le premier compte local :

```cmd
set "BOOTSTRAP_ADMIN_ENABLED=true"
set "BOOTSTRAP_ADMIN_EMAIL=adresse-du-compte-local"
set "BOOTSTRAP_ADMIN_PASSWORD=mot-de-passe-local"
```

Ne place aucun secret réel dans `application.yaml` ou dans Git. Flyway crée le
schéma, les rôles et la table vectorielle `document_chunks` au premier
démarrage. Le bootstrap ne recrée pas un compte dont l’adresse existe déjà.

## 2. Dépendances Python

```cmd
py -3.11 -m venv .venv
.venv\Scripts\activate
python -m pip install -r requirements.txt
python -m pytest -v
```

Le référentiel doit rester disponible localement dans :

```text
storage\referentiels\personnel.xlsx
```

## 3. Dépendances Angular

```cmd
npm install
npm run build
```

## 4. Tests Spring Boot

Vérifie que Java 17 est actif :

```cmd
java -version
mvnw.cmd test
```

Les tests utilisent une base H2 en mémoire et n’ont pas besoin du mot de passe
PostgreSQL local.

## 5. Lancement des trois applications

Après la configuration initiale :

```cmd
scripts\start-all.cmd
```

Ou dans trois fenêtres CMD séparées :

```cmd
scripts\start-ai.cmd
scripts\start-backend.cmd
scripts\start-frontend.cmd
```

Accès locaux :

- Angular : `http://localhost:4200`
- Spring Boot : `http://localhost:8082`
- FastAPI technique : `http://127.0.0.1:8000`
- documentation FastAPI : `http://127.0.0.1:8000/docs`

## Flux d’analyse

1. L’utilisateur connecté ouvre `/upload` dans Angular.
2. Angular envoie les DOCX à `POST /api/documents/analyze` sur Spring.
3. Spring vérifie le JWT et les rôles `SUPER_ADMIN` ou `RH`.
4. Spring transmet les documents à `POST /api/analyze` sur FastAPI.
5. FastAPI exécute la pipeline et renvoie les résultats.
6. Angular affiche classification, complétude, matching et champs extraits.

Après validation RH, le texte complet est indexé automatiquement dans pgvector.
La page **Recherche IA** permet aussi de réindexer tous les anciens documents
approuvés, d'effectuer une recherche en langage naturel et de filtrer par type
de document ou matricule.
