import { CommonModule } from '@angular/common';
import { Component, OnInit } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { Employee } from '../../core/models/employee.model';
import { Page } from '../../core/models/user.model';
import { EmployeeService } from '../../core/services/employee.service';
import { PersonnelFormComponent } from './personnel-form/personnel-form.component';

@Component({
  selector: 'app-personnel',
  standalone: true,
  imports: [
    CommonModule,
    FormsModule,
    PersonnelFormComponent
  ],
  templateUrl: './personnel.component.html',
  styleUrls: ['../employees/employees.component.css']
})
export class PersonnelComponent implements OnInit {
  employees: Employee[] = [];
  totalElements = 0;
  totalPages = 0;
  pageIndex = 0;
  pageSize = 10;

  searchTerm = '';
  activeStatutFilter = '';

  loading = false;
  errorMessage = '';
  deleteErrorMessage = '';

  showForm = false;
  editingEmployee: Employee | null = null;

  employeePendingDelete: Employee | null = null;
  deleting = false;

  constructor(private employeeService: EmployeeService) {}

  ngOnInit(): void {
    this.loadEmployees();
  }

  loadEmployees(): void {
    this.loading = true;
    this.errorMessage = '';

    this.employeeService.getAll({
      search: this.searchTerm || undefined,
      statut: this.activeStatutFilter || undefined,
      page: this.pageIndex,
      size: this.pageSize,
      sort: 'nom,asc'
    }).subscribe({
      next: (page: Page<Employee>) => {
        this.employees = page.content;
        this.totalElements = page.totalElements;
        this.totalPages = page.totalPages;
        this.loading = false;
      },
      error: error => {
        this.errorMessage =
          'Impossible de charger les employés.';
        this.loading = false;
        console.error(error);
      }
    });
  }

  onSearchChange(): void {
    this.pageIndex = 0;
    this.loadEmployees();
  }

  onFilterStatut(statut: string): void {
    this.activeStatutFilter = statut;
    this.pageIndex = 0;
    this.loadEmployees();
  }

  resetFilters(): void {
    this.activeStatutFilter = '';
    this.pageIndex = 0;
    this.loadEmployees();
  }

  goToPage(index: number): void {
    if (index < 0 || index >= this.totalPages) return;
    this.pageIndex = index;
    this.loadEmployees();
  }

  openCreateForm(): void {
    this.editingEmployee = null;
    this.showForm = true;
  }

  openEditForm(employee: Employee): void {
    this.editingEmployee = employee;
    this.showForm = true;
  }

  closeForm(saved: boolean): void {
    this.showForm = false;
    this.editingEmployee = null;
    if (saved) this.loadEmployees();
  }

  onStatutChange(employee: Employee, statut: string): void {
    if (statut === employee.statut) return;

    const previous = employee.statut;
    employee.statut = statut;

    this.employeeService.changeStatut(employee.id, statut).subscribe({
      next: () => this.loadEmployees(),
      error: error => {
        employee.statut = previous;
        this.errorMessage =
          'Impossible de changer le statut de cet employé.';
        console.error(error);
      }
    });
  }

  confirmDelete(employee: Employee): void {
    this.employeePendingDelete = employee;
    this.deleteErrorMessage = '';
  }

  cancelDelete(): void {
    this.employeePendingDelete = null;
    this.deleteErrorMessage = '';
  }

  deleteConfirmed(): void {
    if (!this.employeePendingDelete) return;

    this.deleting = true;
    this.deleteErrorMessage = '';

    this.employeeService.delete(this.employeePendingDelete.id).subscribe({
      next: () => {
        this.deleting = false;
        this.employeePendingDelete = null;
        this.loadEmployees();
      },
      error: error => {
        this.deleting = false;
        this.deleteErrorMessage =
          error?.error?.message ??
          'Une erreur est survenue lors de la suppression.';
        console.error(error);
      }
    });
  }

  initials(employee: Employee): string {
    return `${employee.prenom?.[0] ?? ''}${employee.nom?.[0] ?? ''}`
      .toUpperCase();
  }
}
