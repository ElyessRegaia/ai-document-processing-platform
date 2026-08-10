// src/app/pages/personnel/promote-employee-modal/promote-employee-modal.component.ts

import { Component, EventEmitter, Input, OnInit, Output } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { Employee } from '../../../core/models/employee.model';
import { Role, UtilisateurCreateRequest } from '../../../core/models/user.model';
import { UserService } from '../../../core/services/user.service';
import { PermissionService } from '../../../core/services/permission.service';

@Component({
  selector: 'app-promote-employee-modal',
  standalone: true,
  imports: [CommonModule, FormsModule],
  templateUrl: './promote-employee-modal.component.html',
  styleUrls: ['./promote-employee-modal.component.css']
})
export class PromoteEmployeeModalComponent implements OnInit {
  @Input({ required: true }) employee!: Employee;
  @Output() closed = new EventEmitter<boolean>(); // true = utilisateur créé avec succès

  roles: Role[] = [];
  email = '';
  motDePasse = '';
  roleId: number | null = null;

  loadingRoles = false;
  saving = false;
  errorMessage = '';

  constructor(
    private userService: UserService,
    private permissionService: PermissionService
  ) {}

  ngOnInit(): void {
    this.email = this.employee.email ?? '';
    this.loadingRoles = true;
    this.permissionService.getAllRoles().subscribe({
      next: (roles) => {
        this.roles = roles;
        this.loadingRoles = false;
      },
      error: () => {
        this.errorMessage = 'Impossible de charger la liste des rôles.';
        this.loadingRoles = false;
      }
    });
  }

  submit(): void {
    this.errorMessage = '';

    if (!this.email || !this.motDePasse || !this.roleId) {
      this.errorMessage = 'Veuillez remplir tous les champs obligatoires.';
      return;
    }
    if (this.motDePasse.length < 8) {
      this.errorMessage = 'Le mot de passe doit contenir au moins 8 caractères.';
      return;
    }

    const payload: UtilisateurCreateRequest = {
      nom: this.employee.nom,
      prenom: this.employee.prenom ?? '',
      email: this.email,
      motDePasse: this.motDePasse,
      roleId: this.roleId,
      fonction: this.employee.fonction ?? undefined,
      matricule: this.employee.matricule ?? undefined,
      site: this.employee.site ?? undefined,
      service: this.employee.service ?? undefined,
      dateRecrutement: this.employee.dateRecrutement ?? undefined,
      soldeConge: this.employee.soldeConge ?? undefined,
      promuDepuisEmploye: true   // ← NOUVEAU
    } as UtilisateurCreateRequest;

    this.saving = true;
    this.userService.create(payload).subscribe({
      next: () => {
        this.saving = false;
        this.closed.emit(true);
      },
      error: (err) => {
        this.saving = false;
        this.errorMessage = err.error?.message ?? "Erreur lors de la création de l'utilisateur.";
      }
    });
  }

  cancel(): void {
    this.closed.emit(false);
  }
}
