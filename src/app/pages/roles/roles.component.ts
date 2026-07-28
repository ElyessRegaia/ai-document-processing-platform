// src/app/pages/roles/roles.component.ts

import { Component, OnInit } from '@angular/core';
import { CommonModule } from '@angular/common';
import { PermissionService } from '../../core/services/permission.service';
import { NiveauAcces, RoleMatrixRow, RolePermission } from '../../core/models/user.model';

const NIVEAU_ORDER: NiveauAcces[] = ['AUCUN', 'LECTURE', 'COMPLET'];

const NIVEAU_ICON: Record<NiveauAcces, string> = {
  AUCUN: '❌',
  LECTURE: '👁️',
  COMPLET: '✅',
};

@Component({
  selector: 'app-roles',
  standalone: true,
  imports: [CommonModule],
  templateUrl: './roles.component.html',
  styleUrl: './roles.component.css',
})
export class RolesComponent implements OnInit {
  matrix: RoleMatrixRow[] = [];
  loading = true;
  savingRoleId: number | null = null;
  saveErrorRoleId: number | null = null;
  saveSuccessRoleId: number | null = null;

  readonly niveauIcon = NIVEAU_ICON;

  constructor(private permissionService: PermissionService) {}

  ngOnInit(): void {
    this.loadMatrix();
  }

  loadMatrix(): void {
    this.loading = true;
    this.permissionService.getMatrix().subscribe({
      next: (matrix) => {
        this.matrix = matrix;
        this.loading = false;
      },
      error: () => {
        this.loading = false;
      },
    });
  }

  /** Les libellés de permissions sont identiques pour chaque rôle -> on prend la première ligne comme référence pour l'en-tête des lignes du tableau */
  get permissionLabels(): { code: string; libelle: string }[] {
    if (this.matrix.length === 0) return [];
    return this.matrix[0].permissions.map((p) => ({ code: p.permissionCode, libelle: p.libelle }));
  }

  getPermission(row: RoleMatrixRow, code: string): RolePermission | undefined {
    return row.permissions.find((p) => p.permissionCode === code);
  }

  cycleNiveau(perm: RolePermission): void {
    const next = NIVEAU_ORDER[(NIVEAU_ORDER.indexOf(perm.niveau) + 1) % NIVEAU_ORDER.length];
    perm.niveau = next;
  }

  saveRole(row: RoleMatrixRow): void {
    this.savingRoleId = row.roleId;
    this.saveErrorRoleId = null;
    this.saveSuccessRoleId = null;

    const payload = row.permissions.map((p) => ({
      permissionId: p.permissionId,
      niveau: p.niveau,
    }));

    this.permissionService.updateRolePermissions(row.roleId, payload).subscribe({
      next: () => {
        this.savingRoleId = null;
        this.saveSuccessRoleId = row.roleId;
        setTimeout(() => {
          if (this.saveSuccessRoleId === row.roleId) this.saveSuccessRoleId = null;
        }, 2000);
      },
      error: () => {
        this.savingRoleId = null;
        this.saveErrorRoleId = row.roleId;
      },
    });
  }
}
