import { Component, OnInit, OnDestroy, inject } from '@angular/core';
import { RouterOutlet, Router, NavigationEnd } from '@angular/router';
import { Subscription, filter } from 'rxjs';
import { PermissionService } from './core/services/permission.service';
import { AuthService } from './core/services/auth.service';

@Component({
  selector: 'app-root',
  standalone: true,
  imports: [RouterOutlet],
  templateUrl: './app.component.html',
  styleUrl: './app.component.css'
})
export class AppComponent implements OnInit, OnDestroy {
  title = 'ADWYA';

  private router = inject(Router);
  private permissionService = inject(PermissionService);
  private authService = inject(AuthService);
  private navSub?: Subscription;

  ngOnInit(): void {
    this.navSub = this.router.events
      .pipe(filter((event) => event instanceof NavigationEnd))
      .subscribe(() => {
        if (this.authService.currentUser()) {
          this.permissionService.refresh();
        }
      });
  }

  ngOnDestroy(): void {
    this.navSub?.unsubscribe();
  }
}
