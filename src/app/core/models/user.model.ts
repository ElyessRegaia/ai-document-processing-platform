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
  promuDepuisEmploye?: boolean; // NOUVEAU — true si créé depuis la fiche d'un employé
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

// ============================================================================
// NOUVEAU — Système de permissions (défauts par rôle + overrides par
// utilisateur). Voir PermissionService / UserPermissionService.
// ============================================================================

export type NiveauAcces = 'AUCUN' | 'LECTURE' | 'COMPLET';

/** Une ligne de permission telle que renvoyée par le backend (défauts de rôle ou permissions effectives de l'utilisateur connecté) */
export interface RolePermission {
  permissionId: number;
  permissionCode: string;
  libelle: string;
  niveau: NiveauAcces;
}

/** Une ligne de la matrice d'admin (page /roles) : un rôle x toutes ses permissions par défaut */
export interface RoleMatrixRow {
  roleId: number;
  roleCode: string;
  roleLibelle: string;
  permissions: RolePermission[];
}

/** Une permission pour UN utilisateur précis, avec indication héritée/personnalisée */
export interface UserPermission {
  permissionId: number;
  code: string;
  libelle: string;
  niveauEffectif: NiveauAcces;
  /** true = valeur personnalisée pour CET utilisateur ; false = héritée du rôle */
  isOverride: boolean;
}

export interface UpdatePermissionDto {
  permissionId: number;
  niveau: NiveauAcces;
}
