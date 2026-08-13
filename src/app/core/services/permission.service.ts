// src/app/core/services/permission.service.ts

import { Injectable, signal } from '@angular/core';
import { HttpClient } from '@angular/common/http';
import { Observable, tap } from 'rxjs';
import { environment } from '../../../environments/environment';
import {
  NiveauAcces,
  Role,
  RoleMatrixRow,
  RolePermission,
  UpdatePermissionDto,
} from '../models/user.model';

const RANK: Record<NiveauAcces, number> = { AUCUN: 0, LECTURE: 1, COMPLET: 2 };

@Injectable({ providedIn: 'root' })
export class PermissionService {
  private baseUrl = `${environment.apiUrl}/api/roles`;

  private permissionsMap = signal<Map<string, NiveauAcces>>(new Map());
  readonly permissions = this.permissionsMap.asReadonly();

  constructor(private http: HttpClient) {}

  loadMyPermissions(): Observable<RolePermission[]> {
    return this.http.get<RolePermission[]>(`${this.baseUrl}/me/permissions`).pipe(
      tap((perms) => {
        const map = new Map<string, NiveauAcces>();
        perms.forEach((p) => map.set(p.permissionCode, p.niveau));
        this.permissionsMap.set(map);
        localStorage.setItem('permissions', JSON.stringify(perms));
      })
    );
  }

  refresh(): void {
    this.loadMyPermissions().subscribe({
      error: () => {
        // Silently ignore — a transient failure here shouldn't disrupt
        // navigation. The user keeps their last-known permissions until
        // the next successful refresh.
      }
    });
  }

  restoreFromStorage(): void {
    const raw = localStorage.getItem('permissions');
    if (!raw) return;
    const map = new Map<string, NiveauAcces>();
    (JSON.parse(raw) as RolePermission[]).forEach((p) => map.set(p.permissionCode, p.niveau));
    this.permissionsMap.set(map);
  }

  clear(): void {
    this.permissionsMap.set(new Map());
    localStorage.removeItem('permissions');
  }

  has(code: string, minNiveau: NiveauAcces = 'LECTURE'): boolean {
    const niveau = this.permissionsMap().get(code) ?? 'AUCUN';
    return RANK[niveau] >= RANK[minNiveau];
  }

  hasAnyData(): boolean {
    return this.permissionsMap().size > 0;
  }

  getMatrix(): Observable<RoleMatrixRow[]> {
    return this.http.get<RoleMatrixRow[]>(`${this.baseUrl}/matrix`);
  }

  updateRolePermissions(roleId: number, permissions: UpdatePermissionDto[]): Observable<void> {
    return this.http.put<void>(`${this.baseUrl}/${roleId}/permissions`, { permissions });
  }

  // -------------------------------------------------------------------
  // NOUVEAU — liste simple des rôles (id, code, libelle), utilisée pour
  // remplir un <select> dans un formulaire (ex: création d'utilisateur).
  // -------------------------------------------------------------------
  getAllRoles(): Observable<Role[]> {
    return this.http.get<Role[]>(this.baseUrl);
  }
}
