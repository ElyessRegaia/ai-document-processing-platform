// src/app/core/services/user-permission.service.ts

import { Injectable } from '@angular/core';
import { HttpClient } from '@angular/common/http';
import { Observable } from 'rxjs';
import { environment } from '../../../environments/environment';
import { UpdatePermissionDto, UserPermission } from '../models/user.model';

/**
 * Gère les overrides individuels d'UN utilisateur précis.
 * Deux comptes du même rôle peuvent avoir des permissions différentes une
 * fois que l'admin a modifié explicitement l'un des deux via ce service.
 */
@Injectable({ providedIn: 'root' })
export class UserPermissionService {
  constructor(private http: HttpClient) {}

  private urlFor(userId: number): string {
    return `${environment.apiUrl}/api/utilisateurs/${userId}/permissions`;
  }

  /** Permissions effectives de cet utilisateur + indication héritée/personnalisée */
  getPermissions(userId: number): Observable<UserPermission[]> {
    return this.http.get<UserPermission[]>(this.urlFor(userId));
  }

  /** Applique des overrides personnalisés pour cet utilisateur uniquement */
  updatePermissions(userId: number, permissions: UpdatePermissionDto[]): Observable<void> {
    return this.http.put<void>(this.urlFor(userId), { permissions });
  }

  /** Fait revenir UNE permission de cet utilisateur au défaut de son rôle */
  resetPermission(userId: number, permissionCode: string): Observable<void> {
    return this.http.delete<void>(`${this.urlFor(userId)}/${permissionCode}`);
  }
}
