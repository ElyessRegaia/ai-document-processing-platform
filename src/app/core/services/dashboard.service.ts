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

@Injectable({
  providedIn: 'root'
})
export class DashboardService {

  private baseUrl = `${environment.apiUrl}/api/dashboard`;

  constructor(
    private http: HttpClient
  ) {}

  getStats(): Observable<DashboardStats> {
    return this.http.get<DashboardStats>(
      `${this.baseUrl}/stats`
    );
  }
}
