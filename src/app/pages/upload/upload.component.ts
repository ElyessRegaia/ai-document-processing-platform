import { CommonModule } from '@angular/common';
import { Component, computed, signal } from '@angular/core';
import { finalize } from 'rxjs';
import {
  DocumentAnalysisResponse,
  ExtractedField
} from '../../core/models/document-analysis.model';
import { DocumentAnalysisService } from '../../core/services/document-analysis.service';

@Component({
  selector: 'app-upload',
  standalone: true,
  imports: [CommonModule],
  templateUrl: './upload.component.html',
  styleUrls: ['./upload.component.css']
})
export class UploadComponent {
  readonly selectedFiles = signal<File[]>([]);
  readonly analyzing = signal(false);
  readonly errorMessage = signal('');
  readonly analysis = signal<DocumentAnalysisResponse | null>(null);
  readonly canAnalyze = computed(
    () => this.selectedFiles().length > 0 && !this.analyzing()
  );

  constructor(
    private documentAnalysisService: DocumentAnalysisService
  ) {}

  selectFiles(event: Event): void {
    const input = event.target as HTMLInputElement;
    const files = Array.from(input.files ?? []);
    const invalidFiles = files.filter(
      file => !file.name.toLowerCase().endsWith('.docx')
    );

    if (invalidFiles.length > 0) {
      this.errorMessage.set('Seuls les fichiers DOCX sont acceptés.');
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
