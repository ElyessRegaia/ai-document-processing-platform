import { CommonModule } from '@angular/common';
import { Component, ElementRef, OnInit, ViewChild } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { RouterLink } from '@angular/router';
import {
  LucideBot,
  LucideDynamicIcon,
  LucideExternalLink,
  LucideFileText,
  LucideFolderOpen,
  LucideLockKeyhole,
  LucideRotateCcw,
  LucideSend,
  LucideShieldCheck,
  LucideSparkles
} from '@lucide/angular';
import {
  GraphRagMessage,
  GraphRagResponse,
  GraphRagSource,
  GraphRagStatus,
  RetrievalMode
} from '../../core/models/graphrag.model';
import { DossierService } from '../../core/services/dossier.service';
import { GraphRagService } from '../../core/services/graphrag.service';

@Component({
  selector: 'app-chat',
  standalone: true,
  imports: [
    CommonModule,
    FormsModule,
    RouterLink,
    LucideDynamicIcon,
    LucideBot,
    LucideExternalLink,
    LucideFileText,
    LucideFolderOpen,
    LucideLockKeyhole,
    LucideRotateCcw,
    LucideSend,
    LucideShieldCheck,
    LucideSparkles
  ],
  templateUrl: './chat.component.html',
  styleUrl: './chat.component.css'
})
export class ChatComponent implements OnInit {
  @ViewChild('conversation') conversation?: ElementRef<HTMLElement>;

  question = '';
  loading = false;
  openingDocumentId: number | null = null;
  expandedResponses = new Set<GraphRagResponse>();
  errorMessage = '';
  status: GraphRagStatus | null = null;

  messages: GraphRagMessage[];

  readonly examples = [
    {
      title: 'Piloter les effectifs',
      text: 'Combien d’employés avons-nous ?',
      icon: 'users'
    },
    {
      title: 'Vérifier un dossier',
      text: 'Quels documents manquent à l’employé 0074 ?',
      icon: 'folder-open'
    },
    {
      title: 'Explorer un employé',
      text: 'Quels documents sont associés à Mariem Abbassi ?',
      icon: 'search'
    },
    {
      title: 'Comprendre le contenu',
      text: 'Qui doit reprendre son poste après une absence injustifiée ?',
      icon: 'file-text'
    },
    {
      title: 'Connaître ADWYA',
      text: 'Présente ADWYA et Kilani Groupe',
      icon: 'sparkles'
    }
  ];

  constructor(
    private graphRagService: GraphRagService,
    private dossierService: DossierService
  ) {
    this.messages = this.graphRagService.conversation;
  }

  ngOnInit(): void {
    this.graphRagService.status().subscribe({
      next: status => this.status = status,
      error: () => this.status = null
    });
  }

  useExample(text: string): void {
    if (this.loading) return;
    this.question = text;
    this.send();
  }

  send(): void {
    const question = this.question.trim();
    if (question.length < 3 || this.loading) return;

    const history = this.messages.slice(-20).map(message => ({
      role: message.role,
      content: message.text
    }));
    this.messages.push({ role: 'user', text: question });
    this.question = '';
    this.loading = true;
    this.errorMessage = '';
    this.scrollToBottom();

    this.graphRagService.ask(question, history).subscribe({
      next: response => {
        this.messages.push({
          role: 'assistant',
          text: response.answer,
          response
        });
        this.loading = false;
        this.scrollToLatestMessage();
      },
      error: error => {
        this.errorMessage = error?.error?.message
          ?? error?.error?.detail
          ?? 'L’assistant ne peut pas répondre pour le moment.';
        this.loading = false;
      }
    });
  }

  resetConversation(): void {
    if (this.loading) return;
    this.graphRagService.resetConversation();
    this.expandedResponses.clear();
    this.errorMessage = '';
    this.question = '';
  }

  onComposerKeydown(event: Event): void {
    const keyboardEvent = event as KeyboardEvent;
    if (!keyboardEvent.shiftKey) {
      keyboardEvent.preventDefault();
      this.send();
    }
  }

  retrievalLabel(mode: RetrievalMode): string {
    const labels: Record<RetrievalMode, string> = {
      GRAPH: 'Raisonnement par graphe',
      SEMANTIC: 'Recherche dans le contenu',
      HYBRID: 'Graphe + contenu',
      KNOWLEDGE: 'Base de connaissances vérifiée'
    };
    return labels[mode];
  }

  confidenceLabel(response: GraphRagResponse): string {
    return {
      HIGH: 'Confiance élevée',
      MEDIUM: 'Confiance moyenne',
      LOW: 'À vérifier'
    }[response.confidence];
  }

  sourceInitials(source: GraphRagSource): string {
    if (source.source_type === 'GRAPH') return 'RH';
    if (source.source_type === 'KNOWLEDGE') return 'KB';
    if (source.source_type === 'POLICY') return 'PD';
    return (source.employee_name || 'Document')
      .split(/\s+/)
      .slice(0, 2)
      .map(part => part.charAt(0))
      .join('')
      .toUpperCase();
  }

  sourceOwner(source: GraphRagSource): string {
    if (source.employee_name) return source.employee_name;
    const labels: Record<GraphRagSource['source_type'], string> = {
      GRAPH: 'Graphe RH Neo4j',
      KNOWLEDGE: 'Base de connaissances',
      POLICY: 'Politique documentaire',
      DOSSIER: 'Dossier RH',
      DOCUMENT: 'Document RH'
    };
    return labels[source.source_type];
  }

  sourceKind(source: GraphRagSource): string {
    const labels: Record<GraphRagSource['source_type'], string> = {
      GRAPH: 'Résultat agrégé Neo4j',
      KNOWLEDGE: 'Information vérifiée',
      POLICY: 'Règle de classement',
      DOSSIER: 'Dossier employé',
      DOCUMENT: 'Document approuvé'
    };
    return labels[source.source_type];
  }

  visibleSources(response: GraphRagResponse): GraphRagSource[] {
    return this.expandedResponses.has(response)
      ? response.sources
      : response.sources.slice(0, 4);
  }

  toggleSources(response: GraphRagResponse): void {
    if (this.expandedResponses.has(response)) {
      this.expandedResponses.delete(response);
    } else {
      this.expandedResponses.add(response);
    }
  }

  openDocument(source: GraphRagSource): void {
    if (!source.document_id || this.openingDocumentId !== null) return;
    this.openingDocumentId = source.document_id;
    this.dossierService.content(source.document_id).subscribe({
      next: blob => {
        const url = URL.createObjectURL(blob);
        window.open(url, '_blank', 'noopener');
        setTimeout(() => URL.revokeObjectURL(url), 60_000);
        this.openingDocumentId = null;
      },
      error: () => {
        this.errorMessage = 'Impossible d’ouvrir ce document.';
        this.openingDocumentId = null;
      }
    });
  }

  trackMessage(index: number): number {
    return index;
  }

  private scrollToBottom(): void {
    setTimeout(() => {
      const element = this.conversation?.nativeElement;
      element?.scrollTo({ top: element.scrollHeight, behavior: 'smooth' });
    });
  }

  private scrollToLatestMessage(): void {
    setTimeout(() => {
      const element = this.conversation?.nativeElement;
      const messages = element?.querySelectorAll<HTMLElement>('.message');
      const latest = messages?.item(messages.length - 1);
      if (element && latest) {
        element.scrollTo({
          top: latest.offsetTop - element.offsetTop - 6,
          behavior: 'smooth'
        });
      }
    });
  }
}
