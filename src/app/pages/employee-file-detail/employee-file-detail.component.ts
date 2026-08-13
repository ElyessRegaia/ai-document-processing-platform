import { CommonModule } from '@angular/common';
import { Component, OnInit } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { ActivatedRoute, RouterLink } from '@angular/router';
import { forkJoin } from 'rxjs';
import {
  DocumentType,
  Dossier,
  StoredDocument
} from '../../core/models/dossier.model';
import { AuthService } from '../../core/services/auth.service';
import { DossierService } from '../../core/services/dossier.service';
import { PermissionService } from '../../core/services/permission.service';

@Component({
  selector: 'app-employee-file-detail',
  standalone: true,
  imports: [CommonModule, FormsModule, RouterLink],
  templateUrl: './employee-file-detail.component.html',
  styleUrls: ['./employee-file-detail.component.css']
})
export class EmployeeFileDetailComponent implements OnInit {
  dossier: Dossier | null = null;
  documents: StoredDocument[] = [];
  documentTypes: DocumentType[] = [];
  selectedFile: File | null = null;
  loading = true;
  uploading = false;
  busyDocumentId: number | null = null;
  errorMessage = '';
  successMessage = '';
  private dossierId = 0;
  private fileInput: HTMLInputElement | null = null;

  constructor(
    private route: ActivatedRoute,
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

  get canDeleteDocuments(): boolean {
    return this.permissionService.has('SUPPRIMER_DOCUMENTS', 'COMPLET');
  }

  ngOnInit(): void {
    this.dossierId = Number(this.route.snapshot.paramMap.get('id'));
    if (!Number.isInteger(this.dossierId) || this.dossierId <= 0) {
      this.errorMessage = 'Identifiant du dossier invalide.';
      this.loading = false;
      return;
    }
    this.load();
  }

  load(): void {
    this.loading = true;
    forkJoin({
      dossier: this.dossierService.getById(this.dossierId),
      documents: this.dossierService.getDocuments(this.dossierId),
      types: this.dossierService.getDocumentTypes()
    }).subscribe({
      next: response => {
        this.dossier = response.dossier;
        this.documents = response.documents;
        this.documentTypes = response.types;
        this.loading = false;
      },
      error: error => {
        this.errorMessage =
          error?.error?.message ?? 'Impossible de charger le dossier.';
        this.loading = false;
      }
    });
  }

  fileSelected(event: Event): void {
    const input = event.target as HTMLInputElement;
    this.fileInput = input;
    this.selectedFile = input.files?.[0] ?? null;
    this.errorMessage = '';
    this.successMessage = '';
  }

  upload(): void {
    if (!this.selectedFile || this.uploading) return;
    this.uploading = true;
    this.errorMessage = '';
    this.successMessage = '';
    this.dossierService.upload(
      this.dossierId,
      this.selectedFile,
      null
    ).subscribe({
      next: document => {
        this.documents = [document, ...this.documents];
        if (this.dossier) {
          this.dossier = {
            ...this.dossier,
            nombreDocuments: this.dossier.nombreDocuments + 1
          };
        }
        this.selectedFile = null;
        if (this.fileInput) {
          this.fileInput.value = '';
        }
        this.successMessage = document.statutTraitement === 'ANALYSE'
          ? 'Document analysé. Vérifiez la proposition avant validation.'
          : 'Document enregistré. L’analyse pourra être relancée.';
        this.uploading = false;
      },
      error: error => {
        this.errorMessage =
          error?.error?.message ?? 'Impossible d’importer le document.';
        this.uploading = false;
      }
    });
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

  analyze(document: StoredDocument): void {
    this.busyDocumentId = document.id;
    this.errorMessage = '';
    this.dossierService.analyze(document.id).subscribe({
      next: updated => {
        this.replaceDocument(updated);
        this.busyDocumentId = null;
        this.successMessage =
          'Analyse terminée. La décision finale reste manuelle.';
      },
      error: error => {
        this.busyDocumentId = null;
        this.errorMessage =
          error?.error?.message ?? 'Impossible d’analyser le document.';
      }
    });
  }

  validate(
    document: StoredDocument,
    decision: 'APPROUVER' | 'REFUSER'
  ): void {
    this.busyDocumentId = document.id;
    this.errorMessage = '';
    this.dossierService.validate(document.id, decision).subscribe({
      next: updated => {
        this.replaceDocument(updated);
        this.busyDocumentId = null;
        this.successMessage = decision === 'APPROUVER'
          ? 'Proposition approuvée et classement appliqué.'
          : 'Proposition refusée. Le document reste à classer.';
      },
      error: error => {
        this.busyDocumentId = null;
        this.errorMessage =
          error?.error?.message ?? 'Impossible d’enregistrer la décision.';
      }
    });
  }

  delete(document: StoredDocument): void {
    if (!window.confirm(`Supprimer ${document.nomFichier} ?`)) return;
    this.dossierService.delete(document.id).subscribe({
      next: () => {
        this.documents = this.documents.filter(
          current => current.id !== document.id
        );
        if (this.dossier) {
          this.dossier = {
            ...this.dossier,
            nombreDocuments: Math.max(
              0,
              this.dossier.nombreDocuments - 1
            )
          };
        }
      },
      error: error => this.errorMessage =
        error?.error?.message ?? 'Impossible de supprimer le document.'
    });
  }

  treatmentLabel(document: StoredDocument): string {
    return ({
      A_ANALYSER: 'À analyser',
      EN_COURS: 'Analyse…',
      ANALYSE: 'Analysé',
      ERREUR: 'Erreur'
    } as Record<string, string>)[document.statutTraitement]
      ?? document.statutTraitement;
  }

  validationLabel(document: StoredDocument): string {
    return ({
      EN_ATTENTE: 'En attente',
      APPROUVE: 'Approuvé',
      REFUSE: 'Refusé'
    } as Record<string, string>)[document.statutValidation]
      ?? document.statutValidation;
  }

  formatSize(bytes: number): string {
    if (bytes < 1024) return `${bytes} o`;
    if (bytes < 1024 * 1024) return `${(bytes / 1024).toFixed(1)} Ko`;
    return `${(bytes / (1024 * 1024)).toFixed(1)} Mo`;
  }

  formatPercent(value: number | null): string {
    return value === null ? '—' : `${Math.round(value * 100)} %`;
  }

  private replaceDocument(updated: StoredDocument): void {
    this.documents = this.documents.map(document =>
      document.id === updated.id ? updated : document
    );
  }
}
