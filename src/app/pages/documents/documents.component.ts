import { CommonModule } from '@angular/common';
import { Component, OnInit } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { RouterLink } from '@angular/router';
import { StoredDocument } from '../../core/models/dossier.model';
import { AuthService } from '../../core/services/auth.service';
import { DossierService } from '../../core/services/dossier.service';
import { PermissionService } from '../../core/services/permission.service';

type DocumentFilter = 'TOUS' | 'EN_ATTENTE' | 'APPROUVE' | 'REFUSE' | 'ERREUR';

@Component({
  selector: 'app-documents',
  standalone: true,
  imports: [CommonModule, FormsModule, RouterLink],
  templateUrl: './documents.component.html',
  styleUrl: './documents.component.css'
})
export class DocumentsComponent implements OnInit {
  documents: StoredDocument[] = [];
  search = '';
  filter: DocumentFilter = 'TOUS';
  page = 0;
  totalPages = 0;
  totalElements = 0;
  loading = true;
  busyDocumentId: number | null = null;
  errorMessage = '';
  successMessage = '';

  constructor(
    private dossierService: DossierService,
    private authService: AuthService,
    private permissionService: PermissionService
  ) {}

  get canUploadDocuments(): boolean {
    return this.permissionService.has('UPLOAD_DOCUMENTS', 'COMPLET');
  }

  get canValidateDocuments(): boolean {
    return this.permissionService.has('VALIDER_DOCUMENTS', 'COMPLET');
  }

  // Alias so the template's `canValidate` reference resolves.
  get canValidate(): boolean {
    return this.canValidateDocuments;
  }

  get canDeleteDocuments(): boolean {
    return this.permissionService.has('SUPPRIMER_DOCUMENTS', 'COMPLET');
  }

  get visibleDocuments(): StoredDocument[] {
    if (this.filter === 'TOUS') {
      return this.documents;
    }
    if (this.filter === 'ERREUR') {
      return this.documents.filter(
        document => document.statutTraitement === 'ERREUR'
      );
    }
    return this.documents.filter(
      document => document.statutValidation === this.filter
    );
  }

  ngOnInit(): void {
    this.load();
  }

  load(): void {
    this.loading = true;
    this.errorMessage = '';
    this.dossierService
      .getAllDocuments(this.search, this.page)
      .subscribe({
        next: response => {
          this.documents = response.content;
          this.totalPages = response.totalPages;
          this.totalElements = response.totalElements;
          this.loading = false;
        },
        error: error => {
          this.errorMessage =
            error?.error?.message ?? 'Impossible de charger les documents.';
          this.loading = false;
        }
      });
  }

  searchChanged(): void {
    this.page = 0;
    this.load();
  }

  setFilter(filter: DocumentFilter): void {
    this.filter = filter;
  }

  goToPage(page: number): void {
    if (page < 0 || page >= this.totalPages) {
      return;
    }
    this.page = page;
    this.load();
  }

  analyze(document: StoredDocument): void {
    this.runDocumentAction(
      document,
      this.dossierService.analyze(document.id),
      'Analyse intelligente terminée.'
    );
  }

  validate(
    document: StoredDocument,
    decision: 'APPROUVER' | 'REFUSER'
  ): void {
    this.runDocumentAction(
      document,
      this.dossierService.validate(document.id, decision),
      decision === 'APPROUVER'
        ? 'Proposition approuvée et dossier mis à jour.'
        : 'Proposition refusée. Le document reste à classer.'
    );
  }

  open(document: StoredDocument): void {
    this.dossierService.content(document.id).subscribe({
      next: blob => {
        const url = URL.createObjectURL(blob);
        window.open(url, '_blank', 'noopener');
        setTimeout(() => URL.revokeObjectURL(url), 60_000);
      },
      error: error => this.errorMessage =
        error?.error?.message ?? 'Impossible d’ouvrir le document.'
    });
  }

  download(document: StoredDocument): void {
    this.dossierService.content(document.id).subscribe({
      next: blob => {
        const url = URL.createObjectURL(blob);
        const link = window.document.createElement('a');
        link.href = url;
        link.download = document.nomFichier;
        link.click();
        URL.revokeObjectURL(url);
      },
      error: error => this.errorMessage =
        error?.error?.message ?? 'Impossible de télécharger le document.'
    });
  }

  treatmentLabel(document: StoredDocument): string {
    const labels: Record<string, string> = {
      A_ANALYSER: 'À analyser',
      EN_COURS: 'Analyse…',
      ANALYSE: 'Analysé',
      ERREUR: 'Erreur'
    };
    return labels[document.statutTraitement] ?? document.statutTraitement;
  }

  validationLabel(document: StoredDocument): string {
    const labels: Record<string, string> = {
      EN_ATTENTE: 'En attente',
      APPROUVE: 'Approuvé',
      REFUSE: 'Refusé'
    };
    return labels[document.statutValidation] ?? document.statutValidation;
  }

  formatSize(bytes: number): string {
    if (bytes < 1024) return `${bytes} o`;
    if (bytes < 1024 * 1024) return `${(bytes / 1024).toFixed(1)} Ko`;
    return `${(bytes / (1024 * 1024)).toFixed(1)} Mo`;
  }

  formatPercent(value: number | null): string {
    return value === null ? '—' : `${Math.round(value * 100)} %`;
  }

  private runDocumentAction(
    original: StoredDocument,
    request: import('rxjs').Observable<StoredDocument>,
    message: string
  ): void {
    this.busyDocumentId = original.id;
    this.errorMessage = '';
    this.successMessage = '';
    request.subscribe({
      next: updated => {
        this.documents = this.documents.map(document =>
          document.id === updated.id ? updated : document
        );
        this.busyDocumentId = null;
        this.successMessage = message;
      },
      error: error => {
        this.busyDocumentId = null;
        this.errorMessage =
          error?.error?.message ?? 'L’action a échoué.';
      }
    });
  }
}
