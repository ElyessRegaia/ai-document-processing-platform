export interface JournalAudit {
  id: number;
  utilisateurId: number | null;
  utilisateurNomComplet: string;
  action: string;
  entite: string;
  entiteId: number | null;
  details: string;
  adresseIp: string;
  dateAction: string; // ISO string renvoyé par le backend
}

export interface PageResponse<T> {
  content: T[];
  totalElements: number;
  totalPages: number;
  number: number; // page courante (0-indexée)
  size: number;
}

export interface JournalAuditFilters {
  action?: string;
  entite?: string;
  utilisateurId?: number;
  dateDebut?: string;
  dateFin?: string;
}

// Doit rester synchronisé avec les actions journalisées côté backend
export const AUDIT_ACTIONS: { value: string; label: string }[] = [
  { value: 'CONSULTATION_DOCUMENT', label: "Consultation d'un document" },
  { value: 'TELECHARGEMENT_DOCUMENT', label: "Téléchargement d'un document" },
  { value: 'IMPORT_DOCUMENT', label: "Upload d'un document" },
  { value: 'ANALYSE_DOCUMENT', label: "Analyse IA d'un document" },
  { value: 'VALIDATION_DOCUMENT', label: "Validation d'un document" },
  { value: 'SUPPRESSION_DOCUMENT', label: "Suppression d'un document" },
  { value: 'CREATION_UTILISATEUR', label: "Création d'un utilisateur" },
  { value: 'MODIFICATION_UTILISATEUR', label: "Modification d'un utilisateur" },
  { value: 'SUPPRESSION_UTILISATEUR', label: "Suppression d'un utilisateur" },
  { value: 'CHANGEMENT_ROLE', label: "Changement de rôle" },
  { value: 'CHANGEMENT_PERMISSION', label: "Changement de permission" },
];

export const AUDIT_ENTITES: { value: string; label: string }[] = [
  { value: 'DOCUMENT', label: 'Document' },
  { value: 'UTILISATEUR', label: 'Utilisateur' },
  { value: 'ROLE', label: 'Rôle' },
];
