import { HttpClient, HttpParams } from '@angular/common/http';
import { Injectable } from '@angular/core';
import { Observable } from 'rxjs';
import { environment } from '../../../environments/environment';
import { JournalAudit, JournalAuditFilters, PageResponse } from '../models/journal-audit.model';

@Injectable({ providedIn: 'root' })
export class JournalAuditService {
  private baseUrl = `${environment.apiUrl}/api/journal-audit`;

  constructor(private http: HttpClient) {}

  getAll(
    filters: JournalAuditFilters,
    page: number,
    size: number
  ): Observable<PageResponse<JournalAudit>> {
    let params = new HttpParams()
      .set('page', page.toString())
      .set('size', size.toString())
      .set('sort', 'dateAction,desc');

    if (filters.action) {
      params = params.set('action', filters.action);
    }
    if (filters.entite) {
      params = params.set('entite', filters.entite);
    }
    if (filters.utilisateurId) {
      params = params.set('utilisateurId', filters.utilisateurId.toString());
    }
    if (filters.dateDebut) {
      params = params.set('dateDebut', filters.dateDebut);
    }
    if (filters.dateFin) {
      params = params.set('dateFin', filters.dateFin);
    }

    return this.http.get<PageResponse<JournalAudit>>(this.baseUrl, { params });
  }
}
