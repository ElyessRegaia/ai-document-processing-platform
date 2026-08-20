import { HttpClient, HttpParams } from '@angular/common/http';
import { Injectable } from '@angular/core';
import { Observable } from 'rxjs';
import { environment } from '../../../environments/environment';
import {
  DocumentType,
  Dossier,
  FolderImportMode,
  StoredDocument
} from '../models/dossier.model';
import { Page } from '../models/user.model';

@Injectable({ providedIn: 'root' })
export class DossierService {
  private readonly apiUrl = environment.apiUrl;

  constructor(private http: HttpClient) {}

  getAll(
    search = '',
    page = 0,
    size = 20
  ): Observable<Page<Dossier>> {
    let params = new HttpParams()
      .set('page', page)
      .set('size', size)
      .set('sort', 'nomEmploye,asc');

    if (search.trim()) {
      params = params.set('search', search.trim());
    }

    return this.http.get<Page<Dossier>>(
      `${this.apiUrl}/api/dossiers`,
      { params }
    );
  }

  getById(id: number): Observable<Dossier> {
    return this.http.get<Dossier>(
      `${this.apiUrl}/api/dossiers/${id}`
    );
  }

  getDocuments(dossierId: number): Observable<StoredDocument[]> {
    return this.http.get<StoredDocument[]>(
      `${this.apiUrl}/api/dossiers/${dossierId}/documents`
    );
  }

  getAllDocuments(
    search = '',
    page = 0,
    size = 20
  ): Observable<Page<StoredDocument>> {
    let params = new HttpParams()
      .set('page', page)
      .set('size', size)
      .set('sort', 'dateNumerisation,desc');
    if (search.trim()) {
      params = params.set('search', search.trim());
    }
    return this.http.get<Page<StoredDocument>>(
      `${this.apiUrl}/api/documents`,
      { params }
    );
  }

  getDocumentTypes(): Observable<DocumentType[]> {
    return this.http.get<DocumentType[]>(
      `${this.apiUrl}/api/types-document`
    );
  }

  upload(
    dossierId: number,
    file: File,
    importMode: FolderImportMode,
    typeDocumentId: number | null = null,
    manualFields: Record<string, string> | null = null
  ): Observable<StoredDocument> {
    const formData = new FormData();
    formData.append('file', file, file.name);
    formData.append('importMode', importMode);
    if (typeDocumentId !== null) {
      formData.append('typeDocumentId', String(typeDocumentId));
    }
    if (manualFields !== null) {
      formData.append('manualFields', JSON.stringify(manualFields));
    }

    return this.http.post<StoredDocument>(
      `${this.apiUrl}/api/dossiers/${dossierId}/documents`,
      formData
    );
  }

  content(documentId: number): Observable<Blob> {
    return this.http.get(
      `${this.apiUrl}/api/documents/${documentId}/content`,
      { responseType: 'blob' }
    );
  }

  delete(documentId: number): Observable<void> {
    return this.http.delete<void>(
      `${this.apiUrl}/api/documents/${documentId}`
    );
  }

  analyze(documentId: number): Observable<StoredDocument> {
    return this.http.post<StoredDocument>(
      `${this.apiUrl}/api/documents/${documentId}/analyze`,
      {}
    );
  }

  validate(
    documentId: number,
    decision: 'APPROUVER' | 'REFUSER'
  ): Observable<StoredDocument> {
    return this.http.post<StoredDocument>(
      `${this.apiUrl}/api/documents/${documentId}/validate`,
      { decision }
    );
  }

  correctOcrText(
    documentId: number,
    texteCorrige: string
  ): Observable<StoredDocument> {
    return this.http.post<StoredDocument>(
      `${this.apiUrl}/api/documents/${documentId}/ocr-text`,
      { texteCorrige }
    );
  }
}
