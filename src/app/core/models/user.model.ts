// src/app/core/models/user.model.ts

export interface Role {
  id: number;
  code: string;
  libelle: string;
}

export type Statut = 'Actif' | 'Inactif' | 'Conge';

export interface Utilisateur {
  id: number;
  nom: string;
  prenom: string;
  email: string;
  roleId: number;
  roleCode: string;
  roleLibelle: string;
  fonction: string | null;
  matricule: string | null;
  site: string | null;
  service: string | null;
  dateRecrutement: string | null; // ISO date string
  soldeConge: number;
  dernierMajSoldeConge: string | null;
  statut: Statut;
}

export interface UtilisateurCreateRequest {
  nom: string;
  prenom: string;
  email: string;
  motDePasse: string;
  roleId: number;
  fonction?: string;
  matricule?: string;
  site?: string;
  service?: string;
  dateRecrutement?: string;
  soldeConge?: number;
}

export interface UtilisateurUpdateRequest {
  nom: string;
  prenom: string;
  email: string;
  roleId: number;
  fonction?: string;
  matricule?: string;
  site?: string;
  service?: string;
  dateRecrutement?: string;
  soldeConge?: number;
  statut?: Statut;
}

/** Spring Data Page<T> shape, as returned by GET /api/utilisateurs */
export interface Page<T> {
  content: T[];
  totalElements: number;
  totalPages: number;
  number: number; // current page index (0-based)
  size: number;
}

// ============================================================================
// Auth models — used by AuthService for login / current session
// Renamed from "User" to "AuthUser" to avoid colliding with "Utilisateur" above.
// ============================================================================

export interface AuthUser {
  token: string;
  nom: string;
  prenom: string;
  email: string;
  role: string;
}

export interface LoginRequest {
  email: string;
  password: string;
}
