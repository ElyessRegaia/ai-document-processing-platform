--
-- PostgreSQL database dump
--

\restrict GJjVnAeTinqi6tpiJENXM9hKhTxFAIqQYhYUxqupnpBdUB3exkeHo0RzA4crVrq

-- Dumped from database version 17.10
-- Dumped by pg_dump version 17.10

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Name: uuid-ossp; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS "uuid-ossp" WITH SCHEMA public;


--
-- Name: EXTENSION "uuid-ossp"; Type: COMMENT; Schema: -; Owner: -
--

COMMENT ON EXTENSION "uuid-ossp" IS 'generate universally unique identifiers (UUIDs)';


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: document_versions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.document_versions (
    id bigint NOT NULL,
    document_id bigint NOT NULL,
    numero_version integer NOT NULL,
    chemin_stockage character varying(500) NOT NULL,
    modifie_par bigint,
    date_version timestamp without time zone DEFAULT now() NOT NULL,
    commentaire text
);


--
-- Name: document_versions_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.document_versions_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: document_versions_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.document_versions_id_seq OWNED BY public.document_versions.id;


--
-- Name: documents; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.documents (
    id bigint NOT NULL,
    dossier_id bigint NOT NULL,
    type_document_id bigint NOT NULL,
    nom_fichier character varying(255) NOT NULL,
    chemin_stockage character varying(500) NOT NULL,
    format character varying(10),
    taille_octets bigint,
    texte_ocr text,
    version integer DEFAULT 1 NOT NULL,
    numerise_par bigint,
    date_numerisation timestamp without time zone DEFAULT now() NOT NULL,
    date_maj timestamp without time zone DEFAULT now() NOT NULL,
    type_document_propose character varying(50),
    dossier_propose_id bigint,
    statut_traitement character varying(30) DEFAULT 'A_ANALYSER'::character varying NOT NULL,
    statut_validation character varying(30) DEFAULT 'EN_ATTENTE'::character varying NOT NULL,
    score_classification numeric(6,5),
    score_completude numeric(6,5),
    score_matching numeric(6,5),
    resultat_analyse text,
    erreur_traitement text,
    date_traitement timestamp without time zone,
    valide_par bigint,
    date_validation timestamp without time zone
);


--
-- Name: documents_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.documents_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: documents_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.documents_id_seq OWNED BY public.documents.id;


--
-- Name: dossiers; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.dossiers (
    id bigint NOT NULL,
    matricule character varying(20) NOT NULL,
    nom_employe character varying(100) NOT NULL,
    prenom_employe character varying(100) NOT NULL,
    departement character varying(100),
    poste character varying(100),
    date_embauche date,
    statut character varying(20) DEFAULT 'ACTIF'::character varying NOT NULL,
    date_creation timestamp without time zone DEFAULT now() NOT NULL
);


--
-- Name: dossiers_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.dossiers_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: dossiers_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.dossiers_id_seq OWNED BY public.dossiers.id;


--
-- Name: droits_acces; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.droits_acces (
    id bigint NOT NULL,
    utilisateur_id bigint NOT NULL,
    type_document_id bigint,
    dossier_id bigint,
    peut_lire boolean DEFAULT true NOT NULL,
    peut_ecrire boolean DEFAULT false NOT NULL,
    peut_supprimer boolean DEFAULT false NOT NULL,
    accorde_par bigint NOT NULL,
    date_octroi timestamp without time zone DEFAULT now() NOT NULL,
    date_expiration timestamp without time zone,
    actif boolean DEFAULT true NOT NULL
);


--
-- Name: droits_acces_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.droits_acces_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: droits_acces_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.droits_acces_id_seq OWNED BY public.droits_acces.id;


--
-- Name: employes; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.employes (
    id bigint NOT NULL,
    matricule character varying(20) NOT NULL,
    nom character varying(100) NOT NULL,
    prenom character varying(100),
    fonction character varying(150),
    site character varying(100),
    service character varying(150),
    date_recrutement date,
    signataire character varying(20),
    email character varying(150),
    solde_conge numeric(10,2),
    dernier_maj_solde_conge timestamp without time zone,
    etat character varying(30),
    statut character varying(30),
    societe character varying(100),
    source character varying(30) DEFAULT 'EXCEL'::character varying NOT NULL,
    date_synchronisation timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: employes_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.employes ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.employes_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: flyway_schema_history; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.flyway_schema_history (
    installed_rank integer NOT NULL,
    version character varying(50),
    description character varying(200) NOT NULL,
    type character varying(20) NOT NULL,
    script character varying(1000) NOT NULL,
    checksum integer,
    installed_by character varying(100) NOT NULL,
    installed_on timestamp without time zone DEFAULT now() NOT NULL,
    execution_time integer NOT NULL,
    success boolean NOT NULL
);


--
-- Name: journal_audit; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.journal_audit (
    id bigint NOT NULL,
    utilisateur_id bigint,
    action character varying(50) NOT NULL,
    entite character varying(50) NOT NULL,
    entite_id bigint,
    details text,
    adresse_ip character varying(45),
    date_action timestamp without time zone DEFAULT now() NOT NULL
);


--
-- Name: journal_audit_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.journal_audit_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: journal_audit_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.journal_audit_id_seq OWNED BY public.journal_audit.id;


--
-- Name: roles; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.roles (
    id integer NOT NULL,
    code character varying(30) NOT NULL,
    libelle character varying(100) NOT NULL,
    description text,
    created_at timestamp without time zone DEFAULT now() NOT NULL
);


--
-- Name: roles_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.roles_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: roles_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.roles_id_seq OWNED BY public.roles.id;


--
-- Name: types_document; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.types_document (
    id bigint NOT NULL,
    code character varying(30) NOT NULL,
    libelle character varying(150) NOT NULL,
    description text,
    duree_archivage_mois integer,
    actif boolean DEFAULT true NOT NULL,
    cree_par bigint,
    date_creation timestamp without time zone DEFAULT now() NOT NULL,
    date_maj timestamp without time zone DEFAULT now() NOT NULL
);


--
-- Name: types_document_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.types_document_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: types_document_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.types_document_id_seq OWNED BY public.types_document.id;


--
-- Name: utilisateurs; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.utilisateurs (
    id bigint NOT NULL,
    nom character varying(100) NOT NULL,
    prenom character varying(100) NOT NULL,
    email character varying(150) NOT NULL,
    mot_de_passe character varying(255) NOT NULL,
    role_id integer NOT NULL,
    fonction character varying(100),
    site character varying(100),
    service character varying(100),
    date_recrutement date,
    solde_conge numeric(5,2) DEFAULT 0,
    dernier_maj_solde_conge timestamp without time zone,
    statut character varying(10) DEFAULT 'Actif'::character varying NOT NULL,
    matricule character varying(20),
    CONSTRAINT chk_statut CHECK (((statut)::text = ANY (ARRAY[('Actif'::character varying)::text, ('Inactif'::character varying)::text, ('Conge'::character varying)::text])))
);


--
-- Name: utilisateurs_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.utilisateurs_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: utilisateurs_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.utilisateurs_id_seq OWNED BY public.utilisateurs.id;


--
-- Name: document_versions id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.document_versions ALTER COLUMN id SET DEFAULT nextval('public.document_versions_id_seq'::regclass);


--
-- Name: documents id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.documents ALTER COLUMN id SET DEFAULT nextval('public.documents_id_seq'::regclass);


--
-- Name: dossiers id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.dossiers ALTER COLUMN id SET DEFAULT nextval('public.dossiers_id_seq'::regclass);


--
-- Name: droits_acces id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.droits_acces ALTER COLUMN id SET DEFAULT nextval('public.droits_acces_id_seq'::regclass);


--
-- Name: journal_audit id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.journal_audit ALTER COLUMN id SET DEFAULT nextval('public.journal_audit_id_seq'::regclass);


--
-- Name: roles id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.roles ALTER COLUMN id SET DEFAULT nextval('public.roles_id_seq'::regclass);


--
-- Name: types_document id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.types_document ALTER COLUMN id SET DEFAULT nextval('public.types_document_id_seq'::regclass);


--
-- Name: utilisateurs id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.utilisateurs ALTER COLUMN id SET DEFAULT nextval('public.utilisateurs_id_seq'::regclass);


--
-- Data for Name: document_versions; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.document_versions (id, document_id, numero_version, chemin_stockage, modifie_par, date_version, commentaire) FROM stdin;
\.


--
-- Data for Name: documents; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.documents (id, dossier_id, type_document_id, nom_fichier, chemin_stockage, format, taille_octets, texte_ocr, version, numerise_par, date_numerisation, date_maj, type_document_propose, dossier_propose_id, statut_traitement, statut_validation, score_classification, score_completude, score_matching, resultat_analyse, erreur_traitement, date_traitement, valide_par, date_validation) FROM stdin;
4	757	5	blame01.docx	dossiers/49/documents/4/version_1/d4d5da55-fe12-4ab8-a7ee-f5e566c81ddc.docx	docx	7377	Réf : AT. /RH /réf : 01 La Marsa, le ATTESTATION DE TRAVAIL Je soussigné MOHAMED SABRI RADDADI , Directeur des Ressources Humaines de la société « ADWYA » atteste par la présente que ABIDI ANWER, détenteur de la carte d’identité nationale N°12345699, fait partie du personnel titulaire de la société en qualité de Agent de sécurité et ce depuis le 01/03/2026 à ce jour. La présente attestation est délivrée à l’intéressé (e), sur sa demande, pour servir et valoir ce que de droit. Le Directeur des Re	1	5	2026-07-26 22:44:23.453508	2026-07-26 23:13:42.13626	attestation_travail	757	ANALYSE	APPROUVE	1.00000	1.00000	1.00000	{"text_extraction":{"method":"docx_parser","confidence":1.0},"classification":{"document_type":"attestation_travail","family":"attestation","confidence":1.0,"matched_keywords":["attestation de travail","fait partie du personnel","carte d'identite nationale","pour servir et valoir ce que de droit"],"scores":{"contrat_cdi":{"score":0.0,"matched_weight":0,"matched_keywords":[],"family":"contrat"},"attestation_travail":{"score":1.0,"matched_weight":9,"matched_keywords":["attestation de travail","fait partie du personnel","carte d'identite nationale","pour servir et valoir ce que de droit"],"family":"attestation"},"mise_en_demeure":{"score":0.0,"matched_weight":0,"matched_keywords":[],"family":"disciplinaire"},"mise_a_pied":{"score":0.0,"matched_weight":0,"matched_keywords":[],"family":"disciplinaire"},"suspension":{"score":0.0,"matched_weight":0,"matched_keywords":[],"family":"disciplinaire"},"blame":{"score":0.0,"matched_weight":0,"matched_keywords":[],"family":"disciplinaire"},"avertissement":{"score":0.0,"matched_weight":0,"matched_keywords":[],"family":"disciplinaire"},"questionnaire_disciplinaire":{"score":0.0,"matched_weight":0,"matched_keywords":[],"family":"disciplinaire"}}},"extracted_fields":{"fields":{"matricule":{"value":null,"confidence":0.0,"needs_manual_input":true},"qualification":{"value":null,"confidence":0.0,"needs_manual_input":true},"affectation":{"value":null,"confidence":0.0,"needs_manual_input":true},"service":{"value":null,"confidence":0.0,"needs_manual_input":true},"cin_number":{"value":"12345699","confidence":1.0,"needs_manual_input":false},"nom_prenom":{"value":"ABIDI ANWER","confidence":1.0,"needs_manual_input":false},"fonction":{"value":"Agent de sécurité","confidence":1.0,"needs_manual_input":false},"date_recrutement":{"value":"01/03/2026","confidence":1.0,"needs_manual_input":false}},"completeness_score":1.0,"confidence":1.0,"expected_fields":["nom_prenom","cin_number","fonction","date_recrutement"],"missing_fields":[]},"matching":{"matched":true,"method":"fuzzy_name","confidence":1.0,"document_matricule":null,"document_matricule_norm":null,"employee_matricule":"0005","employee_name":"ANWER ABIDI","matched_name":"ANWER ABIDI"},"text_preview":"Réf : AT. /RH /réf : 01 La Marsa, le ATTESTATION DE TRAVAIL Je soussigné MOHAMED SABRI RADDADI , Directeur des Ressources Humaines de la société « ADWYA » atteste par la présente que ABIDI ANWER, détenteur de la carte d’identité nationale N°12345699, fait partie du personnel titulaire de la société en qualité de Agent de sécurité et ce depuis le 01/03/2026 à ce jour. La présente attestation est délivrée à l’intéressé (e), sur sa demande, pour servir et valoir ce que de droit. Le Directeur des Re","status":"pending_validation","file_name":"blame01.docx"}	\N	2026-07-26 22:56:39.779725	5	2026-07-26 23:13:42.13626
2	49	6	mise en demeure03.docx	dossiers/49/documents/2/version_1/f293f57d-a69f-4048-80e6-d6e216d4fe93.docx	docx	7391	Tunis le 18/07/2026 Mme INSAF HAJR I Matricule : 0012 Affectation : VENTE Adresse : 8 Rue Ibn Khaldoun, Ariana OBJET : Mise en demeure Monsieur/ Madame, Nous avons le regret de vous informer que vous êtes absente depuis le 13/07/2026 sans aucune justification. Par conséquent nous vous invitons à rejoindre votre poste de travail au plus tard le 20/07/2026, faute de quoi vous serez considérée en abandon de poste dont vous assumerez la totale responsabilité. Le Directeur des R.H Sabri Raddadi	1	5	2026-07-26 22:37:49.294738	2026-07-26 22:56:51.729627	mise_en_demeure	11	ANALYSE	EN_ATTENTE	0.82000	1.00000	1.00000	{"text_extraction":{"method":"docx_parser","confidence":1.0},"classification":{"document_type":"mise_en_demeure","family":"disciplinaire","confidence":0.82,"matched_keywords":["mise en demeure","abandon de poste","absente depuis","sans aucune justification"],"scores":{"contrat_cdi":{"score":0.0,"matched_weight":0,"matched_keywords":[],"family":"contrat"},"attestation_travail":{"score":0.0,"matched_weight":0,"matched_keywords":[],"family":"attestation"},"mise_en_demeure":{"score":0.818,"matched_weight":9,"matched_keywords":["mise en demeure","abandon de poste","absente depuis","sans aucune justification"],"family":"disciplinaire"},"mise_a_pied":{"score":0.0,"matched_weight":0,"matched_keywords":[],"family":"disciplinaire"},"suspension":{"score":0.0,"matched_weight":0,"matched_keywords":[],"family":"disciplinaire"},"blame":{"score":0.0,"matched_weight":0,"matched_keywords":[],"family":"disciplinaire"},"avertissement":{"score":0.0,"matched_weight":0,"matched_keywords":[],"family":"disciplinaire"},"questionnaire_disciplinaire":{"score":0.0,"matched_weight":0,"matched_keywords":[],"family":"disciplinaire"}}},"extracted_fields":{"fields":{"matricule":{"value":"0012","confidence":1.0,"needs_manual_input":false},"qualification":{"value":null,"confidence":0.0,"needs_manual_input":true},"affectation":{"value":"VENTE","confidence":1.0,"needs_manual_input":false},"service":{"value":null,"confidence":0.0,"needs_manual_input":true},"cin_number":{"value":null,"confidence":0.0,"needs_manual_input":true},"nom_prenom":{"value":"INSAF HAJR","confidence":1.0,"needs_manual_input":false},"adresse":{"value":"8 Rue Ibn Khaldoun, Ariana","confidence":1.0,"needs_manual_input":false},"date_absence":{"value":"13/07/2026","confidence":1.0,"needs_manual_input":false},"date_limite_reprise":{"value":"20/07/2026","confidence":1.0,"needs_manual_input":false},"motif":{"value":"absence sans justification","confidence":0.8,"needs_manual_input":false}},"completeness_score":1.0,"confidence":1.0,"expected_fields":["nom_prenom","matricule","affectation","adresse","date_absence","date_limite_reprise","motif"],"missing_fields":[]},"matching":{"matched":true,"method":"matricule","confidence":1.0,"document_matricule":"0012","document_matricule_norm":"0012","employee_matricule":"0012","employee_name":"INSAF HAJRI"},"text_preview":"Tunis le 18/07/2026 Mme INSAF HAJR I Matricule : 0012 Affectation : VENTE Adresse : 8 Rue Ibn Khaldoun, Ariana OBJET : Mise en demeure Monsieur/ Madame, Nous avons le regret de vous informer que vous êtes absente depuis le 13/07/2026 sans aucune justification. Par conséquent nous vous invitons à rejoindre votre poste de travail au plus tard le 20/07/2026, faute de quoi vous serez considérée en abandon de poste dont vous assumerez la totale responsabilité. Le Directeur des R.H Sabri Raddadi","status":"pending_validation","file_name":"mise en demeure03.docx"}	\N	2026-07-26 22:56:51.729627	\N	\N
6	11	3	mise en demeure03.docx	dossiers/11/documents/6/version_1/14803d25-960b-4435-88ee-d1889e09ce89.docx	docx	7391	Tunis le 18/07/2026 Mme INSAF HAJR I Matricule : 0012 Affectation : VENTE Adresse : 8 Rue Ibn Khaldoun, Ariana OBJET : Mise en demeure Monsieur/ Madame, Nous avons le regret de vous informer que vous êtes absente depuis le 13/07/2026 sans aucune justification. Par conséquent nous vous invitons à rejoindre votre poste de travail au plus tard le 20/07/2026, faute de quoi vous serez considérée en abandon de poste dont vous assumerez la totale responsabilité. Le Directeur des R.H Sabri Raddadi	1	5	2026-07-26 23:02:34.830861	2026-07-26 23:03:07.008481	mise_en_demeure	11	ANALYSE	APPROUVE	0.82000	1.00000	1.00000	{"text_extraction":{"method":"docx_parser","confidence":1.0},"classification":{"document_type":"mise_en_demeure","family":"disciplinaire","confidence":0.82,"matched_keywords":["mise en demeure","abandon de poste","absente depuis","sans aucune justification"],"scores":{"contrat_cdi":{"score":0.0,"matched_weight":0,"matched_keywords":[],"family":"contrat"},"attestation_travail":{"score":0.0,"matched_weight":0,"matched_keywords":[],"family":"attestation"},"mise_en_demeure":{"score":0.818,"matched_weight":9,"matched_keywords":["mise en demeure","abandon de poste","absente depuis","sans aucune justification"],"family":"disciplinaire"},"mise_a_pied":{"score":0.0,"matched_weight":0,"matched_keywords":[],"family":"disciplinaire"},"suspension":{"score":0.0,"matched_weight":0,"matched_keywords":[],"family":"disciplinaire"},"blame":{"score":0.0,"matched_weight":0,"matched_keywords":[],"family":"disciplinaire"},"avertissement":{"score":0.0,"matched_weight":0,"matched_keywords":[],"family":"disciplinaire"},"questionnaire_disciplinaire":{"score":0.0,"matched_weight":0,"matched_keywords":[],"family":"disciplinaire"}}},"extracted_fields":{"fields":{"matricule":{"value":"0012","confidence":1.0,"needs_manual_input":false},"qualification":{"value":null,"confidence":0.0,"needs_manual_input":true},"affectation":{"value":"VENTE","confidence":1.0,"needs_manual_input":false},"service":{"value":null,"confidence":0.0,"needs_manual_input":true},"cin_number":{"value":null,"confidence":0.0,"needs_manual_input":true},"nom_prenom":{"value":"INSAF HAJR","confidence":1.0,"needs_manual_input":false},"adresse":{"value":"8 Rue Ibn Khaldoun, Ariana","confidence":1.0,"needs_manual_input":false},"date_absence":{"value":"13/07/2026","confidence":1.0,"needs_manual_input":false},"date_limite_reprise":{"value":"20/07/2026","confidence":1.0,"needs_manual_input":false},"motif":{"value":"absence sans justification","confidence":0.8,"needs_manual_input":false}},"completeness_score":1.0,"confidence":1.0,"expected_fields":["nom_prenom","matricule","affectation","adresse","date_absence","date_limite_reprise","motif"],"missing_fields":[]},"matching":{"matched":true,"method":"matricule","confidence":1.0,"document_matricule":"0012","document_matricule_norm":"0012","employee_matricule":"0012","employee_name":"INSAF HAJRI"},"text_preview":"Tunis le 18/07/2026 Mme INSAF HAJR I Matricule : 0012 Affectation : VENTE Adresse : 8 Rue Ibn Khaldoun, Ariana OBJET : Mise en demeure Monsieur/ Madame, Nous avons le regret de vous informer que vous êtes absente depuis le 13/07/2026 sans aucune justification. Par conséquent nous vous invitons à rejoindre votre poste de travail au plus tard le 20/07/2026, faute de quoi vous serez considérée en abandon de poste dont vous assumerez la totale responsabilité. Le Directeur des R.H Sabri Raddadi","status":"pending_validation","file_name":"mise en demeure03.docx"}	\N	2026-07-26 23:02:34.848671	5	2026-07-26 23:03:07.008481
7	324	6	Contrat_CDI02.docx	dossiers/324/documents/7/version_1/2964bc23-0cf3-4efe-92dd-48190a1a6e1e.docx	docx	7143	La Marsa, le 14/07/2026 DÉCISION A l’attention de Mr Hajlawi Marwen , Matricule : 0080 Qualification : Délégué Médical Service d’affectation : PM Objet : Mise à Pied À la suite du questionnaire qui vous a été adressé en date du 15/06/2026 ; À la suite de votre réponse jugée par la direction peu convaincante ; À la suite de la gravité de votre comportement qui porte préjudice à la bonne marche du travail et aux éthiques de votre métier ; Vu les pouvoirs qui lui sont conférés le directeur général 	1	5	2026-07-26 23:14:14.211446	2026-07-26 23:14:14.268461	mise_a_pied	79	ANALYSE	EN_ATTENTE	1.00000	1.00000	1.00000	{"text_extraction":{"method":"docx_parser","confidence":1.0},"classification":{"document_type":"mise_a_pied","family":"disciplinaire","confidence":1.0,"matched_keywords":["mise a pied","privative de toute remuneration","article premier","questionnaire qui vous a ete adresse","prend effet a partir"],"scores":{"contrat_cdi":{"score":0.0,"matched_weight":0,"matched_keywords":[],"family":"contrat"},"attestation_travail":{"score":0.0,"matched_weight":0,"matched_keywords":[],"family":"attestation"},"mise_en_demeure":{"score":0.0,"matched_weight":0,"matched_keywords":[],"family":"disciplinaire"},"mise_a_pied":{"score":1.0,"matched_weight":11,"matched_keywords":["mise a pied","privative de toute remuneration","article premier","questionnaire qui vous a ete adresse","prend effet a partir"],"family":"disciplinaire"},"suspension":{"score":0.1,"matched_weight":1,"matched_keywords":["questionnaire qui vous a ete adresse"],"family":"disciplinaire"},"blame":{"score":0.0,"matched_weight":0,"matched_keywords":[],"family":"disciplinaire"},"avertissement":{"score":0.0,"matched_weight":0,"matched_keywords":[],"family":"disciplinaire"},"questionnaire_disciplinaire":{"score":0.333,"matched_weight":4,"matched_keywords":["questionnaire"],"family":"disciplinaire"}}},"extracted_fields":{"fields":{"matricule":{"value":"0080","confidence":1.0,"needs_manual_input":false},"qualification":{"value":"Délégué Médical","confidence":1.0,"needs_manual_input":false},"affectation":{"value":"PM","confidence":1.0,"needs_manual_input":false},"service":{"value":"PM","confidence":1.0,"needs_manual_input":false},"cin_number":{"value":null,"confidence":0.0,"needs_manual_input":true},"nom_prenom":{"value":"Hajlawi Marwen","confidence":1.0,"needs_manual_input":false},"date_questionnaire":{"value":"15/06/2026","confidence":1.0,"needs_manual_input":false},"date_effet":{"value":"15/06/2026","confidence":1.0,"needs_manual_input":false},"duree_jours":{"value":"1","confidence":1.0,"needs_manual_input":false},"type_sanction":{"value":"mise à pied","confidence":1.0,"needs_manual_input":false}},"completeness_score":1.0,"confidence":1.0,"expected_fields":["nom_prenom","matricule","qualification","service","date_questionnaire","date_effet","duree_jours","type_sanction"],"missing_fields":[]},"matching":{"matched":true,"method":"matricule","confidence":1.0,"document_matricule":"0080","document_matricule_norm":"0080","employee_matricule":"0080","employee_name":"MARWEN HAJLAOUI"},"text_preview":"La Marsa, le 14/07/2026 DÉCISION A l’attention de Mr Hajlawi Marwen , Matricule : 0080 Qualification : Délégué Médical Service d’affectation : PM Objet : Mise à Pied À la suite du questionnaire qui vous a été adressé en date du 15/06/2026 ; À la suite de votre réponse jugée par la direction peu convaincante ; À la suite de la gravité de votre comportement qui porte préjudice à la bonne marche du travail et aux éthiques de votre métier ; Vu les pouvoirs qui lui sont conférés le directeur général ","status":"pending_validation","file_name":"Contrat_CDI02.docx"}	\N	2026-07-26 23:14:14.268461	\N	\N
8	79	3	Contrat_CDI02.docx	dossiers/79/documents/8/version_1/ec3f0d59-1f92-4f25-bba6-c4b3efa0212d.docx	docx	7143	La Marsa, le 14/07/2026 DÉCISION A l’attention de Mr Hajlawi Marwen , Matricule : 0080 Qualification : Délégué Médical Service d’affectation : PM Objet : Mise à Pied À la suite du questionnaire qui vous a été adressé en date du 15/06/2026 ; À la suite de votre réponse jugée par la direction peu convaincante ; À la suite de la gravité de votre comportement qui porte préjudice à la bonne marche du travail et aux éthiques de votre métier ; Vu les pouvoirs qui lui sont conférés le directeur général 	1	5	2026-07-26 23:14:57.355123	2026-07-26 23:15:00.738478	mise_a_pied	79	ANALYSE	APPROUVE	1.00000	1.00000	1.00000	{"text_extraction":{"method":"docx_parser","confidence":1.0},"classification":{"document_type":"mise_a_pied","family":"disciplinaire","confidence":1.0,"matched_keywords":["mise a pied","privative de toute remuneration","article premier","questionnaire qui vous a ete adresse","prend effet a partir"],"scores":{"contrat_cdi":{"score":0.0,"matched_weight":0,"matched_keywords":[],"family":"contrat"},"attestation_travail":{"score":0.0,"matched_weight":0,"matched_keywords":[],"family":"attestation"},"mise_en_demeure":{"score":0.0,"matched_weight":0,"matched_keywords":[],"family":"disciplinaire"},"mise_a_pied":{"score":1.0,"matched_weight":11,"matched_keywords":["mise a pied","privative de toute remuneration","article premier","questionnaire qui vous a ete adresse","prend effet a partir"],"family":"disciplinaire"},"suspension":{"score":0.1,"matched_weight":1,"matched_keywords":["questionnaire qui vous a ete adresse"],"family":"disciplinaire"},"blame":{"score":0.0,"matched_weight":0,"matched_keywords":[],"family":"disciplinaire"},"avertissement":{"score":0.0,"matched_weight":0,"matched_keywords":[],"family":"disciplinaire"},"questionnaire_disciplinaire":{"score":0.333,"matched_weight":4,"matched_keywords":["questionnaire"],"family":"disciplinaire"}}},"extracted_fields":{"fields":{"matricule":{"value":"0080","confidence":1.0,"needs_manual_input":false},"qualification":{"value":"Délégué Médical","confidence":1.0,"needs_manual_input":false},"affectation":{"value":"PM","confidence":1.0,"needs_manual_input":false},"service":{"value":"PM","confidence":1.0,"needs_manual_input":false},"cin_number":{"value":null,"confidence":0.0,"needs_manual_input":true},"nom_prenom":{"value":"Hajlawi Marwen","confidence":1.0,"needs_manual_input":false},"date_questionnaire":{"value":"15/06/2026","confidence":1.0,"needs_manual_input":false},"date_effet":{"value":"15/06/2026","confidence":1.0,"needs_manual_input":false},"duree_jours":{"value":"1","confidence":1.0,"needs_manual_input":false},"type_sanction":{"value":"mise à pied","confidence":1.0,"needs_manual_input":false}},"completeness_score":1.0,"confidence":1.0,"expected_fields":["nom_prenom","matricule","qualification","service","date_questionnaire","date_effet","duree_jours","type_sanction"],"missing_fields":[]},"matching":{"matched":true,"method":"matricule","confidence":1.0,"document_matricule":"0080","document_matricule_norm":"0080","employee_matricule":"0080","employee_name":"MARWEN HAJLAOUI"},"text_preview":"La Marsa, le 14/07/2026 DÉCISION A l’attention de Mr Hajlawi Marwen , Matricule : 0080 Qualification : Délégué Médical Service d’affectation : PM Objet : Mise à Pied À la suite du questionnaire qui vous a été adressé en date du 15/06/2026 ; À la suite de votre réponse jugée par la direction peu convaincante ; À la suite de la gravité de votre comportement qui porte préjudice à la bonne marche du travail et aux éthiques de votre métier ; Vu les pouvoirs qui lui sont conférés le directeur général ","status":"pending_validation","file_name":"Contrat_CDI02.docx"}	\N	2026-07-26 23:14:57.403949	5	2026-07-26 23:15:00.738478
9	8	1	Contrat_CDI01.docx	dossiers/8/documents/9/version_1/2e058b39-567b-4260-870e-eff652530724.docx	docx	37138	CONTRAT DE TRAVAIL A DUREE INDETERMINEE Entre les soussignés : Les Laboratoires ADWYA, Société Anonyme, représentée par sa Direction Générale, ci-après « La Société » D’une part et, Monsieur : RAMZI SAIDANI Né le : 20/01/1992 Titulaire de la CIN n° : 87654321 Demeurant : 25 Rue de Carthage, Tunis Ci-après dénommé « l’employé » ARTICLE 1er : ENGAGEMENT La Société engage Monsieur RAMZI SAIDANI en qualité de « Analyste Data ». ARTICLE 2 : DURÉE DU CONTRAT Le présent contrat est conclu pour une duré	1	5	2026-07-26 23:16:37.160591	2026-07-26 23:16:54.959838	contrat_cdi	8	ANALYSE	APPROUVE	1.00000	1.00000	1.00000	{"text_extraction":{"method":"docx_parser","confidence":1.0},"classification":{"document_type":"contrat_cdi","family":"contrat","confidence":1.0,"matched_keywords":["contrat de travail a duree indeterminee","duree indeterminee","article 1er","engagement","remuneration mensuelle brute"],"scores":{"contrat_cdi":{"score":1.0,"matched_weight":10,"matched_keywords":["contrat de travail a duree indeterminee","duree indeterminee","article 1er","engagement","remuneration mensuelle brute"],"family":"contrat"},"attestation_travail":{"score":0.0,"matched_weight":0,"matched_keywords":[],"family":"attestation"},"mise_en_demeure":{"score":0.0,"matched_weight":0,"matched_keywords":[],"family":"disciplinaire"},"mise_a_pied":{"score":0.0,"matched_weight":0,"matched_keywords":[],"family":"disciplinaire"},"suspension":{"score":0.0,"matched_weight":0,"matched_keywords":[],"family":"disciplinaire"},"blame":{"score":0.0,"matched_weight":0,"matched_keywords":[],"family":"disciplinaire"},"avertissement":{"score":0.0,"matched_weight":0,"matched_keywords":[],"family":"disciplinaire"},"questionnaire_disciplinaire":{"score":0.0,"matched_weight":0,"matched_keywords":[],"family":"disciplinaire"}}},"extracted_fields":{"fields":{"matricule":{"value":null,"confidence":0.0,"needs_manual_input":true},"qualification":{"value":null,"confidence":0.0,"needs_manual_input":true},"affectation":{"value":null,"confidence":0.0,"needs_manual_input":true},"service":{"value":null,"confidence":0.0,"needs_manual_input":true},"cin_number":{"value":"87654321","confidence":1.0,"needs_manual_input":false},"nom_prenom":{"value":"RAMZI SAIDANI","confidence":1.0,"needs_manual_input":false},"date_naissance":{"value":"20/01/1992","confidence":1.0,"needs_manual_input":false},"adresse":{"value":"25 Rue de Carthage, Tunis","confidence":1.0,"needs_manual_input":false},"poste":{"value":"Analyste Data","confidence":1.0,"needs_manual_input":false},"date_effet":{"value":"01/07/2026","confidence":1.0,"needs_manual_input":false},"periode_essai":{"value":"06","confidence":1.0,"needs_manual_input":false},"salaire_brut":{"value":"3500.000","confidence":1.0,"needs_manual_input":false},"type_contrat":{"value":"CDI","confidence":1.0,"needs_manual_input":false}},"completeness_score":1.0,"confidence":1.0,"expected_fields":["nom_prenom","cin_number","date_naissance","adresse","poste","date_effet","periode_essai","salaire_brut","type_contrat"],"missing_fields":[]},"matching":{"matched":true,"method":"fuzzy_name","confidence":1.0,"document_matricule":null,"document_matricule_norm":null,"employee_matricule":"0009","employee_name":"RAMZI SAIDANI","matched_name":"RAMZI SAIDANI"},"text_preview":"CONTRAT DE TRAVAIL A DUREE INDETERMINEE Entre les soussignés : Les Laboratoires ADWYA, Société Anonyme, représentée par sa Direction Générale, ci-après « La Société » D’une part et, Monsieur : RAMZI SAIDANI Né le : 20/01/1992 Titulaire de la CIN n° : 87654321 Demeurant : 25 Rue de Carthage, Tunis Ci-après dénommé « l’employé » ARTICLE 1er : ENGAGEMENT La Société engage Monsieur RAMZI SAIDANI en qualité de « Analyste Data ». ARTICLE 2 : DURÉE DU CONTRAT Le présent contrat est conclu pour une duré","status":"pending_validation","file_name":"Contrat_CDI01.docx"}	\N	2026-07-26 23:16:37.186141	5	2026-07-26 23:16:54.959838
10	9	3	mise en demeure02.docx	dossiers/9/documents/10/version_1/c7713086-ffe5-4f32-b922-85662804c960.docx	docx	7389	Tunis le 14/07/2026 Mr AYMEN LANDOLSI Matricule : 0010 Affectation : VENTE Adresse : 45 Avenue Habib Bourguiba, Tunis OBJET : Mise en demeure Monsieur/ Madame, Nous avons le regret de vous informer que vous êtes absent depuis le 09/07/2026 sans aucune justification. Par conséquent nous vous invitons à rejoindre votre poste de travail au plus tard le 16/07/2026, faute de quoi vous serez considéré en abandon de poste dont vous assumerez la totale responsabilité. Le Directeur des R.H Sabri Raddadi	1	5	2026-07-26 23:17:58.267771	2026-07-26 23:18:05.598596	mise_en_demeure	9	ANALYSE	APPROUVE	0.82000	1.00000	1.00000	{"text_extraction":{"method":"docx_parser","confidence":1.0},"classification":{"document_type":"mise_en_demeure","family":"disciplinaire","confidence":0.82,"matched_keywords":["mise en demeure","abandon de poste","absent depuis","sans aucune justification"],"scores":{"contrat_cdi":{"score":0.0,"matched_weight":0,"matched_keywords":[],"family":"contrat"},"attestation_travail":{"score":0.0,"matched_weight":0,"matched_keywords":[],"family":"attestation"},"mise_en_demeure":{"score":0.818,"matched_weight":9,"matched_keywords":["mise en demeure","abandon de poste","absent depuis","sans aucune justification"],"family":"disciplinaire"},"mise_a_pied":{"score":0.0,"matched_weight":0,"matched_keywords":[],"family":"disciplinaire"},"suspension":{"score":0.0,"matched_weight":0,"matched_keywords":[],"family":"disciplinaire"},"blame":{"score":0.0,"matched_weight":0,"matched_keywords":[],"family":"disciplinaire"},"avertissement":{"score":0.0,"matched_weight":0,"matched_keywords":[],"family":"disciplinaire"},"questionnaire_disciplinaire":{"score":0.0,"matched_weight":0,"matched_keywords":[],"family":"disciplinaire"}}},"extracted_fields":{"fields":{"matricule":{"value":"0010","confidence":1.0,"needs_manual_input":false},"qualification":{"value":null,"confidence":0.0,"needs_manual_input":true},"affectation":{"value":"VENTE","confidence":1.0,"needs_manual_input":false},"service":{"value":null,"confidence":0.0,"needs_manual_input":true},"cin_number":{"value":null,"confidence":0.0,"needs_manual_input":true},"nom_prenom":{"value":"AYMEN LANDOLSI","confidence":1.0,"needs_manual_input":false},"adresse":{"value":"45 Avenue Habib Bourguiba, Tunis","confidence":1.0,"needs_manual_input":false},"date_absence":{"value":"09/07/2026","confidence":1.0,"needs_manual_input":false},"date_limite_reprise":{"value":"16/07/2026","confidence":1.0,"needs_manual_input":false},"motif":{"value":"absence sans justification","confidence":0.8,"needs_manual_input":false}},"completeness_score":1.0,"confidence":1.0,"expected_fields":["nom_prenom","matricule","affectation","adresse","date_absence","date_limite_reprise","motif"],"missing_fields":[]},"matching":{"matched":true,"method":"matricule","confidence":1.0,"document_matricule":"0010","document_matricule_norm":"0010","employee_matricule":"0010","employee_name":"AYMEN LANDOLSI"},"text_preview":"Tunis le 14/07/2026 Mr AYMEN LANDOLSI Matricule : 0010 Affectation : VENTE Adresse : 45 Avenue Habib Bourguiba, Tunis OBJET : Mise en demeure Monsieur/ Madame, Nous avons le regret de vous informer que vous êtes absent depuis le 09/07/2026 sans aucune justification. Par conséquent nous vous invitons à rejoindre votre poste de travail au plus tard le 16/07/2026, faute de quoi vous serez considéré en abandon de poste dont vous assumerez la totale responsabilité. Le Directeur des R.H Sabri Raddadi","status":"pending_validation","file_name":"mise en demeure02.docx"}	\N	2026-07-26 23:17:58.284099	5	2026-07-26 23:18:05.598596
11	757	5	blame01.docx	dossiers/757/documents/11/version_1/167bd558-4e32-436e-b944-6d418779580f.docx	docx	7377	Réf : AT. /RH /réf : 01 La Marsa, le ATTESTATION DE TRAVAIL Je soussigné MOHAMED SABRI RADDADI , Directeur des Ressources Humaines de la société « ADWYA » atteste par la présente que ABIDI ANWER, détenteur de la carte d’identité nationale N°12345699, fait partie du personnel titulaire de la société en qualité de Agent de sécurité et ce depuis le 01/03/2026 à ce jour. La présente attestation est délivrée à l’intéressé (e), sur sa demande, pour servir et valoir ce que de droit. Le Directeur des Re	1	5	2026-07-28 10:24:47.94881	2026-07-28 10:24:52.557377	attestation_travail	757	ANALYSE	APPROUVE	1.00000	1.00000	1.00000	{"text_extraction":{"method":"docx_parser","confidence":1.0},"classification":{"document_type":"attestation_travail","family":"attestation","confidence":1.0,"matched_keywords":["attestation de travail","fait partie du personnel","carte d'identite nationale","pour servir et valoir ce que de droit"],"scores":{"contrat_cdi":{"score":0.0,"matched_weight":0,"matched_keywords":[],"family":"contrat"},"attestation_travail":{"score":1.0,"matched_weight":9,"matched_keywords":["attestation de travail","fait partie du personnel","carte d'identite nationale","pour servir et valoir ce que de droit"],"family":"attestation"},"mise_en_demeure":{"score":0.0,"matched_weight":0,"matched_keywords":[],"family":"disciplinaire"},"mise_a_pied":{"score":0.0,"matched_weight":0,"matched_keywords":[],"family":"disciplinaire"},"suspension":{"score":0.0,"matched_weight":0,"matched_keywords":[],"family":"disciplinaire"},"blame":{"score":0.0,"matched_weight":0,"matched_keywords":[],"family":"disciplinaire"},"avertissement":{"score":0.0,"matched_weight":0,"matched_keywords":[],"family":"disciplinaire"},"questionnaire_disciplinaire":{"score":0.0,"matched_weight":0,"matched_keywords":[],"family":"disciplinaire"}}},"extracted_fields":{"fields":{"matricule":{"value":null,"confidence":0.0,"needs_manual_input":true},"qualification":{"value":null,"confidence":0.0,"needs_manual_input":true},"affectation":{"value":null,"confidence":0.0,"needs_manual_input":true},"service":{"value":null,"confidence":0.0,"needs_manual_input":true},"cin_number":{"value":"12345699","confidence":1.0,"needs_manual_input":false},"nom_prenom":{"value":"ABIDI ANWER","confidence":1.0,"needs_manual_input":false},"fonction":{"value":"Agent de sécurité","confidence":1.0,"needs_manual_input":false},"date_recrutement":{"value":"01/03/2026","confidence":1.0,"needs_manual_input":false}},"completeness_score":1.0,"confidence":1.0,"expected_fields":["nom_prenom","cin_number","fonction","date_recrutement"],"missing_fields":[]},"matching":{"matched":true,"method":"fuzzy_name","confidence":1.0,"document_matricule":null,"document_matricule_norm":null,"employee_matricule":"0005","employee_name":"ANWER ABIDI","matched_name":"ANWER ABIDI"},"text_preview":"Réf : AT. /RH /réf : 01 La Marsa, le ATTESTATION DE TRAVAIL Je soussigné MOHAMED SABRI RADDADI , Directeur des Ressources Humaines de la société « ADWYA » atteste par la présente que ABIDI ANWER, détenteur de la carte d’identité nationale N°12345699, fait partie du personnel titulaire de la société en qualité de Agent de sécurité et ce depuis le 01/03/2026 à ce jour. La présente attestation est délivrée à l’intéressé (e), sur sa demande, pour servir et valoir ce que de droit. Le Directeur des Re","status":"pending_validation","file_name":"blame01.docx"}	\N	2026-07-28 10:24:48.048567	5	2026-07-28 10:24:52.557377
\.


--
-- Data for Name: dossiers; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.dossiers (id, matricule, nom_employe, prenom_employe, departement, poste, date_embauche, statut, date_creation) FROM stdin;
1	0198	SFAXI	ONS	VENTE	VISITEUR MEDICAL	2026-04-07	ACTIF	2026-07-26 22:32:01.61528
2	0090	LAKHAL	NABIL	PM	Délégué Médical	2024-12-23	ACTIF	2026-07-26 22:32:01.61528
3	0590	BEN MAHMOUD CHEKIB		IT	Agent d'entretien	2024-02-01	ACTIF	2026-07-26 22:32:01.61528
4	0596	MAAYOUFI RAAFA		IT	Chargée Magasin PF	2024-02-22	ACTIF	2026-07-26 22:32:01.61528
5	0606	CHEBBI ALYA		IT	Agent de Saisie	2024-05-20	ACTIF	2026-07-26 22:32:01.61528
6	0007	ADEL	BEN REJEB	VENTE	Chargé administration des ventes	2026-01-23	ACTIF	2026-07-26 22:32:01.61528
7	0008	GARA	HANEN	VENTE	Agent de conditionnement	2024-01-01	ACTIF	2026-07-26 22:32:01.61528
8	0009	SAIDANI	RAMZI	VENTE	conducteur machine	2026-03-09	ACTIF	2026-07-26 22:32:01.61528
9	0010	LANDOLSI	AYMEN	VENTE	Technicien de laboratoire	2026-03-06	ACTIF	2026-07-26 22:32:01.61528
10	0011	FEZAI	HAMDI	VENTE	Agent de fabrication	2026-03-10	ACTIF	2026-07-26 22:32:01.61528
11	0012	HAJRI	INSAF	VENTE	Technicienne de laboratoire	2026-03-12	ACTIF	2026-07-26 22:32:01.61528
12	0013	SELMI	KHAIRI	VENTE	Conducteur machine	2026-03-23	ACTIF	2026-07-26 22:32:01.61528
13	0014	KHATERCHI	RAMZI	VENTE	Agent de sécurité	2026-03-24	ACTIF	2026-07-26 22:32:01.61528
14	0015	KHOUILDI	RAYEN	VENTE	Technicien de laboratoire	2026-03-30	ACTIF	2026-07-26 22:32:01.61528
15	0016	HAMROUNI	MARWA	VENTE	Technicienne de laboratoire	2026-03-31	ACTIF	2026-07-26 22:32:01.61528
16	0017	MOUELHI	YASSINE	VENTE	Responsable AQ Système	2026-04-01	ACTIF	2026-07-26 22:32:01.61528
17	0018	ARFAOUI	RANIM	VENTE	agent de conditionnement	2026-04-06	ACTIF	2026-07-26 22:32:01.61528
18	0019	BEN	MALEK  KHAWLA	VENTE	Chargée RH	2026-04-13	ACTIF	2026-07-26 22:32:01.61528
19	0020	HARIZ	YASMINE	VENTE	Pharmacienne responsable Qualité Fournisseurs	2026-04-20	ACTIF	2026-07-26 22:32:01.61528
20	0021	KHAMMASSI	MOEZ	VENTE	Chargé parc Auto	2022-05-22	ACTIF	2026-07-26 22:32:01.61528
21	0022	BEN	OTHMEN  SLIM	VENTE	Responsable Maintenance Process	2026-05-11	ACTIF	2026-07-26 22:32:01.61528
22	0023	BELHADJ	FATMA	VENTE	Pharmacienne chargée MP/AC	2026-05-12	ACTIF	2026-07-26 22:32:01.61528
23	0024	JABBARI	AHMED	VENTE	Chargé de projet R & D	2026-04-01	ACTIF	2026-07-26 22:32:01.61528
24	0025	KHAMMESSI	MED ACHREF	VENTE	Responsable TG & TN	2026-05-18	ACTIF	2026-07-26 22:32:01.61528
25	0026	AROUBI	SAMER	VENTE	Chargé gestion du temps de travail	2026-05-22	ACTIF	2026-07-26 22:32:01.61528
26	0027	HASSINE	MAHA	VENTE	VISITEUR MEDICAL	2026-05-04	ACTIF	2026-07-26 22:32:01.61528
27	0028	TURKI	TAREK	PM	directeur de la promotion médicale	2024-12-23	ACTIF	2026-07-26 22:32:01.61528
28	0029	HARRATH	TAOUIFIK	PM	Responsable de la Formation Médicale	2024-12-23	ACTIF	2026-07-26 22:32:01.61528
29	0030	AFFES	CHANEZ	PM	Chef de produits	2024-12-23	ACTIF	2026-07-26 22:32:01.61528
30	0031	BEN SALAH	AHMED AMINE	PM	Délégué Médical	2024-12-23	ACTIF	2026-07-26 22:32:01.61528
31	0032	LAKHOUA	ALI	PM	Délégué Médical	2024-12-23	ACTIF	2026-07-26 22:32:01.61528
32	0033	BEN GUIRAT	ASMA	PM	délégué médical	2024-12-23	ACTIF	2026-07-26 22:32:01.61528
33	0034	TRAB	DHAFER	PM	délégué médical	2024-12-23	ACTIF	2026-07-26 22:32:01.61528
34	0035	GUIZANI	DORRA	PM	Délégué Médical	2024-12-23	ACTIF	2026-07-26 22:32:01.61528
35	0036	SELLAMI	FARAH	PM	délégué médical	2024-12-23	INACTIF	2026-07-26 22:32:01.61528
36	0037	BELAID	IMEN	PM	Délégué Médical	2024-12-23	ACTIF	2026-07-26 22:32:01.61528
37	0038	OUERTATANI	IMEN	PM	Délégué Médical	2024-12-23	ACTIF	2026-07-26 22:32:01.61528
38	0039	JELIDI	KHALED	PM	Délégué Médical	2024-12-23	ACTIF	2026-07-26 22:32:01.61528
39	0040	BEN JMEAA	KHAOULA	PM	Délégué Médical	2024-12-23	ACTIF	2026-07-26 22:32:01.61528
40	0041	YEDEAS	MARIEM	PM	délégué médical	2024-12-23	ACTIF	2026-07-26 22:32:01.61528
41	0042	BEN HMIDA	MARWA	PM	délégué médical	2024-12-23	ACTIF	2026-07-26 22:32:01.61528
42	0043	BEN JABEUR	MARWA	PM	Délégué Médical	2024-12-23	ACTIF	2026-07-26 22:32:01.61528
43	0044	BOUGUERRA	NADA	PM	délégué médical	2024-12-23	INACTIF	2026-07-26 22:32:01.61528
44	0045	SOUKNI	NAHED	PM	Délégué Médical	2024-12-23	ACTIF	2026-07-26 22:32:01.61528
45	0046	ELKTARI	NISSAF	PM	Délégué Médical	2024-12-23	ACTIF	2026-07-26 22:32:01.61528
46	0047	BACHA	ROUA	PM	Délégué Médical	2024-12-23	ACTIF	2026-07-26 22:32:01.61528
47	0048	BESSEKER	TAKWA	PM	Délégué Médical	2024-12-23	ACTIF	2026-07-26 22:32:01.61528
48	0049	LAHIANI	TARAK	PM	Directeur Business Unit	2024-12-23	ACTIF	2026-07-26 22:32:01.61528
49	0050	ABBASSI	INES	PM	Superviseur	2024-12-23	ACTIF	2026-07-26 22:32:01.61528
50	0051	YAHYAOUI	MANEL	PM	Superviseur	2024-12-23	ACTIF	2026-07-26 22:32:01.61528
51	0052	DEROUICHE	NADRA	PM	Chef de produits	2024-12-23	ACTIF	2026-07-26 22:32:01.61528
52	0053	GUETARI	AMIR	PM	Délégué Médical	2024-12-23	ACTIF	2026-07-26 22:32:01.61528
53	0054	RHOUMA	AZZOUZI	PM	Délégué Médical	2024-12-23	ACTIF	2026-07-26 22:32:01.61528
54	0055	MANSOURI	AYMEN	PM	Délégué Médical	2024-12-23	ACTIF	2026-07-26 22:32:01.61528
55	0056	EL EUCH	HOUSSEM	PM	Délégué Médical	2024-12-23	ACTIF	2026-07-26 22:32:01.61528
56	0057	HLAL	GHAZI	PM	Délégué Médical	2024-12-23	ACTIF	2026-07-26 22:32:01.61528
57	0058	HAMMAMI	MAJDI	PM	Délégué Médical	2024-12-23	ACTIF	2026-07-26 22:32:01.61528
58	0059	NEILI	HEND	PM	Délégué Médical	2024-12-23	ACTIF	2026-07-26 22:32:01.61528
59	0060	GARGOURI	MED ALI	PM	Délégué Médical	2024-12-23	ACTIF	2026-07-26 22:32:01.61528
60	0061	AYARI	INES	PM	délégué médical	2024-12-23	ACTIF	2026-07-26 22:32:01.61528
61	0062	TRIKI	MAHRANE	PM	Délégué Médical	2024-12-23	ACTIF	2026-07-26 22:32:01.61528
62	0063	KECHRID	ASMA	PM	délégué médical	2024-12-23	ACTIF	2026-07-26 22:32:01.61528
63	0064	EL OUED	HAIFA	PM	Délégué Médical	2024-12-23	ACTIF	2026-07-26 22:32:01.61528
64	0065	AYACHI	MOHAMED OTHMEN	PM	Délégué Médical	2024-12-23	ACTIF	2026-07-26 22:32:01.61528
65	0066	HJIRI	MOHAMED SALAH	PM	délégué médical	2024-12-23	ACTIF	2026-07-26 22:32:01.61528
66	0067	KREIDI	MONIA	PM	Délégué Médical	2024-12-23	ACTIF	2026-07-26 22:32:01.61528
67	0068	JAIDI	NOUHA	PM	Délégué Médical	2024-12-23	ACTIF	2026-07-26 22:32:01.61528
68	0069	JEGHAM	SABRINE	PM	délégué médical	2024-12-23	ACTIF	2026-07-26 22:32:01.61528
69	0070	DENGUEZLI	SKANDER	PM	Superviseur	2024-12-23	ACTIF	2026-07-26 22:32:01.61528
70	0071	GHORBEL	WAFI	PM	Superviseur	2024-12-23	ACTIF	2026-07-26 22:32:01.61528
71	0072	BOUSBAIE	ISLEM	PM	Chef de produits	2024-12-23	ACTIF	2026-07-26 22:32:01.61528
72	0073	BEN AMMAR	MERIEM	PM	Délégué Médical (DM)	2024-12-23	ACTIF	2026-07-26 22:32:01.61528
73	0074	ABBASSI	MARIEM	PM	Délégué Médical	2024-12-23	ACTIF	2026-07-26 22:32:01.61528
74	0075	AMAL ABDELJLIL	AMAL ABDELJLIL	PM	Délégué Médical	2024-12-23	ACTIF	2026-07-26 22:32:01.61528
75	0076	KORBI	AMAL	PM	délégué médical	2024-12-23	ACTIF	2026-07-26 22:32:01.61528
76	0077	HIZEM	AMENI	PM	Délégué Médical	2024-12-23	ACTIF	2026-07-26 22:32:01.61528
77	0078	MTIR	CHAIMA	PM	Délégué Médical	2024-12-23	ACTIF	2026-07-26 22:32:01.61528
78	0079	BEN SAAD	MARIEM	PM	Délégué Médical	2024-12-23	ACTIF	2026-07-26 22:32:01.61528
79	0080	HAJLAOUI	MARWEN	PM	Délégué Médical	2024-12-23	ACTIF	2026-07-26 22:32:01.61528
80	0081	OUESLATI	FERDAOUS	PM	Délégué Médical	2024-12-23	ACTIF	2026-07-26 22:32:01.61528
81	0082	DRIDI	ALI	PM	Délégué Médical	2024-12-23	ACTIF	2026-07-26 22:32:01.61528
82	0083	JENDOUBI	HAFEDH	PM	Délégué Médical	2024-12-23	ACTIF	2026-07-26 22:32:01.61528
83	0084	SOLTANI	HAIFA	PM	Délégué Médical	2024-12-23	ACTIF	2026-07-26 22:32:01.61528
84	0085	AMMAR	CYRINE	PM	Délégué Médical	2024-12-23	ACTIF	2026-07-26 22:32:01.61528
85	0086	NABLI	LAMIA	PM	Délégué Médical	2024-12-23	ACTIF	2026-07-26 22:32:01.61528
86	0087	JLIDI	GHADA	PM	délégué médical	2024-12-23	ACTIF	2026-07-26 22:32:01.61528
87	0088	JAMMOUSSI	NADA	PM	délégué médical	2024-12-23	ACTIF	2026-07-26 22:32:01.61528
88	0089	KETATA	NOUR	PM	Délégué Médical	2024-12-23	ACTIF	2026-07-26 22:32:01.61528
89	0091	HOUIDI	SAWSSEN	PM	Délégué Médical	2024-12-23	ACTIF	2026-07-26 22:32:01.61528
90	0092	AYED	DHEKRA	PM	Délégué Médical	2024-12-23	ACTIF	2026-07-26 22:32:01.61528
91	0093	KHIARI	INES	PM	délégué médical	2024-12-23	INACTIF	2026-07-26 22:32:01.61528
92	0094	RAJA BEN ELBAHRI	RAJA BEN ELBAHRI	PM	Délégué Médical	2024-12-23	ACTIF	2026-07-26 22:32:01.61528
93	0095	HANZOUTI	RANIA	PM	Délégué Médical	2024-12-23	ACTIF	2026-07-26 22:32:01.61528
94	0096	KORTOBI	RYM	PM	Délégué Médical	2024-12-23	ACTIF	2026-07-26 22:32:01.61528
95	0097	BOURAOUI	SAFA	PM	Délégué Médical	2024-12-23	ACTIF	2026-07-26 22:32:01.61528
96	0098	DAHMANI	NAWEL	PM	Délégué Médical	2024-12-23	ACTIF	2026-07-26 22:32:01.61528
97	0099	KHEDIM	SENDA	PM	délégué médical	2024-12-23	ACTIF	2026-07-26 22:32:01.61528
98	0100	MECHRI	SYRINE	PM	Délégué Médical	2024-12-23	ACTIF	2026-07-26 22:32:01.61528
99	0101	YOSRA HADJ HAMMOUDA	YOSRA HADJ HAMMOUDA	PM	Délégué Médical	2024-12-23	ACTIF	2026-07-26 22:32:01.61528
100	0102	BEN GUEBILA	ZOHRA	PM	Délégué Médical	2024-12-23	ACTIF	2026-07-26 22:32:01.61528
101	0103	HAMMOUDA	OLFA	PM	Superviseur	2024-12-23	ACTIF	2026-07-26 22:32:01.61528
102	0104	TAGHOUTI	CHIRAZ	PM	Superviseur	2024-12-23	ACTIF	2026-07-26 22:32:01.61528
103	0105	HERMASSI	AICHA	VENTE	VISITEUR PHARMACEUTIQUE	2024-12-23	ACTIF	2026-07-26 22:32:01.61528
104	0106	BARBANA	AKRAM	PM	Visiteur pharmaceutique	2024-12-23	ACTIF	2026-07-26 22:32:01.61528
105	0107	BEN MBAREK	FAWZIA	PM	Visiteur pharmaceutique	2024-12-23	ACTIF	2026-07-26 22:32:01.61528
106	0108	ABIDA	MOHAMED	PM	Visiteur pharmaceutique	2024-12-23	ACTIF	2026-07-26 22:32:01.61528
107	0109	KOCHBATI	NAWEL	PM	Visiteur pharmaceutique	2024-12-23	ACTIF	2026-07-26 22:32:01.61528
108	0110	KOCHBATI	YOSRA	PM	VISITEUR PHARMACEUTIQUE	2024-12-23	ACTIF	2026-07-26 22:32:01.61528
109	0111	ARFAOUI	IMEN	\N	VISITEUR MEDICAL	\N	ACTIF	2026-07-26 22:32:01.61528
110	0112	Saadallah	Samia	VENTE	VISITEUR MEDICAL	2026-03-01	ACTIF	2026-07-26 22:32:01.61528
111	0113	Ben Msaddak	Meriem	Développement & Enregistrement	assistante développement analytique	2025-12-01	ACTIF	2026-07-26 22:32:01.61528
112	0114	HJIRI	Salah	VENTE	Délégué Médical (DM)	2026-04-01	ACTIF	2026-07-26 22:32:01.61528
113	0115	HICHRI	Sarra	Comptabilité & Finance	Responsable Financier	2019-02-18	ACTIF	2026-07-26 22:32:01.61528
114	0116	ALLANI	SOUHAIEL	--	Admin	2024-01-01	ACTIF	2026-07-26 22:32:01.61528
115	0117	BEN JOUDA	AZZA	--	Caissière	2016-10-03	ACTIF	2026-07-26 22:32:01.61528
116	0118	MAAROUFI	YOSRA	CQ	Technicien de Laboratoire	2023-05-15	ACTIF	2026-07-26 22:32:01.61528
117	0119	DEBBICHI	IMEN	Développement	Technicienne de Laboratoire	2023-06-12	ACTIF	2026-07-26 22:32:01.61528
118	0120	SAIDI	NEDIA	CQ	Chargée stabilité	2023-06-12	ACTIF	2026-07-26 22:32:01.61528
119	0121	SOULI	SALOUA	AQ & HSE	Chargée Hygiène	2023-06-12	ACTIF	2026-07-26 22:32:01.61528
120	0122	BOUGHANMI	RIM	Conditionnement Alpha	Agent de Conditionnement	2023-07-17	ACTIF	2026-07-26 22:32:01.61528
121	0123	GHANMI	IKRAM	RH	Responsable RH Rémunération	2023-07-17	ACTIF	2026-07-26 22:32:01.61528
122	0124	BEN REJEB	ADEL	Commercial	Assistant commercial	2023-08-07	ACTIF	2026-07-26 22:32:01.61528
123	0125	CHBICHIB	ACHREF	Prod Bêta	Responsable production	2023-08-25	ACTIF	2026-07-26 22:32:01.61528
124	0126	GADHGADHI	LATIFA	AQ & HSE	Agent d'environnement	2023-09-01	ACTIF	2026-07-26 22:32:01.61528
125	0127	ZANATI	ZINA	AQ & HSE	Agent d'environnement	2023-09-01	ACTIF	2026-07-26 22:32:01.61528
126	0128	HANNOUNA	MOUNIR	IT	Responsable Parc & Support iT	2023-03-27	ACTIF	2026-07-26 22:32:01.61528
127	0129	MANNAI	HANEN	AQ & HSE	Agent d'environnement	2023-09-01	ACTIF	2026-07-26 22:32:01.61528
128	0130	SALLOUHI	SIHEM	AQ & HSE	Agent d'environnement	2023-09-01	ACTIF	2026-07-26 22:32:01.61528
129	0131	GADHGADHI	MOUNIR	Logistique Ind	Aide Magasinier	2023-09-04	ACTIF	2026-07-26 22:32:01.61528
130	0132	BELGHITH	KMAR	Prod Bêta	Pharmacien Production	2023-09-11	ACTIF	2026-07-26 22:32:01.61528
131	0133	MEJDI	ANIS	Prod Alpha	Agent de Conditionnement	2023-09-13	ACTIF	2026-07-26 22:32:01.61528
132	0134	MASTOURI	KAIES	Maintenance	Technicien Utilités ALPHA/GAMM	2023-09-15	ACTIF	2026-07-26 22:32:01.61528
133	0135	KHEMAKHEM	EMNA	Achats	Chef de département Achats	2023-09-25	ACTIF	2026-07-26 22:32:01.61528
134	0136	ZOUAOUI	HAZEM	--	Chef de Département Technique	2023-10-01	ACTIF	2026-07-26 22:32:01.61528
135	0137	ABBES	MOHAMED AMIN	Développement	Technicien de Labo	2023-10-23	ACTIF	2026-07-26 22:32:01.61528
136	0138	MENJLI	RANIA	Développement	Technicienne de Labo	2023-10-23	ACTIF	2026-07-26 22:32:01.61528
137	0139	KARAOUI	AFEF	Comptabilité	Cheffe Département Finance et Comptabilité	2022-06-06	ACTIF	2026-07-26 22:32:01.61528
138	0140	AYARI	JALEL	Prod Bêta	Agent de Conditionnement	2023-10-23	ACTIF	2026-07-26 22:32:01.61528
139	0141	EL BEKRI	MOHAMED	Fabrication alpha	Agent de fabrication ALPHA	2023-10-23	ACTIF	2026-07-26 22:32:01.61528
140	0142	GHAZOUANI	AROUA	CQ	Technicienne de Labo	2023-11-06	ACTIF	2026-07-26 22:32:01.61528
141	0143	ZENAIDI	AHLEM	CQ	Technicien Controle Volant	2023-11-06	ACTIF	2026-07-26 22:32:01.61528
142	0144	FEZAI	SIHEM	CQ	Technicienne de labo	2023-11-13	ACTIF	2026-07-26 22:32:01.61528
143	0145	FERCHICHI	SALMEN	Fabrication alpha	Agent de conditionnement	2023-11-13	ACTIF	2026-07-26 22:32:01.61528
144	0146	ACHOURI	INTISSAR	CQ	Technicienne de labo	2023-11-14	ACTIF	2026-07-26 22:32:01.61528
145	0147	ZAHRA	YOSRI	CQ	Admin	2023-11-30	ACTIF	2026-07-26 22:32:01.61528
146	0148	SOUA	CHIRAZ	CQ	Technicienne de labo	2023-12-01	ACTIF	2026-07-26 22:32:01.61528
147	0149	BEN HAMIDA	HANEN	Prod Bêta	Agent de Conditionnement	2023-12-04	ACTIF	2026-07-26 22:32:01.61528
148	0150	SOULI	MAHER	IT	Technicien	2023-01-04	ACTIF	2026-07-26 22:32:01.61528
149	0151	TBORSKI	HAITHEM	CG	Controleur de Gestion	2023-12-18	ACTIF	2026-07-26 22:32:01.61528
150	0152	TEZI	AMENI	Aff Règlementaires	Pharmacien CQ chargé des MP/AC	2023-04-05	ACTIF	2026-07-26 22:32:01.61528
151	0153	KAROUI	RAED	Prod Bêta	Agent de Conditionnement	2023-05-08	ACTIF	2026-07-26 22:32:01.61528
152	0154	TRABELSI	ARBIA	CQ	Technicien en Microbiologie	2023-05-10	ACTIF	2026-07-26 22:32:01.61528
153	0155	FERJANI	AHLEM	CQ	Technicien de Laboratoire	2023-05-10	ACTIF	2026-07-26 22:32:01.61528
154	0156	KHAMASSI	AMENI	CQ	Technicien de Laboratoire	2023-05-11	ACTIF	2026-07-26 22:32:01.61528
155	0157	HAMMAMI	TAREK EXPORT	--	Admin	2025-09-23	ACTIF	2026-07-26 22:32:01.61528
156	0158	OUESLATI	INES	VENTE	First Line Manager (FLM)	2026-06-01	ACTIF	2026-07-26 22:32:01.61528
157	0159	JARDAK	ZIED	Développement	DIRECTEUR DEVELOPPEMENT	2024-01-01	ACTIF	2026-07-26 22:32:01.61528
158	0160	WADDAY	ALI	--	Admin	2025-07-01	ACTIF	2026-07-26 22:32:01.61528
159	0161	SAYEM	RYM	VENTE	Délégué Médical (DM)	2026-05-14	ACTIF	2026-07-26 22:32:01.61528
160	0162	Ziadi	Helmi	COM	Directeur	2025-07-11	ACTIF	2026-07-26 22:32:01.61528
161	0163	MOALLA	SANA	PM	VISITEUR MEDICAL	2024-12-26	ACTIF	2026-07-26 22:32:01.61528
162	0164	DAMERGI	ABDELKADER	--	Responsable Planification	2025-07-17	ACTIF	2026-07-26 22:32:01.61528
163	0165	HECHMI	HAMDI	LOG	Magasinier	2025-10-22	ACTIF	2026-07-26 22:32:01.61528
164	0166	ALOUINI	Ghada	VENTE	VISITEUR MEDICAL	2025-08-18	ACTIF	2026-07-26 22:32:01.61528
165	0167	DRIDI	ZIED	--	agent de fabrication	2025-06-23	ACTIF	2026-07-26 22:32:01.61528
166	0168	Ben Rzigue	Cyrine	PM	Délégué Médical (DM)	2025-12-01	ACTIF	2026-07-26 22:32:01.61528
167	0169	Test	RT	--	Admin	2025-07-01	ACTIF	2026-07-26 22:32:01.61528
168	0170	KHEMIS	KHOULOUD	VENTE	Délégué Médical (DM)	2025-06-02	ACTIF	2026-07-26 22:32:01.61528
169	0171	BOUGHANMI	HANA	--	Admin	2025-09-23	ACTIF	2026-07-26 22:32:01.61528
170	0172	HEZZI	NAHED	--	Conducteur machine	2025-01-10	ACTIF	2026-07-26 22:32:01.61528
171	0173	Jebri	Nadine	Développement & Enregistrement	Assistante Développement Analytique	2025-12-01	ACTIF	2026-07-26 22:32:01.61528
172	0174	GHARBI	Molka	AQ	Pharmacovigilance Specialist and QPPV for Les laboratoires ADWYA	2025-11-24	ACTIF	2026-07-26 22:32:01.61528
173	0175	Saihi	Ameni	PM	Délégué Médical (DM)	2025-01-01	ACTIF	2026-07-26 22:32:01.61528
174	0176	Ben abbes	Hatem	PM	DELEGUE	2025-01-01	ACTIF	2026-07-26 22:32:01.61528
175	0177	Makhlouf	Ahed	VENTE	Délégué Médical (DM)	2026-05-11	ACTIF	2026-07-26 22:32:01.61528
176	0178	MEDDEB	IMEN	VENTE	Délégué Médical (DM)	2026-06-01	ACTIF	2026-07-26 22:32:01.61528
177	0179	Moujahed	Ahmed	PROD	Directeur	2023-11-07	ACTIF	2026-07-26 22:32:01.61528
178	0180	Triki	Farah	PM	Délégué Médical (DM)	2025-05-01	ACTIF	2026-07-26 22:32:01.61528
179	0181	JANDOUBI	HAMZA	--	Admin	2025-09-23	ACTIF	2026-07-26 22:32:01.61528
180	0182	Benismail	Ameni	IT	Cheffe département SI	2026-06-01	ACTIF	2026-07-26 22:32:01.61528
181	0183	KOBBI	KHOULOUD	VENTE	Délégué Médical (DM)	2026-05-04	ACTIF	2026-07-26 22:32:01.61528
182	0184	Triki	Mohamed Amine	VENTE	VM	2026-05-18	ACTIF	2026-07-26 22:32:01.61528
183	0185	AYEDI	EMNA	PROMOTION MEDICALE	DELEGUE MEDICAL	2025-12-26	ACTIF	2026-07-26 22:32:01.61528
184	0186	Jaziri	Aymen	IT	Chargé support IT	2026-02-09	ACTIF	2026-07-26 22:32:01.61528
185	0188	X	FOOD	IT	Admin	2024-01-12	ACTIF	2026-07-26 22:32:01.61528
186	0189	Trabelsi	Nour	VENTE	DELEGUE MEDICAL	2025-09-01	ACTIF	2026-07-26 22:32:01.61528
187	0190	GUEZMIR	MOHAMED RIDHA	VENTE	Graphic & Packaging Designer	2024-06-24	ACTIF	2026-07-26 22:32:01.61528
188	0191	Ben Saida	Myriam	VENTE	Délégué Médical (DM)	2026-04-01	ACTIF	2026-07-26 22:32:01.61528
189	0192	El Ghoul	Skander	VENTE	Sales and Marketing Manager	2026-01-01	ACTIF	2026-07-26 22:32:01.61528
190	0193	BOUZOUITA	CHIRAZ	VENTE	DELEGUE	2025-06-09	ACTIF	2026-07-26 22:32:01.61528
191	0194	SALLEM	OLFA	VENTE	Délégué Médical (DM)	2026-02-02	ACTIF	2026-07-26 22:32:01.61528
192	0195	RANNA	Chaïma	VENTE	VISITEUR MEDICAL	2025-07-28	ACTIF	2026-07-26 22:32:01.61528
193	0196	KEFI	SIWAR	PROMOTION MEDICALE	DELEGUE MEDICAL	2025-12-26	ACTIF	2026-07-26 22:32:01.61528
194	0197	Khouildi	Nouha	--	Admin	2024-01-08	ACTIF	2026-07-26 22:32:01.61528
195	0199	GHARBI	ARBI	IT	Admin	2023-01-13	ACTIF	2026-07-26 22:32:01.61528
196	0200	ZAMBAA	SALMA	--	Financier	2024-02-05	ACTIF	2026-07-26 22:32:01.61528
197	0201	BelArbi	Wael	ACHAT	Admin	2024-07-22	ACTIF	2026-07-26 22:32:01.61528
198	0202	kacem	Cyrine	VENTE	Délégué Médical (DM)	2026-06-01	ACTIF	2026-07-26 22:32:01.61528
199	0203	KHOUDHAI	HOUSSEM	RH	Chargé de la gestion de l’administration du personnel	2025-06-16	ACTIF	2026-07-26 22:32:01.61528
200	0204	EL MIR	Nour	Assurances Qualité	Respons Format° & réclamat°	2025-04-18	ACTIF	2026-07-26 22:32:01.61528
201	0205	BEN SOLTAN	NESRIA	--	Admin	2025-09-23	ACTIF	2026-07-26 22:32:01.61528
202	0206	CHERIF	MEHDI	--	VM	2024-12-24	ACTIF	2026-07-26 22:32:01.61528
203	0207	Wiwi	Best food	--	Admin	2024-09-17	ACTIF	2026-07-26 22:32:01.61528
204	0208	ZOGHLAMI	LILIA	PM	Délégué Médical (DM)	2026-01-29	ACTIF	2026-07-26 22:32:01.61528
205	0209	SAKKA	TAREK	--	Directeur	2023-01-13	ACTIF	2026-07-26 22:32:01.61528
206	0210	GHRISSI	Asma	VENTE	Pharmacienne chargée réclamations clients	2026-05-01	ACTIF	2026-07-26 22:32:01.61528
207	0211	BEN ABDELATIF	ARIJ	VENTE	Délégué Médical (DM)	2026-03-23	ACTIF	2026-07-26 22:32:01.61528
208	0212	Hassayri	Khouloud	IT	Admin	2024-12-06	ACTIF	2026-07-26 22:32:01.61528
209	0213	ALOUI	CHAIMA	PM	DELEGUE MEDICAL	2025-02-05	ACTIF	2026-07-26 22:32:01.61528
210	0214	FTOUH	SOFIANE	--	Admin	2025-09-23	ACTIF	2026-07-26 22:32:01.61528
211	0215	Hamrouni	Mehdi	VENTE	DELEGUE MEDICAL	2025-06-30	ACTIF	2026-07-26 22:32:01.61528
212	0216	SELMI	MANEL	Production	Agent de conditionnement	2025-02-04	ACTIF	2026-07-26 22:32:01.61528
213	0217	SAYARI	HAMZA	Maintenance	Technicien Fluides	2025-09-01	ACTIF	2026-07-26 22:32:01.61528
214	0218	MHAMDI	MOHAMED	Maintenance	Technicien Fluide	2025-09-02	ACTIF	2026-07-26 22:32:01.61528
215	0219	BEN FARHAT	SLIM	AQ	Chargé validation des procédées	2025-09-30	ACTIF	2026-07-26 22:32:01.61528
216	0220	CHEBBI	JASSEM	Maintenance	Technicien fluides	2025-10-02	ACTIF	2026-07-26 22:32:01.61528
217	0221	SOUII	HANEN	Production	Agent de conditionnement	2025-10-09	ACTIF	2026-07-26 22:32:01.61528
218	0222	OUNISSI	MOHAMED AZIZ	Production	Agent de conditionnement	2025-10-09	ACTIF	2026-07-26 22:32:01.61528
219	0223	MAHDI	MED TAHA	Production	Technicien de production	2025-10-13	ACTIF	2026-07-26 22:32:01.61528
220	0224	ROUAG	MALEK	Production	Technicienne de production	2025-10-13	ACTIF	2026-07-26 22:32:01.61528
221	0225	ATTAYA	JIHEN	Production	Technicienne de production	2025-10-13	ACTIF	2026-07-26 22:32:01.61528
222	0226	NAHDI	INES	Production	Technicienne de production	2025-10-14	ACTIF	2026-07-26 22:32:01.61528
223	0227	CHEBBI	IMEN	Transit	Chargée de transport	2025-10-20	ACTIF	2026-07-26 22:32:01.61528
224	0228	JRIDI	NAHED	Controling	Controleur de gestion	2025-10-20	ACTIF	2026-07-26 22:32:01.61528
225	0229	CHAFFEI	IHEB	Production	Agent de conditionnement	2025-10-22	ACTIF	2026-07-26 22:32:01.61528
226	0230	BOUAZZA	ZEINEB	Production	Agent de conditionnement	2025-11-07	ACTIF	2026-07-26 22:32:01.61528
227	0231	JOUINI	RAMI	Production	Agent de fabrication	2025-11-12	ACTIF	2026-07-26 22:32:01.61528
228	0232	HEDFI TRILLA	CHAIMA	Comptabilité & Finances	Comptable	2025-11-12	ACTIF	2026-07-26 22:32:01.61528
229	0233	GUESMI	BASSEM	Production	Agent de conditionnement	2025-11-21	ACTIF	2026-07-26 22:32:01.61528
230	0234	NAFTI	FAKHREDDINE	Production	Agent de conditionnement	2025-11-27	ACTIF	2026-07-26 22:32:01.61528
231	0235	BEN SAAD	AZER	Production	Agent de conditionnement	2025-11-28	ACTIF	2026-07-26 22:32:01.61528
232	0236	BEN ALI	AMENI	Production	Pharmacienne Assistante Production	2025-12-01	ACTIF	2026-07-26 22:32:01.61528
233	0237	OUNI	SEIFEDDINE	Production	Agent de fabrication	2025-12-03	ACTIF	2026-07-26 22:32:01.61528
234	0238	NOURI	SDIRI	Production	Agent de conditionnement	2025-12-03	ACTIF	2026-07-26 22:32:01.61528
235	0239	SOUALHIA	DALEL	--	Responsable AQ produit	2025-12-04	ACTIF	2026-07-26 22:32:01.61528
236	0240	CHAABANI	WAHID	Maintenance	Technicien maintenance Process	2025-09-01	ACTIF	2026-07-26 22:32:01.61528
237	0241	SAKKA	KHALED	Maintenance	Technicien process	2025-11-11	ACTIF	2026-07-26 22:32:01.61528
238	0242	SAIDENI	SALIHA	MAQ & HSE	Agent d'environnement	2024-01-11	ACTIF	2026-07-26 22:32:01.61528
239	0243	AMDOUNI	FATHIA	MAQ & HSE	Agent d'environnement	2023-01-17	ACTIF	2026-07-26 22:32:01.61528
240	0244	GHAZOUANI	SAWSEN	MAQ & HSE	Agent d'environnement	2023-08-21	ACTIF	2026-07-26 22:32:01.61528
241	0245	YAHIAOUI	RIM	MAQ & HSE	Agent d'environnement	2023-09-08	ACTIF	2026-07-26 22:32:01.61528
242	0246	AIJI	MABROUKA	MAQ & HSE	Agent d'environnement	2024-02-01	ACTIF	2026-07-26 22:32:01.61528
243	0247	ZRIBI	FATHI	MAQ & HSE	Agent d'environnement	2025-02-26	ACTIF	2026-07-26 22:32:01.61528
244	0248	NASRI	MOURAD	MAQ & HSE	Agent d'environnement	2024-09-04	ACTIF	2026-07-26 22:32:01.61528
245	0249	GUIZENI	SENDA	MAQ & HSE	Agent d'environnement	2024-03-07	ACTIF	2026-07-26 22:32:01.61528
246	0250	RAGRAGUI	FATMA	MAQ & HSE	Agent d'environnement	2024-12-20	ACTIF	2026-07-26 22:32:01.61528
247	0251	BEN JALEL	JALILA	MAQ & HSE	Agent d'environnement	2025-03-03	ACTIF	2026-07-26 22:32:01.61528
248	0252	BEN ZENETI	MED ALI	MAQ & HSE	Agent d'environnement	2025-04-23	ACTIF	2026-07-26 22:32:01.61528
249	0253	GADHOUM	CHAIMA	MAQ & HSE	Agent d'environnement	2025-05-12	ACTIF	2026-07-26 22:32:01.61528
250	0254	CHERNI	SONIA	MAQ & HSE	Agent d'environnement	2025-05-20	ACTIF	2026-07-26 22:32:01.61528
251	0255	HADDED	DHRAIFA	Conditionnement Alpha	Agent de conditionnement	2024-12-01	ACTIF	2026-07-26 22:32:01.61528
252	0256	JLASSI	NAHLA	Conditionnement Alpha	Conducteur machine	2024-12-13	ACTIF	2026-07-26 22:32:01.61528
253	0257	SAHRAOUI	MOUIN	--	Agent de conditionnement	2024-12-13	ACTIF	2026-07-26 22:32:01.61528
254	0258	ZAOUI	SALEM	PMO	Chef de Projet Process	2024-12-16	ACTIF	2026-07-26 22:32:01.61528
255	0259	MGHAIETH	BALKIS	--	Responsable  Validation	2024-12-16	ACTIF	2026-07-26 22:32:01.61528
256	0260	JAMAI	SOUMAYA	Fabrication alpha	Agent de fabrication	2024-12-20	ACTIF	2026-07-26 22:32:01.61528
257	0261	FEZAI	AZIZA	Fabrication alpha	Agent de fabrication	2024-12-27	ACTIF	2026-07-26 22:32:01.61528
258	0262	NAFFETI	AHLEM	Gamma	Agent de fabrication	2025-01-02	ACTIF	2026-07-26 22:32:01.61528
259	0263	KHELIFI	OUSSAMA	CG	Admin	2025-01-21	ACTIF	2026-07-26 22:32:01.61528
260	0264	BEN SAID	RANIA	Sécurité Groupe	Admin	2025-01-01	ACTIF	2026-07-26 22:32:01.61528
261	0265	AUBICHE	MOUNIRA	Sécurité Groupe	Agent de sécurité	2025-01-22	ACTIF	2026-07-26 22:32:01.61528
262	0266	HAMDANI	CHARFEDDINE	Fabrication alpha	Chef secteur ALPHA	2004-07-26	ACTIF	2026-07-26 22:32:01.61528
263	0267	HAMDANI	MONCEF	Fabrication alpha	Conducteur machine	2018-10-29	ACTIF	2026-07-26 22:32:01.61528
264	0268	TRAD	AMAL	Achats	Responsable Achat	2025-02-03	ACTIF	2026-07-26 22:32:01.61528
265	0269	BOUZID	SOUHIR	CQ	Chargée Qualité Système CQ	2025-02-03	ACTIF	2026-07-26 22:32:01.61528
266	0270	BEDOUI	MOHAMED ARBI	Maintenance	Technicien main energétique	2010-09-20	ACTIF	2026-07-26 22:32:01.61528
267	0271	KEFI	ALI	Maintenance	Technic Utilité fluide process	2011-05-16	ACTIF	2026-07-26 22:32:01.61528
268	0272	KHADHRAOUI	YASSINE	Maintenance	Technicien Utilité fluide	2017-12-04	ACTIF	2026-07-26 22:32:01.61528
269	0273	RIAHI	WEJDEN	COM	Assistante commerciale	2025-02-18	ACTIF	2026-07-26 22:32:01.61528
270	0274	BESSADOK	MEJDI	--	Admin	2025-02-24	INACTIF	2026-07-26 22:32:01.61528
271	0275	BOUSLAH	ZIED	CG	Controleur de gestion	2023-09-18	ACTIF	2026-07-26 22:32:01.61528
272	0276	ZAAFOURI	RABEH	Logistique Ind	Magasinier	2025-03-03	ACTIF	2026-07-26 22:32:01.61528
273	0277	GHOUMA	SOFIEN	Maintenance	Technicien Fluides	2025-03-03	ACTIF	2026-07-26 22:32:01.61528
274	0278	HAMMAMI	HASSEN	Maintenance	Technicien de maint process	2025-03-03	ACTIF	2026-07-26 22:32:01.61528
275	0279	GUIZA	HAMZA	Maintenance	Technicien Process	2025-03-06	ACTIF	2026-07-26 22:32:01.61528
276	0280	GATRI	MOHAMED NACEUR	Maintenance	Technicien utilité fluide	2025-03-06	ACTIF	2026-07-26 22:32:01.61528
277	0281	DEBIBI	HAYTHEM	Logistique Ind	Assistant logistique	2025-03-10	ACTIF	2026-07-26 22:32:01.61528
278	0282	BOUALI	MAJDEDDINE	Fabrication alpha	Agent de fabrication	2025-03-17	ACTIF	2026-07-26 22:32:01.61528
279	0283	ZOGHBI	OLFA	Assurances Qualité	Chargée rédaction des APR	2025-04-07	ACTIF	2026-07-26 22:32:01.61528
280	0284	MOUSSA	ACHREF	Fabrication alpha	Agent de fabrication	2025-04-10	ACTIF	2026-07-26 22:32:01.61528
281	0285	MISSAOUI	AMINA	Fabrication alpha	Responsable Qualité Production	2025-05-05	ACTIF	2026-07-26 22:32:01.61528
282	0286	DOUIHCH	SARRA	Développement	Chargée de projet	2025-05-05	ACTIF	2026-07-26 22:32:01.61528
283	0287	BACCOURI	RAMZI	Maintenance	Responsable TG & TN	2025-05-12	ACTIF	2026-07-26 22:32:01.61528
284	0288	ZAALOUNI	SABER	Maintenance	Technicien polyvalent	2025-05-12	ACTIF	2026-07-26 22:32:01.61528
285	0289	MEZRIGUI	HATEM	Maintenance	Agent polyvalent TG & TN	2025-05-12	ACTIF	2026-07-26 22:32:01.61528
286	0290	RHAIEM	SARRA	--	Responsable Qualité Fournisseu	2025-05-15	ACTIF	2026-07-26 22:32:01.61528
287	0291	EL KHOUJA	SARRA	Développement	Chargée Change control & CAPA	2022-11-01	ACTIF	2026-07-26 22:32:01.61528
288	0292	BEN SLIMEN	FARAH	Développement	Assistante Développement Validation Analytique	2024-04-01	ACTIF	2026-07-26 22:32:01.61528
289	0293	BOUSSALEM	DORRA	Développement	assistante Développement Analytique	2016-02-01	ACTIF	2026-07-26 22:32:01.61528
290	0294	YARMANI	SAMEH	Développement	Assistante Développement Validation Analytique	2025-04-07	ACTIF	2026-07-26 22:32:01.61528
291	0295	ARFAOUI	HOUSSEMEDDINE	Développement	Superviseur laboratoire	2021-08-16	ACTIF	2026-07-26 22:32:01.61528
292	0296	NEFFATI	ZEINEB	Développement & Enregistrement	Responsable laboratoire	2001-01-09	ACTIF	2026-07-26 22:32:01.61528
293	0297	BEL HAJ BRAIEK	MARWA	Développement	Responsable de projet TERIAK	2021-07-12	ACTIF	2026-07-26 22:32:01.61528
294	0298	HARBAOUI	AMEL	Développement	Responsable Qualité, Coordination projet et TT	2016-04-11	ACTIF	2026-07-26 22:32:01.61528
295	0299	AISSAOUI	MAYSSA	Développement	Responsable Affaires Réglementaires	2022-10-10	ACTIF	2026-07-26 22:32:01.61528
296	0300	SOUIDI	FAROUK	Achats	APPROVISIONNEUR ACHAT PM	2024-05-23	ACTIF	2026-07-26 22:32:01.61528
297	0301	BEN AOUIENE	AHMED	Maintenance	Chargé Planification & méthode	2024-05-27	ACTIF	2026-07-26 22:32:01.61528
298	0302	KACHIE	WIEM	Conditionnement Alpha	Agent de fabrication	2024-05-30	ACTIF	2026-07-26 22:32:01.61528
299	0303	SAIDI	SABRINE	AQ & HSE	Magasinier	2024-06-03	ACTIF	2026-07-26 22:32:01.61528
300	0304	FERJENI	BILEL	Maintenance	Technicien de Maintenance	2024-06-07	ACTIF	2026-07-26 22:32:01.61528
301	0305	TOUMI	MOHAMED	Finance	Responsable Trésorerie	2024-06-10	ACTIF	2026-07-26 22:32:01.61528
302	0306	BACCOUCHE	LATIFA	AQ & HSE	Agent d'environnement	2024-06-18	ACTIF	2026-07-26 22:32:01.61528
303	0307	JENDOUBI	YASSINE	IT	Technicien Support IT	2024-06-24	ACTIF	2026-07-26 22:32:01.61528
304	0308	SAOUDI	NEJIBA	AQ & HSE	Agent de nettoyage	2024-07-01	ACTIF	2026-07-26 22:32:01.61528
305	0309	ALIANI	RAHMA	AQ & HSE	Technicienne HSE	2024-07-15	ACTIF	2026-07-26 22:32:01.61528
306	0310	ABIDLI	MALEK	Gamma	Technicien de Production	2024-08-12	ACTIF	2026-07-26 22:32:01.61528
307	0311	FATTOUM	MARWEN	CQ	Technicien de Laboratoire	2024-08-12	ACTIF	2026-07-26 22:32:01.61528
308	0312	BOURAOUI	TANSIM	Prod bêta	Agent de conditionnement	2024-08-14	ACTIF	2026-07-26 22:32:01.61528
309	0313	HAMDI	WALID	Sécurité Groupe	Agent de sécurité	2024-08-01	ACTIF	2026-07-26 22:32:01.61528
310	0314	HAMMAMI	FIRAS	CG	Controleur de Gestion	2020-11-16	ACTIF	2026-07-26 22:32:01.61528
311	0315	ZAGHDOUDI	AYOUB	Fabrication alpha	Agent de Fabrication	2024-08-27	ACTIF	2026-07-26 22:32:01.61528
312	0316	HARIZI	NAJEH	Conditionnement Alpha	Technicienne de saisie	2024-08-27	ACTIF	2026-07-26 22:32:01.61528
313	0317	BEN ZAHI	MED AYMEN	Maintenance	Technicien de Maintenance	2024-09-09	ACTIF	2026-07-26 22:32:01.61528
314	0318	DRIDI	MAYSSA	Maintenance	Chargée efficacité énergétique	2024-09-09	ACTIF	2026-07-26 22:32:01.61528
315	0319	BEN GAYES	MARIEM	Logistique Ind	Responsable méthodes & amélior	2024-09-17	ACTIF	2026-07-26 22:32:01.61528
316	0320	GADHGADHI	KHALED	Logistique Ind	Magasinier	2024-09-23	ACTIF	2026-07-26 22:32:01.61528
317	0321	JOMLI	EYA	AQ & HSE	Chargée validation	2024-09-25	ACTIF	2026-07-26 22:32:01.61528
318	0322	MESSOUD	FARES	Aff Règlementaires	Responsable affaires réglement	2024-10-01	ACTIF	2026-07-26 22:32:01.61528
319	0323	MANNAI	NASSAR	Maintenance	Technicien de maint process	2024-10-01	ACTIF	2026-07-26 22:32:01.61528
320	0324	MESSAOUDI	YASSINE	Prod bêta	Conducteur machine Alpha	2012-07-18	ACTIF	2026-07-26 22:32:01.61528
321	0325	HAMMEL	NABIHA	Prod bêta	Chef secteur BETA	2000-09-04	ACTIF	2026-07-26 22:32:01.61528
322	0327	HAKIMI	BOCHRA	AQ & HSE	agent d'environnement	2024-10-01	ACTIF	2026-07-26 22:32:01.61528
323	0328	MOHAMED	IMEN	AQ & HSE	Agent de conditionnement	2024-10-01	ACTIF	2026-07-26 22:32:01.61528
324	0329	ABDELMALEK	CHAMSEDDINE	Fabrication alpha	Agent de fabrication	2024-10-15	ACTIF	2026-07-26 22:32:01.61528
325	0330	HKIRI	SAMEH	PROD	Admin	2024-10-16	ACTIF	2026-07-26 22:32:01.61528
326	0331	SEBTI	YASSINE	Maintenance	Technicien de maint process	2010-01-01	ACTIF	2026-07-26 22:32:01.61528
327	0332	HAKIMI	HATEM	Fabrication alpha	Agent de fabrication	2024-10-28	ACTIF	2026-07-26 22:32:01.61528
328	0333	MAAOUI	EMNA	Prod Bêta	Agent de conditionnement	2024-10-28	ACTIF	2026-07-26 22:32:01.61528
329	0334	YARMENI	MARWA	Prod Bêta	Agent de conditionnement	2024-11-04	ACTIF	2026-07-26 22:32:01.61528
330	0335	SOUISSI	IMEN	Développement	Technicienne de Labo Dévelop	2024-11-05	ACTIF	2026-07-26 22:32:01.61528
331	0336	HAKIRI	AMAL	Maintenance	Responsable Méthodes maintena	2022-03-21	ACTIF	2026-07-26 22:32:01.61528
332	0337	GOUISSEM	BAHJA	Maintenance	Chef de département Technique	2024-11-18	ACTIF	2026-07-26 22:32:01.61528
333	0338	CHEMSSI	KHALIL	Maintenance	Responsable fluide	2024-11-18	ACTIF	2026-07-26 22:32:01.61528
334	0339	CHAMMAKHI	SKANDER	Maintenance	Responsable Fluide, TN & TG	2024-11-18	ACTIF	2026-07-26 22:32:01.61528
335	0340	WERHANI	ELYES	Logistique Ind	Magasinier	2024-11-18	ACTIF	2026-07-26 22:32:01.61528
336	0341	LTAIF	MAROUA	Logistique industriel	Chargée magasin PF	2024-12-10	ACTIF	2026-07-26 22:32:01.61528
337	0342	ISSAOUI	MOHAMED	Logistique industriel	Chargé magasin PF	2024-12-02	ACTIF	2026-07-26 22:32:01.61528
338	0343	HAJJEJI	ABDELBARI	Logistique industriel	Magasinier	2024-12-02	ACTIF	2026-07-26 22:32:01.61528
339	0344	OUERTATANI	KAOUTHER	--	Admin	1990-09-07	ACTIF	2026-07-26 22:32:01.61528
340	0345	ESSID	SIHEM	Prod Bêta	Chef de Ligne	1990-09-05	ACTIF	2026-07-26 22:32:01.61528
341	0346	BERRICHE	SAMI	Prod Bêta	Conducteur machine	1990-09-24	ACTIF	2026-07-26 22:32:01.61528
342	0347	BEN HMIDA	RAJA	Prod Bêta	Chef de ligne	1990-12-05	ACTIF	2026-07-26 22:32:01.61528
343	0348	HADDAD	MED FADHEL	--	Responsable du magasin PF Beta	1991-08-27	ACTIF	2026-07-26 22:32:01.61528
344	0349	NEHDI	MOURAD	AQ & HSE	Chargé reprographie	1991-10-01	ACTIF	2026-07-26 22:32:01.61528
345	0350	ANDERI	HEJER	CG	Resp- Data Base & Analyse de l	1992-02-12	ACTIF	2026-07-26 22:32:01.61528
346	0351	DAHMEN	MOHAMED RIDH	Condit Sirop liquide-MAR	Chef de Ligne	1992-02-19	ACTIF	2026-07-26 22:32:01.61528
347	0352	JAZIRI	AMEL	--	Coordinatrice logistique indus	1993-03-05	ACTIF	2026-07-26 22:32:01.61528
348	0353	MAAMER	MOHAMED LAHB	Logistique Ind	Responsable du magasin PF Alph	1992-10-08	ACTIF	2026-07-26 22:32:01.61528
349	0354	MESSAOUDI	ADEL	--	chargé TRS	1992-09-14	ACTIF	2026-07-26 22:32:01.61528
350	0355	BEN CHAIFA	NAIMA	AQ & HSE	Agent d'environnement	1992-09-24	ACTIF	2026-07-26 22:32:01.61528
351	0356	RIFI GHARBI	RIADH	--	Assistant Production	1993-04-05	ACTIF	2026-07-26 22:32:01.61528
352	0357	RIAHI	HAYET	MQ	Chargée de Revue des dossiers	1993-09-06	ACTIF	2026-07-26 22:32:01.61528
353	0358	KHEMIRI	SOFIANE	Prod Bêta	Conducteur machine	1993-07-16	ACTIF	2026-07-26 22:32:01.61528
354	0359	SGHIRI	NEJIA	Prod Alpha	Agent de Conditionnement	1993-07-22	ACTIF	2026-07-26 22:32:01.61528
355	0360	BOURCHID	ADEL	Cont.Qualité beta	Technicien Controle Réception	1993-07-26	ACTIF	2026-07-26 22:32:01.61528
356	0361	LOUFINI	SAMIA	AQ & HSE	Chef secteur	1993-07-30	ACTIF	2026-07-26 22:32:01.61528
357	0362	CHERIF	ADNENE	--	Chef secteur	1993-09-17	ACTIF	2026-07-26 22:32:01.61528
358	0363	B.HASSEN	MOEZ	Prod Bêta	Chef de Ligne	1993-10-04	ACTIF	2026-07-26 22:32:01.61528
359	0364	ZARROUK	ABDELKRIM	--	Coordinateur Production Gamma	1993-10-25	ACTIF	2026-07-26 22:32:01.61528
360	0365	JALGHIT	NIZAR	--	RESPONSABLE MAGASIN PF	1993-10-26	ACTIF	2026-07-26 22:32:01.61528
361	0366	NABOULTANE	MEJDI	--	Technicien QVM	1994-06-08	ACTIF	2026-07-26 22:32:01.61528
362	0367	SOLTANI	NAOUFEL	Maintenance	Responsable maintenance alpha	1994-06-14	ACTIF	2026-07-26 22:32:01.61528
363	0368	BOURAOUI	KHEMAIS	Fabrication alpha	Chef Atelier	1994-07-27	ACTIF	2026-07-26 22:32:01.61528
364	0369	BABAI	SONIA	AQ & HSE	Chargée de la Revue des dossie	1994-07-27	ACTIF	2026-07-26 22:32:01.61528
365	0370	KAHLAOUI	HAMDA	Prod Alpha	Chef Atelier	1994-08-16	ACTIF	2026-07-26 22:32:01.61528
366	0371	OUASLI	SALOUA	Conditionnement Alpha	Agent de Conditionnement	1994-09-02	ACTIF	2026-07-26 22:32:01.61528
367	0372	JAAFAR	SADIKA	CQ	Responsable Archive Qualité	1994-09-06	ACTIF	2026-07-26 22:32:01.61528
368	0373	MELLITI	FAIZA	Achats	Responsable service transit &	1994-09-12	ACTIF	2026-07-26 22:32:01.61528
369	0374	ABDRABBA	AHLEM	Exploitation & Gestion de Site	Assistante admin gestion parc auto	1994-10-13	ACTIF	2026-07-26 22:32:01.61528
370	0375	ELKHALFI	OLFA	--	Chargée Commerciale	1994-11-02	ACTIF	2026-07-26 22:32:01.61528
371	0376	NAOUAR	MUSTAPHA	Prod Alpha	Chef Atelier	1995-01-30	ACTIF	2026-07-26 22:32:01.61528
372	0377	RAJHI	BEYA	Achats	Responsable achats locaux	1995-02-14	ACTIF	2026-07-26 22:32:01.61528
373	0378	JEMAA	HASSEN	Fabrication alpha	Chef secteur	1995-03-09	ACTIF	2026-07-26 22:32:01.61528
374	0326	RABAH	EMTIEZ	--	Admin	2024-10-08	ACTIF	2026-07-26 22:32:01.61528
375	0379	JERBI	NEJLA	Conditionnement Alpha	Agent de Conditionnement	1995-03-09	ACTIF	2026-07-26 22:32:01.61528
376	0380	KANZARI	LAMIA	AQ & HSE	Chargée de la Revue des dossie	1995-03-23	ACTIF	2026-07-26 22:32:01.61528
377	0381	JELASSI	MEJDA	DG	Agent d'accueil & bureau d'ord	1995-03-24	ACTIF	2026-07-26 22:32:01.61528
378	0382	HENDAOUI	RAHIMA	CQ	Responsable coordination&améli	1995-04-20	ACTIF	2026-07-26 22:32:01.61528
379	0383	DRIDI	TOUNES	Conditionne Blistère 3-IMA.130	Conducteur machine	1995-04-26	ACTIF	2026-07-26 22:32:01.61528
380	0384	HASNI	SAMI	Conditionnement Alpha	Conducteur machine	1996-06-11	ACTIF	2026-07-26 22:32:01.61528
381	0385	AYACHI	REKAYA	COM	Responsable Appels d'offres	1995-06-12	ACTIF	2026-07-26 22:32:01.61528
382	0386	BRAHMI	CHOKRI	Exploitation & Gestion de Site	Responsable Sûreté	1995-09-19	ACTIF	2026-07-26 22:32:01.61528
383	0387	DALY	TAREK SLIM	--	Chef du département achats	1995-10-04	ACTIF	2026-07-26 22:32:01.61528
384	0388	LOUKIL	AMEL	CQ	Responsable Labo Analytique Al	1995-10-02	ACTIF	2026-07-26 22:32:01.61528
385	0389	BELGASMI	MONGI	Logistique Ind	Chef Secteur Magasin PF Alpha	1996-01-22	ACTIF	2026-07-26 22:32:01.61528
386	0390	BEN AMMAR	LOKMEN	Maintenance	Technicien assistant responsab	1997-04-14	ACTIF	2026-07-26 22:32:01.61528
387	0391	BHIHI	HMAIED	Maintenance	Agent technique	1997-01-24	ACTIF	2026-07-26 22:32:01.61528
388	0392	BHIHI	MOURAD	--	Admin	1996-01-25	ACTIF	2026-07-26 22:32:01.61528
389	0393	BENI AMOR	ADEL	Prod Alpha	Conducteur machine	1996-03-21	ACTIF	2026-07-26 22:32:01.61528
390	0394	JABRI	NOUREDDINE	Fabrication alpha	Chef Atelier	1996-03-22	ACTIF	2026-07-26 22:32:01.61528
391	0395	BARHOUMI	TOUHEMI	--	Admin	1997-04-08	ACTIF	2026-07-26 22:32:01.61528
392	0396	EL KHAMASSI	KARIM	AQ & HSE	Technicien HSE	1996-04-09	ACTIF	2026-07-26 22:32:01.61528
393	0397	SOUMRANI	KAMEL	Serv.généraux	chauffeur coursier	1996-08-12	ACTIF	2026-07-26 22:32:01.61528
394	0398	EL KAMEL	MOHAMED	--	Admin	1996-09-24	ACTIF	2026-07-26 22:32:01.61528
395	0399	CHAFCHAR	TIJANI	CQ	Responsable de la Gestion Cons	1997-02-03	ACTIF	2026-07-26 22:32:01.61528
396	0400	EL MATERI	TAREK	Site	Directeur exploitation du patrimoine	1997-06-02	ACTIF	2026-07-26 22:32:01.61528
397	0401	CHIHI	SAFIA	AQ & HSE	Agent d'environnement	1997-06-30	ACTIF	2026-07-26 22:32:01.61528
398	0402	GHARBI	SELMA	--	Responsable formation opératio	1997-07-22	ACTIF	2026-07-26 22:32:01.61528
399	0403	BOUSLIMI	MAHER	Conditionnement Alpha	Chef de Ligne	1997-05-10	ACTIF	2026-07-26 22:32:01.61528
400	0404	BELGUASMI	TAOUFIK	Fabrication alpha	Chef Atelier	1997-09-12	ACTIF	2026-07-26 22:32:01.61528
401	0405	MNASSERI	AZIZA	Fabrication alpha	Conducteur machine	1997-10-31	ACTIF	2026-07-26 22:32:01.61528
402	0406	MANNAI	MONGIA	Conditionne Blistère 3-IMA.130	Chef de secteur	1997-11-04	ACTIF	2026-07-26 22:32:01.61528
403	0407	MARROUCH	HAYET	Conditionnement Alpha	Agent de Conditionnement	1997-11-06	ACTIF	2026-07-26 22:32:01.61528
404	0408	KHALDI	NAJET	Conditionnement Alpha	Agent de Conditionnement	1997-11-11	ACTIF	2026-07-26 22:32:01.61528
405	0409	GUABSI	LAMIA	Conditionnement Alpha	Agent de Conditionnement	1997-11-12	ACTIF	2026-07-26 22:32:01.61528
406	0410	NEFZI	NAJOUA	Conditionnement Alpha	Agent de Conditionnement	1997-11-17	ACTIF	2026-07-26 22:32:01.61528
407	0411	BEN MBAREK	MOHAMED ALI	--	Responsable Magasin Technique	1997-12-01	ACTIF	2026-07-26 22:32:01.61528
408	0412	ZAOUI	KHAMISSA	RH	Chargée de la gestion administ	1998-01-12	ACTIF	2026-07-26 22:32:01.61528
409	0413	GHARBI	MEJDI	Maintenance	Technicien en Maintenance	2008-09-01	ACTIF	2026-07-26 22:32:01.61528
410	0414	SELLAMI	BESMA	AQ & HSE	Chargée de Revue de Dossier	1998-01-12	ACTIF	2026-07-26 22:32:01.61528
411	0415	MRAIHI	MONIA	AQ & HSE	Chargée de Revue des dossiers	1998-01-20	ACTIF	2026-07-26 22:32:01.61528
412	0416	MAROUANI	MOUNIRA	--	Responsable AQ Système	1998-06-01	ACTIF	2026-07-26 22:32:01.61528
413	0417	ANDOULSI	WALID	CQ	Chef D'équipe Contrôle Récepti	1998-02-19	ACTIF	2026-07-26 22:32:01.61528
414	0418	GHARSALLI	MONGI	Conditionnement Alpha	Agent Centre de Vignettage	1998-03-02	ACTIF	2026-07-26 22:32:01.61528
415	0419	ANNABI	BARHOUMI	CQ	Technicien Controle Réception	1998-03-02	ACTIF	2026-07-26 22:32:01.61528
416	0420	CHARNI	SAMIA	Logistique Ind	Magasinier	1998-03-03	ACTIF	2026-07-26 22:32:01.61528
417	0421	OUELHAZI	MONDHER	RH	Admin	1998-03-30	ACTIF	2026-07-26 22:32:01.61528
418	0422	MANSOURI	AMEL	--	Directrice gestion des projets	1998-05-18	ACTIF	2026-07-26 22:32:01.61528
419	0423	OURABI	HAJER	AQ & HSE	Chargée gestion de la document	1998-06-08	ACTIF	2026-07-26 22:32:01.61528
420	0424	RHAYEM	MOHAMED ALI	Assurances Qualité	Responsable des APR	1998-06-23	ACTIF	2026-07-26 22:32:01.61528
421	0425	LAROUSSI	NADA	Développement & Enregistrement	Chargée des articles de condit	1998-09-17	ACTIF	2026-07-26 22:32:01.61528
422	0426	BEN MESSAOUD	MED ALI	Conditionnement Alpha	Chef de Ligne	1998-10-19	ACTIF	2026-07-26 22:32:01.61528
423	0427	SAIDANI	KAMEL	CQ	Responsable Contole Volant Alp	1998-10-26	ACTIF	2026-07-26 22:32:01.61528
424	0428	HAFFANI	MAHA	AQ & HSE	Responsable Metrologie	1998-11-03	ACTIF	2026-07-26 22:32:01.61528
425	0429	NAFFETI	RADHIA	CQ	Resp- Forma intra-laboratoire	1999-04-20	ACTIF	2026-07-26 22:32:01.61528
426	0430	HAMOUDA	TAHER	CQ	Chef d'équipe laboratoire	1999-04-20	ACTIF	2026-07-26 22:32:01.61528
427	0431	GASSA	BELHASSEN	Fabrication alpha	Agent de Fabrication	1999-09-13	ACTIF	2026-07-26 22:32:01.61528
428	0432	SALHI	SAMIR	CQ	Technicien Controle Réception	1999-09-16	ACTIF	2026-07-26 22:32:01.61528
429	0433	BEN CHEIFA	HANEN	Conditionnement Alpha	Conducteur machine	1999-09-20	ACTIF	2026-07-26 22:32:01.61528
430	0434	AMRI	ANOUAR	Conditionnement Alpha	Conducteur machine	1999-09-21	ACTIF	2026-07-26 22:32:01.61528
431	0435	TOUIL	WAFA	--	Responsable du suivi des chang	2000-02-07	ACTIF	2026-07-26 22:32:01.61528
432	0436	MAJBOUR	SOUMAYA	Exploitation & Gestion de Site	Standardiste	2000-11-26	ACTIF	2026-07-26 22:32:01.61528
433	0437	AMRI	MOEZ	Conditionnement Alpha	Chef de Ligne	2000-11-01	ACTIF	2026-07-26 22:32:01.61528
434	0438	SALLEMI	ZINE	Conditionnement Alpha	Conducteur machine	2000-11-01	ACTIF	2026-07-26 22:32:01.61528
435	0439	MNASRI	ZAINEB	Fabrication alpha	Conducteur machine	2001-03-27	ACTIF	2026-07-26 22:32:01.61528
436	0440	TRABELSI	WAFA	Conditionnement Alpha	Chef de Ligne	2001-03-27	ACTIF	2026-07-26 22:32:01.61528
437	0441	BHIHI	KARIM	Fabrication alpha	Agent de Fabrication	2001-05-02	ACTIF	2026-07-26 22:32:01.61528
438	0442	BELHADJ	OLFA	Conditionnement Alpha	Conducteur machine	2001-05-07	ACTIF	2026-07-26 22:32:01.61528
439	0443	HAMROUNI	HEDI	--	Responsable magasin MP/AC Béta	2001-08-02	ACTIF	2026-07-26 22:32:01.61528
440	0444	HMIDI	ADEL	Conditionnement Alpha	Chef de Ligne	2001-09-03	ACTIF	2026-07-26 22:32:01.61528
441	0445	ZEYDI	ELYES	Parc Auto	chauffeur coursier	2001-09-04	ACTIF	2026-07-26 22:32:01.61528
442	0446	AMRI	WALID	DG	Responsable documentat° & arch	2001-09-04	ACTIF	2026-07-26 22:32:01.61528
443	0447	HMIDA	HAMLI	MQ	Manutentionnaire	2001-09-26	ACTIF	2026-07-26 22:32:01.61528
444	0448	REZGUI	NEJMA	CQ	Chargée documentation CQ bêta	2002-01-07	ACTIF	2026-07-26 22:32:01.61528
445	0449	AYADI	AFEF	AQ & HSE	Chargée gestion de la document	2001-09-13	ACTIF	2026-07-26 22:32:01.61528
446	0450	BOUCHAKOUR	HOUDA	Prod Bêta	Chef de Ligne	2002-03-02	ACTIF	2026-07-26 22:32:01.61528
447	0451	KILANI	YOSR	CQ	Chef d'équipe laboratoire	2002-10-09	ACTIF	2026-07-26 22:32:01.61528
448	0452	MARZOUK	MOHAMED TAOU	Conditionnement Alpha	Chef secteur	2003-01-06	ACTIF	2026-07-26 22:32:01.61528
449	0453	YAHIAOUI	ANIS	Exploitation & Gestion de Site	Chef de sécurité au kram	2003-04-25	ACTIF	2026-07-26 22:32:01.61528
450	0454	HARZALLAH	MOHAMED AMIN	Developpement	Directeur Busness Développement	2003-10-01	ACTIF	2026-07-26 22:32:01.61528
451	0455	GAROUACHI	ABDELJELIL	CQ	Responsable de la Gestion Cons	2003-09-15	ACTIF	2026-07-26 22:32:01.61528
452	0457	GHANJATI	LOBNA	CQ	Chef d'équipe	2005-04-04	ACTIF	2026-07-26 22:32:01.61528
453	0458	DABBABI	ZAHRA	CQ	Technicienne Contrôle Volant	2005-06-20	ACTIF	2026-07-26 22:32:01.61528
454	0459	TRABELSI	NABIL	Prod Alpha	Responsable fabrication & cond	2005-10-11	ACTIF	2026-07-26 22:32:01.61528
455	0460	MAKNASSY	MOHAMED FOUED	Export	Admin	2005-09-26	ACTIF	2026-07-26 22:32:01.61528
456	0461	GASSOUMA	MOHAMED	Achats	Coordinateur achat	2006-02-25	ACTIF	2026-07-26 22:32:01.61528
457	0462	JEBNOUN	HELA	Développement	Superviseur Labo Développement	2006-06-19	ACTIF	2026-07-26 22:32:01.61528
458	0463	BALTI	HAJER	CQ	Chef d'équipe laboratoire	2006-09-04	ACTIF	2026-07-26 22:32:01.61528
459	0464	BOUCHOUCHA	EMNA	--	Admin	2007-05-14	ACTIF	2026-07-26 22:32:01.61528
460	0465	DAGAHRI	ADLENE	Mag.MPAC Alpha	Responsable Magasin MPAC	2007-09-13	ACTIF	2026-07-26 22:32:01.61528
461	0466	ABIDI	WAHID	Comptabilité	Comptable	2007-10-25	ACTIF	2026-07-26 22:32:01.61528
462	0467	DEROUICH	MALIKA	CQ	Responsable Equipements Acquis	2007-12-03	ACTIF	2026-07-26 22:32:01.61528
463	0468	FATNASSI	SOUNDES	CQ	Technicien de Laboratoire	2008-04-14	ACTIF	2026-07-26 22:32:01.61528
464	0469	DRIDI	RAFIAA	CQ	Chef d'équipe laboratoire	2008-09-17	ACTIF	2026-07-26 22:32:01.61528
465	0470	GATGOUT	CHOKRI	CQ	Technicienne Contrôle Volant	2008-10-31	ACTIF	2026-07-26 22:32:01.61528
466	0471	JOUINI	EMNA	MQ	Responsable environnement sécu	2008-11-18	ACTIF	2026-07-26 22:32:01.61528
467	0472	SASSI	RAHMA	CQ	Responsable Laboratoire microb	2008-12-15	ACTIF	2026-07-26 22:32:01.61528
468	0473	ENNOUICHI	ELKHANSA	AQ & HSE	Directeur Qualitè / PRT	2009-05-07	ACTIF	2026-07-26 22:32:01.61528
469	0474	TNANI	DORRA	Comptabilité & Finance	Cheffe du Département Gestion du Parc Roulant	2009-05-18	ACTIF	2026-07-26 22:32:01.61528
470	0475	SEGHAIER	CHAMS	CQ	Technicien en Microbiologie	2009-10-01	ACTIF	2026-07-26 22:32:01.61528
471	0476	LAARIBI	BELGASSEM	Conditionnement Alpha	Conducteur machine	2009-09-25	ACTIF	2026-07-26 22:32:01.61528
472	0477	BAACHAOUI	MOHAMED	Fabrication alpha	Conducteur machine	2009-09-25	ACTIF	2026-07-26 22:32:01.61528
473	0478	BOUZAANOUNA	MOHIEDDINE	Compres.Beta-Kilian 50	Agent de Fabrication	2009-09-25	ACTIF	2026-07-26 22:32:01.61528
474	0479	CHEBBI	MEFTEH	Fabrication alpha	Chef Atelier	2009-09-25	ACTIF	2026-07-26 22:32:01.61528
475	0480	AMRI	RAMZI	Logistique Ind	Magasinier	2009-09-25	ACTIF	2026-07-26 22:32:01.61528
476	0481	FARHAT	SAMIA	Fabrication alpha	Conducteur machine	2009-09-25	ACTIF	2026-07-26 22:32:01.61528
477	0482	AMRI	ABDELMONEM	Prod Bêta	Conducteur machine	2009-09-25	ACTIF	2026-07-26 22:32:01.61528
478	0483	TEBBINI	MALIKA	Conditionnement Alpha	Conducteur machine	2009-09-25	ACTIF	2026-07-26 22:32:01.61528
479	0484	SAIDANI	FAOUZIA	Prod Bêta	Conducteur machine	2009-09-25	ACTIF	2026-07-26 22:32:01.61528
480	0485	BEN AMMAR	AOUATEF	Prod Bêta	Conducteur machine	2009-09-25	ACTIF	2026-07-26 22:32:01.61528
481	0486	SASSI	IMED	Conditionnement Alpha	Conducteur machine	2009-09-25	ACTIF	2026-07-26 22:32:01.61528
482	0487	AYAT	ANIS	Fabrication alpha	Conducteur machine	2009-09-25	ACTIF	2026-07-26 22:32:01.61528
483	0488	OUERGUI	LEILA	Conditionnement Alpha	Conducteur machine	2009-09-25	ACTIF	2026-07-26 22:32:01.61528
484	0489	JABRI	RIDHA	Fabrication alpha	Chef Atelier	2009-09-25	ACTIF	2026-07-26 22:32:01.61528
485	0490	MOUMNI	KAMEL	Conditionnement Alpha	Conducteur machine	2009-09-25	ACTIF	2026-07-26 22:32:01.61528
486	0491	OUESLATI	WASSIM	Granul  Diosna+LAF1+LAF3	Chef Atelier	2009-09-25	ACTIF	2026-07-26 22:32:01.61528
487	0492	BOUNATTOUF	HSAN	Divers condit Alpha	Agent de Conditionnement	2009-09-25	ACTIF	2026-07-26 22:32:01.61528
488	0493	JEBALI	MOHAMED ALI	Logistique Ind	Magasinier	2009-09-25	ACTIF	2026-07-26 22:32:01.61528
489	0494	ARFAOUI	TAREK	Conditionnement Alpha	Conducteur machine	2009-09-25	ACTIF	2026-07-26 22:32:01.61528
490	0495	HATTABI	RAMZI	Divers Fabric Beta	Conducteur machine	2009-09-25	ACTIF	2026-07-26 22:32:01.61528
491	0496	FAJRIA	AYED	Prod Alpha	Agent de Fabrication	2009-09-25	ACTIF	2026-07-26 22:32:01.61528
492	0497	JEBALI	MOHAMED ALI	Fabrication alpha	Chef Atelier	2009-09-25	ACTIF	2026-07-26 22:32:01.61528
493	0498	BOUJNAIEH	HELMI	Prod Alpha	Conducteur machine	2009-09-25	ACTIF	2026-07-26 22:32:01.61528
494	0499	BEN KHALIFA	BELGASSEM	Prod Bêta	Conducteur machine	2009-09-25	ACTIF	2026-07-26 22:32:01.61528
495	0500	BEN AHMED	SOFIENE	Prod Bêta	Conducteur machine	2009-09-25	ACTIF	2026-07-26 22:32:01.61528
496	0501	HAOUALI	IMED	Maintenance	Electricien	2009-10-25	ACTIF	2026-07-26 22:32:01.61528
497	0502	RAJHI	ZEINEB	Divers DCF	Comptable	2009-01-04	ACTIF	2026-07-26 22:32:01.61528
498	0503	ABIDI	HAJER	CQ	Technicien Contrôle Volant	2010-01-04	ACTIF	2026-07-26 22:32:01.61528
499	0504	KATTALI	MED AYMEN	Logistique Ind	Magasinier	2010-01-13	ACTIF	2026-07-26 22:32:01.61528
500	0505	HADDED	HASSEN	Maintenance	Technicien maintenance	2010-01-22	ACTIF	2026-07-26 22:32:01.61528
501	0506	EL ARBI	RAMI	Fabrication alpha	Conducteur machine	2010-01-20	ACTIF	2026-07-26 22:32:01.61528
502	0507	CHNITI	NAIMA	RH	Responsable RHchargée gest- de	2010-03-01	ACTIF	2026-07-26 22:32:01.61528
503	0508	BEL ARBI	HAJER	Conditionnement Alpha	Conducteur machine	2010-03-04	ACTIF	2026-07-26 22:32:01.61528
504	0509	DAKHLAOUI	SABER	RH	Chef du Département Ressources	2010-03-17	ACTIF	2026-07-26 22:32:01.61528
505	0510	FERJANI	HASEN	Conditionnement Alpha	Agent de Conditionnement	2010-05-10	ACTIF	2026-07-26 22:32:01.61528
506	0511	BARGAOUI	NESRINE	CQ	Technicienne Contrôle Volant	2010-04-25	ACTIF	2026-07-26 22:32:01.61528
507	0512	BHIHI	SOFIENE	Logistique Ind	Magasinier	2010-06-10	ACTIF	2026-07-26 22:32:01.61528
508	0513	JANNADI	CHERIFA	Achats	Chargée achats PM	2010-08-30	ACTIF	2026-07-26 22:32:01.61528
509	0514	BARHOUMI	KHAOULA	Prod Bêta	Conducteur machine	2010-08-25	ACTIF	2026-07-26 22:32:01.61528
510	0515	ATTIA	WALID	Prod Bêta	Conducteur machine	2010-08-25	ACTIF	2026-07-26 22:32:01.61528
511	0516	MATHLOUTHI	SAMI	Conditionnement Alpha	Conducteur machine	2010-08-25	ACTIF	2026-07-26 22:32:01.61528
512	0517	SOUID	AKREM	Prod Bêta	Conducteur machine	2010-08-25	ACTIF	2026-07-26 22:32:01.61528
513	0518	WARTANI	HATEM	CQ	Technicien Contrôle Volant	2010-08-25	ACTIF	2026-07-26 22:32:01.61528
514	0519	BEN SLIMANE	HOUCEM	Conditionnement Alpha	Chef de ligne	2010-09-25	ACTIF	2026-07-26 22:32:01.61528
515	0520	SAIDI	SAMIR	Fabrication alpha	Agent de Fabrication	2010-08-25	ACTIF	2026-07-26 22:32:01.61528
516	0521	HAMMAMI	MEHDI	Maintenance	Technicien maintenance	2010-08-25	ACTIF	2026-07-26 22:32:01.61528
517	0522	AZZEBI	HENDA	Prod Bêta	Conducteur machine	2010-08-25	ACTIF	2026-07-26 22:32:01.61528
518	0523	AMRI	ANIS	Prod Bêta	Conducteur machine	2010-08-25	ACTIF	2026-07-26 22:32:01.61528
519	0524	KRAOUA	OLFA	Prod Bêta	Conducteur machine	2010-08-25	ACTIF	2026-07-26 22:32:01.61528
520	0525	BEN ROUHA	KHALED	Mag.PF Beta	Magasinier	2010-08-25	ACTIF	2026-07-26 22:32:01.61528
521	0526	SHILI	WISSEM	Logistique Ind	Magasinier	2010-08-25	ACTIF	2026-07-26 22:32:01.61528
522	0527	AYADI	KARIM	Fabrication alpha	Agent de Fabrication	2010-10-11	ACTIF	2026-07-26 22:32:01.61528
523	0528	BEN JEDDOU	ATEF	AQ & HSE	Chargé Revue de dossier	2010-10-13	ACTIF	2026-07-26 22:32:01.61528
524	0529	KHAMMASSI	SAMI	Logistique Ind	Magasinier	2010-10-14	ACTIF	2026-07-26 22:32:01.61528
525	0530	JARRAYA	HELLA	Développement	Ingénieur Chargée de lancement	2010-10-01	ACTIF	2026-07-26 22:32:01.61528
526	0531	MAHOUACHI	ABDELKADER	Labo Alpha	Technicien de Laboratoire	2010-11-08	ACTIF	2026-07-26 22:32:01.61528
527	0532	SAHRAOUI	IKRAM	Aff Règlementaires	Chargée Affaires Reglementaire	2010-12-14	ACTIF	2026-07-26 22:32:01.61528
528	0533	BEN KADOUR	AHLEM	CQ	Technicien de Laboratoire	2010-12-25	ACTIF	2026-07-26 22:32:01.61528
529	0534	DJEBALI	AHLEM	Conditionnement Alpha	Conducteur machine	2011-02-01	ACTIF	2026-07-26 22:32:01.61528
530	0535	CHAIFI	NOEMENE	Exploitation & Gestion de Site	Manutentionnaire	2011-02-01	ACTIF	2026-07-26 22:32:01.61528
531	0536	JEMII	HABIBA	AQ & HSE	Femme de ménage	2011-02-01	ACTIF	2026-07-26 22:32:01.61528
532	0537	AMRI	INTISSAR	Conditionnement Alpha	Conducteur machine	2011-02-01	ACTIF	2026-07-26 22:32:01.61528
533	0538	WARWAR	NOURA	Fabrication alpha	Conducteur machine	2011-02-01	ACTIF	2026-07-26 22:32:01.61528
534	0539	SAHRAOUI	THOURAYA	Prod Bêta	Agent de Conditionnement	2011-02-01	ACTIF	2026-07-26 22:32:01.61528
535	0540	BALTI	LOBNA	AQ & HSE	Chargée de la Revue des dossie	2011-02-01	ACTIF	2026-07-26 22:32:01.61528
536	0541	CHERNI	HASSIBA	Conditionnement Alpha	Conducteur machine	2011-02-01	ACTIF	2026-07-26 22:32:01.61528
537	0542	BESROUR	YOSR	AQ & HSE	Agent de buanderie	2011-02-01	ACTIF	2026-07-26 22:32:01.61528
538	0543	WARWAR	AMEL	Conditionnement Alpha	Agent de Conditionnement	2011-02-01	ACTIF	2026-07-26 22:32:01.61528
539	0544	MASSOUSI	NAOUEL	Conditionnement Alpha	Agent de Conditionnement	2011-02-01	ACTIF	2026-07-26 22:32:01.61528
540	0545	ABIDI	OTHMANE	Maintenance	Agent technique	2011-02-01	ACTIF	2026-07-26 22:32:01.61528
541	0546	BEN AYED	NEDIA	RH	Chargée de la gest° médico-soc	2011-02-01	ACTIF	2026-07-26 22:32:01.61528
542	0547	DAHMANE	FATMA	Prod Bêta	Agent de Conditionnement	2011-02-01	ACTIF	2026-07-26 22:32:01.61528
543	0548	GHARBI	MERIEM	Prod Bêta	Assistant de Production	2011-02-01	ACTIF	2026-07-26 22:32:01.61528
544	0549	BEN AYECH	MOHAMED	Mise en sachet-Volpack	Conducteur machine	2011-02-25	ACTIF	2026-07-26 22:32:01.61528
545	0550	HICHRI	HASNA	Logistique Ind	Magasinier	2011-02-01	ACTIF	2026-07-26 22:32:01.61528
546	0551	GUBSSI	THOURAYA	Prod Bêta	Agent de Conditionnement	2011-02-01	ACTIF	2026-07-26 22:32:01.61528
547	0552	GHARBI	AMIRA	Conditionnement Alpha	Conducteur machine	2011-02-01	ACTIF	2026-07-26 22:32:01.61528
548	0553	LABIDI	ICHRAF	CQ	Technicien Contrôle Volant	2011-02-01	ACTIF	2026-07-26 22:32:01.61528
549	0554	TRABELSSI	SONIA	Fabrication alpha	Conducteur machine	2011-02-01	ACTIF	2026-07-26 22:32:01.61528
550	0555	DARDOURI	RADHIA	Conditionnement Alpha	Agent de Conditionnement	2011-02-01	ACTIF	2026-07-26 22:32:01.61528
551	0556	ESSOUFI	MOURAD	Prod Bêta	Conducteur machine	2011-02-01	ACTIF	2026-07-26 22:32:01.61528
552	0557	AROURI	IBTISSEM	AQ & HSE	Technicienne chargée revue dos	2011-02-01	ACTIF	2026-07-26 22:32:01.61528
553	0558	JEBBARI	WAIMA	Conditionnement Alpha	Conducteur machine	2011-02-01	ACTIF	2026-07-26 22:32:01.61528
554	0559	BOUHNICH	SIHEM	Fabrication alpha	Conducteur machine	2011-02-01	ACTIF	2026-07-26 22:32:01.61528
555	0560	BEN AROUS	IBTISSEM	Prod Bêta	Conducteur machine	2011-02-01	ACTIF	2026-07-26 22:32:01.61528
556	0561	DHAOUADI	LEILA	Mise en sachet-Volpack	Conducteur machine	2011-02-01	ACTIF	2026-07-26 22:32:01.61528
557	0562	BEN OTHMANE	MERIEM	AQ & HSE	Coordinatrice entre CQ & AQ	2011-02-01	ACTIF	2026-07-26 22:32:01.61528
558	0563	MHIRI	MOHAMED KARI	MQ	Agent de documentation	2011-02-01	ACTIF	2026-07-26 22:32:01.61528
559	0564	FERJANI	SLAH	Prod Bêta	Conducteur machine	2011-02-01	ACTIF	2026-07-26 22:32:01.61528
560	0565	GUAGUI	DORSAF	Conditionnement Alpha	Conducteur machine	2011-02-01	ACTIF	2026-07-26 22:32:01.61528
561	0566	TOUATI	MOUNA	CQ	Technicien Contrôle Volant	2011-02-01	ACTIF	2026-07-26 22:32:01.61528
562	0567	NAJLAOUI	NAJLA	Prod Bêta	Agent de Conditionnement	2011-02-01	ACTIF	2026-07-26 22:32:01.61528
563	0568	BRAHMI	RIM	Conditionnement Alpha	Agent de Conditionnement	2011-02-01	ACTIF	2026-07-26 22:32:01.61528
564	0569	RIAHI	FAOUZIA	Prod Bêta	Conducteur machine	2011-02-01	ACTIF	2026-07-26 22:32:01.61528
565	0570	BALTI	NOURA	Prod Bêta	Agent de Conditionnement	2011-02-01	ACTIF	2026-07-26 22:32:01.61528
566	0571	AMRI	MILED	Technique	Agent technique	2011-02-01	ACTIF	2026-07-26 22:32:01.61528
567	0572	LOGMIRI	KHADIJA	Melange Beta-Bicone	Chef de ligne	2011-03-28	ACTIF	2026-07-26 22:32:01.61528
568	0573	BEN MAHFOUDH	WASSEF	Divers technique	Responsable Maintenance	2011-04-14	ACTIF	2026-07-26 22:32:01.61528
569	0574	AKILI	FATMA	Prod Bêta	Agent de Conditionnement	2011-09-27	ACTIF	2026-07-26 22:32:01.61528
570	0575	MRAD	ABDERRAZAK	Achats	Responsable Achat	2011-10-03	ACTIF	2026-07-26 22:32:01.61528
571	0576	YOUSFI	IMED	--	Agent de sécurité	2011-10-03	ACTIF	2026-07-26 22:32:01.61528
572	0577	YAKOUBI	YOSRA	--	Agent d'environnement	2011-10-05	ACTIF	2026-07-26 22:32:01.61528
573	0578	ARFA	AYMEN	Parc Auto	Chef du département parc Roula	2011-10-17	ACTIF	2026-07-26 22:32:01.61528
574	0579	BEN MABROUK	HAYDER	Divers Fabric Beta	Conducteur machine	2011-09-25	ACTIF	2026-07-26 22:32:01.61528
575	0580	BEN SALAH	IMEN	Fabrication alpha	Conducteur machine	2011-09-25	ACTIF	2026-07-26 22:32:01.61528
576	0581	HEZZI	NAHED	--	Conducteur machine	2011-09-25	ACTIF	2026-07-26 22:32:01.61528
577	0582	FERCHICHI	WEJDEN	Prod Bêta	Conducteur machine	2011-09-25	ACTIF	2026-07-26 22:32:01.61528
578	0583	BARHOUMI	NOURA	AQ	Agent d'environnement	2011-09-25	ACTIF	2026-07-26 22:32:01.61528
579	0584	BEN EZZINE	SARRA	Fabrication alpha	Conducteur machine	2011-09-25	ACTIF	2026-07-26 22:32:01.61528
580	0585	CHAHBI	HALIMA	Prod Alpha	Conducteur machine	2011-09-25	ACTIF	2026-07-26 22:32:01.61528
581	0586	ZAMMALI	NADA	CQ	Technicienne de Labo	2024-02-01	ACTIF	2026-07-26 22:32:01.61528
582	0587	NAOUI	BALSAM	CQ	Technicienne de Labo	2024-02-01	ACTIF	2026-07-26 22:32:01.61528
583	0588	MEJRI	NABIL	CQ	Technicien de Labo	2024-02-01	ACTIF	2026-07-26 22:32:01.61528
584	0589	BEN GHORBEL	AMINE	CQ	Technicien de Labo	2024-02-01	ACTIF	2026-07-26 22:32:01.61528
585	0591	OUESLETI	NESRINE	--	Admin	2024-02-01	ACTIF	2026-07-26 22:32:01.61528
586	0592	GRIN	IBRAHIM	Logistique Ind	Aide Magasinier	2024-02-01	ACTIF	2026-07-26 22:32:01.61528
587	0593	MAAROUFI	AWATEF	CQ	Technicienne de Laboratoire	2024-02-14	ACTIF	2026-07-26 22:32:01.61528
588	0594	BEN GHANEM	MONUA	Gamma	Responsable unité Gamma	2024-02-19	ACTIF	2026-07-26 22:32:01.61528
589	0595	KADDECH	GHALIA	AQ & HSE	chargée qualificat° & métrolog	2024-02-20	ACTIF	2026-07-26 22:32:01.61528
590	0597	OMRI	RAJA	CQ	Technicienne de Labo Alpha	2024-04-01	ACTIF	2026-07-26 22:32:01.61528
591	0598	HADDED	MEKKI	Achats	Assistant  Achat PM	2024-04-01	ACTIF	2026-07-26 22:32:01.61528
592	0599	NASSER	Ahmed	Maintenance	Chargé Traveaux généraux & neu	2024-04-29	ACTIF	2026-07-26 22:32:01.61528
593	0600	GHARS	AIDA	AQ & HSE	Agent d'environnement	2024-05-01	ACTIF	2026-07-26 22:32:01.61528
594	0601	GDOURA	YASMINE	Développement & Enregistrement	Cheffe de Projet Junior	2024-05-02	ACTIF	2026-07-26 22:32:01.61528
595	0602	MAHMOUDI	Amal	--	Responsable Planification	2024-05-02	ACTIF	2026-07-26 22:32:01.61528
596	0603	ARFAOUI	WAEL	Gamma	Technicien de production	2024-05-06	ACTIF	2026-07-26 22:32:01.61528
597	0604	TURKI	RIM	--	Responsable HSE	2024-05-15	ACTIF	2026-07-26 22:32:01.61528
598	0605	MBAREK	ABIR	CQ	Responsable Contrôle Qualité	2024-05-15	ACTIF	2026-07-26 22:32:01.61528
599	0607	SAIDI	AZZA	AQ & HSE	Agent d'environnement	2011-09-25	ACTIF	2026-07-26 22:32:01.61528
600	0608	HADIDI	SONIA	AQ & HSE	Agent d'environnement	2011-12-12	ACTIF	2026-07-26 22:32:01.61528
601	0609	BEN KHALIFA	KARIM	Prod Bêta	Conducteur machine	2012-01-13	ACTIF	2026-07-26 22:32:01.61528
602	0610	KHLAII	OLFA	Prod Bêta	Agent de Conditionnement	2012-01-13	ACTIF	2026-07-26 22:32:01.61528
603	0611	YAKOUBI	ANIS	Technique	Technicien en Maintenance	2012-06-13	ACTIF	2026-07-26 22:32:01.61528
604	0612	ZEID	BELLALI	Conditionnement Alpha	Conducteur machine	2012-08-10	ACTIF	2026-07-26 22:32:01.61528
605	0613	MEJRI	MOHAMED	IT	Administrateur Système & Résea	2012-11-01	ACTIF	2026-07-26 22:32:01.61528
606	0614	CHEBBI	SOUHEIL	Fabrication alpha	Agent de Fabrication	2014-03-13	ACTIF	2026-07-26 22:32:01.61528
607	0615	SALHI	MAROUANE	Labo Beta	Technicien de Laboratoire	2015-01-08	ACTIF	2026-07-26 22:32:01.61528
608	0616	MEJRI	SOFIENE	Fabrication alpha	Conducteur machine	2014-03-13	ACTIF	2026-07-26 22:32:01.61528
609	0617	MTIR	SIRINE	Finance	Responsable Trésorerie	2014-03-13	ACTIF	2026-07-26 22:32:01.61528
610	0618	GARRACH	OMAR	Fabrication alpha	Conducteur machine	2013-11-18	ACTIF	2026-07-26 22:32:01.61528
611	0619	ESSAHBANI	THOURAYA	AQ & HSE	Agent d'environnement	2014-01-02	ACTIF	2026-07-26 22:32:01.61528
612	0620	BHIHI	HAMED	Maintenance	Electricien	2006-02-25	ACTIF	2026-07-26 22:32:01.61528
613	0621	BHIHI	FOUED	Maintenance	Agent technique	1997-08-12	ACTIF	2026-07-26 22:32:01.61528
614	0622	MEZRIGUI	HASSOUNA	DG	Chauffeur coursier	2005-01-25	ACTIF	2026-07-26 22:32:01.61528
615	0623	MAGHRAOUI	AZIZA	Prod Bêta	Conducteur machine	2015-01-09	ACTIF	2026-07-26 22:32:01.61528
616	0624	ELAMRI	NEILA	Prod Bêta	Conducteur machine	2012-10-08	ACTIF	2026-07-26 22:32:01.61528
617	0625	TABBOUBI	CHABANE	Prod Alpha	Conducteur machine	2015-01-09	ACTIF	2026-07-26 22:32:01.61528
618	0626	REZGUI	JALILA	Fabrication alpha	Conducteur machine	2015-01-05	ACTIF	2026-07-26 22:32:01.61528
619	0627	KHOUTAMI	MOHAMED	CQ	Technicien Controle Réception	2014-10-08	ACTIF	2026-07-26 22:32:01.61528
620	0628	YAACOUBI	HAMDA	Div fab.Alpha	Conducteur machine	2014-10-22	ACTIF	2026-07-26 22:32:01.61528
621	0629	KHALDI	SAMI	Prod Bêta	Conducteur machine	2014-10-10	ACTIF	2026-07-26 22:32:01.61528
622	0630	BOUSILIMI	RAMI	Technique	Technicien maintenance	2015-01-09	ACTIF	2026-07-26 22:32:01.61528
623	0631	YOUSFI	HOSNI	Prod Bêta	Conducteur machine	2015-06-10	ACTIF	2026-07-26 22:32:01.61528
624	0632	TORJEMAN	MOHAMED MOND	audit interne	Directeur d'audit	2015-01-01	ACTIF	2026-07-26 22:32:01.61528
625	0633	ABBESSI	ALAEDDINE	CQ	Chef d'équipe	2015-08-03	ACTIF	2026-07-26 22:32:01.61528
626	0634	AKAICHI	LAMIA	Fabrication alpha	Conducteur machine	2015-08-17	ACTIF	2026-07-26 22:32:01.61528
627	0635	TLILI	YASSINE	Maintenance	Technicien en Maintenance	2015-01-10	ACTIF	2026-07-26 22:32:01.61528
628	0636	OUELHAZI	KAMEL	Conditionnement Alpha	Conducteur machine	2015-11-25	ACTIF	2026-07-26 22:32:01.61528
629	0637	OUESLATI	HANEN	Fabrication alpha	Conducteur machine	2015-11-25	ACTIF	2026-07-26 22:32:01.61528
630	0638	YEZZA	AHMED	--	Admin	2017-10-02	ACTIF	2026-07-26 22:32:01.61528
631	0639	HOUSSEM EDDINE	KHEMIRI	Developpement	Technicien de Laboratoire	2018-03-16	ACTIF	2026-07-26 22:32:01.61528
632	0640	SOLTANI	MAROWA	CQ	Technicien de Laboratoire	2016-03-16	ACTIF	2026-07-26 22:32:01.61528
633	0641	MOUSSAOUI	CHAIMA	CQ	Chef d'équipe de laboratoires	2017-02-06	ACTIF	2026-07-26 22:32:01.61528
634	0642	HADJ DAHMEN	SIHEM	Prod Bêta	Agent centre de vignettage	2016-04-11	ACTIF	2026-07-26 22:32:01.61528
635	0643	SOUMRANI	ABDERAHMANE	Maintenance	Technicien en Maintenance	2016-05-02	ACTIF	2026-07-26 22:32:01.61528
636	0644	LAMMOUCHI	NESRINE	Prod Bêta	Conducteur machine	2016-05-02	ACTIF	2026-07-26 22:32:01.61528
637	0645	OUELHAZI	AHLEM	Prod Bêta	Conducteur Machine	2016-05-02	ACTIF	2026-07-26 22:32:01.61528
638	0646	AGREBI	MARIEM	RH	Responsable RHChargée assiduit	2016-05-03	ACTIF	2026-07-26 22:32:01.61528
639	0647	ALAYA	CHADHA	Developpement	Chef Projet Développement	2018-05-04	ACTIF	2026-07-26 22:32:01.61528
640	0648	HADDED	ABDELWAHED	CQ	Technicien de Laboratoire	2017-11-01	ACTIF	2026-07-26 22:32:01.61528
641	0649	HAMRAOUI	HICHEM	Logistique Ind	Magasinier	2016-06-15	ACTIF	2026-07-26 22:32:01.61528
642	0650	ARBI	JIHEN	Comptabilité	Comptable	2017-11-20	ACTIF	2026-07-26 22:32:01.61528
643	0651	CHERIF	SOUHEIL	Fabrication alpha	Agent de Fabrication	2016-06-23	ACTIF	2026-07-26 22:32:01.61528
644	0652	BEN AMMAR	AHMED FAROUK	Prod Bêta	Agent de Fabrication	2016-06-23	ACTIF	2026-07-26 22:32:01.61528
645	0653	CHIHAOUI	IMEN	CQ	Technicien de Laboratoire	2018-10-18	ACTIF	2026-07-26 22:32:01.61528
646	0654	ZOAUBI	HEDI	--	Agent de sécurité	2016-09-28	ACTIF	2026-07-26 22:32:01.61528
647	0655	MHETLI	GHADA	Développement	Chef Projet Développement	2017-11-13	ACTIF	2026-07-26 22:32:01.61528
648	0656	ZAOUAGHI	MERIEM	--	Agent d'environnement	2016-12-06	ACTIF	2026-07-26 22:32:01.61528
649	0657	M'NASRI	BILEL	Prod Bêta	Conducteur machine	2017-03-06	ACTIF	2026-07-26 22:32:01.61528
650	0658	ZAMALI	SAMIR	Maintenance	Agent d'entretien	2010-04-01	ACTIF	2026-07-26 22:32:01.61528
651	0659	GHARBI	ASMA	Conditionnement Alpha	Conducteur machine	2017-03-15	ACTIF	2026-07-26 22:32:01.61528
652	0660	FARHAT	AMAL	CQ	Technicien en Microbiologie	2019-01-12	ACTIF	2026-07-26 22:32:01.61528
653	0661	MECHKEN	NADIA	Achats mp	Responsable Achats	2017-05-01	ACTIF	2026-07-26 22:32:01.61528
654	0662	KHOUELFI	MOHAMED	Sécurité Groupe	Agent de sécurité	2017-05-18	ACTIF	2026-07-26 22:32:01.61528
655	0663	BOLTANE	HMIDA	CQ	Technicien Contrôle Volant	2017-07-01	ACTIF	2026-07-26 22:32:01.61528
656	0664	BEN KAHLA	NESRINE	Conditionnement Alpha	Conducteur machine	2017-07-01	ACTIF	2026-07-26 22:32:01.61528
657	0665	AOUADHI	JIHEN	Conditionnement Alpha	Conducteur machine	2017-07-01	ACTIF	2026-07-26 22:32:01.61528
658	0666	ATTAFI	MOHAMED HEDI	Maintenance	Technicien en Maintenance	2017-08-15	ACTIF	2026-07-26 22:32:01.61528
659	0667	ABIDI	HOUNAIDA	Prod Bêta	Agent de Conditionnement	2017-10-04	ACTIF	2026-07-26 22:32:01.61528
660	0668	NASRI	BECHIR	Conditionnement Alpha	Conducteur machine	2017-11-01	ACTIF	2026-07-26 22:32:01.61528
661	0669	HADJ FARHAT	BRAHIM	Div.Usine Alpha	Conducteur machine	2017-11-01	ACTIF	2026-07-26 22:32:01.61528
662	0670	BELGUESMI	DONIA	Divers condit Beta	Conducteur machine	2017-11-01	ACTIF	2026-07-26 22:32:01.61528
663	0671	KRIR	JAMEL	Gamma	Responsable production	2017-01-12	ACTIF	2026-07-26 22:32:01.61528
664	0672	CHERNI	FATMA	CG	Chargée contrôle gestion	2018-02-23	ACTIF	2026-07-26 22:32:01.61528
665	0673	BEN TAMROUT	SIRINE	Logistique Ind	Responsable Ordonnanncement&Su	2018-02-27	ACTIF	2026-07-26 22:32:01.61528
666	0674	MSATFIA	LATIF	Divers condit Alpha	Conducteur machine	2019-03-01	ACTIF	2026-07-26 22:32:01.61528
667	0675	MOHAMED AMINE	EZZINE	Fabrication alpha	Conducteur machine	2018-03-07	ACTIF	2026-07-26 22:32:01.61528
668	0676	GHANMI	FAYCEL	Logistique Ind	Responsable magasin consommabl	2018-04-14	ACTIF	2026-07-26 22:32:01.61528
669	0677	ZOUABI	WALID	Comptabilité	Comptable	2018-04-01	ACTIF	2026-07-26 22:32:01.61528
670	0678	EZZINE	DONIA	--	Directrice QSE	2018-05-02	ACTIF	2026-07-26 22:32:01.61528
671	0679	KALIA	KHALED	Div fab.Alpha	Conducteur machine	2018-07-04	ACTIF	2026-07-26 22:32:01.61528
672	0680	MABROUKI	RIM	Cont.Qualité Beta	Technicien de Laboratoire	2020-01-16	ACTIF	2026-07-26 22:32:01.61528
673	0681	NOURI	FIRAS	CQ	Technicien Controle Réception	2018-07-16	ACTIF	2026-07-26 22:32:01.61528
674	0682	KHEMILA	MOHAMED AYOU	Metrologie	Technicien QVM	2020-01-30	ACTIF	2026-07-26 22:32:01.61528
675	0683	CHEBBI	MOHAMED WEJD	Logistique Ind	Magasinier	2018-01-10	ACTIF	2026-07-26 22:32:01.61528
676	0684	HACHANA	SIHEM	AQ & HSE	Chargé validation des procédés	2018-10-01	ACTIF	2026-07-26 22:32:01.61528
677	0685	MRAYHI	ADNEN	Maintenance	Technicien en Maintenance	2018-10-01	ACTIF	2026-07-26 22:32:01.61528
678	0686	BELDI	SIHEM	Labo Alpha	Chef d'équipe	2018-10-08	ACTIF	2026-07-26 22:32:01.61528
679	0687	BEN HASSINE	AMINE	Logistique Ind	Responsable Méthodes & Planifi	2018-11-05	ACTIF	2026-07-26 22:32:01.61528
680	0688	KILANI	AYMEN	Maintenance	Technicien en Maintenance	2018-11-14	ACTIF	2026-07-26 22:32:01.61528
681	0689	KOUKI	MOHAMED	--	Agent de sécurité	2018-12-22	ACTIF	2026-07-26 22:32:01.61528
682	0690	GUEDOUAR BEN ISSMAIL	AICHA	Divers CQ Alpha	Pharmacienne responsable CQ	2019-01-28	ACTIF	2026-07-26 22:32:01.61528
683	0691	MAHJOUBI	ASMA	Commercial	Assistante commercial	2019-03-04	ACTIF	2026-07-26 22:32:01.61528
684	0692	KHELIFI	SANA	CQ	Chargée production Beta	2019-03-05	ACTIF	2026-07-26 22:32:01.61528
685	0693	LAALA	HALIMA	\N	Agent d'environnement	2019-03-22	ACTIF	2026-07-26 22:32:01.61528
686	0694	MATHLOUTHI	CHAMSEDDINE	Sécurité Groupe	Agent de sécurité	2019-06-01	ACTIF	2026-07-26 22:32:01.61528
687	0695	MABROUKI	MARWA	Gamma	cheffe de ligne	2019-06-24	ACTIF	2026-07-26 22:32:01.61528
688	0696	NAOUAR	ACHREF	--	Conducteur machine	2019-06-24	ACTIF	2026-07-26 22:32:01.61528
689	0697	RAZZEK	YASSINE	Maintenance	Chef de Projet infrastructure	2019-07-01	ACTIF	2026-07-26 22:32:01.61528
690	0698	ALOUI	RAJA	DG	Assistante de la DG & Chargée	2019-06-18	ACTIF	2026-07-26 22:32:01.61528
691	0699	CHAHBI	ICHRAK	CQ	Chargée Documentation CQ Apha	2019-07-10	ACTIF	2026-07-26 22:32:01.61528
692	0700	BEN HAMOUDA	NESRINE	Labo Alpha	Technicien de Laboratoire	2019-07-15	ACTIF	2026-07-26 22:32:01.61528
693	0701	SNOUSSI	SARRA	Developpement	Responsable de la recherche scientifiques	2019-10-01	ACTIF	2026-07-26 22:32:01.61528
694	0702	SEBAI	IMEN	MQ	Chef du Service MQ produit	2020-03-01	ACTIF	2026-07-26 22:32:01.61528
695	0703	KRICHEN	AHMED	IT	Chef du Département Systèmes d	2020-07-13	ACTIF	2026-07-26 22:32:01.61528
696	0704	MOULDI	MOHAMED AZIZ	Div fab.Alpha	Pharmacien Chargé de la Production	2020-08-17	ACTIF	2026-07-26 22:32:01.61528
697	0705	ARFAOUI	MOHAMED ALI	Fabrication alpha	Agent de Fabrication	2020-09-01	ACTIF	2026-07-26 22:32:01.61528
698	0706	BEN JRAD	HELA	Aff Règlementaires	Chargée Affaires Reglementaire	2021-09-26	ACTIF	2026-07-26 22:32:01.61528
699	0707	JMILI	ACHRAF	Sécurité	Agent de sécurité	2020-11-23	ACTIF	2026-07-26 22:32:01.61528
700	0708	RADDADI	MOHAMED SABRI	RH	Directeur Ressources Humaines	2020-11-23	ACTIF	2026-07-26 22:32:01.61528
701	0709	SOUASSIA	AMAL	CQ	Technicien de Laboratoire	2022-02-01	ACTIF	2026-07-26 22:32:01.61528
702	0710	BEJAOUI	SAMIR	Gamma	Responsable Maint- Gamma	2021-03-01	ACTIF	2026-07-26 22:32:01.61528
703	0711	SAHRAOUI	KHADOUJA	Gamma	Agent de Fabrication	2021-07-12	ACTIF	2026-07-26 22:32:01.61528
704	0712	BOLTANE	ASLEM	Prod Bêta	Conducteur machine	2021-09-06	ACTIF	2026-07-26 22:32:01.61528
705	0713	SAIDI	CHAIMA	Div.Ass Qualité	Chargée Validation des Procédés	2021-09-09	ACTIF	2026-07-26 22:32:01.61528
706	0714	GUENICHI	MARIEM	CQ	Technicien de Laboratoire	2023-09-06	ACTIF	2026-07-26 22:32:01.61528
707	0715	JAOUA	EYA	CQ	Technicien de Laboratoire	2023-09-06	ACTIF	2026-07-26 22:32:01.61528
708	0716	HAMMAMI	MARIEM	CQ	Technicien de Laboratoire	2023-06-09	ACTIF	2026-07-26 22:32:01.61528
709	0717	BEN YOUSSEF	IMEN	CQ	Technicien de Laboratoire	2021-09-13	ACTIF	2026-07-26 22:32:01.61528
710	0718	HADDAOUI	MOHAMED YASS	Div.Usine Alpha	Agent de Fabrication	2021-09-14	ACTIF	2026-07-26 22:32:01.61528
711	0719	FERSI	HAMZA	Fabrication alpha	Agent de Fabrication	2021-09-20	ACTIF	2026-07-26 22:32:01.61528
712	0720	BEN MAHMOUD	AMENI	MQ	Chargée Qualification des équi	2021-09-21	ACTIF	2026-07-26 22:32:01.61528
713	0721	SLIMANE	MOHAMED	Prod Alpha	Agent de Fabrication	2021-09-21	ACTIF	2026-07-26 22:32:01.61528
714	0722	HAMDI	KHALED	AQ & HSE	Pharmacien responsable qualité	2021-10-05	ACTIF	2026-07-26 22:32:01.61528
715	0723	FERJANI	HOUSSEM EDDI	Divers technique	Responsable Entretien général	2022-04-29	ACTIF	2026-07-26 22:32:01.61528
716	0724	KOCHTA	AMINE	Maintenance	Technicien Fluides et Climatis	2021-11-29	ACTIF	2026-07-26 22:32:01.61528
717	0725	SASSI	AYMEN	Fabrication alpha	Magasinier	2021-12-01	ACTIF	2026-07-26 22:32:01.61528
718	0726	CHIHAOUI	MAKRAM	Div fab.Alpha	Agent de Fabrication	2021-12-01	ACTIF	2026-07-26 22:32:01.61528
719	0727	HSAINI	JABER	Labo Alpha	Technicien de Laboratoire	2021-12-08	ACTIF	2026-07-26 22:32:01.61528
720	0728	AZOUZ	NOUSSAYBA	IT	Responsable Applicatif	2021-12-09	ACTIF	2026-07-26 22:32:01.61528
721	0729	AISSAOUI	MOHAMED ALI	Maintenance	Technicien Fluides et Climatis	2021-12-13	ACTIF	2026-07-26 22:32:01.61528
722	0730	DABBOUKI	NADIA	CQ	Technicien de Laboratoire	2021-12-14	ACTIF	2026-07-26 22:32:01.61528
723	0731	GUEBLAOUI	HOUSSEM	Logistique Ind	Magasinier	2021-12-16	ACTIF	2026-07-26 22:32:01.61528
724	0732	MEDFAI	SIWAR	CQ	Technicien de Laboratoire	2021-12-20	ACTIF	2026-07-26 22:32:01.61528
725	0733	BEN ZEKRI	AMENI	CQ	Technicien de Laboratoire	2021-12-23	ACTIF	2026-07-26 22:32:01.61528
726	0734	AMDOUNI	SANA	Conditionnement Alpha	Agent de Conditionnement	2021-12-25	ACTIF	2026-07-26 22:32:01.61528
727	0735	BEJAOUI	RAGHEB	Climatis & fluides	Technicien Fluides et Climatisations	2022-01-11	ACTIF	2026-07-26 22:32:01.61528
728	0736	BAHRINI	MOATEZ	Logistique Ind	Aide Magasinier	2022-01-28	ACTIF	2026-07-26 22:32:01.61528
729	0737	BOUGACHA	AHMED	MQ	Pharmacien chargé qualité prod	2022-03-01	ACTIF	2026-07-26 22:32:01.61528
730	0738	KRIBI	HOUDA	Divers condit Alpha	Agent de Fabrication	2022-03-07	ACTIF	2026-07-26 22:32:01.61528
731	0739	SAIDI	IMEN	Developpement	Technicien de Laboratoire	2022-04-01	ACTIF	2026-07-26 22:32:01.61528
732	0740	BOURAS	MARWA	Développement	Chef de Projet Développement	2022-04-04	ACTIF	2026-07-26 22:32:01.61528
733	0741	CHNITIR	MOHAMED ACHR	AQ & HSE	Ingénieur Qualification	2022-05-09	ACTIF	2026-07-26 22:32:01.61528
734	0742	JRAIDI	DALINDA	AQ & HSE	Agent d'environnement	2022-05-23	ACTIF	2026-07-26 22:32:01.61528
735	0743	MANI	TAREK	Div.Usine Beta	Pharmacien Production	2022-05-25	ACTIF	2026-07-26 22:32:01.61528
736	0744	BEN AMOR	RIHAB	CQ	Technicien de Laboratoire	2022-06-06	ACTIF	2026-07-26 22:32:01.61528
737	0745	MBARKI	CHAIMA	Logistique Ind	Chargée Méthodes & Amélioratio	2022-06-20	ACTIF	2026-07-26 22:32:01.61528
738	0746	AYADI	WAFA	Labo Alpha	Technicien Controle Qualitè	2022-07-04	ACTIF	2026-07-26 22:32:01.61528
739	0747	Braiki	Moez	Divers Fabric Beta	Agent de Fabrication	2022-07-04	ACTIF	2026-07-26 22:32:01.61528
740	0748	BHIHI	LAMIA	Prod Bêta	Agent de Fabrication	2022-07-05	ACTIF	2026-07-26 22:32:01.61528
741	0749	HAMMAMI	SALEM	CQ	Technicien Contrôle Volant	2022-08-15	ACTIF	2026-07-26 22:32:01.61528
742	0750	BEN SALEM	AHLEM	--	Chargée Management Quali Prod	2022-08-15	ACTIF	2026-07-26 22:32:01.61528
743	0751	KACHROUDI	SAWSSEN	CQ	Technicien Controle Qualitè	2022-08-15	ACTIF	2026-07-26 22:32:01.61528
744	0752	BOUTOURIA	Cyrine	Méthode et Planification	Chargée Méthodes & Améliorations	2022-08-23	ACTIF	2026-07-26 22:32:01.61528
745	0753	BOURNI	SOUMAYA	Developpement	Technicien de Laboratoire	2022-08-29	ACTIF	2026-07-26 22:32:01.61528
746	0754	JALLOUL	Imen	Div.Usine Alpha	Responsable documentation et assistante prod	2022-08-31	ACTIF	2026-07-26 22:32:01.61528
747	0756	LTAIF	MAHA	CG	Directrice contrôle de gestion	2022-10-22	ACTIF	2026-07-26 22:32:01.61528
748	0757	ZGUIMI	SAMI	Fabrication alpha	Techncien de production gamma	2022-10-25	ACTIF	2026-07-26 22:32:01.61528
749	0758	KHALDI	BESMA	Aff Règlementaires	Chargée Affaire Réglementai	2022-11-01	ACTIF	2026-07-26 22:32:01.61528
750	0759	bouaziz	mondher	DIRECTION	DIRECTION	2022-11-01	ACTIF	2026-07-26 22:32:01.61528
751	0760	HAMMAMI	TAREK	Direction	Admin	2022-11-01	ACTIF	2026-07-26 22:32:01.61528
752	0761	benayed	yosra	DIRECTION	DIRECTION	2022-11-01	ACTIF	2026-07-26 22:32:01.61528
753	0001	BAYREM	IBRAHIM	VENTE	Agent de sécurité	2025-12-11	ACTIF	2026-07-26 22:32:01.61528
754	0002	OUJI	AMIRA	ACHAT	Admin	2025-12-15	ACTIF	2026-07-26 22:32:01.61528
755	0003	CHARGUI	AFEF	VENTE	Agent de sécurité	2025-12-18	ACTIF	2026-07-26 22:32:01.61528
756	0004	CHEBBI	KHALIL	VENTE	Assistant développement analytique	2026-01-12	ACTIF	2026-07-26 22:32:01.61528
757	0005	ABIDI	ANWER	VENTE	chargé méthodes maintenance	2026-01-12	ACTIF	2026-07-26 22:32:01.61528
758	0006	IMED	YAHIAOUI	VENTE	Conducteur machine	2026-01-22	ACTIF	2026-07-26 22:32:01.61528
759	0187	Snoussi	Omar	--	Admin	2024-01-09	ACTIF	2026-07-26 22:32:01.61528
760	0456	CHERIF	HAYKEL	CQ	Technicien chargé consommables	2005-04-04	ACTIF	2026-07-26 22:32:01.61528
761	0755	SALLAMI	ASMA	--	Admin	2022-10-03	ACTIF	2026-07-26 22:32:01.61528
762	0762	ARBI	SIHEM	Direction	Chef de service commercial	1991-09-24	ACTIF	2026-07-26 22:32:01.61528
763	0763	Boudabbous	Karim	Direction	Admin	2022-11-01	ACTIF	2026-07-26 22:32:01.61528
764	0764	Jabloun	Amenallah	IT	Resp exploitation IT	2024-10-01	ACTIF	2026-07-26 22:32:01.61528
765	0765	SOUA	OUSSEMA	Technique	Directeur technique	2026-01-07	ACTIF	2026-07-26 22:32:01.61528
766	0766	Bouajila	Amani	PM	Admin	2025-09-08	ACTIF	2026-07-26 22:32:01.61528
767	0767	Hammami	Tarek (MEDICIS)	--	Directeur	2024-01-15	ACTIF	2026-07-26 22:32:01.61528
768	0768	ZOUINEKH	Slim	--	Directeur des opérat° industri	2025-05-21	ACTIF	2026-07-26 22:32:01.61528
769	0769	ALLANI	SOUHAIL	Sécurité Groupe	Directeur	2024-12-23	ACTIF	2026-07-26 22:32:01.61528
770	0770	New	Food	IT	Admin	2024-01-12	ACTIF	2026-07-26 22:32:01.61528
771	0771	OUERTANI	NARIMEN	AQ	Ingénieur HSE	2026-06-17	ACTIF	2026-07-26 22:32:01.61528
772	0772	BEN SLIMANE	MEHDI	--	Admin	2025-09-23	ACTIF	2026-07-26 22:32:01.61528
773	0773	FORMATION	ADWYA	RH	Admin	2024-02-06	ACTIF	2026-07-26 22:32:01.61528
774	0774	JARRAY	AYMEN	PROMOTION MEDICALE	DELEGUE MEDICAL	2025-12-26	ACTIF	2026-07-26 22:32:01.61528
\.


--
-- Data for Name: droits_acces; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.droits_acces (id, utilisateur_id, type_document_id, dossier_id, peut_lire, peut_ecrire, peut_supprimer, accorde_par, date_octroi, date_expiration, actif) FROM stdin;
\.


--
-- Data for Name: employes; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.employes (id, matricule, nom, prenom, fonction, site, service, date_recrutement, signataire, email, solde_conge, dernier_maj_solde_conge, etat, statut, societe, source, date_synchronisation) FROM stdin;
198	0198	SFAXI	ONS	VISITEUR MEDICAL	MARSA	VENTE	2026-04-07	1436	osfaxi@adwya.com.tn	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
90	0090	LAKHAL	NABIL	Délégué Médical	MARSA	PM	2024-12-23	1436	LAKHAL.NABIL@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
772	0590	BEN MAHMOUD CHEKIB	\N	Agent d'entretien	MARSA	IT	2024-02-01	1834	BENMAHMOUDCHEKIB@gmail.com	0.00	2023-01-19 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
773	0596	MAAYOUFI RAAFA	\N	Chargée Magasin PF	MARSA	IT	2024-02-22	0511	MAAYOUFIRAAFA@gmail.com	0.00	2023-01-25 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
774	0606	CHEBBI ALYA	\N	Agent de Saisie	MARSA	IT	2024-05-20	0903	CHEBBIALYA@gmail.com	0.00	2023-02-04 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
7	0007	ADEL	BEN REJEB	Chargé administration des ventes	MARSA	VENTE	2026-01-23	0143	ADEL.BENREJEB@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
8	0008	GARA	HANEN	Agent de conditionnement	MARSA	VENTE	2024-01-01	2149	GARA.HANEN@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
9	0009	SAIDANI	RAMZI	conducteur machine	MARSA	VENTE	2026-03-09	1929	SAIDANI.RAMZI@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
10	0010	LANDOLSI	AYMEN	Technicien de laboratoire	MARSA	VENTE	2026-03-06	1887	LANDOLSI.AYMEN@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
11	0011	FEZAI	HAMDI	Agent de fabrication	MARSA	VENTE	2026-03-10	1929	FEZAI.HAMDI@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
12	0012	HAJRI	INSAF	Technicienne de laboratoire	MARSA	VENTE	2026-03-12	1887	HAJRI.INSAF@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
13	0013	SELMI	KHAIRI	Conducteur machine	MARSA	VENTE	2026-03-23	1929	SELMI.KHAIRI@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
14	0014	KHATERCHI	RAMZI	Agent de sécurité	MARSA	VENTE	2026-03-24	9088	KHATERCHI.RAMZI@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
15	0015	KHOUILDI	RAYEN	Technicien de laboratoire	MARSA	VENTE	2026-03-30	1887	KHOUILDI.RAYEN@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
16	0016	HAMROUNI	MARWA	Technicienne de laboratoire	MARSA	VENTE	2026-03-31	1887	HAMROUNI.MARWA@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
17	0017	MOUELHI	YASSINE	Responsable AQ Système	MARSA	VENTE	2026-04-01	1594	MOUELHI.YASSINE@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
18	0018	ARFAOUI	RANIM	agent de conditionnement	MARSA	VENTE	2026-04-06	1871	ARFAOUI.RANIM@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
19	0019	BEN	MALEK  KHAWLA	Chargée RH	MARSA	VENTE	2026-04-13	1088	BEN.MALEKKHAWLA@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
20	0020	HARIZ	YASMINE	Pharmacienne responsable Qualité Fournisseurs	MARSA	VENTE	2026-04-20	1851	HARIZ.YASMINE@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
21	0021	KHAMMASSI	MOEZ	Chargé parc Auto	MARSA	VENTE	2022-05-22	9107	KHAMMASSI.MOEZ@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
22	0022	BEN	OTHMEN  SLIM	Responsable Maintenance Process	MARSA	VENTE	2026-05-11	2078	BEN.OTHMENSLIM@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
23	0023	BELHADJ	FATMA	Pharmacienne chargée MP/AC	MARSA	VENTE	2026-05-12	1887	BELHADJ.FATMA@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
24	0024	JABBARI	AHMED	Chargé de projet R & D	MARSA	VENTE	2026-04-01	1857	JABBARI.AHMED@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
25	0025	KHAMMESSI	MED ACHREF	Responsable TG & TN	MARSA	VENTE	2026-05-18	2078	KHAMMESSI.MEDACHREF@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
26	0026	AROUBI	SAMER	Chargé gestion du temps de travail	MARSA	VENTE	2026-05-22	1088	AROUBI.SAMER@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
27	0027	HASSINE	MAHA	VISITEUR MEDICAL	MARSA	VENTE	2026-05-04	1294	HASSINE.MAHA@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
28	0028	TURKI	TAREK	directeur de la promotion médicale	MARSA	PM	2024-12-23	1436	TURKI.TAREK@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
29	0029	HARRATH	TAOUIFIK	Responsable de la Formation Médicale	MARSA	PM	2024-12-23	0992	HARRATH.TAOUIFIK@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
30	0030	AFFES	CHANEZ	Chef de produits	MARSA	PM	2024-12-23	1971	AFFES.CHANEZ@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
31	0031	BEN SALAH	AHMED AMINE	Délégué Médical	MARSA	PM	2024-12-23	1300	BENSALAH.AHMEDAMINE@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
32	0032	LAKHOUA	ALI	Délégué Médical	MARSA	PM	2024-12-23	1294	LAKHOUA.ALI@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
33	0033	BEN GUIRAT	ASMA	délégué médical	MARSA	PM	2024-12-23	2109	BENGUIRAT.ASMA@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
34	0034	TRAB	DHAFER	délégué médical	MARSA	PM	2024-12-23	1358	TRAB.DHAFER@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
35	0035	GUIZANI	DORRA	Délégué Médical	MARSA	PM	2024-12-23	1300	GUIZANI.DORRA@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
36	0036	SELLAMI	FARAH	délégué médical	MARSA	PM	2024-12-23	1294	SELLAMI.FARAH@adwya.com	0.00	\N	Interne	Inactif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
37	0037	BELAID	IMEN	Délégué Médical	MARSA	PM	2024-12-23	1294	BELAID.IMEN@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
38	0038	OUERTATANI	IMEN	Délégué Médical	MARSA	PM	2024-12-23	1294	OUERTATANI.IMEN@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
39	0039	JELIDI	KHALED	Délégué Médical	MARSA	PM	2024-12-23	1300	JELIDI.KHALED@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
40	0040	BEN JMEAA	KHAOULA	Délégué Médical	MARSA	PM	2024-12-23	1300	BENJMEAA.KHAOULA@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
41	0041	YEDEAS	MARIEM	délégué médical	MARSA	PM	2024-12-23	2109	YEDEAS.MARIEM@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
42	0042	BEN HMIDA	MARWA	délégué médical	MARSA	PM	2024-12-23	2109	BENHMIDA.MARWA@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
43	0043	BEN JABEUR	MARWA	Délégué Médical	MARSA	PM	2024-12-23	1300	BENJABEUR.MARWA@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
44	0044	BOUGUERRA	NADA	délégué médical	MARSA	PM	2024-12-23	2109	BOUGUERRA.NADA@adwya.com	0.00	\N	Interne	Inactif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
45	0045	SOUKNI	NAHED	Délégué Médical	MARSA	PM	2024-12-23	1294	SOUKNI.NAHED@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
46	0046	ELKTARI	NISSAF	Délégué Médical	MARSA	PM	2024-12-23	1300	ELKTARI.NISSAF@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
47	0047	BACHA	ROUA	Délégué Médical	MARSA	PM	2024-12-23	1300	BACHA.ROUA@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
48	0048	BESSEKER	TAKWA	Délégué Médical	MARSA	PM	2024-12-23	1294	BESSEKER.TAKWA@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
49	0049	LAHIANI	TARAK	Directeur Business Unit	MARSA	PM	2024-12-23	1436	LAHIANI.TARAK@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
50	0050	ABBASSI	INES	Superviseur	MARSA	PM	2024-12-23	1971	ABBASSI.INES@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
51	0051	YAHYAOUI	MANEL	Superviseur	MARSA	PM	2024-12-23	1971	YAHYAOUI.MANEL@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
52	0052	DEROUICHE	NADRA	Chef de produits	MARSA	PM	2024-12-23	1787	DEROUICHE.NADRA@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
53	0053	GUETARI	AMIR	Délégué Médical	MARSA	PM	2024-12-23	1358	GUETARI.AMIR@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
54	0054	RHOUMA	AZZOUZI	Délégué Médical	MARSA	PM	2024-12-23	1374	RHOUMA.AZZOUZI@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
55	0055	MANSOURI	AYMEN	Délégué Médical	MARSA	PM	2024-12-23	1358	MANSOURI.AYMEN@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
56	0056	EL EUCH	HOUSSEM	Délégué Médical	MARSA	PM	2024-12-23	1374	ELEUCH.HOUSSEM@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
57	0057	HLAL	GHAZI	Délégué Médical	MARSA	PM	2024-12-23	1358	HLAL.GHAZI@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
58	0058	HAMMAMI	MAJDI	Délégué Médical	MARSA	PM	2024-12-23	1374	HAMMAMI.MAJDI@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
59	0059	NEILI	HEND	Délégué Médical	MARSA	PM	2024-12-23	1358	NEILI.HEND@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
60	0060	GARGOURI	MED ALI	Délégué Médical	MARSA	PM	2024-12-23	1374	GARGOURI.MEDALI@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
61	0061	AYARI	INES	délégué médical	MARSA	PM	2024-12-23	1638	AYARI.INES@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
62	0062	TRIKI	MAHRANE	Délégué Médical	MARSA	PM	2024-12-23	1358	TRIKI.MAHRANE@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
63	0063	KECHRID	ASMA	délégué médical	MARSA	PM	2024-12-23	1358	KECHRID.ASMA@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
64	0064	EL OUED	HAIFA	Délégué Médical	MARSA	PM	2024-12-23	1374	ELOUED.HAIFA@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
65	0065	AYACHI	MOHAMED OTHMEN	Délégué Médical	MARSA	PM	2024-12-23	1374	AYACHI.MOHAMEDOTHMEN@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
66	0066	HJIRI	MOHAMED SALAH	délégué médical	MARSA	PM	2024-12-23	1358	HJIRI.MOHAMEDSALAH@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
67	0067	KREIDI	MONIA	Délégué Médical	MARSA	PM	2024-12-23	1358	KREIDI.MONIA@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
68	0068	JAIDI	NOUHA	Délégué Médical	MARSA	PM	2024-12-23	1358	JAIDI.NOUHA@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
69	0069	JEGHAM	SABRINE	délégué médical	MARSA	PM	2024-12-23	2109	JEGHAM.SABRINE@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
70	0070	DENGUEZLI	SKANDER	Superviseur	MARSA	PM	2024-12-23	1787	DENGUEZLI.SKANDER@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
71	0071	GHORBEL	WAFI	Superviseur	MARSA	PM	2024-12-23	1787	GHORBEL.WAFI@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
72	0072	BOUSBAIE	ISLEM	Chef de produits	MARSA	PM	2024-12-23	1289	BOUSBAIE.ISLEM@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
73	0073	BEN AMMAR	MERIEM	Délégué Médical (DM)	MARSA	PM	2024-12-23	1289	BENAMMAR.MERIEM@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
74	0074	ABBASSI	MARIEM	Délégué Médical	MARSA	PM	2024-12-23	1393	ABBASSI.MARIEM@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
75	0075	AMAL ABDELJLIL	AMAL ABDELJLIL	Délégué Médical	MARSA	PM	2024-12-23	1393	AMALABDELJLIL.AMALABDELJLIL@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
76	0076	KORBI	AMAL	délégué médical	MARSA	PM	2024-12-23	1294	KORBI.AMAL@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
77	0077	HIZEM	AMENI	Délégué Médical	MARSA	PM	2024-12-23	1393	HIZEM.AMENI@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
78	0078	MTIR	CHAIMA	Délégué Médical	MARSA	PM	2024-12-23	1638	MTIR.CHAIMA@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
79	0079	BEN SAAD	MARIEM	Délégué Médical	MARSA	PM	2024-12-23	1393	BENSAAD.MARIEM@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
80	0080	HAJLAOUI	MARWEN	Délégué Médical	MARSA	PM	2024-12-23	1300	HAJLAOUI.MARWEN@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
81	0081	OUESLATI	FERDAOUS	Délégué Médical	MARSA	PM	2024-12-23	1638	OUESLATI.FERDAOUS@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
82	0082	DRIDI	ALI	Délégué Médical	MARSA	PM	2024-12-23	1393	DRIDI.ALI@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
83	0083	JENDOUBI	HAFEDH	Délégué Médical	MARSA	PM	2024-12-23	1294	JENDOUBI.HAFEDH@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
84	0084	SOLTANI	HAIFA	Délégué Médical	MARSA	PM	2024-12-23	1638	SOLTANI.HAIFA@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
85	0085	AMMAR	CYRINE	Délégué Médical	MARSA	PM	2024-12-23	1393	AMMAR.CYRINE@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
86	0086	NABLI	LAMIA	Délégué Médical	MARSA	PM	2024-12-23	1638	NABLI.LAMIA@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
87	0087	JLIDI	GHADA	délégué médical	MARSA	PM	2024-12-23	1393	JLIDI.GHADA@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
88	0088	JAMMOUSSI	NADA	délégué médical	MARSA	PM	2024-12-23	2109	JAMMOUSSI.NADA@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
89	0089	KETATA	NOUR	Délégué Médical	MARSA	PM	2024-12-23	1300	KETATA.NOUR@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
91	0091	HOUIDI	SAWSSEN	Délégué Médical	MARSA	PM	2024-12-23	1393	HOUIDI.SAWSSEN@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
92	0092	AYED	DHEKRA	Délégué Médical	MARSA	PM	2024-12-23	1393	AYED.DHEKRA@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
93	0093	KHIARI	INES	délégué médical	MARSA	PM	2024-12-23	1300	KHIARI.INES@adwya.com	0.00	\N	Interne	Inactif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
94	0094	RAJA BEN ELBAHRI	RAJA BEN ELBAHRI	Délégué Médical	MARSA	PM	2024-12-23	1638	RAJABENELBAHRI.RAJABENELBAHRI@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
95	0095	HANZOUTI	RANIA	Délégué Médical	MARSA	PM	2024-12-23	1638	HANZOUTI.RANIA@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
96	0096	KORTOBI	RYM	Délégué Médical	MARSA	PM	2024-12-23	1638	KORTOBI.RYM@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
97	0097	BOURAOUI	SAFA	Délégué Médical	MARSA	PM	2024-12-23	1408	BOURAOUI.SAFA@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
98	0098	DAHMANI	NAWEL	Délégué Médical	MARSA	PM	2024-12-23	1393	DAHMANI.NAWEL@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
99	0099	KHEDIM	SENDA	délégué médical	MARSA	PM	2024-12-23	1294	KHEDIM.SENDA@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
100	0100	MECHRI	SYRINE	Délégué Médical	MARSA	PM	2024-12-23	1638	MECHRI.SYRINE@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
101	0101	YOSRA HADJ HAMMOUDA	YOSRA HADJ HAMMOUDA	Délégué Médical	MARSA	PM	2024-12-23	1638	YOSRAHADJHAMMOUDA.YOSRAHADJHAMMOUDA@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
102	0102	BEN GUEBILA	ZOHRA	Délégué Médical	MARSA	PM	2024-12-23	1638	BENGUEBILA.ZOHRA@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
103	0103	HAMMOUDA	OLFA	Superviseur	MARSA	PM	2024-12-23	1289	HAMMOUDA.OLFA@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
104	0104	TAGHOUTI	CHIRAZ	Superviseur	MARSA	PM	2024-12-23	1436	TAGHOUTI.CHIRAZ@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
105	0105	HERMASSI	AICHA	VISITEUR PHARMACEUTIQUE	MARSA	VENTE	2024-12-23	1219	HERMASSI.AICHA@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
106	0106	BARBANA	AKRAM	Visiteur pharmaceutique	MARSA	PM	2024-12-23	1219	BARBANA.AKRAM@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
107	0107	BEN MBAREK	FAWZIA	Visiteur pharmaceutique	MARSA	PM	2024-12-23	1219	BENMBAREK.FAWZIA@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
108	0108	ABIDA	MOHAMED	Visiteur pharmaceutique	MARSA	PM	2024-12-23	1219	ABIDA.MOHAMED@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
109	0109	KOCHBATI	NAWEL	Visiteur pharmaceutique	MARSA	PM	2024-12-23	1219	KOCHBATI.NAWEL@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
110	0110	KOCHBATI	YOSRA	VISITEUR PHARMACEUTIQUE	MARSA	PM	2024-12-23	1219	KOCHBATI.YOSRA@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
111	0111	ARFAOUI	IMEN	VISITEUR MEDICAL	MARSA	\N	\N	\N	\N	\N	\N	\N	\N	\N	EXCEL	2026-07-26 21:21:50.44106
112	0112	Saadallah	Samia	VISITEUR MEDICAL	MARSA	VENTE	2026-03-01	1787	ssaadallah@adwya.com.tn	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
113	0113	Ben Msaddak	Meriem	assistante développement analytique	MARSA	Développement & Enregistrement	2025-12-01	2019	Email_user@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
114	0114	HJIRI	Salah	Délégué Médical (DM)	MARSA	VENTE	2026-04-01	1358	mhjiri@adwya.com.tn	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
115	0115	HICHRI	Sarra	Responsable Financier	MARSA	Comptabilité & Finance	2019-02-18	1828	shichri@adwya.com.tn	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
116	0116	ALLANI	SOUHAIEL	Admin	MARSA	--	2024-01-01	9077	user@adwya.tn	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
117	0117	BEN JOUDA	AZZA	Caissière	MARSA	--	2016-10-03	2009	abenjouda@adwya.com.tn	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
118	0118	MAAROUFI	YOSRA	Technicien de Laboratoire	MARSA	CQ	2023-05-15	1851	user@adwya.tn	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
119	0119	DEBBICHI	IMEN	Technicienne de Laboratoire	MARSA	Développement	2023-06-12	2019	imenedebbichi12@gmail.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
120	0120	SAIDI	NEDIA	Chargée stabilité	MARSA	CQ	2023-06-12	1887	nsaidi@adwya.com.tn	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
121	0121	SOULI	SALOUA	Chargée Hygiène	MARSA	AQ & HSE	2023-06-12	2117	ssouli@adwya.com.tn	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
122	0122	BOUGHANMI	RIM	Agent de Conditionnement	MARSA	Conditionnement Alpha	2023-07-17	2149	rymboughanmi09@gmail.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
123	0123	GHANMI	IKRAM	Responsable RH Rémunération	MARSA	RH	2023-07-17	1088	ighanmi@adwya.com.tn	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
124	0124	BEN REJEB	ADEL	Assistant commercial	MARSA	Commercial	2023-08-07	0143	arjeb@adwya.com.tn	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
125	0125	CHBICHIB	ACHREF	Responsable production	MARSA	Prod Bêta	2023-08-25	1777	achbichib@adwya.com.tn	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
126	0126	GADHGADHI	LATIFA	Agent d'environnement	MARSA	AQ & HSE	2023-09-01	2117	ssouli@adwya.com.tn	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
127	0127	ZANATI	ZINA	Agent d'environnement	MARSA	AQ & HSE	2023-09-01	2117	ssouli@adwya.com.tn	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
128	0128	HANNOUNA	MOUNIR	Responsable Parc & Support iT	MARSA	IT	2023-03-27	2138	mhannouna@adwya.com.tn	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
129	0129	MANNAI	HANEN	Agent d'environnement	MARSA	AQ & HSE	2023-09-01	2117	ssouli@adwya.com.tn	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
130	0130	SALLOUHI	SIHEM	Agent d'environnement	MARSA	AQ & HSE	2023-09-01	2117	ssouli@adwya.com.tn	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
131	0131	GADHGADHI	MOUNIR	Aide Magasinier	MARSA	Logistique Ind	2023-09-04	0511	user@adwya.tn	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
132	0132	BELGHITH	KMAR	Pharmacien Production	MARSA	Prod Bêta	2023-09-11	1819	bkmar@adwya.com.tn	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
133	0133	MEJDI	ANIS	Agent de Conditionnement	MARSA	Prod Alpha	2023-09-13	0903	user@adwya.tn	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
134	0134	MASTOURI	KAIES	Technicien Utilités ALPHA/GAMM	MARSA	Maintenance	2023-09-15	1937	mastouri.kais2022@yahoo.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
135	0135	KHEMAKHEM	EMNA	Chef de département Achats	MARSA	Achats	2023-09-25	9076	ekhemakhem@adwya.com.tn	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
136	0136	ZOUAOUI	HAZEM	Chef de Département Technique	MARSA	--	2023-10-01	1777	zouaoui.hazem@gmail.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
137	0137	ABBES	MOHAMED AMIN	Technicien de Labo	MARSA	Développement	2023-10-23	2019	abbes.amine1998@gmail.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
138	0138	MENJLI	RANIA	Technicienne de Labo	MARSA	Développement	2023-10-23	2019	menjlirania801@gmail.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
139	0139	KARAOUI	AFEF	Cheffe Département Finance et Comptabilité	MARSA	Comptabilité	2022-06-06	1828	akaroui@adwya.com.tn	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
140	0140	AYARI	JALEL	Agent de Conditionnement	MARSA	Prod Bêta	2023-10-23	1825	user@adwya.tn	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
141	0141	EL BEKRI	MOHAMED	Agent de fabrication ALPHA	MARSA	Fabrication alpha	2023-10-23	1929	midoubikri@gmail.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
142	0142	GHAZOUANI	AROUA	Technicienne de Labo	MARSA	CQ	2023-11-06	1887	benjeddouarwa@gmail.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
143	0143	ZENAIDI	AHLEM	Technicien Controle Volant	MARSA	CQ	2023-11-06	1887	zenaidi_ahlem@hotmail.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
144	0144	FEZAI	SIHEM	Technicienne de labo	MARSA	CQ	2023-11-13	1887	sihemfezai90@gmail.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
145	0145	FERCHICHI	SALMEN	Agent de conditionnement	MARSA	Fabrication alpha	2023-11-13	1929	salmengym@gmail.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
146	0146	ACHOURI	INTISSAR	Technicienne de labo	MARSA	CQ	2023-11-14	1887	intissar.achouri26@gmail.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
147	0147	ZAHRA	YOSRI	Admin	MARSA	CQ	2023-11-30	2011	yzahra@adwya.com.tn	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
148	0148	SOUA	CHIRAZ	Technicienne de labo	MARSA	CQ	2023-12-01	1887	souachiraz70@gmail.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
149	0149	BEN HAMIDA	HANEN	Agent de Conditionnement	MARSA	Prod Bêta	2023-12-04	2020	hanen.benhmida035@gmail.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
150	0150	SOULI	MAHER	Technicien	MARSA	IT	2023-01-04	1673	user@adwya.tn	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
151	0151	TBORSKI	HAITHEM	Controleur de Gestion	MARSA	CG	2023-12-18	1779	htbourski@adwya.com.tn	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
152	0152	TEZI	AMENI	Pharmacien CQ chargé des MP/AC	MARSA	Aff Règlementaires	2023-04-05	1921	faressmessaoud@gmail.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
153	0153	KAROUI	RAED	Agent de Conditionnement	MARSA	Prod Bêta	2023-05-08	2020	karoui.raed11@gmail.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
154	0154	TRABELSI	ARBIA	Technicien en Microbiologie	MARSA	CQ	2023-05-10	1887	trabelsiarbia85@gmail.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
155	0155	FERJANI	AHLEM	Technicien de Laboratoire	MARSA	CQ	2023-05-10	1887	ferjaniahlem460@gmail.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
156	0156	KHAMASSI	AMENI	Technicien de Laboratoire	MARSA	CQ	2023-05-11	1887	amenikhammassi05@gmail.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
157	0157	HAMMAMI	TAREK EXPORT	Admin	MARSA	--	2025-09-23	1922	thammami@adwya.com.tn	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
158	0158	OUESLATI	INES	First Line Manager (FLM)	MARSA	VENTE	2026-06-01	1294	Ines.oueslati@adwya.com.tn	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
159	0159	JARDAK	ZIED	DIRECTEUR DEVELOPPEMENT	JB	Développement	2024-01-01	1777	zjardak@adwya.com.tn	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
160	0160	WADDAY	ALI	Admin	MARSA	--	2025-07-01	2078	awadday@adwya.com.tn	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
161	0161	SAYEM	RYM	Délégué Médical (DM)	MARSA	VENTE	2026-05-14	1638	rym.sayem@adwya.com.tn	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
162	0162	Ziadi	Helmi	Directeur	MARSA	COM	2025-07-11	1294	helmi.ziadi@adwya.com.tn	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
163	0163	MOALLA	SANA	VISITEUR MEDICAL	AIN ZAGHOUANE	PM	2024-12-26	1436	smoalla@adwya.com.tn	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
164	0164	DAMERGI	ABDELKADER	Responsable Planification	MARSA	--	2025-07-17	2011	adamergi@adwya.com.tn	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
165	0165	HECHMI	HAMDI	Magasinier	MARSA	LOG	2025-10-22	0218	test@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
166	0166	ALOUINI	Ghada	VISITEUR MEDICAL	MARSA	VENTE	2025-08-18	1300	galouini@adwya.com.tn	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
167	0167	DRIDI	ZIED	agent de fabrication	MARSA	--	2025-06-23	1929	zdridi@adwya.com.tn	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
168	0168	Ben Rzigue	Cyrine	Délégué Médical (DM)	MARSA	PM	2025-12-01	1294	Email_user@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
169	0169	Test	RT	Admin	MARSA	--	2025-07-01	9086	nouha.khouildi@kgs.com.tn	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
170	0170	KHEMIS	KHOULOUD	Délégué Médical (DM)	MARSA	VENTE	2025-06-02	2109	kkhemis@adwya.com.tn	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
171	0171	BOUGHANMI	HANA	Admin	MARSA	--	2025-09-23	1922	hana.boughanmi@kgs.com.tn	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
172	0172	HEZZI	NAHED	Conducteur machine	MARSA	--	2025-01-10	1883	sgharbi@adwya.com.tn	0.00	\N	Interne	Actif	ARGANIA	EXCEL	2026-07-26 21:21:50.44106
173	0173	Jebri	Nadine	Assistante Développement Analytique	MARSA	Développement & Enregistrement	2025-12-01	2019	Email_user@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
174	0174	GHARBI	Molka	Pharmacovigilance Specialist and QPPV for Les laboratoires ADWYA	Charguia (Medicis)	AQ	2025-11-24	9072	molka.gharbi@medicis.tn	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
175	0175	Saihi	Ameni	Délégué Médical (DM)	MARSA	PM	2025-01-01	1358	asaihi@adwya.com.tn	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
176	0176	Ben abbes	Hatem	DELEGUE	MARSA	PM	2025-01-01	1358	hbenabbes@adwya.com.tn	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
177	0177	Makhlouf	Ahed	Délégué Médical (DM)	MARSA	VENTE	2026-05-11	2109	ahed.makhlouf@adwya.com.tn	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
178	0178	MEDDEB	IMEN	Délégué Médical (DM)	MARSA	VENTE	2026-06-01	2145	imen.meddeb@adwya.com.tn	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
179	0179	Moujahed	Ahmed	Directeur	MARSA	PROD	2023-11-07	2011	ahmed.moujehed@adwya.com.tn	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
180	0180	Triki	Farah	Délégué Médical (DM)	MARSA	PM	2025-05-01	1294	ftriki@adwya.com.tn	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
181	0181	JANDOUBI	HAMZA	Admin	MARSA	--	2025-09-23	1922	hamza.j@argania.com.tn	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
182	0182	Benismail	Ameni	Cheffe département SI	MARSA	IT	2026-06-01	9086	ameni.benismail@adwya.com.tn	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
183	0183	KOBBI	KHOULOUD	Délégué Médical (DM)	MARSA	VENTE	2026-05-04	1300	Khouloud.kobbi@adwya.com.tn	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
184	0184	Triki	Mohamed Amine	VM	MARSA	VENTE	2026-05-18	1787	Email_user@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
185	0185	AYEDI	EMNA	DELEGUE MEDICAL	CHARGUIA	PROMOTION MEDICALE	2025-12-26	1294	AYEDI.EMNA@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
186	0186	Jaziri	Aymen	Chargé support IT	MARSA	IT	2026-02-09	2138	ajaziri@adwya.com.tn	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
188	0188	X	FOOD	Admin	AIN ZAGHOUANE	IT	2024-01-12	1922	RES1@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
189	0189	Trabelsi	Nour	DELEGUE MEDICAL	MARSA	VENTE	2025-09-01	2109	nour.trabelsi@adwya.com.tn	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
190	0190	GUEZMIR	MOHAMED RIDHA	Graphic & Packaging Designer	MARSA	VENTE	2024-06-24	1436	mguezmir@adwya.com.tn	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
191	0191	Ben Saida	Myriam	Délégué Médical (DM)	MARSA	VENTE	2026-04-01	2109	mbensaida@adwya.com.tn	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
192	0192	El Ghoul	Skander	Sales and Marketing Manager	MARSA	VENTE	2026-01-01	1436	selghoul@adwya.com.tn	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
193	0193	BOUZOUITA	CHIRAZ	DELEGUE	MARSA	VENTE	2025-06-09	1638	cbouzouita@adwya.com.tn	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
194	0194	SALLEM	OLFA	Délégué Médical (DM)	MARSA	VENTE	2026-02-02	1374	osallem@adwya.com.tn	0.00	\N	Interne	Actif	--	EXCEL	2026-07-26 21:21:50.44106
195	0195	RANNA	Chaïma	VISITEUR MEDICAL	MARSA	VENTE	2025-07-28	1300	cranna@adwya.com.tn	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
196	0196	KEFI	SIWAR	DELEGUE MEDICAL	CHARGUIA	PROMOTION MEDICALE	2025-12-26	1638	KEFI.SIWAR@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
197	0197	Khouildi	Nouha	Admin	AIN ZAGHOUANE	--	2024-01-08	1922	nouha.khouildi@kgs.com.tn	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
199	0199	GHARBI	ARBI	Admin	SG	IT	2023-01-13	9086	arbi.gharbi@kilanigroupe.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
200	0200	ZAMBAA	SALMA	Financier	MARSA	--	2024-02-05	2009	szambaa@adwya.com.tn	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
201	0201	BelArbi	Wael	Admin	MARSA	ACHAT	2024-07-22	1777	wael.belarbi@adwya.com.tn	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
202	0202	kacem	Cyrine	Délégué Médical (DM)	MARSA	VENTE	2026-06-01	1219	Cyrine.kacem@adwya.com.tn	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
203	0203	KHOUDHAI	HOUSSEM	Chargé de la gestion de l’administration du personnel	MARSA	RH	2025-06-16	1088	hkoudhai@adwya.com.tn	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
204	0204	EL MIR	Nour	Respons Format° & réclamat°	MARSA	Assurances Qualité	2025-04-18	1594	nelmir@adwya.com.tn	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
205	0205	BEN SOLTAN	NESRIA	Admin	MARSA	--	2025-09-23	1922	nbensoltan@adwya.com.tn	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
206	0206	CHERIF	MEHDI	VM	AIN ZAGHOUANE	--	2024-12-24	1289	mcherif@adwya.com.tn	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
207	0207	Wiwi	Best food	Admin	AIN ZAGHOUANE	--	2024-09-17	9999	Wiwi@adwya.com.tn	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
208	0208	ZOGHLAMI	LILIA	Délégué Médical (DM)	MARSA	PM	2026-01-29	1638	lzoghlami@adwya.com.tn	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
209	0209	SAKKA	TAREK	Directeur	SG	--	2023-01-13	9076	tarek.sakka@kilanigroupe.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
210	0210	GHRISSI	Asma	Pharmacienne chargée réclamations clients	MARSA	VENTE	2026-05-01	2094	aghrissi@adwya.com.tn	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
211	0211	BEN ABDELATIF	ARIJ	Délégué Médical (DM)	MARSA	VENTE	2026-03-23	1638	aabdelatif@adwya.com.tn	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
212	0212	Hassayri	Khouloud	Admin	AIN ZAGHOUANE	IT	2024-12-06	1922	khouloud.hassayri@kgs.com.tn	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
213	0213	ALOUI	CHAIMA	DELEGUE MEDICAL	MARSA	PM	2025-02-05	1294	caloui@adwya.com.tn	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
214	0214	FTOUH	SOFIANE	Admin	MARSA	--	2025-09-23	1922	sftouh@adwya.com.tn	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
215	0215	Hamrouni	Mehdi	DELEGUE MEDICAL	MARSA	VENTE	2025-06-30	1219	mhamrouni@adwya.com.tn	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
216	0216	SELMI	MANEL	Agent de conditionnement	MARSA	Production	2025-02-04	2149	email@adwya.com	2.00	2023-01-17 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
217	0217	SAYARI	HAMZA	Technicien Fluides	MARSA	Maintenance	2025-09-01	1938	email@adwya.com	3.00	2023-01-18 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
218	0218	MHAMDI	MOHAMED	Technicien Fluide	MARSA	Maintenance	2025-09-02	1938	email@adwya.com	4.00	2023-01-19 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
219	0219	BEN FARHAT	SLIM	Chargé validation des procédées	MARSA	AQ	2025-09-30	0675	sbenfarhat@adwya.com.tn	5.00	2023-01-20 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
220	0220	CHEBBI	JASSEM	Technicien fluides	MARSA	Maintenance	2025-10-02	1938	email@adwya.com	6.00	2023-01-21 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
221	0221	SOUII	HANEN	Agent de conditionnement	MARSA	Production	2025-10-09	2020	email@adwya.com	7.00	2023-01-22 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
222	0222	OUNISSI	MOHAMED AZIZ	Agent de conditionnement	MARSA	Production	2025-10-09	2011	email@adwya.com	8.00	2023-01-23 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
223	0223	MAHDI	MED TAHA	Technicien de production	MARSA	Production	2025-10-13	1871	email@adwya.com	9.00	2023-01-24 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
224	0224	ROUAG	MALEK	Technicienne de production	MARSA	Production	2025-10-13	1871	email@adwya.com	10.00	2023-01-25 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
225	0225	ATTAYA	JIHEN	Technicienne de production	MARSA	Production	2025-10-13	1871	email@adwya.com	11.00	2023-01-26 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
226	0226	NAHDI	INES	Technicienne de production	MARSA	Production	2025-10-14	1871	email@adwya.com	12.00	2023-01-27 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
227	0227	CHEBBI	IMEN	Chargée de transport	MARSA	Transit	2025-10-20	9090	email@adwya.com	13.00	2023-01-28 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
228	0228	JRIDI	NAHED	Controleur de gestion	MARSA	Controling	2025-10-20	1779	email@adwya.com	14.00	2023-01-29 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
229	0229	CHAFFEI	IHEB	Agent de conditionnement	MARSA	Production	2025-10-22	2020	email@adwya.com	15.00	2023-01-30 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
230	0230	BOUAZZA	ZEINEB	Agent de conditionnement	MARSA	Production	2025-11-07	2020	email@adwya.com	17.00	2023-02-01 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
231	0231	JOUINI	RAMI	Agent de fabrication	MARSA	Production	2025-11-12	1929	email@adwya.com	18.00	2023-02-02 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
232	0232	HEDFI TRILLA	CHAIMA	Comptable	MARSA	Comptabilité & Finances	2025-11-12	1799	email@adwya.com	19.00	2023-02-03 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
233	0233	GUESMI	BASSEM	Agent de conditionnement	MARSA	Production	2025-11-21	2020	email@adwya.com	20.00	2023-02-04 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
234	0234	NAFTI	FAKHREDDINE	Agent de conditionnement	MARSA	Production	2025-11-27	2149	email@adwya.com	21.00	2023-02-05 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
235	0235	BEN SAAD	AZER	Agent de conditionnement	MARSA	Production	2025-11-28	2020	email@adwya.com	22.00	2023-02-06 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
236	0236	BEN ALI	AMENI	Pharmacienne Assistante Production	MARSA	Production	2025-12-01	2149	email@adwya.com	23.00	2023-02-07 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
237	0237	OUNI	SEIFEDDINE	Agent de fabrication	MARSA	Production	2025-12-03	1929	email@adwya.com	24.00	2023-02-08 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
238	0238	NOURI	SDIRI	Agent de conditionnement	MARSA	Production	2025-12-03	2020	email@adwya.com	25.00	2023-02-09 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
239	0239	SOUALHIA	DALEL	Responsable AQ produit	MARSA	--	2025-12-04	1594	dsoualhia@adwya.com.tn	26.00	2023-02-10 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
240	0240	CHAABANI	WAHID	Technicien maintenance Process	MARSA	Maintenance	2025-09-01	2146	useradwya@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
241	0241	SAKKA	KHALED	Technicien process	MARSA	Maintenance	2025-11-11	2146	useradwya@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
242	0242	SAIDENI	SALIHA	Agent d'environnement	MARSA	MAQ & HSE	2024-01-11	2117	useradwya@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
243	0243	AMDOUNI	FATHIA	Agent d'environnement	MARSA	MAQ & HSE	2023-01-17	2117	useradwya@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
244	0244	GHAZOUANI	SAWSEN	Agent d'environnement	MARSA	MAQ & HSE	2023-08-21	2117	useradwya@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
245	0245	YAHIAOUI	RIM	Agent d'environnement	MARSA	MAQ & HSE	2023-09-08	2117	useradwya@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
246	0246	AIJI	MABROUKA	Agent d'environnement	MARSA	MAQ & HSE	2024-02-01	2117	useradwya@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
247	0247	ZRIBI	FATHI	Agent d'environnement	MARSA	MAQ & HSE	2025-02-26	2117	useradwya@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
248	0248	NASRI	MOURAD	Agent d'environnement	MARSA	MAQ & HSE	2024-09-04	2117	useradwya@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
249	0249	GUIZENI	SENDA	Agent d'environnement	MARSA	MAQ & HSE	2024-03-07	2117	useradwya@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
250	0250	RAGRAGUI	FATMA	Agent d'environnement	MARSA	MAQ & HSE	2024-12-20	2117	useradwya@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
251	0251	BEN JALEL	JALILA	Agent d'environnement	MARSA	MAQ & HSE	2025-03-03	2117	useradwya@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
252	0252	BEN ZENETI	MED ALI	Agent d'environnement	MARSA	MAQ & HSE	2025-04-23	2117	useradwya@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
253	0253	GADHOUM	CHAIMA	Agent d'environnement	MARSA	MAQ & HSE	2025-05-12	2117	useradwya@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
254	0254	CHERNI	SONIA	Agent d'environnement	MARSA	MAQ & HSE	2025-05-20	2117	useradwya@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
255	0255	HADDED	DHRAIFA	Agent de conditionnement	MARSA	Conditionnement Alpha	2024-12-01	2149	TMARZOUK@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
256	0256	JLASSI	NAHLA	Conducteur machine	MARSA	Conditionnement Alpha	2024-12-13	2149	jlassinahla877@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
257	0257	SAHRAOUI	MOUIN	Agent de conditionnement	MARSA	--	2024-12-13	2020	user@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
258	0258	ZAOUI	SALEM	Chef de Projet Process	MARSA	PMO	2024-12-16	2078	szaoui@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
259	0259	MGHAIETH	BALKIS	Responsable  Validation	MARSA	--	2024-12-16	0675	mbalkis@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
260	0260	JAMAI	SOUMAYA	Agent de fabrication	MARSA	Fabrication alpha	2024-12-20	2149	user@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
261	0261	FEZAI	AZIZA	Agent de fabrication	MARSA	Fabrication alpha	2024-12-27	2149	fezaiaziza572@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
262	0262	NAFFETI	AHLEM	Agent de fabrication	MARSA	Gamma	2025-01-02	1871	user@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
263	0263	KHELIFI	OUSSAMA	Admin	MARSA	CG	2025-01-21	1779	user@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
264	0264	BEN SAID	RANIA	Admin	MARSA	Sécurité Groupe	2025-01-01	9088	bensaidr621@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
265	0265	AUBICHE	MOUNIRA	Agent de sécurité	MARSA	Sécurité Groupe	2025-01-22	9088	aubichemounira@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
266	0266	HAMDANI	CHARFEDDINE	Chef secteur ALPHA	MARSA	Fabrication alpha	2004-07-26	2149	chamdeni@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
267	0267	HAMDANI	MONCEF	Conducteur machine	MARSA	Fabrication alpha	2018-10-29	2020	moncefhamdani958@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
268	0268	TRAD	AMAL	Responsable Achat	MARSA	Achats	2025-02-03	1831	atrad@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
269	0269	BOUZID	SOUHIR	Chargée Qualité Système CQ	MARSA	CQ	2025-02-03	1887	sbouzidi@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
270	0270	BEDOUI	MOHAMED ARBI	Technicien main energétique	MARSA	Maintenance	2010-09-20	1938	bedouimed422@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
271	0271	KEFI	ALI	Technic Utilité fluide process	MARSA	Maintenance	2011-05-16	1938	kefiali1919@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
272	0272	KHADHRAOUI	YASSINE	Technicien Utilité fluide	MARSA	Maintenance	2017-12-04	1938	yassinekhadraoui07@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
273	0273	RIAHI	WEJDEN	Assistante commerciale	MARSA	COM	2025-02-18	0143	wriahi@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
274	0274	BESSADOK	MEJDI	Admin	MARSA	--	2025-02-24	1689	mbessadok@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Inactif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
275	0275	BOUSLAH	ZIED	Controleur de gestion	MARSA	CG	2023-09-18	1779	zbouslah@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
276	0276	ZAAFOURI	RABEH	Magasinier	MARSA	Logistique Ind	2025-03-03	0511	zaafourirebah@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
277	0277	GHOUMA	SOFIEN	Technicien Fluides	MARSA	Maintenance	2025-03-03	1938	sofienghouma896@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
278	0278	HAMMAMI	HASSEN	Technicien de maint process	MARSA	Maintenance	2025-03-03	2146	hammami.hassen.nat@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
279	0279	GUIZA	HAMZA	Technicien Process	MARSA	Maintenance	2025-03-06	2146	hamzaguiza444@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
280	0280	GATRI	MOHAMED NACEUR	Technicien utilité fluide	MARSA	Maintenance	2025-03-06	1938	gatrimohamednaceur01@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
281	0281	DEBIBI	HAYTHEM	Assistant logistique	MARSA	Logistique Ind	2025-03-10	2011	hdebibi@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
282	0282	BOUALI	MAJDEDDINE	Agent de fabrication	MARSA	Fabrication alpha	2025-03-17	1819	majdeddinebouali@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
283	0283	ZOGHBI	OLFA	Chargée rédaction des APR	MARSA	Assurances Qualité	2025-04-07	2094	ozoghbi@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
284	0284	MOUSSA	ACHREF	Agent de fabrication	MARSA	Fabrication alpha	2025-04-10	1929	user@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
285	0285	MISSAOUI	AMINA	Responsable Qualité Production	MARSA	Fabrication alpha	2025-05-05	1819	user@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
286	0286	DOUIHCH	SARRA	Chargée de projet	MARSA	Développement	2025-05-05	1857	sdouihech@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
287	0287	BACCOURI	RAMZI	Responsable TG & TN	MARSA	Maintenance	2025-05-12	2078	rbaccouri@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
288	0288	ZAALOUNI	SABER	Technicien polyvalent	MARSA	Maintenance	2025-05-12	2006	saberzaalouni557@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
289	0289	MEZRIGUI	HATEM	Agent polyvalent TG & TN	MARSA	Maintenance	2025-05-12	2151	user@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
290	0290	RHAIEM	SARRA	Responsable Qualité Fournisseu	MARSA	--	2025-05-15	2020	srhaiem@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
291	0291	EL KHOUJA	SARRA	Chargée Change control & CAPA	MARSA	Développement	2022-11-01	2094	selkhouja@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
292	0292	BEN SLIMEN	FARAH	Assistante Développement Validation Analytique	MARSA	Développement	2024-04-01	2019	benslimenfarah19@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
293	0293	BOUSSALEM	DORRA	assistante Développement Analytique	MARSA	Développement	2016-02-01	2019	dorra.boussalem@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
294	0294	YARMANI	SAMEH	Assistante Développement Validation Analytique	MARSA	Développement	2025-04-07	2019	samehirmani@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
295	0295	ARFAOUI	HOUSSEMEDDINE	Superviseur laboratoire	MARSA	Développement	2021-08-16	2019	HEDDINEARFAOUI@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
296	0296	NEFFATI	ZEINEB	Responsable laboratoire	MARSA	Développement & Enregistrement	2001-01-09	2019	zneffeti@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
297	0297	BEL HAJ BRAIEK	MARWA	Responsable de projet TERIAK	MARSA	Développement	2021-07-12	1857	mbelhajbraik@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
298	0298	HARBAOUI	AMEL	Responsable Qualité, Coordination projet et TT	MARSA	Développement	2016-04-11	1857	aharbaoui@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
299	0299	AISSAOUI	MAYSSA	Responsable Affaires Réglementaires	MARSA	Développement	2022-10-10	2149	maissaoui@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
300	0300	SOUIDI	FAROUK	APPROVISIONNEUR ACHAT PM	MARSA	Achats	2024-05-23	0446	tdaly@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
301	0301	BEN AOUIENE	AHMED	Chargé Planification & méthode	MARSA	Maintenance	2024-05-27	1937	bahja.gouissem2023@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
302	0302	KACHIE	WIEM	Agent de fabrication	MARSA	Conditionnement Alpha	2024-05-30	2149	kachiewiem@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
303	0303	SAIDI	SABRINE	Magasinier	MARSA	AQ & HSE	2024-06-03	0218	ssabrine@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
304	0304	FERJENI	BILEL	Technicien de Maintenance	MARSA	Maintenance	2024-06-07	2146	ferjeni_bilel@hotmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
305	0305	TOUMI	MOHAMED	Responsable Trésorerie	MARSA	Finance	2024-06-10	1016	dtnani@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
306	0306	BACCOUCHE	LATIFA	Agent d'environnement	MARSA	AQ & HSE	2024-06-18	1886	rimturky@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
307	0307	JENDOUBI	YASSINE	Technicien Support IT	MARSA	IT	2024-06-24	1673	akrichen@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
308	0308	SAOUDI	NEJIBA	Agent de nettoyage	MARSA	AQ & HSE	2024-07-01	1906	ssouli@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
309	0309	ALIANI	RAHMA	Technicienne HSE	MARSA	AQ & HSE	2024-07-15	2117	raliani@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
310	0310	ABIDLI	MALEK	Technicien de Production	MARSA	Gamma	2024-08-12	1871	mbenghanem@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
311	0311	FATTOUM	MARWEN	Technicien de Laboratoire	MARSA	CQ	2024-08-12	1887	marouen.fattoum@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
312	0312	BOURAOUI	TANSIM	Agent de conditionnement	MARSA	Prod bêta	2024-08-14	1929	bouraouitansim617@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
313	0313	HAMDI	WALID	Agent de sécurité	MARSA	Sécurité Groupe	2024-08-01	9088	hamdiinfo74@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
314	0314	HAMMAMI	FIRAS	Controleur de Gestion	MARSA	CG	2020-11-16	1779	fhammemi@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
315	0315	ZAGHDOUDI	AYOUB	Agent de Fabrication	MARSA	Fabrication alpha	2024-08-27	1929	sameh_hkiri@yahoo.fr	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
316	0316	HARIZI	NAJEH	Technicienne de saisie	MARSA	Conditionnement Alpha	2024-08-27	2149	nhrizi@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
317	0317	BEN ZAHI	MED AYMEN	Technicien de Maintenance	MARSA	Maintenance	2024-09-09	1937	benzahimedaymen@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
318	0318	DRIDI	MAYSSA	Chargée efficacité énergétique	MARSA	Maintenance	2024-09-09	1937	mdridi@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
319	0319	BEN GAYES	MARIEM	Responsable méthodes & amélior	MARSA	Logistique Ind	2024-09-17	0511	mgayes@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
320	0320	GADHGADHI	KHALED	Magasinier	MARSA	Logistique Ind	2024-09-23	0218	kgadhghadhi@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
321	0321	JOMLI	EYA	Chargée validation	MARSA	AQ & HSE	2024-09-25	0675	ejomli@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
322	0322	MESSOUD	FARES	Responsable affaires réglement	MARSA	Aff Règlementaires	2024-10-01	1014	fmessaoud@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
323	0323	MANNAI	NASSAR	Technicien de maint process	MARSA	Maintenance	2024-10-01	1937	nassarmanai19@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
324	0324	MESSAOUDI	YASSINE	Conducteur machine Alpha	MARSA	Prod bêta	2012-07-18	1929	masoudi.yesine@icloud.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
325	0325	HAMMEL	NABIHA	Chef secteur BETA	MARSA	Prod bêta	2000-09-04	2020	nhammel@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
327	0327	HAKIMI	BOCHRA	agent d'environnement	MARSA	AQ & HSE	2024-10-01	2117	ssouli@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
328	0328	MOHAMED	IMEN	Agent de conditionnement	MARSA	AQ & HSE	2024-10-01	2149	rimturky@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
329	0329	ABDELMALEK	CHAMSEDDINE	Agent de fabrication	MARSA	Fabrication alpha	2024-10-15	1929	chamsid@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
330	0330	HKIRI	SAMEH	Admin	MARSA	PROD	2024-10-16	2149	shkiri@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
331	0331	SEBTI	YASSINE	Technicien de maint process	MARSA	Maintenance	2010-01-01	2146	yassine.sebti@yahoo.fr	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
332	0332	HAKIMI	HATEM	Agent de fabrication	MARSA	Fabrication alpha	2024-10-28	1929	sameh_hkiri@yahoo.fr	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
333	0333	MAAOUI	EMNA	Agent de conditionnement	MARSA	Prod Bêta	2024-10-28	2020	maaouiemna0@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
334	0334	YARMENI	MARWA	Agent de conditionnement	MARSA	Prod Bêta	2024-11-04	2020	kmar.belguith29@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
335	0335	SOUISSI	IMEN	Technicienne de Labo Dévelop	MARSA	Développement	2024-11-05	2019	imensouissi40@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
336	0336	HAKIRI	AMAL	Responsable Méthodes maintena	MARSA	Maintenance	2022-03-21	2078	ahkiri@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
337	0337	GOUISSEM	BAHJA	Chef de département Technique	MARSA	Maintenance	2024-11-18	1777	bgouissem@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
338	0338	CHEMSSI	KHALIL	Responsable fluide	MARSA	Maintenance	2024-11-18	2078	kchemssi@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
339	0339	CHAMMAKHI	SKANDER	Responsable Fluide, TN & TG	MARSA	Maintenance	2024-11-18	1937	bahja.gouissem2023@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
340	0340	WERHANI	ELYES	Magasinier	MARSA	Logistique Ind	2024-11-18	0511	melkamel@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
341	0341	LTAIF	MAROUA	Chargée magasin PF	MARSA	Logistique industriel	2024-12-10	0511	melkamel@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
342	0342	ISSAOUI	MOHAMED	Chargé magasin PF	MARSA	Logistique industriel	2024-12-02	0218	issaouimohameddd@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
343	0343	HAJJEJI	ABDELBARI	Magasinier	MARSA	Logistique industriel	2024-12-02	0218	ajeziri@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
344	0344	OUERTATANI	KAOUTHER	Admin	MARSA	--	1990-09-07	1721	khamdi@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
345	0345	ESSID	SIHEM	Chef de Ligne	MARSA	Prod Bêta	1990-09-05	1825	sihemessid056@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
346	0346	BERRICHE	SAMI	Conducteur machine	MARSA	Prod Bêta	1990-09-24	1819	barchoumi0000@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
347	0347	BEN HMIDA	RAJA	Chef de ligne	MARSA	Prod Bêta	1990-12-05	1825	nrgharbi@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
348	0348	HADDAD	MED FADHEL	Responsable du magasin PF Beta	MARSA	--	1991-08-27	0218	mhaddad@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
349	0349	NEHDI	MOURAD	Chargé reprographie	MARSA	AQ & HSE	1991-10-01	1594	MNEHDI@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
350	0350	ANDERI	HEJER	Resp- Data Base & Analyse de l	MARSA	CG	1992-02-12	1779	handari@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
351	0351	DAHMEN	MOHAMED RIDH	Chef de Ligne	MARSA	Condit Sirop liquide-MAR	1992-02-19	0311	mridhadahmen308@gmail.com	0.00	2023-01-15 00:00:00	Inactif	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
352	0352	JAZIRI	AMEL	Coordinatrice logistique indus	MARSA	--	1993-03-05	2011	ajeziri@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
353	0353	MAAMER	MOHAMED LAHB	Responsable du magasin PF Alph	MARSA	Logistique Ind	1992-10-08	0511	mmaamer@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
354	0354	MESSAOUDI	ADEL	chargé TRS	MARSA	--	1992-09-14	1929	AMASSOUDI@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
355	0355	BEN CHAIFA	NAIMA	Agent d'environnement	MARSA	AQ & HSE	1992-09-24	1886	rimturky@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
356	0356	RIFI GHARBI	RIADH	Assistant Production	MARSA	--	1993-04-05	0535	rgharbi@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
357	0357	RIAHI	HAYET	Chargée de Revue des dossiers	MARSA	MQ	1993-09-06	0648	hriahi@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
358	0358	KHEMIRI	SOFIANE	Conducteur machine	MARSA	Prod Bêta	1993-07-16	1825	sofyen117@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
359	0359	SGHIRI	NEJIA	Agent de Conditionnement	MARSA	Prod Alpha	1993-07-22	0903	sghirinejet@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
360	0360	BOURCHID	ADEL	Technicien Controle Réception	MARSA	Cont.Qualité beta	1993-07-26	1635	bourchideadil@gmail.com	0.00	2023-01-15 00:00:00	Inactif	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
361	0361	LOUFINI	SAMIA	Chef secteur	MARSA	AQ & HSE	1993-07-30	2094	sloufini@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
362	0362	CHERIF	ADNENE	Chef secteur	MARSA	--	1993-09-17	2020	acherif@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
363	0363	B.HASSEN	MOEZ	Chef de Ligne	MARSA	Prod Bêta	1993-10-04	1825	kmar.belguith29@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
364	0364	ZARROUK	ABDELKRIM	Coordinateur Production Gamma	MARSA	--	1993-10-25	1871	azarrouk@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
365	0365	JALGHIT	NIZAR	RESPONSABLE MAGASIN PF	MARSA	--	1993-10-26	0218	njalghit@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
366	0366	NABOULTANE	MEJDI	Technicien QVM	MARSA	--	1994-06-08	0675	mnaboltane@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
367	0367	SOLTANI	NAOUFEL	Responsable maintenance alpha	MARSA	Maintenance	1994-06-14	1834	NSOLTANI@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
368	0368	BOURAOUI	KHEMAIS	Chef Atelier	MARSA	Fabrication alpha	1994-07-27	1819	hjemaa@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
369	0369	BABAI	SONIA	Chargée de la Revue des dossie	MARSA	AQ & HSE	1994-07-27	2094	sbabay@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
370	0370	KAHLAOUI	HAMDA	Chef Atelier	MARSA	Prod Alpha	1994-08-16	0903	kahlaouihamda1@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
371	0371	OUASLI	SALOUA	Agent de Conditionnement	MARSA	Conditionnement Alpha	1994-09-02	1819	waslisalwa802@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
372	0372	JAAFAR	SADIKA	Responsable Archive Qualité	MARSA	CQ	1994-09-06	1594	sjaafar@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
373	0373	MELLITI	FAIZA	Responsable service transit &	MARSA	Achats	1994-09-12	9090	fmelliti@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
374	0374	ABDRABBA	AHLEM	Assistante admin gestion parc auto	MARSA	Exploitation & Gestion de Site	1994-10-13	0524	aabdrabbou@adwya.com.tn	0.00	2023-01-15 00:00:00	Inactif	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
375	0375	ELKHALFI	OLFA	Chargée Commerciale	MARSA	--	1994-11-02	1686	okhalfi@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
376	0376	NAOUAR	MUSTAPHA	Chef Atelier	MARSA	Prod Alpha	1995-01-30	0903	Hela.naouar21@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
377	0377	RAJHI	BEYA	Responsable achats locaux	MARSA	Achats	1995-02-14	1831	brajhi@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
378	0378	JEMAA	HASSEN	Chef secteur	MARSA	Fabrication alpha	1995-03-09	1929	hjemaa@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
326	0326	RABAH	EMTIEZ	Admin	MARSA	--	2024-10-08	1594	donia.ezzine@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
379	0379	JERBI	NEJLA	Agent de Conditionnement	MARSA	Conditionnement Alpha	1995-03-09	2149	TMARZOUK@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
380	0380	KANZARI	LAMIA	Chargée de la Revue des dossie	MARSA	AQ & HSE	1995-03-23	2094	lkanzari@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
381	0381	JELASSI	MEJDA	Agent d'accueil & bureau d'ord	MARSA	DG	1995-03-24	1655	accueil@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
382	0382	HENDAOUI	RAHIMA	Responsable coordination&améli	MARSA	CQ	1995-04-20	1851	yzahra@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
383	0383	DRIDI	TOUNES	Conducteur machine	MARSA	Conditionne Blistère 3-IMA.130	1995-04-26	1675	njalghit@adwya.com.tn	0.00	2023-01-15 00:00:00	Inactif	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
384	0384	HASNI	SAMI	Conducteur machine	MARSA	Conditionnement Alpha	1996-06-11	2149	hosnisami506@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
385	0385	AYACHI	REKAYA	Responsable Appels d'offres	MARSA	COM	1995-06-12	0143	rayachi@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
386	0386	BRAHMI	CHOKRI	Responsable Sûreté	MARSA	Exploitation & Gestion de Site	1995-09-19	0524	cbrahmi@adwya.com.tn	0.00	2023-01-15 00:00:00	Inactif	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
387	0387	DALY	TAREK SLIM	Chef du département achats	MARSA	--	1995-10-04	9076	tdaly@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
388	0388	LOUKIL	AMEL	Responsable Labo Analytique Al	MARSA	CQ	1995-10-02	1887	aloukil@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
389	0389	BELGASMI	MONGI	Chef Secteur Magasin PF Alpha	MARSA	Logistique Ind	1996-01-22	0511	melkamel@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
390	0390	BEN AMMAR	LOKMEN	Technicien assistant responsab	MARSA	Maintenance	1997-04-14	1937	bahja.gouissem2023@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
391	0391	BHIHI	HMAIED	Agent technique	MARSA	Maintenance	1997-01-24	2151	bhihihmaid97@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
392	0392	BHIHI	MOURAD	Admin	MARSA	--	1996-01-25	1937	bahja.gouissem2023@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
393	0393	BENI AMOR	ADEL	Conducteur machine	MARSA	Prod Alpha	1996-03-21	0903	ba8049594@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
394	0394	JABRI	NOUREDDINE	Chef Atelier	MARSA	Fabrication alpha	1996-03-22	2149	jabrinoureddine856@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
395	0395	BARHOUMI	TOUHEMI	Admin	MARSA	--	1997-04-08	1937	bahja.gouissem2023@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
396	0396	EL KHAMASSI	KARIM	Technicien HSE	MARSA	AQ & HSE	1996-04-09	2117	kkhammassi@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
397	0397	SOUMRANI	KAMEL	chauffeur coursier	MARSA	Serv.généraux	1996-08-12	0524	somranikamel079@gmail.com	0.00	2023-01-15 00:00:00	Inactif	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
398	0398	EL KAMEL	MOHAMED	Admin	MARSA	--	1996-09-24	1777	melkamel@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
399	0399	CHAFCHAR	TIJANI	Responsable de la Gestion Cons	MARSA	CQ	1997-02-03	1887	tchafchar@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
400	0400	EL MATERI	TAREK	Directeur exploitation du patrimoine	MARSA	Site	1997-06-02	9076	telmateri@adwya.com.tn	0.00	2023-01-15 00:00:00	Inactif	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
401	0401	CHIHI	SAFIA	Agent d'environnement	MARSA	AQ & HSE	1997-06-30	1886	aloukil@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
402	0402	GHARBI	SELMA	Responsable formation opératio	MARSA	--	1997-07-22	1819	sgharbi@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
403	0403	BOUSLIMI	MAHER	Chef de Ligne	MARSA	Conditionnement Alpha	1997-05-10	0535	sgharbi@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
404	0404	BELGUASMI	TAOUFIK	Chef Atelier	MARSA	Fabrication alpha	1997-09-12	1929	taoufikbelguesmi23@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
405	0405	MNASSERI	AZIZA	Conducteur machine	MARSA	Fabrication alpha	1997-10-31	2149	mhiriaichoucha@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
406	0406	MANNAI	MONGIA	Chef de secteur	MARSA	Conditionne Blistère 3-IMA.130	1997-11-04	0311	mmanai@adwya.com.tn	0.00	2023-01-15 00:00:00	Inactif	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
407	0407	MARROUCH	HAYET	Agent de Conditionnement	MARSA	Conditionnement Alpha	1997-11-06	2149	Awebmatmati@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
408	0408	KHALDI	NAJET	Agent de Conditionnement	MARSA	Conditionnement Alpha	1997-11-11	0535	sgharbi@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
409	0409	GUABSI	LAMIA	Agent de Conditionnement	MARSA	Conditionnement Alpha	1997-11-12	1819	gabsilamia588@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
410	0410	NEFZI	NAJOUA	Agent de Conditionnement	MARSA	Conditionnement Alpha	1997-11-17	2149	TMARZOUK@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
411	0411	BEN MBAREK	MOHAMED ALI	Responsable Magasin Technique	MARSA	--	1997-12-01	1937	mbenmbarek@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
412	0412	ZAOUI	KHAMISSA	Chargée de la gestion administ	MARSA	RH	1998-01-12	1088	kzaoui@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
413	0413	GHARBI	MEJDI	Technicien en Maintenance	MARSA	Maintenance	2008-09-01	1834	gharbimejdi20@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
414	0414	SELLAMI	BESMA	Chargée de Revue de Dossier	MARSA	AQ & HSE	1998-01-12	2094	bsellami@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
415	0415	MRAIHI	MONIA	Chargée de Revue des dossiers	MARSA	AQ & HSE	1998-01-20	2094	mmraihi@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
416	0416	MAROUANI	MOUNIRA	Responsable AQ Système	MARSA	--	1998-06-01	1594	mmarouani@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
417	0417	ANDOULSI	WALID	Chef D'équipe Contrôle Récepti	MARSA	CQ	1998-02-19	1887	wandolsi@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
418	0418	GHARSALLI	MONGI	Agent Centre de Vignettage	MARSA	Conditionnement Alpha	1998-03-02	2149	gharsallimongi69@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
419	0419	ANNABI	BARHOUMI	Technicien Controle Réception	MARSA	CQ	1998-03-02	1887	bannebi73@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
420	0420	CHARNI	SAMIA	Magasinier	MARSA	Logistique Ind	1998-03-03	0218	scherni@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
421	0421	OUELHAZI	MONDHER	Admin	MARSA	RH	1998-03-30	1088	mouelhazi@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
422	0422	MANSOURI	AMEL	Directrice gestion des projets	MARSA	--	1998-05-18	1777	amansouri@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
423	0423	OURABI	HAJER	Chargée gestion de la document	MARSA	AQ & HSE	1998-06-08	1594	hourabi@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
424	0424	RHAYEM	MOHAMED ALI	Responsable des APR	MARSA	Assurances Qualité	1998-06-23	2094	mrhaiem@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
425	0425	LAROUSSI	NADA	Chargée des articles de condit	MARSA	Développement & Enregistrement	1998-09-17	1857	nlaroussi@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
426	0426	BEN MESSAOUD	MED ALI	Chef de Ligne	MARSA	Conditionnement Alpha	1998-10-19	2149	mohamedalibenmassoud24@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
427	0427	SAIDANI	KAMEL	Responsable Contole Volant Alp	MARSA	CQ	1998-10-26	1887	KSAIDANI@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
428	0428	HAFFANI	MAHA	Responsable Metrologie	MARSA	AQ & HSE	1998-11-03	1594	mhaffani@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
429	0429	NAFFETI	RADHIA	Resp- Forma intra-laboratoire	MARSA	CQ	1999-04-20	1851	rnefati@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
430	0430	HAMOUDA	TAHER	Chef d'équipe laboratoire	MARSA	CQ	1999-04-20	1887	thamouda@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
431	0431	GASSA	BELHASSEN	Agent de Fabrication	MARSA	Fabrication alpha	1999-09-13	1929	belhssengassa@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
432	0432	SALHI	SAMIR	Technicien Controle Réception	MARSA	CQ	1999-09-16	1887	salhisamir.0693@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
433	0433	BEN CHEIFA	HANEN	Conducteur machine	MARSA	Conditionnement Alpha	1999-09-20	2149	bencheifahanan1976@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
434	0434	AMRI	ANOUAR	Conducteur machine	MARSA	Conditionnement Alpha	1999-09-21	2149	anouaramri684@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
435	0435	TOUIL	WAFA	Responsable du suivi des chang	MARSA	--	2000-02-07	1594	wtouil@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
436	0436	MAJBOUR	SOUMAYA	Standardiste	MARSA	Exploitation & Gestion de Site	2000-11-26	0524	soumaya.malek12@gmail.com	0.00	2023-01-15 00:00:00	Inactif	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
437	0437	AMRI	MOEZ	Chef de Ligne	MARSA	Conditionnement Alpha	2000-11-01	2149	moezamri78@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
438	0438	SALLEMI	ZINE	Conducteur machine	MARSA	Conditionnement Alpha	2000-11-01	2149	salamizine4@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
439	0439	MNASRI	ZAINEB	Conducteur machine	MARSA	Fabrication alpha	2001-03-27	2149	mnasrizaineb75@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
440	0440	TRABELSI	WAFA	Chef de Ligne	MARSA	Conditionnement Alpha	2001-03-27	2149	TMARZOUK@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
441	0441	BHIHI	KARIM	Agent de Fabrication	MARSA	Fabrication alpha	2001-05-02	1929	HJEMAA@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
442	0442	BELHADJ	OLFA	Conducteur machine	MARSA	Conditionnement Alpha	2001-05-07	2020	TMARZOUK@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
443	0443	HAMROUNI	HEDI	Responsable magasin MP/AC Béta	MARSA	--	2001-08-02	0218	hhamrouni@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
444	0444	HMIDI	ADEL	Chef de Ligne	MARSA	Conditionnement Alpha	2001-09-03	2149	hmidiadel033@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
445	0445	ZEYDI	ELYES	chauffeur coursier	MARSA	Parc Auto	2001-09-04	9107	ezaidi@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
446	0446	AMRI	WALID	Responsable documentat° & arch	MARSA	DG	2001-09-04	1655	wamri@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
447	0447	HMIDA	HAMLI	Manutentionnaire	MARSA	MQ	2001-09-26	1594	hssinehm678@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
448	0448	REZGUI	NEJMA	Chargée documentation CQ bêta	MARSA	CQ	2002-01-07	1887	nrezgui@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
449	0449	AYADI	AFEF	Chargée gestion de la document	MARSA	AQ & HSE	2001-09-13	1594	aayadi@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
450	0450	BOUCHAKOUR	HOUDA	Chef de Ligne	MARSA	Prod Bêta	2002-03-02	2020	houdabouchakour77@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
451	0451	KILANI	YOSR	Chef d'équipe laboratoire	MARSA	CQ	2002-10-09	1887	yabdelkefi@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
452	0452	MARZOUK	MOHAMED TAOU	Chef secteur	MARSA	Conditionnement Alpha	2003-01-06	2149	tmarzouk@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
453	0453	YAHIAOUI	ANIS	Chef de sécurité au kram	MARSA	Exploitation & Gestion de Site	2003-04-25	0524	ayahyaoui@adwya.com.tn	0.00	2023-01-15 00:00:00	Inactif	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
454	0454	HARZALLAH	MOHAMED AMIN	Directeur Busness Développement	MARSA	Developpement	2003-10-01	9074	aharzallah@adwya.com.tn	0.00	2023-01-15 00:00:00	Inactif	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
455	0455	GAROUACHI	ABDELJELIL	Responsable de la Gestion Cons	MARSA	CQ	2003-09-15	1887	aguarouechi@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
457	0457	GHANJATI	LOBNA	Chef d'équipe	MARSA	CQ	2005-04-04	1887	lghanjati@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
458	0458	DABBABI	ZAHRA	Technicienne Contrôle Volant	MARSA	CQ	2005-06-20	1887	KSAIDANI@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
459	0459	TRABELSI	NABIL	Responsable fabrication & cond	MARSA	Prod Alpha	2005-10-11	1819	ntrabelsi@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
460	0460	MAKNASSY	MOHAMED FOUED	Admin	MARSA	Export	2005-09-26	9085	fmaknassy@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
461	0461	GASSOUMA	MOHAMED	Coordinateur achat	MARSA	Achats	2006-02-25	1831	mgassouma@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
462	0462	JEBNOUN	HELA	Superviseur Labo Développement	MARSA	Développement	2006-06-19	2019	hjebnoun@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
463	0463	BALTI	HAJER	Chef d'équipe laboratoire	MARSA	CQ	2006-09-04	1887	hbalti@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
464	0464	BOUCHOUCHA	EMNA	Admin	MARSA	--	2007-05-14	1857	zied.jardak@kilanigroupe.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
465	0465	DAGAHRI	ADLENE	Responsable Magasin MPAC	MARSA	Mag.MPAC Alpha	2007-09-13	0511	adaghari@adwya.com.tn	0.00	2023-01-15 00:00:00	Inactif	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
466	0466	ABIDI	WAHID	Comptable	MARSA	Comptabilité	2007-10-25	1799	wabidi@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
467	0467	DEROUICH	MALIKA	Responsable Equipements Acquis	MARSA	CQ	2007-12-03	1887	mderouich@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
468	0468	FATNASSI	SOUNDES	Technicien de Laboratoire	MARSA	CQ	2008-04-14	1887	sondesfatnassi05@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
469	0469	DRIDI	RAFIAA	Chef d'équipe laboratoire	MARSA	CQ	2008-09-17	1887	RDRIDI@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
470	0470	GATGOUT	CHOKRI	Technicienne Contrôle Volant	MARSA	CQ	2008-10-31	1887	gatgoutchokri8@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
471	0471	JOUINI	EMNA	Responsable environnement sécu	MARSA	MQ	2008-11-18	0648	khjouiniemna@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
472	0472	SASSI	RAHMA	Responsable Laboratoire microb	MARSA	CQ	2008-12-15	1887	rsassi@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
473	0473	ENNOUICHI	ELKHANSA	Directeur Qualitè / PRT	MARSA	AQ & HSE	2009-05-07	1777	k.ennouichi@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
474	0474	TNANI	DORRA	Cheffe du Département Gestion du Parc Roulant	MARSA	Comptabilité & Finance	2009-05-18	9107	dtnani@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
475	0475	SEGHAIER	CHAMS	Technicien en Microbiologie	MARSA	CQ	2009-10-01	1887	sghaierchams2@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
476	0476	LAARIBI	BELGASSEM	Conducteur machine	MARSA	Conditionnement Alpha	2009-09-25	2149	laribirayen10@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
477	0477	BAACHAOUI	MOHAMED	Conducteur machine	MARSA	Fabrication alpha	2009-09-25	2149	mbaachaoui42@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
478	0478	BOUZAANOUNA	MOHIEDDINE	Agent de Fabrication	MARSA	Compres.Beta-Kilian 50	2009-09-25	1758	bouzaanounahouhi66@gmail.com	0.00	2023-01-15 00:00:00	Inactif	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
479	0479	CHEBBI	MEFTEH	Chef Atelier	MARSA	Fabrication alpha	2009-09-25	1929	sameh_hkiri@yahoo.fr	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
480	0480	AMRI	RAMZI	Magasinier	MARSA	Logistique Ind	2009-09-25	0218	NJALGHIT@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
481	0481	FARHAT	SAMIA	Conducteur machine	MARSA	Fabrication alpha	2009-09-25	1929	samiafarhat48@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
482	0482	AMRI	ABDELMONEM	Conducteur machine	MARSA	Prod Bêta	2009-09-25	2020	amriabdelmonem11@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
483	0483	TEBBINI	MALIKA	Conducteur machine	MARSA	Conditionnement Alpha	2009-09-25	2149	malikatebbeni11@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
484	0484	SAIDANI	FAOUZIA	Conducteur machine	MARSA	Prod Bêta	2009-09-25	2149	TMARZOUK@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
485	0485	BEN AMMAR	AOUATEF	Conducteur machine	MARSA	Prod Bêta	2009-09-25	1825	kmar.belguith29@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
486	0486	SASSI	IMED	Conducteur machine	MARSA	Conditionnement Alpha	2009-09-25	2149	isassi@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
487	0487	AYAT	ANIS	Conducteur machine	MARSA	Fabrication alpha	2009-09-25	1929	anisbenmoncefayat@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
488	0488	OUERGUI	LEILA	Conducteur machine	MARSA	Conditionnement Alpha	2009-09-25	2149	leilabakhri0@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
489	0489	JABRI	RIDHA	Chef Atelier	MARSA	Fabrication alpha	2009-09-25	1929	ridhaj01@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
490	0490	MOUMNI	KAMEL	Conducteur machine	MARSA	Conditionnement Alpha	2009-09-25	2149	moumnikamel183@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
491	0491	OUESLATI	WASSIM	Chef Atelier	MARSA	Granul  Diosna+LAF1+LAF3	2009-09-25	0903	hjemaa@adwya.com.tn	0.00	2023-01-15 00:00:00	Inactif	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
492	0492	BOUNATTOUF	HSAN	Agent de Conditionnement	MARSA	Divers condit Alpha	2009-09-25	0311	hbounatouf@adwya.com.tn	0.00	2023-01-15 00:00:00	Inactif	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
493	0493	JEBALI	MOHAMED ALI	Magasinier	MARSA	Logistique Ind	2009-09-25	0218	mohamedalijebali609@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
494	0494	ARFAOUI	TAREK	Conducteur machine	MARSA	Conditionnement Alpha	2009-09-25	2149	njalghit@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
495	0495	HATTABI	RAMZI	Conducteur machine	MARSA	Divers Fabric Beta	2009-09-25	1758	ramzihattabi1048@outlook.fr	0.00	2023-01-15 00:00:00	Inactif	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
496	0496	FAJRIA	AYED	Agent de Fabrication	MARSA	Prod Alpha	2009-09-25	0903	ayedfejria1050@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
497	0497	JEBALI	MOHAMED ALI	Chef Atelier	MARSA	Fabrication alpha	2009-09-25	1929	djebali214@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
498	0498	BOUJNAIEH	HELMI	Conducteur machine	MARSA	Prod Alpha	2009-09-25	0903	helmiboujnaieh81@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
499	0499	BEN KHALIFA	BELGASSEM	Conducteur machine	MARSA	Prod Bêta	2009-09-25	2020	belgassembenkhalifa@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
500	0500	BEN AHMED	SOFIENE	Conducteur machine	MARSA	Prod Bêta	2009-09-25	2020	bahmedsofien@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
501	0501	HAOUALI	IMED	Electricien	MARSA	Maintenance	2009-10-25	1937	bahja.gouissem2023@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
502	0502	RAJHI	ZEINEB	Comptable	MARSA	Divers DCF	2009-01-04	9073	zrajhi@adwya.com.tn	0.00	2023-01-15 00:00:00	Inactif	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
503	0503	ABIDI	HAJER	Technicien Contrôle Volant	MARSA	CQ	2010-01-04	1887	KSAIDANI@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
504	0504	KATTALI	MED AYMEN	Magasinier	MARSA	Logistique Ind	2010-01-13	0218	aymenkatelly30@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
505	0505	HADDED	HASSEN	Technicien maintenance	MARSA	Maintenance	2010-01-22	2146	hhashas73@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
506	0506	EL ARBI	RAMI	Conducteur machine	MARSA	Fabrication alpha	2010-01-20	1819	ramilarbi1992@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
507	0507	CHNITI	NAIMA	Responsable RHchargée gest- de	MARSA	RH	2010-03-01	1088	nchniti@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
508	0508	BEL ARBI	HAJER	Conducteur machine	MARSA	Conditionnement Alpha	2010-03-04	2149	TMARZOUK@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
509	0509	DAKHLAOUI	SABER	Chef du Département Ressources	MARSA	RH	2010-03-17	2116	sdakhlaoui@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
510	0510	FERJANI	HASEN	Agent de Conditionnement	MARSA	Conditionnement Alpha	2010-05-10	2149	hassenferjni1981@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
511	0511	BARGAOUI	NESRINE	Technicienne Contrôle Volant	MARSA	CQ	2010-04-25	1887	bargaouinesrine5@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
512	0512	BHIHI	SOFIENE	Magasinier	MARSA	Logistique Ind	2010-06-10	0218	sbhihi@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
513	0513	JANNADI	CHERIFA	Chargée achats PM	MARSA	Achats	2010-08-30	9076	cjannadi@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
514	0514	BARHOUMI	KHAOULA	Conducteur machine	MARSA	Prod Bêta	2010-08-25	1819	njalghit@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
515	0515	ATTIA	WALID	Conducteur machine	MARSA	Prod Bêta	2010-08-25	1929	Wattia303@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
516	0516	MATHLOUTHI	SAMI	Conducteur machine	MARSA	Conditionnement Alpha	2010-08-25	2149	mthlthsami@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
517	0517	SOUID	AKREM	Conducteur machine	MARSA	Prod Bêta	2010-08-25	2020	akramsouid5@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
518	0518	WARTANI	HATEM	Technicien Contrôle Volant	MARSA	CQ	2010-08-25	1887	wertanihatem7@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
519	0519	BEN SLIMANE	HOUCEM	Chef de ligne	MARSA	Conditionnement Alpha	2010-09-25	2149	houssembenslimane41@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
520	0520	SAIDI	SAMIR	Agent de Fabrication	MARSA	Fabrication alpha	2010-08-25	1929	58181132si@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
521	0521	HAMMAMI	MEHDI	Technicien maintenance	MARSA	Maintenance	2010-08-25	1834	mahdihammami83@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
522	0522	AZZEBI	HENDA	Conducteur machine	MARSA	Prod Bêta	2010-08-25	2020	Henda.azzabi01@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
523	0523	AMRI	ANIS	Conducteur machine	MARSA	Prod Bêta	2010-08-25	2020	amrianis197@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
524	0524	KRAOUA	OLFA	Conducteur machine	MARSA	Prod Bêta	2010-08-25	2149	olfakrawa2@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
525	0525	BEN ROUHA	KHALED	Magasinier	MARSA	Mag.PF Beta	2010-08-25	0511	mhaddad@adwya.com.tn	0.00	2023-01-15 00:00:00	Inactif	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
526	0526	SHILI	WISSEM	Magasinier	MARSA	Logistique Ind	2010-08-25	0218	wshili@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
527	0527	AYADI	KARIM	Agent de Fabrication	MARSA	Fabrication alpha	2010-10-11	1929	karimayadi255@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
528	0528	BEN JEDDOU	ATEF	Chargé Revue de dossier	MARSA	AQ & HSE	2010-10-13	2094	abenjeddou@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
529	0529	KHAMMASSI	SAMI	Magasinier	MARSA	Logistique Ind	2010-10-14	0218	samykhamassi56@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
530	0530	JARRAYA	HELLA	Ingénieur Chargée de lancement	MARSA	Développement	2010-10-01	1857	hjarraya@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
531	0531	MAHOUACHI	ABDELKADER	Technicien de Laboratoire	MARSA	Labo Alpha	2010-11-08	1635	gadra2021@gmail.com	0.00	2023-01-15 00:00:00	Inactif	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
532	0532	SAHRAOUI	IKRAM	Chargée Affaires Reglementaire	MARSA	Aff Règlementaires	2010-12-14	1851	isahraoui@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
533	0533	BEN KADOUR	AHLEM	Technicien de Laboratoire	MARSA	CQ	2010-12-25	1887	benkaddourahlem2021@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
534	0534	DJEBALI	AHLEM	Conducteur machine	MARSA	Conditionnement Alpha	2011-02-01	0535	sgharbi@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
535	0535	CHAIFI	NOEMENE	Manutentionnaire	MARSA	Exploitation & Gestion de Site	2011-02-01	0524	nchaifi03@gmail.com	0.00	2023-01-15 00:00:00	Inactif	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
536	0536	JEMII	HABIBA	Femme de ménage	MARSA	AQ & HSE	2011-02-01	1886	rimturky@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
537	0537	AMRI	INTISSAR	Conducteur machine	MARSA	Conditionnement Alpha	2011-02-01	2149	TMARZOUK@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
538	0538	WARWAR	NOURA	Conducteur machine	MARSA	Fabrication alpha	2011-02-01	2149	nourawarwar02@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
539	0539	SAHRAOUI	THOURAYA	Agent de Conditionnement	MARSA	Prod Bêta	2011-02-01	2020	amassoudi@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
540	0540	BALTI	LOBNA	Chargée de la Revue des dossie	MARSA	AQ & HSE	2011-02-01	2094	LBALTI@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
541	0541	CHERNI	HASSIBA	Conducteur machine	MARSA	Conditionnement Alpha	2011-02-01	2149	njalghit@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
542	0542	BESROUR	YOSR	Agent de buanderie	MARSA	AQ & HSE	2011-02-01	2117	ssouli@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
543	0543	WARWAR	AMEL	Agent de Conditionnement	MARSA	Conditionnement Alpha	2011-02-01	2149	TMARZOUK@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
544	0544	MASSOUSI	NAOUEL	Agent de Conditionnement	MARSA	Conditionnement Alpha	2011-02-01	2149	njalghit@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
545	0545	ABIDI	OTHMANE	Agent technique	MARSA	Maintenance	2011-02-01	1834	othmeneabidi648@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
546	0546	BEN AYED	NEDIA	Chargée de la gest° médico-soc	MARSA	RH	2011-02-01	1088	nbayed@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
547	0547	DAHMANE	FATMA	Agent de Conditionnement	MARSA	Prod Bêta	2011-02-01	2020	fatmadadou10@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
548	0548	GHARBI	MERIEM	Assistant de Production	MARSA	Prod Bêta	2011-02-01	2020	mgharbi@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
549	0549	BEN AYECH	MOHAMED	Conducteur machine	MARSA	Mise en sachet-Volpack	2011-02-25	1758	mohamedbelayech@outlook.com	0.00	2023-01-15 00:00:00	Inactif	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
550	0550	HICHRI	HASNA	Magasinier	MARSA	Logistique Ind	2011-02-01	0218	hhichri@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
551	0551	GUBSSI	THOURAYA	Agent de Conditionnement	MARSA	Prod Bêta	2011-02-01	1825	user@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
552	0552	GHARBI	AMIRA	Conducteur machine	MARSA	Conditionnement Alpha	2011-02-01	2149	njalghit@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
553	0553	LABIDI	ICHRAF	Technicien Contrôle Volant	MARSA	CQ	2011-02-01	1887	ichraflaabidi23@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
554	0554	TRABELSSI	SONIA	Conducteur machine	MARSA	Fabrication alpha	2011-02-01	2149	sonytrabelsi2210@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
555	0555	DARDOURI	RADHIA	Agent de Conditionnement	MARSA	Conditionnement Alpha	2011-02-01	2149	TMARZOUK@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
556	0556	ESSOUFI	MOURAD	Conducteur machine	MARSA	Prod Bêta	2011-02-01	2020	essoufimourad1@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
557	0557	AROURI	IBTISSEM	Technicienne chargée revue dos	MARSA	AQ & HSE	2011-02-01	2094	iarouri@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
558	0558	JEBBARI	WAIMA	Conducteur machine	MARSA	Conditionnement Alpha	2011-02-01	2020	jebariwaima@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
559	0559	BOUHNICH	SIHEM	Conducteur machine	MARSA	Fabrication alpha	2011-02-01	2149	sahoumabouhnich@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
560	0560	BEN AROUS	IBTISSEM	Conducteur machine	MARSA	Prod Bêta	2011-02-01	2020	ibtissembenarous998@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
561	0561	DHAOUADI	LEILA	Conducteur machine	MARSA	Mise en sachet-Volpack	2011-02-01	1758	dhaoudimoezlaila01@gmail.com	0.00	2023-01-15 00:00:00	Inactif	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
562	0562	BEN OTHMANE	MERIEM	Coordinatrice entre CQ & AQ	MARSA	AQ & HSE	2011-02-01	1594	mbenothman@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
563	0563	MHIRI	MOHAMED KARI	Agent de documentation	MARSA	MQ	2011-02-01	1594	karimmehiri980@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
564	0564	FERJANI	SLAH	Conducteur machine	MARSA	Prod Bêta	2011-02-01	2020	ferjenisleh5@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
565	0565	GUAGUI	DORSAF	Conducteur machine	MARSA	Conditionnement Alpha	2011-02-01	2149	dorsafguagui@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
566	0566	TOUATI	MOUNA	Technicien Contrôle Volant	MARSA	CQ	2011-02-01	1887	touitimouna17@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
567	0567	NAJLAOUI	NAJLA	Agent de Conditionnement	MARSA	Prod Bêta	2011-02-01	2020	acherif@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
568	0568	BRAHMI	RIM	Agent de Conditionnement	MARSA	Conditionnement Alpha	2011-02-01	2149	rym.brahmi55@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
569	0569	RIAHI	FAOUZIA	Conducteur machine	MARSA	Prod Bêta	2011-02-01	1825	kmar.belguith29@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
570	0570	BALTI	NOURA	Agent de Conditionnement	MARSA	Prod Bêta	2011-02-01	2020	njabri44@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
571	0571	AMRI	MILED	Agent technique	MARSA	Technique	2011-02-01	2151	amrimiled2@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
572	0572	LOGMIRI	KHADIJA	Chef de ligne	MARSA	Melange Beta-Bicone	2011-03-28	1758	user@adwya.com.tn	0.00	2023-01-15 00:00:00	Inactif	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
573	0573	BEN MAHFOUDH	WASSEF	Responsable Maintenance	MARSA	Divers technique	2011-04-14	1777	wbenmahfoudh@adwya.com.tn	0.00	2023-01-15 00:00:00	Inactif	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
574	0574	AKILI	FATMA	Agent de Conditionnement	MARSA	Prod Bêta	2011-09-27	2020	fatmaaguili1236@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
575	0575	MRAD	ABDERRAZAK	Responsable Achat	MARSA	Achats	2011-10-03	1831	amrad@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
576	0576	YOUSFI	IMED	Agent de sécurité	MARSA	--	2011-10-03	9088	osnoussi@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
577	0577	YAKOUBI	YOSRA	Agent d'environnement	MARSA	--	2011-10-05	2117	ssouli@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
578	0578	ARFA	AYMEN	Chef du département parc Roula	MARSA	Parc Auto	2011-10-17	1686	aarfa@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
579	0579	BEN MABROUK	HAYDER	Conducteur machine	MARSA	Divers Fabric Beta	2011-09-25	1758	hayderbenmabrouk1243@outlook.fr	0.00	2023-01-15 00:00:00	Inactif	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
580	0580	BEN SALAH	IMEN	Conducteur machine	MARSA	Fabrication alpha	2011-09-25	0535	sameh_hkiri@yahoo.fr	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
581	0581	HEZZI	NAHED	Conducteur machine	MARSA	--	2011-09-25	2149	hezinehed@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
582	0582	FERCHICHI	WEJDEN	Conducteur machine	MARSA	Prod Bêta	2011-09-25	2020	ferchichiwejwej@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
583	0583	BARHOUMI	NOURA	Agent d'environnement	MARSA	AQ	2011-09-25	2117	ssouli@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
584	0584	BEN EZZINE	SARRA	Conducteur machine	MARSA	Fabrication alpha	2011-09-25	1929	hessenhammami525@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
585	0585	CHAHBI	HALIMA	Conducteur machine	MARSA	Prod Alpha	2011-09-25	0903	halimachahebi@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
586	0586	ZAMMALI	NADA	Technicienne de Labo	MARSA	CQ	2024-02-01	1887	nadazammali0@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
587	0587	NAOUI	BALSAM	Technicienne de Labo	MARSA	CQ	2024-02-01	1887	balssemnaoui@gmail.com	0.00	2023-01-16 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
588	0588	MEJRI	NABIL	Technicien de Labo	MARSA	CQ	2024-02-01	1887	nebil20111985@yahoo.com	0.00	2023-01-17 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
589	0589	BEN GHORBEL	AMINE	Technicien de Labo	MARSA	CQ	2024-02-01	1887	benghorbal.amine@yahoo.com	0.00	2023-01-18 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
590	0591	OUESLETI	NESRINE	Admin	MARSA	--	2024-02-01	9088	osnoussi@adwya.com.tn	0.00	2023-01-20 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
591	0592	GRIN	IBRAHIM	Aide Magasinier	MARSA	Logistique Ind	2024-02-01	0218	brahim.grina58@gmail.com	0.00	2023-01-21 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
592	0593	MAAROUFI	AWATEF	Technicienne de Laboratoire	MARSA	CQ	2024-02-14	1887	amaaroufi48@gmail.com	0.00	2023-01-22 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
593	0594	BEN GHANEM	MONUA	Responsable unité Gamma	MARSA	Gamma	2024-02-19	2149	mbenghanem@adwya.com.tn	0.00	2023-01-23 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
594	0595	KADDECH	GHALIA	chargée qualificat° & métrolog	MARSA	AQ & HSE	2024-02-20	0675	gkaddeche@adwya.com.tn	0.00	2023-01-24 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
595	0597	OMRI	RAJA	Technicienne de Labo Alpha	MARSA	CQ	2024-04-01	1887	raja.omri18@gmail.com	0.00	2023-01-26 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
596	0598	HADDED	MEKKI	Assistant  Achat PM	MARSA	Achats	2024-04-01	1103	mhadded@adwya.com.tn	0.00	2023-01-27 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
597	0599	NASSER	Ahmed	Chargé Traveaux généraux & neu	MARSA	Maintenance	2024-04-29	1937	bahja.gouissem2023@gmail.com	0.00	2023-01-28 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
598	0600	GHARS	AIDA	Agent d'environnement	MARSA	AQ & HSE	2024-05-01	2117	ssouli@adwya.com.tn	0.00	2023-01-29 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
599	0601	GDOURA	YASMINE	Cheffe de Projet Junior	MARSA	Développement & Enregistrement	2024-05-02	1857	ygdoura@adwya.com.tn	0.00	2023-01-30 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
600	0602	MAHMOUDI	Amal	Responsable Planification	MARSA	--	2024-05-02	0511	amahmoudi@adwya.com.tn	0.00	2023-01-31 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
601	0603	ARFAOUI	WAEL	Technicien de production	MARSA	Gamma	2024-05-06	1871	arfaouiwael221@gmail.com	0.00	2023-02-01 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
602	0604	TURKI	RIM	Responsable HSE	MARSA	--	2024-05-15	1594	rturki@adwya.com.tn	0.00	2023-02-02 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
603	0605	MBAREK	ABIR	Responsable Contrôle Qualité	MARSA	CQ	2024-05-15	1851	ambarek@adwya.com.tn	0.00	2023-02-03 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
604	0607	SAIDI	AZZA	Agent d'environnement	MARSA	AQ & HSE	2011-09-25	2117	ssouli@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
605	0608	HADIDI	SONIA	Agent d'environnement	MARSA	AQ & HSE	2011-12-12	2117	soniahdidi7@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
606	0609	BEN KHALIFA	KARIM	Conducteur machine	MARSA	Prod Bêta	2012-01-13	2020	karimbenkhalifa17@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
607	0610	KHLAII	OLFA	Agent de Conditionnement	MARSA	Prod Bêta	2012-01-13	2020	bahmedsofien@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
608	0611	YAKOUBI	ANIS	Technicien en Maintenance	MARSA	Technique	2012-06-13	2146	yakoubianis28@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
609	0612	ZEID	BELLALI	Conducteur machine	MARSA	Conditionnement Alpha	2012-08-10	2149	Zeidbellali5@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
610	0613	MEJRI	MOHAMED	Administrateur Système & Résea	MARSA	IT	2012-11-01	2138	mmejri@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
611	0614	CHEBBI	SOUHEIL	Agent de Fabrication	MARSA	Fabrication alpha	2014-03-13	1819	sameh_hkiri@yahoo.fr	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
612	0615	SALHI	MAROUANE	Technicien de Laboratoire	MARSA	Labo Beta	2015-01-08	1635	elkaicar.marouane@gmail.com	0.00	2023-01-15 00:00:00	Inactif	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
613	0616	MEJRI	SOFIENE	Conducteur machine	MARSA	Fabrication alpha	2014-03-13	1929	mejrisofienne16@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
614	0617	MTIR	SIRINE	Responsable Trésorerie	MARSA	Finance	2014-03-13	1016	smtir@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
615	0618	GARRACH	OMAR	Conducteur machine	MARSA	Fabrication alpha	2013-11-18	1929	omargarrach5@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
616	0619	ESSAHBANI	THOURAYA	Agent d'environnement	MARSA	AQ & HSE	2014-01-02	2117	thourayasahbeni007@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
617	0620	BHIHI	HAMED	Electricien	MARSA	Maintenance	2006-02-25	2151	hamedbhihi3@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
618	0621	BHIHI	FOUED	Agent technique	MARSA	Maintenance	1997-08-12	2151	foued.bhihi2020@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
619	0622	MEZRIGUI	HASSOUNA	Chauffeur coursier	MARSA	DG	2005-01-25	1655	hsounamezrigui54@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
620	0623	MAGHRAOUI	AZIZA	Conducteur machine	MARSA	Prod Bêta	2015-01-09	2020	acherif@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
621	0624	ELAMRI	NEILA	Conducteur machine	MARSA	Prod Bêta	2012-10-08	2020	acherif@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
622	0625	TABBOUBI	CHABANE	Conducteur machine	MARSA	Prod Alpha	2015-01-09	0903	Chaabentaboubi@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
623	0626	REZGUI	JALILA	Conducteur machine	MARSA	Fabrication alpha	2015-01-05	2149	5319872j@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
624	0627	KHOUTAMI	MOHAMED	Technicien Controle Réception	MARSA	CQ	2014-10-08	1851	khoutemimohamed470@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
625	0628	YAACOUBI	HAMDA	Conducteur machine	MARSA	Div fab.Alpha	2014-10-22	0903	yakoubihamda729@gmail.com	0.00	2023-01-15 00:00:00	Inactif	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
626	0629	KHALDI	SAMI	Conducteur machine	MARSA	Prod Bêta	2014-10-10	2020	khaldisami404@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
627	0630	BOUSILIMI	RAMI	Technicien maintenance	MARSA	Technique	2015-01-09	2146	ramibouslimi1@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
628	0631	YOUSFI	HOSNI	Conducteur machine	MARSA	Prod Bêta	2015-06-10	2020	hosniyousfi74@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
629	0632	TORJEMAN	MOHAMED MOND	Directeur d'audit	MARSA	audit interne	2015-01-01	9075	mtorjmane@adwya.com.tn	0.00	2023-01-15 00:00:00	Inactif	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
630	0633	ABBESSI	ALAEDDINE	Chef d'équipe	MARSA	CQ	2015-08-03	1887	AABBESSI@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
631	0634	AKAICHI	LAMIA	Conducteur machine	MARSA	Fabrication alpha	2015-08-17	2149	TMARZOUK@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
632	0635	TLILI	YASSINE	Technicien en Maintenance	MARSA	Maintenance	2015-01-10	1834	yassmohayous@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
633	0636	OUELHAZI	KAMEL	Conducteur machine	MARSA	Conditionnement Alpha	2015-11-25	2149	welhazikamel72@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
634	0637	OUESLATI	HANEN	Conducteur machine	MARSA	Fabrication alpha	2015-11-25	2149	TMARZOUK@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
635	0638	YEZZA	AHMED	Admin	MARSA	--	2017-10-02	9088	osnoussi@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
636	0639	HOUSSEM EDDINE	KHEMIRI	Technicien de Laboratoire	MARSA	Developpement	2018-03-16	0946	houssemkhemiri91@gmail.com	0.00	2023-01-15 00:00:00	Inactif	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
637	0640	SOLTANI	MAROWA	Technicien de Laboratoire	MARSA	CQ	2016-03-16	1887	soltanii.marwa@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
638	0641	MOUSSAOUI	CHAIMA	Chef d'équipe de laboratoires	MARSA	CQ	2017-02-06	1887	cmoussaoui@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
639	0642	HADJ DAHMEN	SIHEM	Agent centre de vignettage	MARSA	Prod Bêta	2016-04-11	2020	selhajdahmen@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
640	0643	SOUMRANI	ABDERAHMANE	Technicien en Maintenance	MARSA	Maintenance	2016-05-02	1937	bahja.gouissem2023@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
641	0644	LAMMOUCHI	NESRINE	Conducteur machine	MARSA	Prod Bêta	2016-05-02	2020	nesrinelamouchi88@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
642	0645	OUELHAZI	AHLEM	Conducteur Machine	MARSA	Prod Bêta	2016-05-02	2020	welhaziahlem123@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
643	0646	AGREBI	MARIEM	Responsable RHChargée assiduit	MARSA	RH	2016-05-03	1088	magrebi@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
644	0647	ALAYA	CHADHA	Chef Projet Développement	MARSA	Developpement	2018-05-04	0849	calaya@adwya.com.tn	0.00	2023-01-15 00:00:00	Inactif	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
645	0648	HADDED	ABDELWAHED	Technicien de Laboratoire	MARSA	CQ	2017-11-01	1887	abdelwahedlidar@yahoo.fr	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
646	0649	HAMRAOUI	HICHEM	Magasinier	MARSA	Logistique Ind	2016-06-15	0218	hichemhamraoui61@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
647	0650	ARBI	JIHEN	Comptable	MARSA	Comptabilité	2017-11-20	1799	jarbi@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
648	0651	CHERIF	SOUHEIL	Agent de Fabrication	MARSA	Fabrication alpha	2016-06-23	1929	sameh_hkiri@yahoo.fr	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
649	0652	BEN AMMAR	AHMED FAROUK	Agent de Fabrication	MARSA	Prod Bêta	2016-06-23	2020	benammar872@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
650	0653	CHIHAOUI	IMEN	Technicien de Laboratoire	MARSA	CQ	2018-10-18	1887	chihaouii.imen@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
651	0654	ZOAUBI	HEDI	Agent de sécurité	MARSA	--	2016-09-28	9088	osnoussi@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
652	0655	MHETLI	GHADA	Chef Projet Développement	MARSA	Développement	2017-11-13	1857	gmhetli@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
653	0656	ZAOUAGHI	MERIEM	Agent d'environnement	MARSA	--	2016-12-06	2117	mariemzouaghi23@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
654	0657	M'NASRI	BILEL	Conducteur machine	MARSA	Prod Bêta	2017-03-06	0903	Mnasrib2019@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
655	0658	ZAMALI	SAMIR	Agent d'entretien	MARSA	Maintenance	2010-04-01	1937	bahja.gouissem2023@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
656	0659	GHARBI	ASMA	Conducteur machine	MARSA	Conditionnement Alpha	2017-03-15	2149	asmagh0210@outlook.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
657	0660	FARHAT	AMAL	Technicien en Microbiologie	MARSA	CQ	2019-01-12	1887	farhatamel1989@outlook.fr	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
658	0661	MECHKEN	NADIA	Responsable Achats	MARSA	Achats mp	2017-05-01	0446	NMECHKEN@adwya.com.tn	0.00	2023-01-15 00:00:00	Inactif	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
659	0662	KHOUELFI	MOHAMED	Agent de sécurité	MARSA	Sécurité Groupe	2017-05-18	9088	osnoussi@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
660	0663	BOLTANE	HMIDA	Technicien Contrôle Volant	MARSA	CQ	2017-07-01	1887	hmidaboltan98@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
661	0664	BEN KAHLA	NESRINE	Conducteur machine	MARSA	Conditionnement Alpha	2017-07-01	2149	nesrinebelkahla7@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
662	0665	AOUADHI	JIHEN	Conducteur machine	MARSA	Conditionnement Alpha	2017-07-01	2149	jihen.aouediii@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
663	0666	ATTAFI	MOHAMED HEDI	Technicien en Maintenance	MARSA	Maintenance	2017-08-15	1834	mohamedhadiatafi@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
664	0667	ABIDI	HOUNAIDA	Agent de Conditionnement	MARSA	Prod Bêta	2017-10-04	2020	abidihounaida202@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
665	0668	NASRI	BECHIR	Conducteur machine	MARSA	Conditionnement Alpha	2017-11-01	2149	bechirnasri673@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
666	0669	HADJ FARHAT	BRAHIM	Conducteur machine	MARSA	Div.Usine Alpha	2017-11-01	0903	spookitoon@hotmail.com	0.00	2023-01-15 00:00:00	Inactif	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
667	0670	BELGUESMI	DONIA	Conducteur machine	MARSA	Divers condit Beta	2017-11-01	1758	doudoudoya@gmail.com	0.00	2023-01-15 00:00:00	Inactif	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
668	0671	KRIR	JAMEL	Responsable production	MARSA	Gamma	2017-01-12	1777	jkrir@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
669	0672	CHERNI	FATMA	Chargée contrôle gestion	MARSA	CG	2018-02-23	1779	fcherni@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
670	0673	BEN TAMROUT	SIRINE	Responsable Ordonnanncement&Su	MARSA	Logistique Ind	2018-02-27	0511	cbentamarouet@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
671	0674	MSATFIA	LATIF	Conducteur machine	MARSA	Divers condit Alpha	2019-03-01	0311	latif2008@hotmail.fr	0.00	2023-01-15 00:00:00	Inactif	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
672	0675	MOHAMED AMINE	EZZINE	Conducteur machine	MARSA	Fabrication alpha	2018-03-07	1819	zanettiezzine@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
673	0676	GHANMI	FAYCEL	Responsable magasin consommabl	MARSA	Logistique Ind	2018-04-14	0511	fghanmi@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
674	0677	ZOUABI	WALID	Comptable	MARSA	Comptabilité	2018-04-01	9073	wzouabi@adwya.com.tn	0.00	2023-01-15 00:00:00	Inactif	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
675	0678	EZZINE	DONIA	Directrice QSE	MARSA	--	2018-05-02	1014	dezzine@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
676	0679	KALIA	KHALED	Conducteur machine	MARSA	Div fab.Alpha	2018-07-04	0903	Khaledkalia94@gmail.com	0.00	2023-01-15 00:00:00	Inactif	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
677	0680	MABROUKI	RIM	Technicien de Laboratoire	MARSA	Cont.Qualité Beta	2020-01-16	1635	rymmabrouki@outlook.com	0.00	2023-01-15 00:00:00	Inactif	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
678	0681	NOURI	FIRAS	Technicien Controle Réception	MARSA	CQ	2018-07-16	1887	firasnouri936@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
679	0682	KHEMILA	MOHAMED AYOU	Technicien QVM	MARSA	Metrologie	2020-01-30	0648	ayoubkhmila@yahoo.com	0.00	2023-01-15 00:00:00	Inactif	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
680	0683	CHEBBI	MOHAMED WEJD	Magasinier	MARSA	Logistique Ind	2018-01-10	0511	wchebbi@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
681	0684	HACHANA	SIHEM	Chargé validation des procédés	MARSA	AQ & HSE	2018-10-01	0675	shachana@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
682	0685	MRAYHI	ADNEN	Technicien en Maintenance	MARSA	Maintenance	2018-10-01	2146	adnenadnen128@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
683	0686	BELDI	SIHEM	Chef d'équipe	MARSA	Labo Alpha	2018-10-08	1635	sbaldi@adwya.com.tn>	0.00	2023-01-15 00:00:00	Inactif	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
684	0687	BEN HASSINE	AMINE	Responsable Méthodes & Planifi	MARSA	Logistique Ind	2018-11-05	0511	abenhassine@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
685	0688	KILANI	AYMEN	Technicien en Maintenance	MARSA	Maintenance	2018-11-14	1834	aymenkilani55@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
686	0689	KOUKI	MOHAMED	Agent de sécurité	MARSA	--	2018-12-22	9088	osnoussi@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
687	0690	GUEDOUAR BEN ISSMAIL	AICHA	Pharmacienne responsable CQ	MARSA	Divers CQ Alpha	2019-01-28	1777	aguedouar@adwya.com.tn	0.00	2023-01-15 00:00:00	Inactif	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
688	0691	MAHJOUBI	ASMA	Assistante commercial	MARSA	Commercial	2019-03-04	0143	amahjoubi@adwya.com.tn	0.00	2023-01-15 00:00:00	Inactif	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
689	0692	KHELIFI	SANA	Chargée production Beta	MARSA	CQ	2019-03-05	2020	skhlifi@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
690	0693	LAALA	HALIMA	Agent d'environnement	MARSA	\N	2019-03-22	2117	halimalaala38@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
691	0694	MATHLOUTHI	CHAMSEDDINE	Agent de sécurité	MARSA	Sécurité Groupe	2019-06-01	9088	chamesmathlouthi1@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
692	0695	MABROUKI	MARWA	cheffe de ligne	MARSA	Gamma	2019-06-24	1871	mmabrouki@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
693	0696	NAOUAR	ACHREF	Conducteur machine	MARSA	--	2019-06-24	2149	achref_naouar@yahoo.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
694	0697	RAZZEK	YASSINE	Chef de Projet infrastructure	MARSA	Maintenance	2019-07-01	0648	yrazzek@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
695	0698	ALOUI	RAJA	Assistante de la DG & Chargée	MARSA	DG	2019-06-18	1777	raloui@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
696	0699	CHAHBI	ICHRAK	Chargée Documentation CQ Apha	MARSA	CQ	2019-07-10	1887	ichahbi@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
697	0700	BEN HAMOUDA	NESRINE	Technicien de Laboratoire	MARSA	Labo Alpha	2019-07-15	1635	nesrinebenhammouda42@gmail.com	0.00	2023-01-15 00:00:00	Inactif	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
698	0701	SNOUSSI	SARRA	Responsable de la recherche scientifiques	MARSA	Developpement	2019-10-01	0849	ssnoussi@adwya.com.tn	0.00	2023-01-15 00:00:00	Inactif	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
699	0702	SEBAI	IMEN	Chef du Service MQ produit	MARSA	MQ	2020-03-01	1014	isebai@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
700	0703	KRICHEN	AHMED	Chef du Département Systèmes d	MARSA	IT	2020-07-13	9086	akrichen@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
701	0704	MOULDI	MOHAMED AZIZ	Pharmacien Chargé de la Production	MARSA	Div fab.Alpha	2020-08-17	1777	amouldi@adwya.com.tn	0.00	2023-01-15 00:00:00	Inactif	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
702	0705	ARFAOUI	MOHAMED ALI	Agent de Fabrication	MARSA	Fabrication alpha	2020-09-01	1929	daliarfaoui270@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
703	0706	BEN JRAD	HELA	Chargée Affaires Reglementaire	MARSA	Aff Règlementaires	2021-09-26	1851	hbenjrad@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
704	0707	JMILI	ACHRAF	Agent de sécurité	MARSA	Sécurité	2020-11-23	9088	cbrahmi@adwya.com.t	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
705	0708	RADDADI	MOHAMED SABRI	Directeur Ressources Humaines	MARSA	RH	2020-11-23	1777	sraddadi@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
706	0709	SOUASSIA	AMAL	Technicien de Laboratoire	MARSA	CQ	2022-02-01	1887	amoulasouassia75@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
707	0710	BEJAOUI	SAMIR	Responsable Maint- Gamma	MARSA	Gamma	2021-03-01	1834	sbejaoui@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
708	0711	SAHRAOUI	KHADOUJA	Agent de Fabrication	MARSA	Gamma	2021-07-12	1871	Sahraouikhadouja@outlook.fr	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
709	0712	BOLTANE	ASLEM	Conducteur machine	MARSA	Prod Bêta	2021-09-06	2020	boltanaslam@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
710	0713	SAIDI	CHAIMA	Chargée Validation des Procédés	MARSA	Div.Ass Qualité	2021-09-09	0648	csaidi@adwya.com.tn	0.00	2023-01-15 00:00:00	Inactif	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
711	0714	GUENICHI	MARIEM	Technicien de Laboratoire	MARSA	CQ	2023-09-06	1887	gnichimariem95@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
712	0715	JAOUA	EYA	Technicien de Laboratoire	MARSA	CQ	2023-09-06	1851	jaouaeya5@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
713	0716	HAMMAMI	MARIEM	Technicien de Laboratoire	MARSA	CQ	2023-06-09	1851	mariem.hammami.1999@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
714	0717	BEN YOUSSEF	IMEN	Technicien de Laboratoire	MARSA	CQ	2021-09-13	1887	imenyoussefdaddou@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
715	0718	HADDAOUI	MOHAMED YASS	Agent de Fabrication	MARSA	Div.Usine Alpha	2021-09-14	0903	yassinehaddaoui81@gmail.com	0.00	2023-01-15 00:00:00	Inactif	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
716	0719	FERSI	HAMZA	Agent de Fabrication	MARSA	Fabrication alpha	2021-09-20	1929	fersihamza823@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
717	0720	BEN MAHMOUD	AMENI	Chargée Qualification des équi	MARSA	MQ	2021-09-21	0648	abenmahmoud@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
718	0721	SLIMANE	MOHAMED	Agent de Fabrication	MARSA	Prod Alpha	2021-09-21	1819	mslimen39@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
719	0722	HAMDI	KHALED	Pharmacien responsable qualité	MARSA	AQ & HSE	2021-10-05	1594	khamdi@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
720	0723	FERJANI	HOUSSEM EDDI	Responsable Entretien général	MARSA	Divers technique	2022-04-29	1215	hferjeni@adwya.com.tn	0.00	2023-01-15 00:00:00	Inactif	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
721	0724	KOCHTA	AMINE	Technicien Fluides et Climatis	MARSA	Maintenance	2021-11-29	1937	bahja.gouissem2023@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
722	0725	SASSI	AYMEN	Magasinier	MARSA	Fabrication alpha	2021-12-01	0218	sassiaymen039@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
723	0726	CHIHAOUI	MAKRAM	Agent de Fabrication	MARSA	Div fab.Alpha	2021-12-01	0903	mchihaoui41@gmail.com	0.00	2023-01-15 00:00:00	Inactif	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
724	0727	HSAINI	JABER	Technicien de Laboratoire	MARSA	Labo Alpha	2021-12-08	1635	hsainijaber@gmail.com	0.00	2023-01-15 00:00:00	Inactif	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
725	0728	AZOUZ	NOUSSAYBA	Responsable Applicatif	MARSA	IT	2021-12-09	1673	nazouz@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
726	0729	AISSAOUI	MOHAMED ALI	Technicien Fluides et Climatis	MARSA	Maintenance	2021-12-13	1938	issaoui.medali.92@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
727	0730	DABBOUKI	NADIA	Technicien de Laboratoire	MARSA	CQ	2021-12-14	1887	daboukin@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
728	0731	GUEBLAOUI	HOUSSEM	Magasinier	MARSA	Logistique Ind	2021-12-16	0218	hgueblaoui@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
729	0732	MEDFAI	SIWAR	Technicien de Laboratoire	MARSA	CQ	2021-12-20	1887	Medfaisiwar11@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
730	0733	BEN ZEKRI	AMENI	Technicien de Laboratoire	MARSA	CQ	2021-12-23	1887	benzekriameni@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
731	0734	AMDOUNI	SANA	Agent de Conditionnement	MARSA	Conditionnement Alpha	2021-12-25	2149	TMARZOUK@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
732	0735	BEJAOUI	RAGHEB	Technicien Fluides et Climatisations	MARSA	Climatis & fluides	2022-01-11	1215	rbejaoui@adwya.com.tn	0.00	2023-01-15 00:00:00	Inactif	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
733	0736	BAHRINI	MOATEZ	Aide Magasinier	MARSA	Logistique Ind	2022-01-28	0511	ajeziri@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
734	0737	BOUGACHA	AHMED	Pharmacien chargé qualité prod	MARSA	MQ	2022-03-01	1594	abougacha@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
735	0738	KRIBI	HOUDA	Agent de Fabrication	MARSA	Divers condit Alpha	2022-03-07	0903	Kribihoude@gmail.com	0.00	2023-01-15 00:00:00	Inactif	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
736	0739	SAIDI	IMEN	Technicien de Laboratoire	MARSA	Developpement	2022-04-01	0946	imenesaidi3@gmail.com	0.00	2023-01-15 00:00:00	Inactif	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
737	0740	BOURAS	MARWA	Chef de Projet Développement	MARSA	Développement	2022-04-04	1857	mbouras@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
738	0741	CHNITIR	MOHAMED ACHR	Ingénieur Qualification	MARSA	AQ & HSE	2022-05-09	0675	achnitir@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
739	0742	JRAIDI	DALINDA	Agent d'environnement	MARSA	AQ & HSE	2022-05-23	2117	ssouli@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
740	0743	MANI	TAREK	Pharmacien Production	MARSA	Div.Usine Beta	2022-05-25	1777	tmani@adwya.com.tn	0.00	2023-01-15 00:00:00	Inactif	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
741	0744	BEN AMOR	RIHAB	Technicien de Laboratoire	MARSA	CQ	2022-06-06	1887	rihabbenamor766@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
742	0745	MBARKI	CHAIMA	Chargée Méthodes & Amélioratio	MARSA	Logistique Ind	2022-06-20	0511	cmbarki@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
743	0746	AYADI	WAFA	Technicien Controle Qualitè	MARSA	Labo Alpha	2022-07-04	1635	wafaayadi001@gmail.com	0.00	2023-01-15 00:00:00	Inactif	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
744	0747	Braiki	Moez	Agent de Fabrication	MARSA	Divers Fabric Beta	2022-07-04	1758	brikimoez5600@gmail.com	0.00	2023-01-15 00:00:00	Inactif	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
745	0748	BHIHI	LAMIA	Agent de Fabrication	MARSA	Prod Bêta	2022-07-05	2020	bhlamia352@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
746	0749	HAMMAMI	SALEM	Technicien Contrôle Volant	MARSA	CQ	2022-08-15	1887	salemhammami7@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
747	0750	BEN SALEM	AHLEM	Chargée Management Quali Prod	MARSA	--	2022-08-15	2094	abensalem@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
748	0751	KACHROUDI	SAWSSEN	Technicien Controle Qualitè	MARSA	CQ	2022-08-15	1851	Kachroudisawssen@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
749	0752	BOUTOURIA	Cyrine	Chargée Méthodes & Améliorations	MARSA	Méthode et Planification	2022-08-23	0511	cboutouria@adwya.com.tn	0.00	2023-01-15 00:00:00	Inactif	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
750	0753	BOURNI	SOUMAYA	Technicien de Laboratoire	MARSA	Developpement	2022-08-29	0946	soumayaborni8@gmail.com	0.00	2023-01-15 00:00:00	Inactif	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
751	0754	JALLOUL	Imen	Responsable documentation et assistante prod	MARSA	Div.Usine Alpha	2022-08-31	0311	ijalloul@adwya.com.tn	0.00	2023-01-15 00:00:00	Inactif	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
753	0756	LTAIF	MAHA	Directrice contrôle de gestion	MARSA	CG	2022-10-22	1777	mltaief@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
754	0757	ZGUIMI	SAMI	Techncien de production gamma	MARSA	Fabrication alpha	2022-10-25	1871	sami.zguimi@gmail.com	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
755	0758	KHALDI	BESMA	Chargée Affaire Réglementai	MARSA	Aff Règlementaires	2022-11-01	1851	bkhaldi@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
756	0759	bouaziz	mondher	DIRECTION	MARSA	DIRECTION	2022-11-01	9075	user@adwya.com.tn	0.00	2023-01-16 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
757	0760	HAMMAMI	TAREK	Admin	MARSA	Direction	2022-11-01	9074	user@adwya.com.tn	0.00	2023-01-17 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
758	0761	benayed	yosra	DIRECTION	MARSA	DIRECTION	2022-11-01	9073	user@adwya.com.tn	0.00	2023-01-18 00:00:00	Inactif	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
1	0001	BAYREM	IBRAHIM	Agent de sécurité	MARSA	VENTE	2025-12-11	9088	BAYREM.IBRAHIM@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
2	0002	OUJI	AMIRA	Admin	MARSA	ACHAT	2025-12-15	1831	OUJI.AMIRA@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
3	0003	CHARGUI	AFEF	Agent de sécurité	MARSA	VENTE	2025-12-18	9088	CHARGUI.AFEF@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
4	0004	CHEBBI	KHALIL	Assistant développement analytique	MARSA	VENTE	2026-01-12	2019	CHEBBI.KHALIL@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
5	0005	ABIDI	ANWER	chargé méthodes maintenance	MARSA	VENTE	2026-01-12	1936	ABIDI.ANWER@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
6	0006	IMED	YAHIAOUI	Conducteur machine	MARSA	VENTE	2026-01-22	2020	IMED.YAHIAOUI@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
187	0187	Snoussi	Omar	Admin	JB	--	2024-01-09	9077	osnoussi@adwya.com.tn	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
456	0456	CHERIF	HAYKEL	Technicien chargé consommables	MARSA	CQ	2005-04-04	1887	hcherif@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
752	0755	SALLAMI	ASMA	Admin	MARSA	--	2022-10-03	1777	asma.sellami@adwya.com.tn	0.00	2023-01-15 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
759	0762	ARBI	SIHEM	Chef de service commercial	MARSA	Direction	1991-09-24	9106	sarbi@adwya.com.tn	0.00	2023-01-19 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
760	0763	Boudabbous	Karim	Admin	MARSA	Direction	2022-11-01	1828	kboudabous@adwya.com.tn	0.00	2023-01-18 00:00:00	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
761	0764	Jabloun	Amenallah	Resp exploitation IT	JB	IT	2024-10-01	9086	amenallah.jabloun@gmail.com	19.25	2022-10-31 00:00:00	Interne	Actif	TERIAK	EXCEL	2026-07-26 21:21:50.44106
762	0765	SOUA	OUSSEMA	Directeur technique	MARSA	Technique	2026-01-07	1777	osoua@adwya.com.tn	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
763	0766	Bouajila	Amani	Admin	MARSA	PM	2025-09-08	1374	abouajila@adwya.com.tn	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
764	0767	Hammami	Tarek (MEDICIS)	Directeur	MARSA	--	2024-01-15	9078	tarek.hammami@kilanigroupe.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
765	0768	ZOUINEKH	Slim	Directeur des opérat° industri	JB	--	2025-05-21	1777	szouinekh@adwya.com.tn	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
766	0769	ALLANI	SOUHAIL	Directeur	JB	Sécurité Groupe	2024-12-23	9077	souhail.allani@kilanigroupe.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
767	0770	New	Food	Admin	AIN ZAGHOUANE	IT	2024-01-12	1922	RES2@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
768	0771	OUERTANI	NARIMEN	Ingénieur HSE	MARSA	AQ	2026-06-17	1594	nouertani@adwya.com.tn	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
769	0772	BEN SLIMANE	MEHDI	Admin	MARSA	--	2025-09-23	1922	mbenslimane@adwya.com.tn	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
770	0773	FORMATION	ADWYA	Admin	MARSA	RH	2024-02-06	1922	amenallah.jabloun@kgs.com.tn	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
771	0774	JARRAY	AYMEN	DELEGUE MEDICAL	CHARGUIA	PROMOTION MEDICALE	2025-12-26	1358	JARRAY.AYMEN@adwya.com	0.00	\N	Interne	Actif	ADWYA	EXCEL	2026-07-26 21:21:50.44106
\.


--
-- Data for Name: flyway_schema_history; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.flyway_schema_history (installed_rank, version, description, type, script, checksum, installed_by, installed_on, execution_time, success) FROM stdin;
1	1	<< Flyway Baseline >>	BASELINE	<< Flyway Baseline >>	\N	postgres	2026-07-26 21:15:23.043558	0	t
2	2	create employes	SQL	V2__create_employes.sql	156108821	postgres	2026-07-26 21:15:23.159131	20	t
3	3	allow missing employee first name	SQL	V3__allow_missing_employee_first_name.sql	-219504351	postgres	2026-07-26 21:17:12.778497	7	t
4	4	initialize employee folders	SQL	V4__initialize_employee_folders.sql	-2109428880	postgres	2026-07-26 22:32:01.598171	48	t
5	5	add document intelligence workflow	SQL	V5__add_document_intelligence_workflow.sql	1648819695	postgres	2026-07-26 22:51:51.240891	121	t
\.


--
-- Data for Name: journal_audit; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.journal_audit (id, utilisateur_id, action, entite, entite_id, details, adresse_ip, date_action) FROM stdin;
1	2	IMPORT_DOCUMENT	DOCUMENT	1	Import de .tmp_dossier_import.docx dans le dossier 0050	127.0.0.1	2026-07-26 22:32:46.460618
2	2	SUPPRESSION_DOCUMENT	DOCUMENT	1	Suppression de .tmp_dossier_import.docx	127.0.0.1	2026-07-26 22:32:47.026465
3	5	IMPORT_DOCUMENT	DOCUMENT	2	Import de mise en demeure03.docx dans le dossier 0050	0:0:0:0:0:0:0:1	2026-07-26 22:37:49.368958
4	5	IMPORT_DOCUMENT	DOCUMENT	3	Import de blame01.docx dans le dossier 0050	0:0:0:0:0:0:0:1	2026-07-26 22:43:36.375509
5	5	SUPPRESSION_DOCUMENT	DOCUMENT	3	Suppression de blame01.docx	0:0:0:0:0:0:0:1	2026-07-26 22:43:47.29698
6	5	IMPORT_DOCUMENT	DOCUMENT	4	Import de blame01.docx dans le dossier 0050	0:0:0:0:0:0:0:1	2026-07-26 22:44:23.459512
7	2	ANALYSE_DOCUMENT	DOCUMENT	4	Proposition IA attestation_travail, validation RH requise	127.0.0.1	2026-07-26 22:56:39.781722
8	2	ANALYSE_DOCUMENT	DOCUMENT	2	Proposition IA mise_en_demeure, validation RH requise	127.0.0.1	2026-07-26 22:56:51.729627
9	2	IMPORT_DOCUMENT	DOCUMENT	5	Import de validation-flux-blame01.docx dans le dossier 0005	127.0.0.1	2026-07-26 22:59:43.975239
10	2	ANALYSE_DOCUMENT	DOCUMENT	5	Proposition IA attestation_travail, validation RH requise	127.0.0.1	2026-07-26 22:59:43.985649
11	2	VALIDATION_DOCUMENT	DOCUMENT	5	APPROUVER de la proposition IA	127.0.0.1	2026-07-26 22:59:44.068909
12	2	SUPPRESSION_DOCUMENT	DOCUMENT	5	Suppression de validation-flux-blame01.docx	127.0.0.1	2026-07-26 22:59:44.106302
13	5	IMPORT_DOCUMENT	DOCUMENT	6	Import de mise en demeure03.docx dans le dossier 0012	0:0:0:0:0:0:0:1	2026-07-26 23:02:34.841749
14	5	ANALYSE_DOCUMENT	DOCUMENT	6	Proposition IA mise_en_demeure, validation RH requise	0:0:0:0:0:0:0:1	2026-07-26 23:02:34.848671
15	5	VALIDATION_DOCUMENT	DOCUMENT	6	APPROUVER de la proposition IA	0:0:0:0:0:0:0:1	2026-07-26 23:03:07.011202
16	5	VALIDATION_DOCUMENT	DOCUMENT	4	APPROUVER de la proposition IA	0:0:0:0:0:0:0:1	2026-07-26 23:13:42.138423
17	5	IMPORT_DOCUMENT	DOCUMENT	7	Import de Contrat_CDI02.docx dans le dossier 0329	0:0:0:0:0:0:0:1	2026-07-26 23:14:14.231902
18	5	ANALYSE_DOCUMENT	DOCUMENT	7	Proposition IA mise_a_pied, validation RH requise	0:0:0:0:0:0:0:1	2026-07-26 23:14:14.269453
19	5	IMPORT_DOCUMENT	DOCUMENT	8	Import de Contrat_CDI02.docx dans le dossier 0080	0:0:0:0:0:0:0:1	2026-07-26 23:14:57.362746
20	5	ANALYSE_DOCUMENT	DOCUMENT	8	Proposition IA mise_a_pied, validation RH requise	0:0:0:0:0:0:0:1	2026-07-26 23:14:57.403949
21	5	VALIDATION_DOCUMENT	DOCUMENT	8	APPROUVER de la proposition IA	0:0:0:0:0:0:0:1	2026-07-26 23:15:00.740476
22	5	IMPORT_DOCUMENT	DOCUMENT	9	Import de Contrat_CDI01.docx dans le dossier 0009	0:0:0:0:0:0:0:1	2026-07-26 23:16:37.180596
23	5	ANALYSE_DOCUMENT	DOCUMENT	9	Proposition IA contrat_cdi, validation RH requise	0:0:0:0:0:0:0:1	2026-07-26 23:16:37.18814
24	5	VALIDATION_DOCUMENT	DOCUMENT	9	APPROUVER de la proposition IA	0:0:0:0:0:0:0:1	2026-07-26 23:16:54.961846
25	5	IMPORT_DOCUMENT	DOCUMENT	10	Import de mise en demeure02.docx dans le dossier 0010	0:0:0:0:0:0:0:1	2026-07-26 23:17:58.280098
26	5	ANALYSE_DOCUMENT	DOCUMENT	10	Proposition IA mise_en_demeure, validation RH requise	0:0:0:0:0:0:0:1	2026-07-26 23:17:58.285104
27	5	VALIDATION_DOCUMENT	DOCUMENT	10	APPROUVER de la proposition IA	0:0:0:0:0:0:0:1	2026-07-26 23:18:05.600312
28	5	IMPORT_DOCUMENT	DOCUMENT	11	Import de blame01.docx dans le dossier 0005	0:0:0:0:0:0:0:1	2026-07-28 10:24:48.032691
29	5	ANALYSE_DOCUMENT	DOCUMENT	11	Proposition IA attestation_travail, validation RH requise	0:0:0:0:0:0:0:1	2026-07-28 10:24:48.048567
30	5	VALIDATION_DOCUMENT	DOCUMENT	11	APPROUVER de la proposition IA	0:0:0:0:0:0:0:1	2026-07-28 10:24:52.558378
\.


--
-- Data for Name: roles; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.roles (id, code, libelle, description, created_at) FROM stdin;
1	SUPER_ADMIN	Super Administrateur	Accès total : gestion des utilisateurs, des droits et des paramètres système	2026-07-07 10:31:39.62651
2	RH	Équipe RH	Gestion complète des dossiers et documents du personnel	2026-07-07 10:31:39.62651
3	DIRECTION	Direction Générale	Accès restreint en consultation aux dossiers sensibles	2026-07-07 10:31:39.62651
4	MANAGER	Manager	Accès partiel selon droits accordés par le Super Admin	2026-07-07 10:31:39.62651
\.


--
-- Data for Name: types_document; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.types_document (id, code, libelle, description, duree_archivage_mois, actif, cree_par, date_creation, date_maj) FROM stdin;
1	CONTRAT	Contrat de travail	Contrats CDI, CDD, avenants	120	t	\N	2026-07-07 10:31:39.62651	2026-07-07 10:31:39.62651
2	BULLETIN_PAIE	Bulletin de paie	Fiches de paie mensuelles	60	t	\N	2026-07-07 10:31:39.62651	2026-07-07 10:31:39.62651
3	DISCIPLINAIRE	Document disciplinaire	Avertissements, mises en garde, sanctions	120	t	\N	2026-07-07 10:31:39.62651	2026-07-07 10:31:39.62651
4	EVALUATION	Évaluation annuelle	Comptes-rendus d'entretiens annuels	60	t	\N	2026-07-07 10:31:39.62651	2026-07-07 10:31:39.62651
5	PIECE_ADMIN	Pièce administrative	CIN, diplômes, attestations de formation	120	t	\N	2026-07-07 10:31:39.62651	2026-07-07 10:31:39.62651
6	A_CLASSER	À classer	Document importé en attente de classification et de validation RH	\N	t	\N	2026-07-26 22:32:01.61528	2026-07-26 22:32:01.61528
\.


--
-- Data for Name: utilisateurs; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.utilisateurs (id, nom, prenom, email, mot_de_passe, role_id, fonction, site, service, date_recrutement, solde_conge, dernier_maj_solde_conge, statut, matricule) FROM stdin;
2	JABLOUN	Amenallah	admin@adwya.com	$2a$10$OkvitWtpQoWPRDHOs0hxqOYmeW1ni5q4VBInnVhhHqPqmC6QmNbfe	1	Super Administrateur	tunis	IT	2026-07-01	0.00	\N	Actif	EMP001
4	mdiri	ala	alamdiri@adwya.com	$2a$10$BterDDN1kuC8O4EuYpaZTON4C9zuSmgWXAu6GdrT9.QLc2J1Vl3Re	2	RH	sousse	VENTE	2026-07-16	0.00	\N	Actif	EMP003
5	regaia	elyes	elyes.regaia2@gmail.com	$2a$10$aSIsk4VgIleexgsIiv6oZ.Va3suQxHUSxQG.WtDseUelywaOrkFuC	1	Super Administrateur		Tunis / IT	2025-12-22	0.00	\N	Actif	003
\.


--
-- Name: document_versions_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.document_versions_id_seq', 1, false);


--
-- Name: documents_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.documents_id_seq', 11, true);


--
-- Name: dossiers_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.dossiers_id_seq', 775, true);


--
-- Name: droits_acces_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.droits_acces_id_seq', 1, false);


--
-- Name: employes_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.employes_id_seq', 776, true);


--
-- Name: journal_audit_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.journal_audit_id_seq', 30, true);


--
-- Name: roles_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.roles_id_seq', 4, true);


--
-- Name: types_document_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.types_document_id_seq', 6, true);


--
-- Name: utilisateurs_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.utilisateurs_id_seq', 5, true);


--
-- Name: document_versions document_versions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.document_versions
    ADD CONSTRAINT document_versions_pkey PRIMARY KEY (id);


--
-- Name: documents documents_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.documents
    ADD CONSTRAINT documents_pkey PRIMARY KEY (id);


--
-- Name: dossiers dossiers_matricule_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.dossiers
    ADD CONSTRAINT dossiers_matricule_key UNIQUE (matricule);


--
-- Name: dossiers dossiers_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.dossiers
    ADD CONSTRAINT dossiers_pkey PRIMARY KEY (id);


--
-- Name: droits_acces droits_acces_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.droits_acces
    ADD CONSTRAINT droits_acces_pkey PRIMARY KEY (id);


--
-- Name: employes employes_matricule_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.employes
    ADD CONSTRAINT employes_matricule_key UNIQUE (matricule);


--
-- Name: employes employes_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.employes
    ADD CONSTRAINT employes_pkey PRIMARY KEY (id);


--
-- Name: flyway_schema_history flyway_schema_history_pk; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.flyway_schema_history
    ADD CONSTRAINT flyway_schema_history_pk PRIMARY KEY (installed_rank);


--
-- Name: journal_audit journal_audit_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.journal_audit
    ADD CONSTRAINT journal_audit_pkey PRIMARY KEY (id);


--
-- Name: roles roles_code_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.roles
    ADD CONSTRAINT roles_code_key UNIQUE (code);


--
-- Name: roles roles_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.roles
    ADD CONSTRAINT roles_pkey PRIMARY KEY (id);


--
-- Name: types_document types_document_code_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.types_document
    ADD CONSTRAINT types_document_code_key UNIQUE (code);


--
-- Name: types_document types_document_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.types_document
    ADD CONSTRAINT types_document_pkey PRIMARY KEY (id);


--
-- Name: utilisateurs utilisateurs_email_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.utilisateurs
    ADD CONSTRAINT utilisateurs_email_key UNIQUE (email);


--
-- Name: utilisateurs utilisateurs_matricule_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.utilisateurs
    ADD CONSTRAINT utilisateurs_matricule_key UNIQUE (matricule);


--
-- Name: utilisateurs utilisateurs_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.utilisateurs
    ADD CONSTRAINT utilisateurs_pkey PRIMARY KEY (id);


--
-- Name: flyway_schema_history_s_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX flyway_schema_history_s_idx ON public.flyway_schema_history USING btree (success);


--
-- Name: idx_audit_date; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_audit_date ON public.journal_audit USING btree (date_action);


--
-- Name: idx_audit_utilisateur; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_audit_utilisateur ON public.journal_audit USING btree (utilisateur_id);


--
-- Name: idx_documents_dossier; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_documents_dossier ON public.documents USING btree (dossier_id);


--
-- Name: idx_documents_dossier_propose; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_documents_dossier_propose ON public.documents USING btree (dossier_propose_id);


--
-- Name: idx_documents_ocr; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_documents_ocr ON public.documents USING gin (to_tsvector('french'::regconfig, COALESCE(texte_ocr, ''::text)));


--
-- Name: idx_documents_traitement; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_documents_traitement ON public.documents USING btree (statut_traitement);


--
-- Name: idx_documents_type; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_documents_type ON public.documents USING btree (type_document_id);


--
-- Name: idx_documents_validation; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_documents_validation ON public.documents USING btree (statut_validation);


--
-- Name: idx_droits_utilisateur; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_droits_utilisateur ON public.droits_acces USING btree (utilisateur_id);


--
-- Name: idx_employes_nom_prenom; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_employes_nom_prenom ON public.employes USING btree (nom, prenom);


--
-- Name: idx_employes_service; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_employes_service ON public.employes USING btree (service);


--
-- Name: idx_employes_site; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_employes_site ON public.employes USING btree (site);


--
-- Name: idx_employes_statut; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_employes_statut ON public.employes USING btree (statut);


--
-- Name: idx_utilisateurs_email; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_utilisateurs_email ON public.utilisateurs USING btree (email);


--
-- Name: idx_utilisateurs_role; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_utilisateurs_role ON public.utilisateurs USING btree (role_id);


--
-- Name: uq_droit_acces; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uq_droit_acces ON public.droits_acces USING btree (utilisateur_id, COALESCE(type_document_id, ('-1'::integer)::bigint), COALESCE(dossier_id, ('-1'::integer)::bigint));


--
-- Name: document_versions document_versions_document_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.document_versions
    ADD CONSTRAINT document_versions_document_id_fkey FOREIGN KEY (document_id) REFERENCES public.documents(id);


--
-- Name: document_versions document_versions_modifie_par_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.document_versions
    ADD CONSTRAINT document_versions_modifie_par_fkey FOREIGN KEY (modifie_par) REFERENCES public.utilisateurs(id);


--
-- Name: documents documents_dossier_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.documents
    ADD CONSTRAINT documents_dossier_id_fkey FOREIGN KEY (dossier_id) REFERENCES public.dossiers(id);


--
-- Name: documents documents_dossier_propose_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.documents
    ADD CONSTRAINT documents_dossier_propose_id_fkey FOREIGN KEY (dossier_propose_id) REFERENCES public.dossiers(id);


--
-- Name: documents documents_numerise_par_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.documents
    ADD CONSTRAINT documents_numerise_par_fkey FOREIGN KEY (numerise_par) REFERENCES public.utilisateurs(id);


--
-- Name: documents documents_type_document_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.documents
    ADD CONSTRAINT documents_type_document_id_fkey FOREIGN KEY (type_document_id) REFERENCES public.types_document(id);


--
-- Name: documents documents_valide_par_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.documents
    ADD CONSTRAINT documents_valide_par_fkey FOREIGN KEY (valide_par) REFERENCES public.utilisateurs(id);


--
-- Name: droits_acces droits_acces_accorde_par_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.droits_acces
    ADD CONSTRAINT droits_acces_accorde_par_fkey FOREIGN KEY (accorde_par) REFERENCES public.utilisateurs(id);


--
-- Name: droits_acces droits_acces_dossier_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.droits_acces
    ADD CONSTRAINT droits_acces_dossier_id_fkey FOREIGN KEY (dossier_id) REFERENCES public.dossiers(id);


--
-- Name: droits_acces droits_acces_type_document_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.droits_acces
    ADD CONSTRAINT droits_acces_type_document_id_fkey FOREIGN KEY (type_document_id) REFERENCES public.types_document(id);


--
-- Name: droits_acces droits_acces_utilisateur_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.droits_acces
    ADD CONSTRAINT droits_acces_utilisateur_id_fkey FOREIGN KEY (utilisateur_id) REFERENCES public.utilisateurs(id) ON DELETE CASCADE;


--
-- Name: journal_audit journal_audit_utilisateur_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.journal_audit
    ADD CONSTRAINT journal_audit_utilisateur_id_fkey FOREIGN KEY (utilisateur_id) REFERENCES public.utilisateurs(id);


--
-- Name: types_document types_document_cree_par_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.types_document
    ADD CONSTRAINT types_document_cree_par_fkey FOREIGN KEY (cree_par) REFERENCES public.utilisateurs(id);


--
-- Name: utilisateurs utilisateurs_role_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.utilisateurs
    ADD CONSTRAINT utilisateurs_role_id_fkey FOREIGN KEY (role_id) REFERENCES public.roles(id);


--
-- PostgreSQL database dump complete
--

\unrestrict GJjVnAeTinqi6tpiJENXM9hKhTxFAIqQYhYUxqupnpBdUB3exkeHo0RzA4crVrq

