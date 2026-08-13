import { CommonModule } from '@angular/common';
import { Component, OnInit } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { JournalAuditService } from '../../core/services/journal-audit.service';
import {
  AUDIT_ACTIONS,
  AUDIT_ENTITES,
  JournalAudit,
  JournalAuditFilters,
} from '../../core/models/journal-audit.model';

@Component({
  selector: 'app-audit-logs',
  standalone: true,
  imports: [CommonModule, FormsModule],
  templateUrl: './audit-logs.component.html',
  styleUrls: ['./audit-logs.component.css'],
})
export class AuditLogsComponent implements OnInit {
  logs: JournalAudit[] = [];
  loading = false;
  errorMessage: string | null = null;

  page = 0;
  size = 20;
  totalPages = 0;
  totalElements = 0;

  filters: JournalAuditFilters = {};

  readonly actions = AUDIT_ACTIONS;
  readonly entites = AUDIT_ENTITES;

  constructor(private journalAuditService: JournalAuditService) {}

  ngOnInit(): void {
    this.loadLogs();
  }

  loadLogs(): void {
    this.loading = true;
    this.errorMessage = null;

    this.journalAuditService.getAll(this.filters, this.page, this.size).subscribe({
      next: (response) => {
        this.logs = response.content;
        this.totalPages = response.totalPages;
        this.totalElements = response.totalElements;
        this.loading = false;
      },
      error: () => {
        this.errorMessage =
          "Impossible de charger les journaux d'audit. Veuillez réessayer.";
        this.loading = false;
      },
    });
  }

  applyFilters(): void {
    this.page = 0;
    this.loadLogs();
  }

  resetFilters(): void {
    this.filters = {};
    this.page = 0;
    this.loadLogs();
  }

  goToPage(newPage: number): void {
    if (newPage < 0 || newPage >= this.totalPages) {
      return;
    }
    this.page = newPage;
    this.loadLogs();
  }

  actionLabel(actionCode: string): string {
    return this.actions.find((a) => a.value === actionCode)?.label ?? actionCode;
  }

  entiteLabel(entiteCode: string): string {
    return this.entites.find((e) => e.value === entiteCode)?.label ?? entiteCode;
  }

  actionBadgeClass(actionCode: string): string {
    if (actionCode.startsWith('SUPPRESSION')) return 'badge badge-danger';
    if (actionCode.startsWith('CREATION') || actionCode.startsWith('IMPORT')) return 'badge badge-success';
    if (actionCode.startsWith('MODIFICATION') || actionCode.startsWith('CHANGEMENT')) return 'badge badge-warning';
    return 'badge badge-neutral';
  }
}
