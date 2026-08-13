// src/app/pages/employees/employees.component.ts

import { Component, OnInit } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { UserService } from '../../core/services/user.service';
import { AuthService } from '../../core/services/auth.service';
import { Utilisateur, Page, Statut } from '../../core/models/user.model';
import { EmployeeFormComponent } from './employee-form/employee-form.component';
import { UserPermissionsModalComponent } from '../../shared/components/user-permissions-modal/user-permissions-modal.component';

@Component({
  selector: 'app-employees',
  standalone: true,
  imports: [CommonModule, FormsModule, EmployeeFormComponent, UserPermissionsModalComponent],
  templateUrl: './employees.component.html',
  styleUrls: ['./employees.component.css']
})
export class EmployeesComponent implements OnInit {

  users: Utilisateur[] = [];
  totalElements = 0;
  totalPages = 0;
  pageIndex = 0;
  pageSize = 10;

  searchTerm = '';
  activeSiteFilter = '';
  siteOptions: string[] = [];

  activeStatutFilter: '' | Statut = '';

  loading = false;
  errorMessage = '';
  deleteErrorMessage = '';

  showForm = false;
  editingUser: Utilisateur | null = null;

  userPendingDelete: Utilisateur | null = null;
  deleting = false;

  // -------------------------------------------------------------------
  // NOUVEAU — gestion des accès (permissions individuelles)
  // -------------------------------------------------------------------
  userForPermissions: Utilisateur | null = null;

  constructor(
    private userService: UserService,
    private auth: AuthService
  ) {}

  get isSuperAdmin(): boolean {
    return this.auth.currentUser()?.role === 'SUPER_ADMIN';
  }

  // -------------------------------------------------------------------
  // Granular permission flags used by the template. Currently all admin
  // actions are gated the same way (SUPER_ADMIN only), matching the
  // checks already used in openCreateForm/openEditForm/openPermissions/
  // confirmDelete below. Split these out into their own logic if finer
  // grained roles are introduced later.
  // -------------------------------------------------------------------
  get canCreateUser(): boolean {
    return this.isSuperAdmin;
  }

  get canModifyUser(): boolean {
    return this.isSuperAdmin;
  }

  get canManageAccess(): boolean {
    return this.isSuperAdmin;
  }

  get canDeleteUser(): boolean {
    return this.isSuperAdmin;
  }

  ngOnInit(): void {
    this.loadUsers();
  }

  loadUsers(): void {
    this.loading = true;
    this.errorMessage = '';
    this.userService.getAll({
      search: this.searchTerm || undefined,
      site: this.activeSiteFilter || undefined,
      statut: this.activeStatutFilter || undefined,
      page: this.pageIndex,
      size: this.pageSize,
      sort: 'nom,asc'
    }).subscribe({
      next: (page: Page<Utilisateur>) => {
        this.users = page.content;
        this.totalElements = page.totalElements;
        this.totalPages = page.totalPages;
        this.loading = false;
      },
      error: (err) => {
        this.errorMessage = 'Impossible de charger les utilisateurs.';
        this.loading = false;
        console.error(err);
      }
    });
  }

  onSearchChange(): void {
    this.pageIndex = 0;
    this.loadUsers();
  }

  onFilterSite(site: string): void {
    this.activeSiteFilter = site;
    this.pageIndex = 0;
    this.loadUsers();
  }

  onFilterStatut(statut: '' | Statut): void {
    this.activeStatutFilter = statut;
    this.pageIndex = 0;
    this.loadUsers();
  }

  resetFilters(): void {
    this.activeSiteFilter = '';
    this.activeStatutFilter = '';
    this.pageIndex = 0;
    this.loadUsers();
  }

  goToPage(index: number): void {
    if (index < 0 || index >= this.totalPages) return;
    this.pageIndex = index;
    this.loadUsers();
  }

  openCreateForm(): void {
    if (!this.isSuperAdmin) return;
    this.editingUser = null;
    this.showForm = true;
  }

  openEditForm(user: Utilisateur): void {
    if (!this.isSuperAdmin) return;
    this.editingUser = user;
    this.showForm = true;
  }

  closeForm(saved: boolean): void {
    this.showForm = false;
    this.editingUser = null;
    if (saved) this.loadUsers();
  }

  // -------------------------------------------------------------------
  // NOUVEAU — ouvrir / fermer le modal "Gérer les accès"
  // -------------------------------------------------------------------
  openPermissions(user: Utilisateur): void {
    if (!this.isSuperAdmin) return;
    this.userForPermissions = user;
  }

  closePermissions(): void {
    this.userForPermissions = null;
  }

  get userForPermissionsLabel(): string {
    if (!this.userForPermissions) return '';
    return `${this.userForPermissions.prenom} ${this.userForPermissions.nom}`;
  }

  onStatutChange(user: Utilisateur, newStatut: Statut): void {
    if (!this.isSuperAdmin) return;
    if (newStatut === user.statut) return;
    const previous = user.statut;
    user.statut = newStatut;
    this.userService.changeStatut(user.id, newStatut).subscribe({
      next: () => this.loadUsers(),
      error: (err) => {
        user.statut = previous;
        this.errorMessage = "Impossible de changer le statut de cet utilisateur.";
        console.error(err);
      }
    });
  }

  confirmDelete(user: Utilisateur): void {
    if (!this.isSuperAdmin) return;
    this.userPendingDelete = user;
    this.deleteErrorMessage = '';
  }

  cancelDelete(): void {
    this.userPendingDelete = null;
    this.deleteErrorMessage = '';
  }

  deleteConfirmed(): void {
    if (!this.userPendingDelete) return;
    this.deleting = true;
    this.deleteErrorMessage = '';
    this.userService.delete(this.userPendingDelete.id).subscribe({
      next: () => {
        this.deleting = false;
        this.userPendingDelete = null;
        this.loadUsers();
      },
      error: (err) => {
        this.deleting = false;
        if (err.status === 403) {
          this.deleteErrorMessage = "Accès refusé : votre compte n'a pas les droits pour supprimer un utilisateur.";
        } else if (err.status === 409) {
          this.deleteErrorMessage = "Cet utilisateur ne peut pas être supprimé (données liées existantes).";
        } else {
          this.deleteErrorMessage = "Une erreur est survenue lors de la suppression.";
        }
        console.error('Erreur suppression utilisateur:', err);
      }
    });
  }

  initials(user: Utilisateur): string {
    return `${user.prenom?.[0] ?? ''}${user.nom?.[0] ?? ''}`.toUpperCase();
  }

  // -------------------------------------------------------------------
  // NOUVEAU — avatar illustré (DiceBear notionists) avec repli initiales
  // -------------------------------------------------------------------
  avatarUrl(user: Utilisateur): string {
    const seed = user.matricule || user.email || `${user.prenom}${user.nom}`;
    return `https://api.dicebear.com/7.x/notionists/svg?seed=${encodeURIComponent(seed)}&backgroundColor=transparent`;
  }

  onAvatarError(event: Event): void {
    const img = event.target as HTMLImageElement;
    img.style.display = 'none';
    const fallback = img.nextElementSibling as HTMLElement;
    if (fallback) fallback.style.display = 'flex';
  }
}
