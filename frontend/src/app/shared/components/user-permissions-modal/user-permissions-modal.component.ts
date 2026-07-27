// src/app/shared/user-permissions-modal/user-permissions-modal.component.ts

import { Component, EventEmitter, Input, OnChanges, Output, SimpleChanges } from '@angular/core';
import { CommonModule } from '@angular/common';
import { UserPermissionService } from '../../../core/services/user-permission.service';
import { NiveauAcces, UserPermission } from '../../../core/models/user.model';

const NIVEAU_ORDER: NiveauAcces[] = ['AUCUN', 'LECTURE', 'COMPLET'];

const NIVEAU_ICON: Record<NiveauAcces, string> = {
  AUCUN: '❌',
  LECTURE: '👁️',
  COMPLET: '✅',
};

/**
 * Modal "Gérer les accès de [Nom Prénom]".
 * Affiche les 16 permissions avec leur niveau EFFECTIF pour cet utilisateur
 * précis, distingue visuellement ce qui est hérité du rôle de ce qui a été
 * personnalisé, et permet à l'admin de modifier ou réinitialiser au cas par
 * cas (deux utilisateurs du même rôle peuvent donc finir avec des accès
 * différents).
 *
 * Usage dans un parent (ex: users.component.html) :
 *   <app-user-permissions-modal
 *     [userId]="selectedUser?.id ?? null"
 *     [userLabel]="selectedUser ? selectedUser.prenom + ' ' + selectedUser.nom : ''"
 *     (closed)="selectedUser = null"
 *   />
 */
@Component({
  selector: 'app-user-permissions-modal',
  standalone: true,
  imports: [CommonModule],
  templateUrl: './user-permissions-modal.component.html',
  styleUrl: './user-permissions-modal.component.css',
})
export class UserPermissionsModalComponent implements OnChanges {
  @Input() userId: number | null = null;
  @Input() userLabel = '';
  @Output() closed = new EventEmitter<void>();

  permissions: UserPermission[] = [];
  loading = false;
  saving = false;
  errorMessage: string | null = null;

  readonly niveauIcon = NIVEAU_ICON;

  constructor(private userPermissionService: UserPermissionService) {}

  ngOnChanges(changes: SimpleChanges): void {
    if (changes['userId'] && this.userId != null) {
      this.load();
    }
  }

  get isOpen(): boolean {
    return this.userId != null;
  }

  load(): void {
    if (this.userId == null) return;
    this.loading = true;
    this.errorMessage = null;

    this.userPermissionService.getPermissions(this.userId).subscribe({
      next: (perms) => {
        this.permissions = perms;
        this.loading = false;
      },
      error: () => {
        this.errorMessage = "Impossible de charger les accès de cet utilisateur.";
        this.loading = false;
      },
    });
  }

  cycleNiveau(perm: UserPermission): void {
    const next = NIVEAU_ORDER[(NIVEAU_ORDER.indexOf(perm.niveauEffectif) + 1) % NIVEAU_ORDER.length];
    perm.niveauEffectif = next;
    perm.isOverride = true; // toute modification manuelle devient un override
  }

  reset(perm: UserPermission): void {
    if (this.userId == null) return;
    this.userPermissionService.resetPermission(this.userId, perm.code).subscribe({
      next: () => this.load(), // recharge pour récupérer la vraie valeur du rôle
      error: () => {
        this.errorMessage = 'Impossible de réinitialiser cette permission.';
      },
    });
  }

  save(): void {
    if (this.userId == null) return;
    this.saving = true;
    this.errorMessage = null;

    const overridden = this.permissions.filter((p) => p.isOverride);
    const payload = overridden.map((p) => ({
      permissionId: p.permissionId,
      niveau: p.niveauEffectif,
    }));

    this.userPermissionService.updatePermissions(this.userId, payload).subscribe({
      next: () => {
        this.saving = false;
        this.close();
      },
      error: () => {
        this.saving = false;
        this.errorMessage = "Impossible d'enregistrer les modifications.";
      },
    });
  }

  close(): void {
    this.closed.emit();
  }
}
