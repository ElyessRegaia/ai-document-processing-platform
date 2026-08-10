import { HttpClient } from '@angular/common/http';
import { Injectable } from '@angular/core';
import { Observable } from 'rxjs';
import { environment } from '../../../environments/environment';
import {
  FolderCompletenessResponse,
  ReindexResponse,
  SearchIndexStatus,
  SemanticSearchRequest,
  SemanticSearchResponse
} from '../models/semantic-search.model';

@Injectable({ providedIn: 'root' })
export class SemanticSearchService {
  private readonly baseUrl = `${environment.apiUrl}/api/search`;

  constructor(private http: HttpClient) {}

  status(): Observable<SearchIndexStatus> {
    return this.http.get<SearchIndexStatus>(`${this.baseUrl}/status`);
  }

  search(
    request: SemanticSearchRequest
  ): Observable<SemanticSearchResponse> {
    return this.http.post<SemanticSearchResponse>(
      this.baseUrl,
      request
    );
  }

  reindex(): Observable<ReindexResponse> {
    return this.http.post<ReindexResponse>(
      `${this.baseUrl}/reindex`,
      {}
    );
  }

  missingDocuments(
    employeeQuery: string
  ): Observable<FolderCompletenessResponse> {
    return this.http.post<FolderCompletenessResponse>(
      `${this.baseUrl}/missing-documents`,
      { employeeQuery }
    );
  }
}
