import { inject } from '@angular/core';
import { CanActivateFn, Router } from '@angular/router';
import { map, catchError, of } from 'rxjs';
import { PermissionService } from '../services/permission.service';
import { NiveauAcces } from '../models/user.model';

/**
 * Guards a route behind a specific permission code + minimum niveau.
 *
 * Two things this guard deliberately avoids, both of which caused the
 * page-freeze bug:
 *
 * 1. It never redirects to a route that is itself gated by this same
 *    guard for the same failing condition — that creates an infinite
 *    navigate -> guard -> navigate loop that locks up the browser tab.
 *    If /dashboard itself is denied, we go to /login instead.
 *
 * 2. It does NOT judge access against an empty/not-yet-loaded
 *    permissions map. On a hard refresh, permissionsMap starts empty,
 *    so has() would always return false and every route would look
 *    "denied" for a split second. Instead, if permissions haven't been
 *    loaded yet this session, we load them first and only then decide.
 */
export const permissionGuard: CanActivateFn = (route, state) => {
  const permissionService = inject(PermissionService);
  const router = inject(Router);

  const requiredCode = route.data['permission'] as string | undefined;
  const minNiveau = (route.data['minNiveau'] as NiveauAcces | undefined) ?? 'LECTURE';

  // No permission requirement declared on this route.
  if (!requiredCode) {
    return true;
  }

  const evaluate = (): boolean => {
    if (permissionService.has(requiredCode, minNiveau)) {
      return true;
    }

    // Avoid redirecting back into a route that would deny again.
    if (state.url.startsWith('/dashboard')) {
      router.navigate(['/login']);
      return false;
    }

    router.navigate(['/dashboard']);
    return false;
  };

  if (permissionService.hasAnyData()) {
    return evaluate();
  }

  // First navigation this session (e.g. hard refresh) — load permissions
  // once, then decide, instead of judging an empty map.
  return permissionService.loadMyPermissions().pipe(
    map(() => evaluate()),
    catchError(() => {
      router.navigate(['/login']);
      return of(false);
    })
  );
};
