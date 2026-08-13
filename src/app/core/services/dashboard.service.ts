import { Injectable } from '@angular/core';
import { HttpClient } from '@angular/common/http';
import { Observable } from 'rxjs';
import { environment } from '../../../environments/environment';

export interface DashboardStats {
  totalEmployees: number;
  activeEmployees: number;
  totalDocuments: number;
  scannedToday: number;
  ocrSuccess: number;
  pendingValidation: number;
  missingDocs: number;
  expired: number;
}

export interface RecentDocumentDto {
  name: string;
  meta: string;
  status: 'expired' | 'valid' | 'pending' | null;
}

export interface ActivityItemDto {
  actor: string;
  action: string;
  subject: string;
  time: string;
}

export interface TypeDistributionDto {
  label: string;
  value: number;
  color: string;
}

export interface SeriesDto {
  uploads: number[];
  ocr: number[];
}

export interface MonthlyDocumentsDto {
  documents: number[];
}

@Injectable({
  providedIn: 'root'
})
export class DashboardService {

  private baseUrl = `${environment.apiUrl}/api/dashboard`;

  constructor(
    private http: HttpClient
  ) {}

  getStats(): Observable<DashboardStats> {
    return this.http.get<DashboardStats>(`${this.baseUrl}/stats`);
  }

  getRecentDocuments(): Observable<RecentDocumentDto[]> {
    return this.http.get<RecentDocumentDto[]>(`${this.baseUrl}/recent-documents`);
  }

  getActivityFeed(): Observable<ActivityItemDto[]> {
    return this.http.get<ActivityItemDto[]>(`${this.baseUrl}/activity-feed`);
  }

  getTypeDistribution(): Observable<TypeDistributionDto[]> {
    return this.http.get<TypeDistributionDto[]>(`${this.baseUrl}/type-distribution`);
  }

  getUploadsOcrSeries(period: 'week' | 'month' | 'year'): Observable<SeriesDto> {
    return this.http.get<SeriesDto>(`${this.baseUrl}/uploads-ocr-series?period=${period}`);
  }

  getMonthlyDocuments(): Observable<MonthlyDocumentsDto> {
    return this.http.get<MonthlyDocumentsDto>(`${this.baseUrl}/monthly-documents`);
  }
}