import { Injectable } from '@angular/core';
import { HttpClient } from '@angular/common/http';
import { Observable } from 'rxjs';
import { environment } from '../../../environments/environment';
import { DocumentAnalysisResponse } from '../models/document-analysis.model';

@Injectable({ providedIn: 'root' })
export class DocumentAnalysisService {
  private readonly endpoint = `${environment.apiUrl}/api/documents/analyze`;

  constructor(private http: HttpClient) {}

  analyze(documents: File[]): Observable<DocumentAnalysisResponse> {
    const formData = new FormData();

    documents.forEach(document => {
      formData.append('documents', document, document.name);
    });

    return this.http.post<DocumentAnalysisResponse>(this.endpoint, formData);
  }
}
