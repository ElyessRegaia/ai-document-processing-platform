import { CommonModule } from '@angular/common';
import { Component, OnDestroy, OnInit } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { RouterLink } from '@angular/router';
import { DomSanitizer, SafeResourceUrl } from '@angular/platform-browser';
import { StoredDocument } from '../../core/models/dossier.model';
import { DossierService } from '../../core/services/dossier.service';
import { DocumentAnalysisService } from '../../core/services/document-analysis.service';
import { PermissionService } from '../../core/services/permission.service';

type OcrFilter = 'TOUS' | 'A_ANALYSER' | 'A_VERIFIER' | 'APPROUVE' | 'ERREUR';

@Component({
  selector: 'app-ocr',
  standalone: true,
  imports: [CommonModule, FormsModule, RouterLink],
  templateUrl: './ocr.component.html',
  styleUrl: './ocr.component.css'
})
export class OcrComponent implements OnInit, OnDestroy {
  documents: StoredDocument[] = [];
  selected: StoredDocument | null = null;
  filter: OcrFilter = 'TOUS';
  search = '';
  correctedText = '';
  previewUrl: SafeResourceUrl | null = null;
  private previewObjectUrl: string | null = null;
  loading = true;
  previewLoading = false;
  uploading = false;
  busyAction = '';
  errorMessage = '';
  successMessage = '';

  constructor(
    private dossierService: DossierService,
    private documentAnalysisService: DocumentAnalysisService,
    private permissionService: PermissionService,
    private sanitizer: DomSanitizer
  ) {}

  get canValidate(): boolean {
    return this.permissionService.has('VALIDER_DOCUMENTS', 'COMPLET');
  }

  get ocrDocuments(): StoredDocument[] {
    const formats = new Set(['pdf', 'png', 'jpg', 'jpeg']);
    return this.documents.filter(document =>
      formats.has(document.format.toLowerCase())
    );
  }

  get visibleDocuments(): StoredDocument[] {
    const query = this.search.trim().toLocaleLowerCase('fr');
    return this.ocrDocuments.filter(document => {
      const matchesQuery = !query || [
        document.nomFichier,
        document.dossierEmployeNom,
        document.dossierMatricule
      ].some(value => value.toLocaleLowerCase('fr').includes(query));
      return matchesQuery && this.matchesFilter(document);
    });
  }

  get pendingCount(): number {
    return this.ocrDocuments.filter(document =>
      document.statutTraitement === 'A_ANALYSER'
    ).length;
  }

  get reviewCount(): number {
    return this.ocrDocuments.filter(document =>
      document.statutTraitement === 'ANALYSE'
      && document.statutValidation === 'EN_ATTENTE'
    ).length;
  }

  get approvedCount(): number {
    return this.ocrDocuments.filter(document =>
      document.statutValidation === 'APPROUVE'
    ).length;
  }

  get errorCount(): number {
    return this.ocrDocuments.filter(document =>
      document.statutTraitement === 'ERREUR'
    ).length;
  }

  get selectedIsImage(): boolean {
    return !!this.selected && ['png', 'jpg', 'jpeg'].includes(
      this.selected.format.toLowerCase()
    );
  }

  ngOnInit(): void {
    this.load();
  }

  ngOnDestroy(): void {
    this.revokePreview();
  }

  importScan(event: Event): void {
    const input = event.target as HTMLInputElement;
    const file = input.files?.[0];
    if (!file) return;

    const extension = file.name.toLowerCase().split('.').pop() ?? '';
    if (!['pdf', 'png', 'jpg', 'jpeg'].includes(extension)) {
      this.errorMessage = 'Formats OCR acceptés : PDF, PNG, JPG et JPEG.';
      input.value = '';
      return;
    }
    if (file.size > 20 * 1024 * 1024) {
      this.errorMessage = 'Le document ne doit pas dépasser 20 Mo.';
      input.value = '';
      return;
    }

    this.uploading = true;
    this.errorMessage = '';
    this.successMessage = '';
    this.documentAnalysisService.analyze([file]).subscribe({
      next: response => {
        this.uploading = false;
        input.value = '';
        const result = response.results[0];
        if (!result?.persisted || !result.document_id) {
          this.errorMessage = result?.persistence_message
            ?? 'Aucun employé fiable n’a été trouvé. Le document n’a pas été enregistré.';
          return;
        }
        this.successMessage = 'Scan importé et analysé. Vérifiez maintenant le texte reconnu.';
        this.load(result.document_id);
      },
      error: error => {
        this.uploading = false;
        input.value = '';
        this.errorMessage = this.errorText(
          error,
          'Impossible d’importer et d’analyser ce scan.'
        );
      }
    });
  }

  load(preferredId?: number): void {
    this.loading = true;
    this.errorMessage = '';
    this.dossierService.getAllDocuments('', 0, 200).subscribe({
      next: response => {
        this.documents = response.content;
        this.loading = false;
        const next = this.ocrDocuments.find(document =>
          document.id === (preferredId ?? this.selected?.id)
        ) ?? this.ocrDocuments[0] ?? null;
        if (next) {
          this.selectDocument(next);
        } else {
          this.selected = null;
          this.correctedText = '';
          this.revokePreview();
        }
      },
      error: error => {
        this.loading = false;
        this.errorMessage = this.errorText(
          error,
          'Impossible de charger la file OCR.'
        );
      }
    });
  }

  setFilter(filter: OcrFilter): void {
    this.filter = filter;
    const firstVisible = this.visibleDocuments[0];
    if (firstVisible && !this.visibleDocuments.some(item => item.id === this.selected?.id)) {
      this.selectDocument(firstVisible);
    }
  }

  selectDocument(document: StoredDocument): void {
    if (this.selected?.id === document.id && this.previewUrl) return;
    this.selected = document;
    this.correctedText = document.texteExtrait ?? '';
    this.successMessage = '';
    this.loadPreview(document);
  }

  analyze(): void {
    if (!this.selected) return;
    this.runAction(
      'analyze',
      this.dossierService.analyze(this.selected.id),
      'OCR terminé. Vérifiez le texte avant de valider.'
    );
  }

  saveCorrection(): void {
    if (!this.selected || !this.correctedText.trim()) return;
    this.runAction(
      'save',
      this.dossierService.correctOcrText(this.selected.id, this.correctedText.trim()),
      'Correction OCR enregistrée dans le document.'
    );
  }

  validate(decision: 'APPROUVER' | 'REFUSER'): void {
    if (!this.selected) return;
    this.runAction(
      decision.toLowerCase(),
      this.dossierService.validate(this.selected.id, decision),
      decision === 'APPROUVER'
        ? 'Document approuvé et indexé pour la recherche.'
        : 'Proposition OCR refusée.'
    );
  }

  openOriginal(): void {
    if (!this.selected) return;
    this.dossierService.content(this.selected.id).subscribe({
      next: blob => {
        const url = URL.createObjectURL(blob);
        window.open(url, '_blank', 'noopener');
        setTimeout(() => URL.revokeObjectURL(url), 60_000);
      },
      error: error => this.errorMessage = this.errorText(
        error,
        'Impossible d’ouvrir le fichier.'
      )
    });
  }

  confidence(document: StoredDocument): string {
    return document.scoreOcr === null
      ? '—'
      : `${Math.round(document.scoreOcr * 100)} %`;
  }

  methodLabel(document: StoredDocument): string {
    const labels: Record<string, string> = {
      tesseract_ocr: 'OCR Tesseract',
      pdf_hybrid_ocr: 'PDF hybride',
      pdf_text_parser: 'Texte PDF natif',
      docx_parser: 'Texte Word'
    };
    return labels[document.methodeExtraction ?? ''] ?? 'Extraction à lancer';
  }

  statusLabel(document: StoredDocument): string {
    if (document.statutTraitement === 'ERREUR') return 'Échec OCR';
    if (document.statutValidation === 'APPROUVE') return 'Approuvé';
    if (document.statutValidation === 'REFUSE') return 'Refusé';
    if (document.statutTraitement === 'ANALYSE') return 'À vérifier';
    if (document.statutTraitement === 'EN_COURS') return 'OCR en cours';
    return 'À analyser';
  }

  statusClass(document: StoredDocument): string {
    if (document.statutTraitement === 'ERREUR' || document.statutValidation === 'REFUSE') return 'danger';
    if (document.statutValidation === 'APPROUVE') return 'success';
    if (document.statutTraitement === 'ANALYSE') return 'warning';
    return 'neutral';
  }

  formatSize(bytes: number): string {
    if (bytes < 1024) return `${bytes} o`;
    if (bytes < 1024 * 1024) return `${(bytes / 1024).toFixed(1)} Ko`;
    return `${(bytes / (1024 * 1024)).toFixed(1)} Mo`;
  }

  trackDocument(_: number, document: StoredDocument): number {
    return document.id;
  }

  private matchesFilter(document: StoredDocument): boolean {
    if (this.filter === 'TOUS') return true;
    if (this.filter === 'A_ANALYSER') return document.statutTraitement === 'A_ANALYSER';
    if (this.filter === 'A_VERIFIER') {
      return document.statutTraitement === 'ANALYSE'
        && document.statutValidation === 'EN_ATTENTE';
    }
    if (this.filter === 'APPROUVE') return document.statutValidation === 'APPROUVE';
    return document.statutTraitement === 'ERREUR';
  }

  private loadPreview(document: StoredDocument): void {
    this.previewLoading = true;
    this.revokePreview();
    this.dossierService.content(document.id).subscribe({
      next: blob => {
        if (this.selected?.id !== document.id) return;
        this.previewObjectUrl = URL.createObjectURL(blob);
        this.previewUrl = this.sanitizer.bypassSecurityTrustResourceUrl(
          this.previewObjectUrl
        );
        this.previewLoading = false;
      },
      error: error => {
        this.previewLoading = false;
        this.errorMessage = this.errorText(error, 'L’aperçu du document est indisponible.');
      }
    });
  }

  private runAction(
    action: string,
    request: import('rxjs').Observable<StoredDocument>,
    success: string
  ): void {
    this.busyAction = action;
    this.errorMessage = '';
    this.successMessage = '';
    request.subscribe({
      next: updated => {
        this.documents = this.documents.map(document =>
          document.id === updated.id ? updated : document
        );
        this.selected = updated;
        this.correctedText = updated.texteExtrait ?? '';
        this.busyAction = '';
        this.successMessage = success;
      },
      error: error => {
        this.busyAction = '';
        this.errorMessage = this.errorText(error, 'L’action OCR a échoué.');
      }
    });
  }

  private revokePreview(): void {
    if (this.previewObjectUrl) URL.revokeObjectURL(this.previewObjectUrl);
    this.previewObjectUrl = null;
    this.previewUrl = null;
  }

  private errorText(error: any, fallback: string): string {
    return error?.error?.message
      ?? error?.error?.detail
      ?? error?.error?.error
      ?? fallback;
  }
}
