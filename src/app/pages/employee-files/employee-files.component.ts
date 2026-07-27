import { CommonModule } from '@angular/common';
import { Component, OnInit } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { RouterLink } from '@angular/router';
import { Dossier } from '../../core/models/dossier.model';
import { DossierService } from '../../core/services/dossier.service';

@Component({
  selector: 'app-employee-files',
  standalone: true,
  imports: [CommonModule, FormsModule, RouterLink],
  templateUrl: './employee-files.component.html',
  styleUrls: ['./employee-files.component.css']
})
export class EmployeeFilesComponent implements OnInit {
  dossiers: Dossier[] = [];
  search = '';
  page = 0;
  totalPages = 0;
  totalElements = 0;
  loading = false;
  errorMessage = '';
  activeStatus: '' | 'ACTIF' | 'INACTIF' = '';

  constructor(private dossierService: DossierService) {}

  ngOnInit(): void {
    this.load();
  }

  load(): void {
    this.loading = true;
    this.errorMessage = '';
    this.dossierService.getAll(this.search, this.page).subscribe({
      next: response => {
        this.dossiers = response.content;
        this.totalPages = response.totalPages;
        this.totalElements = response.totalElements;
        this.loading = false;
      },
      error: error => {
        this.errorMessage =
          error?.error?.message ??
          'Impossible de charger les dossiers employés.';
        this.loading = false;
      }
    });
  }

  searchChanged(): void {
    this.page = 0;
    this.load();
  }

  goToPage(page: number): void {
    if (page < 0 || page >= this.totalPages) {
      return;
    }
    this.page = page;
    this.load();
  }

  get visibleDossiers(): Dossier[] {
    if (!this.activeStatus) {
      return this.dossiers;
    }
    return this.dossiers.filter(
      dossier => dossier.statut === this.activeStatus
    );
  }

  filterByStatus(status: '' | 'ACTIF' | 'INACTIF'): void {
    this.activeStatus = status;
  }

  initials(dossier: Dossier): string {
    return `${dossier.prenomEmploye?.[0] ?? ''}${dossier.nomEmploye?.[0] ?? ''}`
      .toUpperCase();
  }
}
