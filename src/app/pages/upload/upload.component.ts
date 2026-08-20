import { CommonModule } from '@angular/common';
import { Component, computed, signal } from '@angular/core';
import { finalize } from 'rxjs';
import {
  DocumentAnalysisResult,
  DocumentAnalysisResponse,
  ExtractedField
} from '../../core/models/document-analysis.model';
import { DocumentAnalysisService } from '../../core/services/document-analysis.service';
import { DossierService } from '../../core/services/dossier.service';

@Component({
  selector: 'app-upload',
  standalone: true,
  imports: [CommonModule],
  templateUrl: './upload.component.html',
  styleUrls: ['./upload.component.css']
})
export class UploadComponent {
  private readonly supportedExtensions = new Set([
    'docx', 'pdf', 'png', 'jpg', 'jpeg'
  ]);
  readonly selectedFiles = signal<File[]>([]);
  readonly analyzing = signal(false);
  readonly errorMessage = signal('');
  readonly analysis = signal<DocumentAnalysisResponse | null>(null);
  readonly canAnalyze = computed(
    () => this.selectedFiles().length > 0 && !this.analyzing()
  );

  constructor(
    private documentAnalysisService: DocumentAnalysisService,
    private dossierService: DossierService
  ) {}

  selectFiles(event: Event): void {
    const input = event.target as HTMLInputElement;
    const files = Array.from(input.files ?? []);
    const invalidFiles = files.filter(
      file => !this.supportedExtensions.has(
        file.name.toLowerCase().split('.').pop() ?? ''
      )
    );

    if (invalidFiles.length > 0) {
      this.errorMessage.set(
        'Formats acceptés : DOCX, PDF, PNG, JPG et JPEG.'
      );
      input.value = '';
      return;
    }

    this.selectedFiles.set(files);
    this.errorMessage.set('');
    this.analysis.set(null);
  }

  removeFile(index: number): void {
    this.selectedFiles.update(files =>
      files.filter((_, currentIndex) => currentIndex !== index)
    );
    this.analysis.set(null);
  }

  analyze(): void {
    if (!this.canAnalyze()) {
      return;
    }

    this.analyzing.set(true);
    this.errorMessage.set('');
    this.analysis.set(null);

    this.documentAnalysisService
      .analyze(this.selectedFiles())
      .pipe(finalize(() => this.analyzing.set(false)))
      .subscribe({
        next: response => this.analysis.set(response),
        error: error => {
          const message = error?.error?.message
            ?? error?.error?.detail
            ?? 'Impossible d’analyser les documents.';
          this.errorMessage.set(message);
        }
      });
  }

  review(
    resultIndex: number,
    decision: 'approved' | 'rejected'
  ): void {
    const current = this.analysis()?.results[resultIndex];
    if (!current?.document_id) {
      this.errorMessage.set(
        current?.persistence_message
          ?? 'Ce document n’a pas été enregistré : validation impossible.'
      );
      return;
    }

    this.dossierService
      .validate(
        current.document_id,
        decision === 'approved' ? 'APPROUVER' : 'REFUSER'
      )
      .subscribe({
        next: () => this.applyReview(resultIndex, decision),
        error: error => this.errorMessage.set(
          error?.error?.message
            ?? 'Impossible d’enregistrer la décision.'
        )
      });
  }

  private applyReview(
    resultIndex: number,
    decision: 'approved' | 'rejected'
  ): void {
    this.analysis.update(response => {
      if (!response) {
        return response;
      }

      const currentResult = response.results[resultIndex];

      if (!currentResult || currentResult.status !== 'pending_validation') {
        return response;
      }

      const results = response.results.map((result, index) =>
        index === resultIndex
          ? { ...result, status: decision } as DocumentAnalysisResult
          : result
      );

      return {
        ...response,
        summary: {
          ...response.summary,
          pending_validation: Math.max(
            0,
            response.summary.pending_validation - 1
          ),
          approved:
            response.summary.approved + (decision === 'approved' ? 1 : 0),
          rejected:
            response.summary.rejected + (decision === 'rejected' ? 1 : 0)
        },
        results
      };
    });
  }

  statusLabel(status: DocumentAnalysisResult['status']): string {
    if (status === 'approved') {
      return 'Approuvé';
    }

    if (status === 'rejected') {
      return 'Refusé';
    }

    return 'En attente de validation RH';
  }

  fieldEntries(
    fields: Record<string, ExtractedField>
  ): Array<[string, ExtractedField]> {
    return Object.entries(fields).filter(
      ([, field]) => field.value !== null && field.value !== ''
    );
  }

  formatFieldValue(value: unknown): string {
    if (value === null || value === undefined) {
      return '—';
    }

    return typeof value === 'object'
      ? JSON.stringify(value)
      : String(value);
  }

  formatPercent(value: number): string {
    return `${Math.round(value * 100)} %`;
  }
}
