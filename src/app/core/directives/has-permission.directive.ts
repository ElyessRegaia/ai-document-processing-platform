// src/app/core/directives/has-permission.directive.ts

import { Directive, effect, EffectRef, Input, OnChanges, OnDestroy, TemplateRef, ViewContainerRef } from '@angular/core';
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
export class HasPermissionDirective implements OnChanges, OnDestroy {
  @Input('appHasPermission') code = '';
  @Input('appHasPermissionNiveau') niveau: NiveauAcces = 'COMPLET';

  private hasView = false;
  private readonly stopEffect: EffectRef;

  constructor(
    private templateRef: TemplateRef<unknown>,
    private viewContainer: ViewContainerRef,
    private permissionService: PermissionService
  ) {
    this.stopEffect = effect(() => this.updateView());
  }

  ngOnChanges(): void {
    this.updateView();
  }

  ngOnDestroy(): void {
    this.stopEffect.destroy();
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
