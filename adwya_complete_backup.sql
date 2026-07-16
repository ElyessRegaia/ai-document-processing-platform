--
-- PostgreSQL database dump
--

\restrict 8884FUtyvMeETRMMXCahzcY0OFTfUv2zHDBdE2PJnAhjurcIIdsVH5SZJXbedRA

-- Dumped from database version 17.10
-- Dumped by pg_dump version 17.10

-- Started on 2026-07-16 11:01:05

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
-- TOC entry 2 (class 3079 OID 17515)
-- Name: uuid-ossp; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS "uuid-ossp" WITH SCHEMA public;


--
-- TOC entry 4927 (class 0 OID 0)
-- Dependencies: 2
-- Name: EXTENSION "uuid-ossp"; Type: COMMENT; Schema: -; Owner: 
--

COMMENT ON EXTENSION "uuid-ossp" IS 'generate universally unique identifiers (UUIDs)';


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- TOC entry 229 (class 1259 OID 17622)
-- Name: document_versions; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.document_versions OWNER TO postgres;

--
-- TOC entry 228 (class 1259 OID 17621)
-- Name: document_versions_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.document_versions_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.document_versions_id_seq OWNER TO postgres;

--
-- TOC entry 4928 (class 0 OID 0)
-- Dependencies: 228
-- Name: document_versions_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.document_versions_id_seq OWNED BY public.document_versions.id;


--
-- TOC entry 227 (class 1259 OID 17592)
-- Name: documents; Type: TABLE; Schema: public; Owner: postgres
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
    date_maj timestamp without time zone DEFAULT now() NOT NULL
);


ALTER TABLE public.documents OWNER TO postgres;

--
-- TOC entry 226 (class 1259 OID 17591)
-- Name: documents_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.documents_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.documents_id_seq OWNER TO postgres;

--
-- TOC entry 4929 (class 0 OID 0)
-- Dependencies: 226
-- Name: documents_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.documents_id_seq OWNED BY public.documents.id;


--
-- TOC entry 225 (class 1259 OID 17581)
-- Name: dossiers; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.dossiers OWNER TO postgres;

--
-- TOC entry 224 (class 1259 OID 17580)
-- Name: dossiers_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.dossiers_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.dossiers_id_seq OWNER TO postgres;

--
-- TOC entry 4930 (class 0 OID 0)
-- Dependencies: 224
-- Name: dossiers_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.dossiers_id_seq OWNED BY public.dossiers.id;


--
-- TOC entry 231 (class 1259 OID 17642)
-- Name: droits_acces; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.droits_acces OWNER TO postgres;

--
-- TOC entry 230 (class 1259 OID 17641)
-- Name: droits_acces_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.droits_acces_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.droits_acces_id_seq OWNER TO postgres;

--
-- TOC entry 4931 (class 0 OID 0)
-- Dependencies: 230
-- Name: droits_acces_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.droits_acces_id_seq OWNED BY public.droits_acces.id;


--
-- TOC entry 233 (class 1259 OID 17676)
-- Name: journal_audit; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.journal_audit OWNER TO postgres;

--
-- TOC entry 232 (class 1259 OID 17675)
-- Name: journal_audit_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.journal_audit_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.journal_audit_id_seq OWNER TO postgres;

--
-- TOC entry 4932 (class 0 OID 0)
-- Dependencies: 232
-- Name: journal_audit_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.journal_audit_id_seq OWNED BY public.journal_audit.id;


--
-- TOC entry 219 (class 1259 OID 17527)
-- Name: roles; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.roles (
    id integer NOT NULL,
    code character varying(30) NOT NULL,
    libelle character varying(100) NOT NULL,
    description text,
    created_at timestamp without time zone DEFAULT now() NOT NULL
);


ALTER TABLE public.roles OWNER TO postgres;

--
-- TOC entry 218 (class 1259 OID 17526)
-- Name: roles_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.roles_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.roles_id_seq OWNER TO postgres;

--
-- TOC entry 4933 (class 0 OID 0)
-- Dependencies: 218
-- Name: roles_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.roles_id_seq OWNED BY public.roles.id;


--
-- TOC entry 223 (class 1259 OID 17562)
-- Name: types_document; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.types_document OWNER TO postgres;

--
-- TOC entry 222 (class 1259 OID 17561)
-- Name: types_document_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.types_document_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.types_document_id_seq OWNER TO postgres;

--
-- TOC entry 4934 (class 0 OID 0)
-- Dependencies: 222
-- Name: types_document_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.types_document_id_seq OWNED BY public.types_document.id;


--
-- TOC entry 221 (class 1259 OID 17539)
-- Name: utilisateurs; Type: TABLE; Schema: public; Owner: postgres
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
    CONSTRAINT chk_statut CHECK (((statut)::text = ANY ((ARRAY['Actif'::character varying, 'Inactif'::character varying, 'Conge'::character varying])::text[])))
);


ALTER TABLE public.utilisateurs OWNER TO postgres;

--
-- TOC entry 220 (class 1259 OID 17538)
-- Name: utilisateurs_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.utilisateurs_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.utilisateurs_id_seq OWNER TO postgres;

--
-- TOC entry 4935 (class 0 OID 0)
-- Dependencies: 220
-- Name: utilisateurs_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.utilisateurs_id_seq OWNED BY public.utilisateurs.id;


--
-- TOC entry 4703 (class 2604 OID 17625)
-- Name: document_versions id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.document_versions ALTER COLUMN id SET DEFAULT nextval('public.document_versions_id_seq'::regclass);


--
-- TOC entry 4699 (class 2604 OID 17595)
-- Name: documents id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.documents ALTER COLUMN id SET DEFAULT nextval('public.documents_id_seq'::regclass);


--
-- TOC entry 4696 (class 2604 OID 17584)
-- Name: dossiers id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.dossiers ALTER COLUMN id SET DEFAULT nextval('public.dossiers_id_seq'::regclass);


--
-- TOC entry 4705 (class 2604 OID 17645)
-- Name: droits_acces id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.droits_acces ALTER COLUMN id SET DEFAULT nextval('public.droits_acces_id_seq'::regclass);


--
-- TOC entry 4711 (class 2604 OID 17679)
-- Name: journal_audit id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.journal_audit ALTER COLUMN id SET DEFAULT nextval('public.journal_audit_id_seq'::regclass);


--
-- TOC entry 4687 (class 2604 OID 17530)
-- Name: roles id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.roles ALTER COLUMN id SET DEFAULT nextval('public.roles_id_seq'::regclass);


--
-- TOC entry 4692 (class 2604 OID 17565)
-- Name: types_document id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.types_document ALTER COLUMN id SET DEFAULT nextval('public.types_document_id_seq'::regclass);


--
-- TOC entry 4689 (class 2604 OID 17542)
-- Name: utilisateurs id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.utilisateurs ALTER COLUMN id SET DEFAULT nextval('public.utilisateurs_id_seq'::regclass);


--
-- TOC entry 4917 (class 0 OID 17622)
-- Dependencies: 229
-- Data for Name: document_versions; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.document_versions (id, document_id, numero_version, chemin_stockage, modifie_par, date_version, commentaire) FROM stdin;
\.


--
-- TOC entry 4915 (class 0 OID 17592)
-- Dependencies: 227
-- Data for Name: documents; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.documents (id, dossier_id, type_document_id, nom_fichier, chemin_stockage, format, taille_octets, texte_ocr, version, numerise_par, date_numerisation, date_maj) FROM stdin;
\.


--
-- TOC entry 4913 (class 0 OID 17581)
-- Dependencies: 225
-- Data for Name: dossiers; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.dossiers (id, matricule, nom_employe, prenom_employe, departement, poste, date_embauche, statut, date_creation) FROM stdin;
\.


--
-- TOC entry 4919 (class 0 OID 17642)
-- Dependencies: 231
-- Data for Name: droits_acces; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.droits_acces (id, utilisateur_id, type_document_id, dossier_id, peut_lire, peut_ecrire, peut_supprimer, accorde_par, date_octroi, date_expiration, actif) FROM stdin;
\.


--
-- TOC entry 4921 (class 0 OID 17676)
-- Dependencies: 233
-- Data for Name: journal_audit; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.journal_audit (id, utilisateur_id, action, entite, entite_id, details, adresse_ip, date_action) FROM stdin;
\.


--
-- TOC entry 4907 (class 0 OID 17527)
-- Dependencies: 219
-- Data for Name: roles; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.roles (id, code, libelle, description, created_at) FROM stdin;
1	SUPER_ADMIN	Super Administrateur	Accès total : gestion des utilisateurs, des droits et des paramètres système	2026-07-07 10:31:39.62651
2	RH	Équipe RH	Gestion complète des dossiers et documents du personnel	2026-07-07 10:31:39.62651
3	DIRECTION	Direction Générale	Accès restreint en consultation aux dossiers sensibles	2026-07-07 10:31:39.62651
4	MANAGER	Manager	Accès partiel selon droits accordés par le Super Admin	2026-07-07 10:31:39.62651
\.


--
-- TOC entry 4911 (class 0 OID 17562)
-- Dependencies: 223
-- Data for Name: types_document; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.types_document (id, code, libelle, description, duree_archivage_mois, actif, cree_par, date_creation, date_maj) FROM stdin;
1	CONTRAT	Contrat de travail	Contrats CDI, CDD, avenants	120	t	\N	2026-07-07 10:31:39.62651	2026-07-07 10:31:39.62651
2	BULLETIN_PAIE	Bulletin de paie	Fiches de paie mensuelles	60	t	\N	2026-07-07 10:31:39.62651	2026-07-07 10:31:39.62651
3	DISCIPLINAIRE	Document disciplinaire	Avertissements, mises en garde, sanctions	120	t	\N	2026-07-07 10:31:39.62651	2026-07-07 10:31:39.62651
4	EVALUATION	Évaluation annuelle	Comptes-rendus d'entretiens annuels	60	t	\N	2026-07-07 10:31:39.62651	2026-07-07 10:31:39.62651
5	PIECE_ADMIN	Pièce administrative	CIN, diplômes, attestations de formation	120	t	\N	2026-07-07 10:31:39.62651	2026-07-07 10:31:39.62651
\.


--
-- TOC entry 4909 (class 0 OID 17539)
-- Dependencies: 221
-- Data for Name: utilisateurs; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.utilisateurs (id, nom, prenom, email, mot_de_passe, role_id, fonction, site, service, date_recrutement, solde_conge, dernier_maj_solde_conge, statut, matricule) FROM stdin;
2	JABLOUN	Amenallah	admin@adwya.com	$2a$10$OkvitWtpQoWPRDHOs0hxqOYmeW1ni5q4VBInnVhhHqPqmC6QmNbfe	1	Super Administrateur	tunis	IT	2026-07-01	0.00	\N	Actif	EMP001
4	mdiri	ala	alamdiri@adwya.com	$2a$10$BterDDN1kuC8O4EuYpaZTON4C9zuSmgWXAu6GdrT9.QLc2J1Vl3Re	2	RH	sousse	VENTE	2026-07-16	0.00	\N	Actif	EMP003
\.


--
-- TOC entry 4936 (class 0 OID 0)
-- Dependencies: 228
-- Name: document_versions_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.document_versions_id_seq', 1, false);


--
-- TOC entry 4937 (class 0 OID 0)
-- Dependencies: 226
-- Name: documents_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.documents_id_seq', 1, false);


--
-- TOC entry 4938 (class 0 OID 0)
-- Dependencies: 224
-- Name: dossiers_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.dossiers_id_seq', 1, false);


--
-- TOC entry 4939 (class 0 OID 0)
-- Dependencies: 230
-- Name: droits_acces_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.droits_acces_id_seq', 1, false);


--
-- TOC entry 4940 (class 0 OID 0)
-- Dependencies: 232
-- Name: journal_audit_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.journal_audit_id_seq', 1, false);


--
-- TOC entry 4941 (class 0 OID 0)
-- Dependencies: 218
-- Name: roles_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.roles_id_seq', 4, true);


--
-- TOC entry 4942 (class 0 OID 0)
-- Dependencies: 222
-- Name: types_document_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.types_document_id_seq', 5, true);


--
-- TOC entry 4943 (class 0 OID 0)
-- Dependencies: 220
-- Name: utilisateurs_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.utilisateurs_id_seq', 4, true);


--
-- TOC entry 4740 (class 2606 OID 17630)
-- Name: document_versions document_versions_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.document_versions
    ADD CONSTRAINT document_versions_pkey PRIMARY KEY (id);


--
-- TOC entry 4735 (class 2606 OID 17602)
-- Name: documents documents_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.documents
    ADD CONSTRAINT documents_pkey PRIMARY KEY (id);


--
-- TOC entry 4731 (class 2606 OID 17590)
-- Name: dossiers dossiers_matricule_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.dossiers
    ADD CONSTRAINT dossiers_matricule_key UNIQUE (matricule);


--
-- TOC entry 4733 (class 2606 OID 17588)
-- Name: dossiers dossiers_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.dossiers
    ADD CONSTRAINT dossiers_pkey PRIMARY KEY (id);


--
-- TOC entry 4742 (class 2606 OID 17652)
-- Name: droits_acces droits_acces_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.droits_acces
    ADD CONSTRAINT droits_acces_pkey PRIMARY KEY (id);


--
-- TOC entry 4748 (class 2606 OID 17684)
-- Name: journal_audit journal_audit_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.journal_audit
    ADD CONSTRAINT journal_audit_pkey PRIMARY KEY (id);


--
-- TOC entry 4715 (class 2606 OID 17537)
-- Name: roles roles_code_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.roles
    ADD CONSTRAINT roles_code_key UNIQUE (code);


--
-- TOC entry 4717 (class 2606 OID 17535)
-- Name: roles roles_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.roles
    ADD CONSTRAINT roles_pkey PRIMARY KEY (id);


--
-- TOC entry 4727 (class 2606 OID 17574)
-- Name: types_document types_document_code_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.types_document
    ADD CONSTRAINT types_document_code_key UNIQUE (code);


--
-- TOC entry 4729 (class 2606 OID 17572)
-- Name: types_document types_document_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.types_document
    ADD CONSTRAINT types_document_pkey PRIMARY KEY (id);


--
-- TOC entry 4721 (class 2606 OID 17553)
-- Name: utilisateurs utilisateurs_email_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.utilisateurs
    ADD CONSTRAINT utilisateurs_email_key UNIQUE (email);


--
-- TOC entry 4723 (class 2606 OID 17696)
-- Name: utilisateurs utilisateurs_matricule_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.utilisateurs
    ADD CONSTRAINT utilisateurs_matricule_key UNIQUE (matricule);


--
-- TOC entry 4725 (class 2606 OID 17549)
-- Name: utilisateurs utilisateurs_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.utilisateurs
    ADD CONSTRAINT utilisateurs_pkey PRIMARY KEY (id);


--
-- TOC entry 4745 (class 1259 OID 17691)
-- Name: idx_audit_date; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_audit_date ON public.journal_audit USING btree (date_action);


--
-- TOC entry 4746 (class 1259 OID 17690)
-- Name: idx_audit_utilisateur; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_audit_utilisateur ON public.journal_audit USING btree (utilisateur_id);


--
-- TOC entry 4736 (class 1259 OID 17618)
-- Name: idx_documents_dossier; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_documents_dossier ON public.documents USING btree (dossier_id);


--
-- TOC entry 4737 (class 1259 OID 17620)
-- Name: idx_documents_ocr; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_documents_ocr ON public.documents USING gin (to_tsvector('french'::regconfig, COALESCE(texte_ocr, ''::text)));


--
-- TOC entry 4738 (class 1259 OID 17619)
-- Name: idx_documents_type; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_documents_type ON public.documents USING btree (type_document_id);


--
-- TOC entry 4743 (class 1259 OID 17673)
-- Name: idx_droits_utilisateur; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_droits_utilisateur ON public.droits_acces USING btree (utilisateur_id);


--
-- TOC entry 4718 (class 1259 OID 17560)
-- Name: idx_utilisateurs_email; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_utilisateurs_email ON public.utilisateurs USING btree (email);


--
-- TOC entry 4719 (class 1259 OID 17559)
-- Name: idx_utilisateurs_role; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_utilisateurs_role ON public.utilisateurs USING btree (role_id);


--
-- TOC entry 4744 (class 1259 OID 17674)
-- Name: uq_droit_acces; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX uq_droit_acces ON public.droits_acces USING btree (utilisateur_id, COALESCE(type_document_id, ('-1'::integer)::bigint), COALESCE(dossier_id, ('-1'::integer)::bigint));


--
-- TOC entry 4754 (class 2606 OID 17631)
-- Name: document_versions document_versions_document_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.document_versions
    ADD CONSTRAINT document_versions_document_id_fkey FOREIGN KEY (document_id) REFERENCES public.documents(id);


--
-- TOC entry 4755 (class 2606 OID 17636)
-- Name: document_versions document_versions_modifie_par_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.document_versions
    ADD CONSTRAINT document_versions_modifie_par_fkey FOREIGN KEY (modifie_par) REFERENCES public.utilisateurs(id);


--
-- TOC entry 4751 (class 2606 OID 17603)
-- Name: documents documents_dossier_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.documents
    ADD CONSTRAINT documents_dossier_id_fkey FOREIGN KEY (dossier_id) REFERENCES public.dossiers(id);


--
-- TOC entry 4752 (class 2606 OID 17613)
-- Name: documents documents_numerise_par_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.documents
    ADD CONSTRAINT documents_numerise_par_fkey FOREIGN KEY (numerise_par) REFERENCES public.utilisateurs(id);


--
-- TOC entry 4753 (class 2606 OID 17608)
-- Name: documents documents_type_document_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.documents
    ADD CONSTRAINT documents_type_document_id_fkey FOREIGN KEY (type_document_id) REFERENCES public.types_document(id);


--
-- TOC entry 4756 (class 2606 OID 17668)
-- Name: droits_acces droits_acces_accorde_par_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.droits_acces
    ADD CONSTRAINT droits_acces_accorde_par_fkey FOREIGN KEY (accorde_par) REFERENCES public.utilisateurs(id);


--
-- TOC entry 4757 (class 2606 OID 17663)
-- Name: droits_acces droits_acces_dossier_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.droits_acces
    ADD CONSTRAINT droits_acces_dossier_id_fkey FOREIGN KEY (dossier_id) REFERENCES public.dossiers(id);


--
-- TOC entry 4758 (class 2606 OID 17658)
-- Name: droits_acces droits_acces_type_document_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.droits_acces
    ADD CONSTRAINT droits_acces_type_document_id_fkey FOREIGN KEY (type_document_id) REFERENCES public.types_document(id);


--
-- TOC entry 4759 (class 2606 OID 17653)
-- Name: droits_acces droits_acces_utilisateur_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.droits_acces
    ADD CONSTRAINT droits_acces_utilisateur_id_fkey FOREIGN KEY (utilisateur_id) REFERENCES public.utilisateurs(id) ON DELETE CASCADE;


--
-- TOC entry 4760 (class 2606 OID 17685)
-- Name: journal_audit journal_audit_utilisateur_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.journal_audit
    ADD CONSTRAINT journal_audit_utilisateur_id_fkey FOREIGN KEY (utilisateur_id) REFERENCES public.utilisateurs(id);


--
-- TOC entry 4750 (class 2606 OID 17575)
-- Name: types_document types_document_cree_par_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.types_document
    ADD CONSTRAINT types_document_cree_par_fkey FOREIGN KEY (cree_par) REFERENCES public.utilisateurs(id);


--
-- TOC entry 4749 (class 2606 OID 17554)
-- Name: utilisateurs utilisateurs_role_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.utilisateurs
    ADD CONSTRAINT utilisateurs_role_id_fkey FOREIGN KEY (role_id) REFERENCES public.roles(id);


-- Completed on 2026-07-16 11:01:05

--
-- PostgreSQL database dump complete
--

\unrestrict 8884FUtyvMeETRMMXCahzcY0OFTfUv2zHDBdE2PJnAhjurcIIdsVH5SZJXbedRA

