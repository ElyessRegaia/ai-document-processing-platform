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

type UploadMode = 'AI' | 'MANUAL';
type ManualInputType = 'text' | 'date' | 'number' | 'textarea' | 'select';

interface ManualFieldDefinition {
  key: string;
  label: string;
  type: ManualInputType;
  required?: boolean;
  placeholder?: string;
  defaultToday?: boolean;
  options?: Array<{ value: string; label: string }>;
}

const COMMON_MANUAL_FIELDS: ManualFieldDefinition[] = [
  {
    key: 'date_document',
    label: 'Date du document',
    type: 'date',
    required: true,
    defaultToday: true
  },
  {
    key: 'reference',
    label: 'Référence',
    type: 'select',
    options: [
      { value: 'INTERNE', label: 'Interne' },
      { value: 'EXTERNE', label: 'Externe' }
    ]
  }
];

const MANUAL_FIELDS_BY_TYPE: Record<string, ManualFieldDefinition[]> = {
  CONTRAT: [
    {
      key: 'type_contrat',
      label: 'Type de contrat',
      type: 'select',
      required: true,
      options: [
        { value: 'CDI', label: 'CDI' },
        { value: 'CDD', label: 'CDD' },
        { value: 'AVENANT', label: 'Avenant' },
        { value: 'STAGE', label: 'Stage' },
        { value: 'SIVP', label: 'SIVP' }
      ]
    },
    { key: 'poste', label: 'Poste', type: 'text', required: true },
    { key: 'date_effet', label: 'Date d’effet', type: 'date', required: true, defaultToday: true },
    { key: 'date_fin', label: 'Date de fin', type: 'date' },
    { key: 'salaire_brut', label: 'Salaire brut', type: 'number' }
  ],
  BULLETIN_PAIE: [
    { key: 'periode', label: 'Période de paie', type: 'text', required: true, placeholder: 'Ex. juillet 2026' },
    { key: 'salaire_brut', label: 'Salaire brut', type: 'number' },
    { key: 'salaire_net', label: 'Salaire net', type: 'number', required: true }
  ],
  DISCIPLINAIRE: [
    {
      key: 'nature_sanction',
      label: 'Nature du document',
      type: 'select',
      required: true,
      options: [
        { value: 'AVERTISSEMENT', label: 'Avertissement' },
        { value: 'BLAME', label: 'Blâme' },
        { value: 'MISE_A_PIED', label: 'Mise à pied' },
        { value: 'SUSPENSION', label: 'Suspension' },
        { value: 'MISE_EN_DEMEURE', label: 'Mise en demeure' },
        {
          value: 'QUESTIONNAIRE_DISCIPLINAIRE',
          label: 'Questionnaire disciplinaire'
        }
      ]
    },
    { key: 'date_fait', label: 'Date des faits', type: 'date', defaultToday: true },
    { key: 'date_effet', label: 'Date d’effet', type: 'date', defaultToday: true },
    { key: 'motif', label: 'Motif', type: 'textarea', required: true }
  ],
  EVALUATION: [
    { key: 'periode_evaluation', label: 'Période évaluée', type: 'text', required: true },
    { key: 'evaluateur', label: 'Évaluateur', type: 'text', required: true },
    { key: 'note', label: 'Note', type: 'number' },
    { key: 'commentaire', label: 'Commentaire', type: 'textarea' }
  ],
  PIECE_ADMIN: [
    {
      key: 'nature_piece',
      label: 'Nature de la pièce',
      type: 'select',
      required: true,
      options: [
        { value: 'ATTESTATION_TRAVAIL', label: 'Attestation de travail' },
        { value: 'CIN', label: 'Carte d’identité nationale' },
        { value: 'DIPLOME', label: 'Diplôme' },
        { value: 'RIB', label: 'RIB' },
        { value: 'CERTIFICAT_MEDICAL', label: 'Certificat médical' },
        { value: 'AUTRE_PIECE', label: 'Autre pièce administrative' }
      ]
    },
    { key: 'numero_piece', label: 'Numéro de la pièce', type: 'text' },
    { key: 'date_emission', label: 'Date d’émission', type: 'date', defaultToday: true },
    { key: 'date_expiration', label: 'Date d’expiration', type: 'date' }
  ]
};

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
  uploadMode: UploadMode = 'AI';
  selectedTypeId: number | null = null;
  manualValues: Record<string, string> = {};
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

  get manualDocumentTypes(): DocumentType[] {
    return this.documentTypes.filter(type => type.code !== 'A_CLASSER');
  }

  get selectedDocumentType(): DocumentType | null {
    return this.documentTypes.find(
      type => type.id === this.selectedTypeId
    ) ?? null;
  }

  get manualFields(): ManualFieldDefinition[] {
    const typeCode = this.selectedDocumentType?.code;
    return [
      ...COMMON_MANUAL_FIELDS,
      ...(typeCode ? MANUAL_FIELDS_BY_TYPE[typeCode] ?? [] : [])
    ];
  }

  get canSubmitUpload(): boolean {
    if (!this.selectedFile || this.uploading) return false;
    if (this.uploadMode === 'AI') return true;
    if (this.selectedTypeId === null) return false;
    return this.manualFields
      .filter(field => field.required)
      .every(field => this.manualValues[field.key]?.trim());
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

  setUploadMode(mode: UploadMode): void {
    if (this.uploading) return;
    this.uploadMode = mode;
    if (mode === 'MANUAL') {
      this.applyDefaultManualDates();
    }
    this.errorMessage = '';
    this.successMessage = '';
  }

  manualTypeChanged(): void {
    this.manualValues = {};
    this.applyDefaultManualDates();
    this.errorMessage = '';
    this.successMessage = '';
  }

  upload(): void {
    if (!this.canSubmitUpload || !this.selectedFile) return;
    this.uploading = true;
    this.errorMessage = '';
    this.successMessage = '';

    const manualFields = this.uploadMode === 'MANUAL'
      ? Object.fromEntries(
          Object.entries(this.manualValues)
            .map(([key, value]) => [key, value.trim()])
            .filter(([, value]) => value)
        )
      : null;

    this.dossierService.upload(
      this.dossierId,
      this.selectedFile,
      this.uploadMode === 'MANUAL' ? 'MANUAL' : 'TARGETED_AI',
      this.uploadMode === 'MANUAL' ? this.selectedTypeId : null,
      manualFields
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
        this.manualValues = {};
        this.selectedTypeId = null;
        this.successMessage = document.modeImport === 'MANUAL'
          ? 'Document enregistré et validé manuellement dans ce dossier.'
          : document.statutTraitement === 'ANALYSE'
            ? 'Document analysé. Vérifiez la proposition ; le dossier employé restera inchangé.'
            : 'Document enregistré dans ce dossier. L’analyse pourra être relancée.';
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
          ? 'Proposition approuvée. Le document reste dans ce dossier employé.'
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
      MANUEL: 'Saisie manuelle',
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

  documentExcerpt(document: StoredDocument): string {
    const text = document.texteExtrait?.replace(/\s+/g, ' ').trim();
    if (!text) {
      return document.modeImport === 'MANUAL'
        ? 'Document ajouté et classé manuellement dans ce dossier.'
        : 'Le contenu extrait sera disponible après l’analyse IA.';
    }
    return text.length > 220 ? `${text.slice(0, 220)}…` : text;
  }

  proposalLabel(document: StoredDocument): string {
    if (document.modeImport === 'MANUAL') {
      return 'Classement manuel';
    }
    return document.typeDocumentPropose
      ? document.typeDocumentPropose.replaceAll('_', ' ')
      : 'En attente d’analyse';
  }

  documentDisplayType(document: StoredDocument): string {
    const fields = this.parseManualFields(document);
    if (document.typeDocumentCode === 'PIECE_ADMIN') {
      const labels: Record<string, string> = {
        ATTESTATION_TRAVAIL: 'Attestation de travail',
        CIN: 'Carte d’identité nationale',
        DIPLOME: 'Diplôme',
        RIB: 'RIB',
        CERTIFICAT_MEDICAL: 'Certificat médical',
        AUTRE_PIECE: 'Autre pièce administrative'
      };
      return labels[fields['nature_piece']] ?? document.typeDocumentLibelle;
    }
    return document.typeDocumentLibelle;
  }

  private parseManualFields(document: StoredDocument): Record<string, string> {
    if (!document.champsManuels) return {};
    try {
      return JSON.parse(document.champsManuels) as Record<string, string>;
    } catch {
      return {};
    }
  }

  private applyDefaultManualDates(): void {
    const now = new Date();
    const localToday = new Date(
      now.getTime() - now.getTimezoneOffset() * 60_000
    ).toISOString().slice(0, 10);
    for (const field of this.manualFields) {
      if (field.defaultToday && !this.manualValues[field.key]) {
        this.manualValues[field.key] = localToday;
      }
    }
  }

  private replaceDocument(updated: StoredDocument): void {
    this.documents = this.documents.map(document =>
      document.id === updated.id ? updated : document
    );
  }
}
