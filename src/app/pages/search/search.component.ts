import { CommonModule } from '@angular/common';
import { Component, OnDestroy, OnInit } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { ActivatedRoute, Router, RouterLink } from '@angular/router';
import { forkJoin, Subscription } from 'rxjs';
import { Dossier, StoredDocument } from '../../core/models/dossier.model';
import { Utilisateur, Page } from '../../core/models/user.model';
import { Employee } from '../../core/models/employee.model';
import { DossierService } from '../../core/services/dossier.service';
import { EmployeeService } from '../../core/services/employee.service';
import { UserService } from '../../core/services/user.service';

interface HighlightPart {
  text: string;
  match: boolean;
}

@Component({
  selector: 'app-search',
  standalone: true,
  imports: [CommonModule, FormsModule, RouterLink],
  templateUrl: './search.component.html',
  styleUrls: ['./search.component.css']
})
export class SearchComponent implements OnInit, OnDestroy {
  searchTerm = '';
  loading = false;
  errorMessage = '';

  documents: StoredDocument[] = [];
  dossiers: Dossier[] = [];
  users: Utilisateur[] = [];
  employees: Employee[] = [];

  totalDocuments = 0;
  totalDossiers = 0;
  totalUsers = 0;
  totalEmployees = 0;

  private querySub?: Subscription;

  constructor(
    private route: ActivatedRoute,
    private router: Router,
    private dossierService: DossierService,
    private userService: UserService,
    private employeeService: EmployeeService
  ) {}

  ngOnInit(): void {
    this.querySub = this.route.queryParamMap.subscribe(params => {
      const q = params.get('q')?.trim() ?? '';
      if (q === this.searchTerm) {
        return;
      }
      this.searchTerm = q;
      this.load();
    });
  }

  ngOnDestroy(): void {
    this.querySub?.unsubscribe();
  }

  get totalResults(): number {
    return this.totalDocuments + this.totalDossiers + this.totalUsers + this.totalEmployees;
  }

  onSearchSubmit(): void {
    const query = this.searchTerm.trim();
    if (!query) {
      return;
    }
    this.router.navigate(['/search'], { queryParams: { q: query } });
  }

  /** Initials shown in the round avatar chip, e.g. "Ala Mdiri" -> "AM". */
  getInitials(first?: string | null, last?: string | null): string {
    const a = (first || '').trim().charAt(0);
    const b = (last || '').trim().charAt(0);
    const initials = (a + b).toUpperCase();
    return initials || '?';
  }

  /**
   * Splits text into segments so the template can wrap the part(s)
   * matching the current search term in a <mark>, keeping the rest as
   * plain text (no innerHTML / sanitizer needed).
   */
  highlightParts(text?: string | null): HighlightPart[] {
    const value = text || '';
    const term = this.searchTerm.trim();
    if (!value) {
      return [{ text: '', match: false }];
    }
    if (!term) {
      return [{ text: value, match: false }];
    }

    const escaped = term.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
    const regex = new RegExp(`(${escaped})`, 'gi');
    const lowerTerm = term.toLowerCase();

    return value
      .split(regex)
      .filter(part => part !== '')
      .map(part => ({ text: part, match: part.toLowerCase() === lowerTerm }));
  }

  private load(): void {
    if (!this.searchTerm) {
      this.documents = [];
      this.dossiers = [];
      this.users = [];
      this.employees = [];
      this.totalDocuments = 0;
      this.totalDossiers = 0;
      this.totalUsers = 0;
      this.totalEmployees = 0;
      this.loading = false;
      this.errorMessage = '';
      return;
    }

    this.loading = true;
    this.errorMessage = '';

    forkJoin({
      documents: this.dossierService.getAllDocuments(this.searchTerm, 0, 5),
      dossiers: this.dossierService.getAll(this.searchTerm, 0, 5),
      users: this.userService.getAll({ search: this.searchTerm, page: 0, size: 5, sort: 'nom,asc' }),
      employees: this.employeeService.getAll({ search: this.searchTerm, page: 0, size: 5, sort: 'nom,asc' })
    }).subscribe({
      next: result => {
        this.documents = result.documents.content;
        this.totalDocuments = result.documents.totalElements;

        this.dossiers = result.dossiers.content;
        this.totalDossiers = result.dossiers.totalElements;

        this.users = result.users.content;
        this.totalUsers = result.users.totalElements;

        this.employees = result.employees.content;
        this.totalEmployees = result.employees.totalElements;

        this.loading = false;
      },
      error: error => {
        this.errorMessage =
          error?.error?.message ??
          'Impossible de lancer la recherche. Réessayez plus tard.';
        this.loading = false;
      }
    });
  }
}
