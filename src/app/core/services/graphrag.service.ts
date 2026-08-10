import { HttpClient } from '@angular/common/http';
import { Injectable } from '@angular/core';
import { Observable } from 'rxjs';
import { environment } from '../../../environments/environment';
import {
  GraphRagResponse,
  GraphRagStatus,
  GraphRagHistoryMessage
} from '../models/graphrag.model';

@Injectable({ providedIn: 'root' })
export class GraphRagService {
  private readonly baseUrl = `${environment.apiUrl}/api/graphrag`;

  constructor(private http: HttpClient) {}

  status(): Observable<GraphRagStatus> {
    return this.http.get<GraphRagStatus>(`${this.baseUrl}/status`);
  }

  ask(
    question: string,
    history: GraphRagHistoryMessage[] = []
  ): Observable<GraphRagResponse> {
    return this.http.post<GraphRagResponse>(`${this.baseUrl}/chat`, {
      question,
      history: history.slice(-10)
    });
  }
}
