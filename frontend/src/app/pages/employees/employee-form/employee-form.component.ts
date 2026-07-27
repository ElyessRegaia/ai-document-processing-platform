// src/app/pages/employees/employee-form/employee-form.component.ts

import { Component, EventEmitter, Input, OnInit, Output } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormBuilder, FormGroup, ReactiveFormsModule, Validators } from '@angular/forms';
import { HttpClient } from '@angular/common/http';
import { environment } from '../../../../environments/environment';
import { UserService } from '../../../core/services/user.service';
import {
  Utilisateur,
  UtilisateurCreateRequest,
  UtilisateurUpdateRequest,
  Role
} from '../../../core/models/user.model';

@Component({
  selector: 'app-employee-form',
  standalone: true,
  imports: [CommonModule, ReactiveFormsModule],
  templateUrl: './employee-form.component.html',
  styleUrls: ['./employee-form.component.css']
})
export class EmployeeFormComponent implements OnInit {

  @Input() existingUser: Utilisateur | null = null;
  @Output() closed = new EventEmitter<boolean>(); // emits true if saved

  form!: FormGroup;
  roles: Role[] = [];
  submitting = false;
  errorMessage = '';
  rolesLoadFailed = false;

  get isEdit(): boolean {
    return !!this.existingUser;
  }

  constructor(
    private fb: FormBuilder,
    private userService: UserService,
    private http: HttpClient
  ) {}

  ngOnInit(): void {
    this.buildForm();
    this.loadRoles();
  }

  private buildForm(): void {
    this.form = this.fb.group({
      nom: [this.existingUser?.nom ?? '', [Validators.required, Validators.minLength(2)]],
      prenom: [this.existingUser?.prenom ?? '', [Validators.required, Validators.minLength(2)]],
      email: [this.existingUser?.email ?? '', [Validators.required, Validators.email]],
      motDePasse: ['', this.isEdit ? [] : [Validators.required, Validators.minLength(8)]],
      roleId: [this.existingUser?.roleId ?? null, Validators.required],
      fonction: [this.existingUser?.fonction ?? ''],
      matricule: [this.existingUser?.matricule ?? ''],
      site: [this.existingUser?.site ?? ''],
      service: [this.existingUser?.service ?? ''],
      dateRecrutement: [this.existingUser?.dateRecrutement ?? ''],
      soldeConge: [this.existingUser?.soldeConge ?? 0, [Validators.min(0)]],
      statut: [this.existingUser?.statut ?? 'Actif']
    });
  }

  private loadRoles(): void {
    this.http.get<Role[]>(`${environment.apiUrl}/api/roles`).subscribe({
      next: (roles) => {
        this.roles = roles;
        this.rolesLoadFailed = false;
      },
      error: (err) => {
        this.rolesLoadFailed = true;
        console.error('Impossible de charger les rôles', err);
      }
    });
  }

  /** Returns a human-readable error message for a given control, or '' if valid/untouched. */
  fieldError(controlName: string, label: string): string {
    const control = this.form.get(controlName);
    if (!control || !control.touched || !control.errors) return '';

    if (control.errors['required']) return `${label} est obligatoire.`;
    if (control.errors['email']) return `Adresse email invalide.`;
    if (control.errors['minlength']) {
      const required = control.errors['minlength'].requiredLength;
      const actual = control.errors['minlength'].actualLength;
      return `${label} doit contenir au moins ${required} caractères (actuellement ${actual}).`;
    }
    if (control.errors['min']) return `${label} ne peut pas être négatif.`;

    return `${label} est invalide.`;
  }

  hasError(controlName: string): boolean {
    const control = this.form.get(controlName);
    return !!control && control.touched && control.invalid;
  }

  save(): void {
    if (this.form.invalid) {
      this.form.markAllAsTouched();
      Object.keys(this.form.controls).forEach(key => {
        const control = this.form.get(key);
        if (control && control.invalid) {
          console.warn(`Champ invalide: ${key}`, control.errors);
        }
      });
      this.errorMessage = 'Veuillez corriger les champs en rouge ci-dessous.';
      return;
    }
    this.submitting = true;
    this.errorMessage = '';
    const value = this.form.value;

    if (this.isEdit && this.existingUser) {
      const payload: UtilisateurUpdateRequest = {
        nom: value.nom,
        prenom: value.prenom,
        email: value.email,
        roleId: value.roleId,
        fonction: value.fonction,
        matricule: value.matricule,
        site: value.site,
        service: value.service,
        dateRecrutement: value.dateRecrutement || undefined,
        soldeConge: value.soldeConge,
        statut: value.statut
      };
      this.userService.update(this.existingUser.id, payload).subscribe({
        next: () => this.closed.emit(true),
        error: (err) => this.handleError(err)
      });
    } else {
      const payload: UtilisateurCreateRequest = {
        nom: value.nom,
        prenom: value.prenom,
        email: value.email,
        motDePasse: value.motDePasse,
        roleId: value.roleId,
        fonction: value.fonction,
        matricule: value.matricule,
        site: value.site,
        service: value.service,
        dateRecrutement: value.dateRecrutement || undefined,
        soldeConge: value.soldeConge
      };
      this.userService.create(payload).subscribe({
        next: () => this.closed.emit(true),
        error: (err) => this.handleError(err)
      });
    }
  }

  private handleError(err: any): void {
    this.submitting = false;
    if (err.status === 403) {
      this.errorMessage = "Accès refusé : votre compte n'a pas les droits Super Admin.";
    } else if (err.status === 409) {
      this.errorMessage = err?.error?.message || 'Cet email ou matricule existe déjà.';
    } else {
      this.errorMessage = err?.error?.message || 'Une erreur est survenue.';
    }
    console.error('Erreur sauvegarde utilisateur:', err);
  }

  cancel(): void {
    this.closed.emit(false);
  }
}
