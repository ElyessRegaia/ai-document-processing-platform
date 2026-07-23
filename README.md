# AI Document Processing Platform — ADWYA

Plateforme interne de Document Intelligence destinée à la numérisation et au traitement intelligent des dossiers administratifs RH d’ADWYA.

## Objectifs

La plateforme permet notamment de :

- charger des documents administratifs RH ;
- extraire et nettoyer leur contenu ;
- classifier automatiquement leur type selon le contenu ;
- extraire les champs métier importants ;
- associer le document au bon employé ;
- signaler les documents incomplets ou incertains ;
- préparer la validation RH et l’archivage numérique.

## Composants du projet

Le projet regroupe plusieurs composants :

- **Pipeline IA documentaire** : extraction, classification, extraction des champs et matching employé ;
- **Backend** : API et services métier ;
- **Frontend** : interface utilisateur Angular ;
- **Base de données** : stockage des employés, documents et résultats d’analyse ;
- **Stockage documentaire** : conservation des fichiers numériques.

## Pipeline documentaire V1

La première version repose sur :

- `python-docx` pour lire les documents Word numériques ;
- des règles métier et des mots-clés pondérés pour la classification ;
- des expressions régulières pour extraire les champs ;
- RapidFuzz pour le matching par nom et prénom ;
- le matricule normalisé sur quatre chiffres pour le matching exact.

L’OCR, la recherche sémantique et le RAG seront ajoutés dans des phases ultérieures.

## Lancer les tests Python

Depuis la racine du projet :

```bash
python -m pytest -v