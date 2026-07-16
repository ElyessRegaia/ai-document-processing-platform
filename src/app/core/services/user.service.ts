// src/app/core/services/user.service.ts

import { Injectable } from '@angular/core';
import { HttpClient, HttpParams } from '@angular/common/http';
import { Observable } from 'rxjs';
import { environment } from '../../../environments/environment';
import {
  Utilisateur,
  UtilisateurCreateRequest,
  UtilisateurUpdateRequest,
  Page,
  Statut
} from '../models/user.model';

@Injectable({ providedIn: 'root' })
export class UserService {
  private baseUrl = `${environment.apiUrl}/api/utilisateurs`;

  constructor(private http: HttpClient) {}

  getAll(params: {
    search?: string;
    site?: string;
    service?: string;
    statut?: string;
    page?: number;
    size?: number;
    sort?: string;
  } = {}): Observable<Page<Utilisateur>> {
    let httpParams = new HttpParams()
      .set('page', params.page ?? 0)
      .set('size', params.size ?? 10);
    if (params.search) httpParams = httpParams.set('search', params.search);
    if (params.site) httpParams = httpParams.set('site', params.site);
    if (params.service) httpParams = httpParams.set('service', params.service);
    if (params.statut) httpParams = httpParams.set('statut', params.statut);
    if (params.sort) httpParams = httpParams.set('sort', params.sort);

    return this.http.get<Page<Utilisateur>>(this.baseUrl, { params: httpParams });
  }

  getById(id: number): Observable<Utilisateur> {
    return this.http.get<Utilisateur>(`${this.baseUrl}/${id}`);
  }

  create(user: UtilisateurCreateRequest): Observable<Utilisateur> {
    return this.http.post<Utilisateur>(this.baseUrl, user);
  }

  update(id: number, user: UtilisateurUpdateRequest): Observable<Utilisateur> {
    return this.http.put<Utilisateur>(`${this.baseUrl}/${id}`, user);
  }

  changeStatut(id: number, statut: Statut): Observable<Utilisateur> {
    return this.http.patch<Utilisateur>(`${this.baseUrl}/${id}/statut`, { statut });
  }

  delete(id: number): Observable<void> {
    return this.http.delete<void>(`${this.baseUrl}/${id}`);
  }
}
