import { CommonModule } from '@angular/common';
import { Component, OnInit } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { RouterLink } from '@angular/router';
import {
  FolderCompletenessResponse,
  SearchIndexStatus,
  SemanticSearchResult
} from '../../core/models/semantic-search.model';
import { AuthService } from '../../core/services/auth.service';
import { DossierService } from '../../core/services/dossier.service';
import { SemanticSearchService } from '../../core/services/semantic-search.service';

@Component({
  selector: 'app-ai-search',
  standalone: true,
  imports: [CommonModule, FormsModule, RouterLink],
  templateUrl: './ai-search.component.html',
  styleUrl: './ai-search.component.css'
})
export class AiSearchComponent implements OnInit {
  mode: 'semantic' | 'completeness' = 'semantic';
  query = '';
  documentType = '';
  employeeId = '';
  results: SemanticSearchResult[] = [];
  completenessResult: FolderCompletenessResponse | null = null;
  status: SearchIndexStatus | null = null;
  searched = false;
  loading = false;
  reindexing = false;
  statusLoading = true;
  errorMessage = '';
  successMessage = '';
  reindexErrors: string[] = [];

  readonly documentTypes = [
    { value: '', label: 'Tous les types' },
    { value: 'CONTRAT', label: 'Contrat de travail' },
    { value: 'DISCIPLINAIRE', label: 'Document disciplinaire' },
    { value: 'ATTESTATION', label: 'Attestation' },
    { value: 'BULLETIN_PAIE', label: 'Bulletin de paie' },
    { value: 'EVALUATION', label: 'Évaluation' },
    { value: 'PIECE_ADMIN', label: 'Pièce administrative' }
  ];

  readonly searchExamples = [
    {
      label: 'Documents manquants',
      query: 'Quels documents manquent à Mariem Abbassi ?',
      documentType: '',
      mode: 'completeness' as const
    },
    {
      label: 'Reprise de poste',
      query: 'Quel employé doit reprendre son poste ?',
      documentType: 'DISCIPLINAIRE',
      mode: 'semantic' as const
    },
    {
      label: 'Contrats CDI',
      query: 'Quels employés ont un contrat de travail CDI ?',
      documentType: 'CONTRAT',
      mode: 'semantic' as const
    },
    {
      label: 'Absence injustifiée',
      query: 'Qui a reçu une mise en demeure pour absence injustifiée ?',
      documentType: 'DISCIPLINAIRE',
      mode: 'semantic' as const
    },
    {
      label: 'Attestations de travail',
      query: 'Trouver les attestations de travail des employés',
      documentType: 'ATTESTATION',
      mode: 'semantic' as const
    }
  ];

  constructor(
    private semanticSearchService: SemanticSearchService,
    private dossierService: DossierService,
    private authService: AuthService
  ) {}

  get canReindex(): boolean {
    return ['SUPER_ADMIN', 'RH'].includes(
      this.authService.currentUser()?.role ?? ''
    );
  }

  ngOnInit(): void {
    this.loadStatus();
  }

  loadStatus(): void {
    this.statusLoading = true;
    this.semanticSearchService.status().subscribe({
      next: status => {
        this.status = status;
        this.statusLoading = false;
      },
      error: error => {
        this.statusLoading = false;
        this.errorMessage = this.extractError(
          error,
          'Le moteur de recherche IA est indisponible.'
        );
      }
    });
  }

  search(): void {
    const normalizedQuery = this.query.trim();
    if (normalizedQuery.length < 2 || this.loading) {
      if (normalizedQuery.length < 2) {
        this.errorMessage =
          'Saisissez une question d’au moins deux caractères.';
      }
      return;
    }

    if (this.mode === 'completeness'
        || this.isMissingDocumentsQuestion(normalizedQuery)) {
      this.mode = 'completeness';
      this.checkCompleteness(normalizedQuery);
      return;
    }

    this.loading = true;
    this.searched = true;
    this.errorMessage = '';
    this.successMessage = '';
    this.reindexErrors = [];
    this.completenessResult = null;

    this.semanticSearchService.search({
      query: normalizedQuery,
      topK: 5,
      minScore: 0,
      documentType: this.documentType || undefined,
      employeeId: this.employeeId.trim() || undefined
    }).subscribe({
      next: response => {
        this.results = response.results;
        this.status = {
          ...(this.status ?? {
            ready: true,
            model_source: '',
            index_directory: '',
            storage_backend: 'pgvector',
            pgvector_version: null,
            embedding_dimension: null
          }),
          total_documents: response.total_indexed_documents,
          total_chunks: response.total_indexed_chunks
        };
        this.loading = false;
      },
      error: error => {
        this.results = [];
        this.loading = false;
        this.errorMessage = this.extractError(
          error,
          'La recherche intelligente a échoué.'
        );
      }
    });
  }

  reindex(): void {
    if (this.reindexing) {
      return;
    }
    this.reindexing = true;
    this.errorMessage = '';
    this.successMessage = '';

    this.semanticSearchService.reindex().subscribe({
      next: response => {
        this.reindexing = false;
        this.successMessage =
          `${response.indexed_documents} document(s) approuvé(s) indexé(s).`;
        if (response.failed_documents > 0) {
          const details = response.errors.map(
            item => `${item.file_name} : ${item.message}`
          );
          this.errorMessage =
            `${response.failed_documents} document(s) n’ont pas pu être indexés.`;
          this.reindexErrors = details;
        }
        this.loadStatus();
      },
      error: error => {
        this.reindexing = false;
        this.reindexErrors = [];
        this.errorMessage = this.extractError(
          error,
          'La réindexation a échoué.'
        );
      }
    });
  }

  clearSearch(): void {
    this.query = '';
    this.documentType = '';
    this.employeeId = '';
    this.results = [];
    this.completenessResult = null;
    this.searched = false;
    this.errorMessage = '';
    this.successMessage = '';
    this.reindexErrors = [];
  }

  runExample(
    query: string,
    documentType: string,
    mode: 'semantic' | 'completeness' = 'semantic'
  ): void {
    if (this.loading) {
      return;
    }
    this.query = query;
    this.mode = mode;
    this.documentType = documentType;
    this.employeeId = '';
    this.search();
  }

  selectMode(mode: 'semantic' | 'completeness'): void {
    if (this.loading || this.mode === mode) {
      return;
    }
    this.mode = mode;
    this.query = '';
    this.documentType = '';
    this.employeeId = '';
    this.results = [];
    this.completenessResult = null;
    this.searched = false;
    this.errorMessage = '';
  }

  get missingRequirements() {
    return this.completenessResult?.requirements.filter(
      requirement => !requirement.present
    ) ?? [];
  }

  get presentRequirements() {
    return this.completenessResult?.requirements.filter(
      requirement => requirement.present
    ) ?? [];
  }

  relevanceLabel(index: number): string {
    if (index === 0) {
      return 'Meilleure correspondance';
    }
    return 'Résultat pertinent';
  }

  employeeInitials(name: string | null): string {
    if (!name) return 'RH';
    return name
      .trim()
      .split(/\s+/)
      .slice(0, 2)
      .map(part => part[0] ?? '')
      .join('')
      .toUpperCase();
  }

  openDocument(result: SemanticSearchResult): void {
    const documentId = Number(result.document_id);
    if (!Number.isFinite(documentId)) {
      this.errorMessage = 'Identifiant du document invalide.';
      return;
    }
    this.dossierService.content(documentId).subscribe({
      next: blob => {
        const url = URL.createObjectURL(blob);
        window.open(url, '_blank', 'noopener');
        setTimeout(() => URL.revokeObjectURL(url), 60_000);
      },
      error: error => {
        this.errorMessage = this.extractError(
          error,
          'Impossible d’ouvrir ce document.'
        );
      }
    });
  }

  private extractError(error: any, fallback: string): string {
    return error?.error?.message ?? error?.error?.detail ?? fallback;
  }

  private checkCompleteness(employeeQuery: string): void {
    this.loading = true;
    this.searched = true;
    this.results = [];
    this.completenessResult = null;
    this.errorMessage = '';
    this.successMessage = '';

    this.semanticSearchService.missingDocuments(employeeQuery).subscribe({
      next: response => {
        this.completenessResult = response;
        this.loading = false;
      },
      error: error => {
        this.loading = false;
        this.errorMessage = this.extractError(
          error,
          'Impossible de vérifier les documents de cet employé.'
        );
      }
    });
  }

  private isMissingDocumentsQuestion(query: string): boolean {
    const normalized = query
      .normalize('NFD')
      .replace(/[\u0300-\u036f]/g, '')
      .toLowerCase();
    return normalized.includes('document')
      && (normalized.includes('manqu')
        || normalized.includes('absent')
        || normalized.includes('incomplet'));
  }
}
