export interface Dossier {
  id: number;
  matricule: string;
  nomEmploye: string;
  prenomEmploye: string;
  departement: string | null;
  poste: string | null;
  dateEmbauche: string | null;
  statut: string;
  dateCreation: string;
  nombreDocuments: number;
}

export interface StoredDocument {
  id: number;
  dossierId: number;
  dossierMatricule: string;
  dossierEmployeNom: string;
  typeDocumentId: number;
  typeDocumentCode: string;
  typeDocumentLibelle: string;
  typeDocumentPropose: string | null;
  dossierProposeId: number | null;
  dossierProposeMatricule: string | null;
  dossierProposeEmployeNom: string | null;
  statutTraitement:
    | 'A_ANALYSER'
    | 'EN_COURS'
    | 'ANALYSE'
    | 'MANUEL'
    | 'ERREUR';
  statutValidation: 'EN_ATTENTE' | 'APPROUVE' | 'REFUSE';
  modeImport: 'SMART' | 'TARGETED_AI' | 'MANUAL';
  champsManuels: string | null;
  scoreClassification: number | null;
  scoreCompletude: number | null;
  scoreMatching: number | null;
  texteExtrait: string | null;
  methodeExtraction: string | null;
  scoreOcr: number | null;
  nombrePages: number | null;
  pagesOcr: number | null;
  revisionOcrRequise: boolean | null;
  nomFichier: string;
  format: string;
  tailleOctets: number;
  version: number;
  numeriseParId: number | null;
  numeriseParNom: string | null;
  valideParId: number | null;
  valideParNom: string | null;
  dateNumerisation: string;
  dateMaj: string;
  dateTraitement: string | null;
  dateValidation: string | null;
}

export interface DocumentType {
  id: number;
  code: string;
  libelle: string;
  description: string | null;
  obligatoireDossier: boolean;
}

export type FolderImportMode = 'TARGETED_AI' | 'MANUAL';
