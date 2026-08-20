import { HttpClient } from '@angular/common/http';
import { Injectable } from '@angular/core';
import { Observable } from 'rxjs';
import { environment } from '../../../environments/environment';
import {
  GraphRagMessage,
  GraphRagResponse,
  GraphRagStatus,
  GraphRagHistoryMessage
} from '../models/graphrag.model';

@Injectable({ providedIn: 'root' })
export class GraphRagService {
  private readonly baseUrl = `${environment.apiUrl}/api/graphrag`;

  constructor(private http: HttpClient) {}

  readonly conversation: GraphRagMessage[] = [
    {
      role: 'assistant',
      text: 'Bonjour ! Je suis votre assistant documentaire RH. Décrivez ce que vous cherchez, même avec vos propres mots : je peux vous poser une question si une précision est nécessaire.'
    }
  ];

  resetConversation(): void {
    this.conversation.splice(0, this.conversation.length, {
      role: 'assistant',
      text: 'Nouvelle conversation démarrée. Comment puis-je vous aider ?'
    });
  }

  status(): Observable<GraphRagStatus> {
    return this.http.get<GraphRagStatus>(`${this.baseUrl}/status`);
  }

  ask(
    question: string,
    history: GraphRagHistoryMessage[] = []
  ): Observable<GraphRagResponse> {
    return this.http.post<GraphRagResponse>(`${this.baseUrl}/chat`, {
      question,
      history: history.slice(-20)
    });
  }
}
