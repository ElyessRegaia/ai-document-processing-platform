"""Règles explicables utilisées par le classifieur documentaire."""

# Les poids élevés sont attribués aux titres et formulations discriminantes.
# La classification repose uniquement sur le contenu du document.
DOCUMENT_RULES = {
    "contrat_cdi": {
        "family": "contrat",
        "keywords": {
            "contrat de travail a duree indeterminee": 4,
            "duree indeterminee": 3,
            "article 1er": 1,
            "engagement": 1,
            "remuneration mensuelle brute": 1,
        },
    },
    "attestation_travail": {
        "family": "attestation",
        "keywords": {
            "attestation de travail": 4,
            "fait partie du personnel": 2,
            "carte d'identite nationale": 1,
            "pour servir et valoir ce que de droit": 2,
        },
    },
    "mise_en_demeure": {
        "family": "disciplinaire",
        "keywords": {
            "mise en demeure": 4,
            "abandon de poste": 3,
            "lettre recommandee": 1,
            "absente depuis": 1,
            "absent depuis": 1,
            "sans aucune justification": 1,
        },
    },
    "mise_a_pied": {
        "family": "disciplinaire",
        "keywords": {
            "mise a pied": 4,
            "privative de toute remuneration": 3,
            "article premier": 1,
            "questionnaire qui vous a ete adresse": 1,
            "prend effet a partir": 2,
        },
    },
    "suspension": {
        "family": "disciplinaire",
        "keywords": {
            "decision de suspension": 4,
            "suspendre de votre fonction": 3,
            "comparution devant le conseil de discipline": 2,
            "questionnaire qui vous a ete adresse": 1,
        },
    },
    "blame": {
        "family": "disciplinaire",
        "keywords": {
            "blame": 4,
            "un blame": 3,
            "sanction de blame": 2,
            "inscription au dossier": 1,
            "article unique": 1,
        },
    },
    "avertissement": {
        "family": "disciplinaire",
        "keywords": {
            "avertissement": 4,
            "un avertissement": 3,
            "inscription au dossier": 2,
            "absence enregistree": 1,
            "aucun justificatif": 1,
            "48 h": 1,
        },
    },
    "questionnaire_disciplinaire": {
        "family": "disciplinaire",
        "keywords": {
            "questionnaire": 4,
            "circonstances de l'incident": 3,
            "faits reproches": 2,
            "reponse de l'employe": 1,
            "proposition du chef hierarchique": 1,
            "decision de la direction": 1,
        },
    },
}
