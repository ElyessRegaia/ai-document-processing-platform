// src/app/core/directives/has-permission.directive.ts
// NOTE : ton projet n'a pas encore de dossier core/directives — c'est un
// nouveau dossier à créer, au même niveau que core/guards, core/services, etc.

import { Directive, Input, OnInit, OnChanges, TemplateRef, ViewContainerRef } from '@angular/core';
import { PermissionService } from '../services/permission.service';
import { NiveauAcces } from '../models/user.model';

/**
 * Cache/affiche un élément selon la permission de l'utilisateur connecté.
 *
 * Usage :
 *   <button *appHasPermission="'SUPPRIMER_UTILISATEUR'">Supprimer</button>
 *
 * Avec un niveau minimum explicite (défaut: COMPLET) :
 *   <div *appHasPermission="'JOURNAL_AUDIT'; niveau: 'LECTURE'">...</div>
 */
@Directive({
  selector: '[appHasPermission]',
  standalone: true,
})
export class HasPermissionDirective implements OnInit, OnChanges {
  @Input('appHasPermission') code = '';
  @Input('appHasPermissionNiveau') niveau: NiveauAcces = 'COMPLET';

  private hasView = false;

  constructor(
    private templateRef: TemplateRef<unknown>,
    private viewContainer: ViewContainerRef,
    private permissionService: PermissionService
  ) {}

  ngOnInit(): void {
    this.updateView();
  }

  ngOnChanges(): void {
    this.updateView();
  }

  private updateView(): void {
    const allowed = this.permissionService.has(this.code, this.niveau);

    if (allowed && !this.hasView) {
      this.viewContainer.createEmbeddedView(this.templateRef);
      this.hasView = true;
    } else if (!allowed && this.hasView) {
      this.viewContainer.clear();
      this.hasView = false;
    }
  }
}
