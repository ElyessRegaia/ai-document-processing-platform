// src/app/core/guards/role.guard.ts
// INCHANGÉ — aucune modification nécessaire pour le système de permissions.
// Continue de protéger les PAGES par rôle brut. Les permissions fines
// (boutons/actions à l'intérieur des pages) sont gérées séparément par
// HasPermissionDirective (core/directives/has-permission.directive.ts).

import { inject } from '@angular/core';
import { CanActivateFn, Router } from '@angular/router';
import { AuthService } from '../services/auth.service';

export const roleGuard: CanActivateFn = (route) => {
  const auth = inject(AuthService);
  const router = inject(Router);

  const allowedRoles = route.data['roles'] as string[] | undefined;
  const user = auth.currentUser();

  // No role restriction declared on this route, or no user at all (authGuard already handles that case)
  if (!allowedRoles || allowedRoles.length === 0) {
    return true;
  }

  if (user && allowedRoles.includes(user.role)) {
    return true;
  }

  // Logged in, but this role isn't permitted here — send to dashboard instead of blank/broken page
  router.navigate(['/dashboard']);
  return false;
};
