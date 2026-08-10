export interface AppNotification {
  id: number;
  type: string;
  titre: string;
  message: string;
  entite: string | null;
  entiteId: number | null;
  lien: string | null;
  declenchePar: string | null;
  lu: boolean;
  dateCreation: string;
  dateLecture: string | null;
}

export interface PageResponse<T> {
  content: T[];
  totalElements: number;
  totalPages: number;
  number: number;
  size: number;
}

export const NOTIFICATION_ICONS: Record<string, string> = {
  CREATION_EMPLOYE: '👤',
  ACTIVATION_COMPTE: '✅',
  DESACTIVATION_COMPTE: '⛔',
  // NOUVEAU : notification quand un admin crée un compte utilisateur pour un employé
  PROMOTION_EMPLOYE: '🔑',
  SUPPRESSION_UTILISATEUR: '🗑️',
  NOUVEAU_DOCUMENT: '📄',
  DOCUMENT_VALIDE: '✔️',
  DOCUMENT_REFUSE: '❌',
  DOCUMENT_SUPPRIME: '🗑️',
  DOCUMENT_EXPIRE_BIENTOT: '⏰',
  ECHEC_OCR: '⚠️',
};

export const ENTITE_LABELS: Record<string, string> = {
  DOCUMENT: 'Document',
  UTILISATEUR: 'Utilisateur',
  EMPLOYE: 'Employé',
  ROLE: 'Rôle',
};
