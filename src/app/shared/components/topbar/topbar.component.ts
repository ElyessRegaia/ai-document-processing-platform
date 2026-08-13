import { Component, inject, OnInit, OnDestroy } from '@angular/core';
import { CommonModule } from '@angular/common';
import { Router } from '@angular/router';
import { LucideSearch, LucideBell } from '@lucide/angular';
import { AuthService } from '../../../core/services/auth.service';
import { PageTitleService } from '../../../core/services/page-title.service';
import { NotificationService } from '../../../core/services/notification.service';
import { FormsModule } from '@angular/forms';
import { interval, Subscription } from 'rxjs';

@Component({
  selector: 'app-topbar',
  standalone: true,
  imports: [CommonModule, FormsModule, LucideSearch, LucideBell],
  templateUrl: './topbar.component.html',
  styleUrl: './topbar.component.css'
})
export class TopbarComponent implements OnInit, OnDestroy {
  private router = inject(Router);
  private pollSub?: Subscription;

  searchQuery = '';

  constructor(
    public auth: AuthService,
    public pageTitle: PageTitleService,
    public notificationService: NotificationService
  ) {}

  ngOnInit(): void {
    this.notificationService.refreshUnreadCount();
    // Rafraîchit le badge toutes les 30 secondes
    this.pollSub = interval(30000).subscribe(() => {
      this.notificationService.refreshUnreadCount();
    });
  }

  ngOnDestroy(): void {
    this.pollSub?.unsubscribe();
  }

  initials(): string {
    const user = this.auth.currentUser();
    if (!user) return '?';
    return `${user.prenom?.charAt(0) ?? ''}${user.nom?.charAt(0) ?? ''}`.toUpperCase();
  }

  avatarSeed(): string {
    const user = this.auth.currentUser();
    return user?.email ?? 'admin';
  }

  onAvatarError(event: Event): void {
    const img = event.target as HTMLImageElement;
    img.style.display = 'none';
  }

  onSearchSubmit(): void {
    const query = this.searchQuery.trim();
    if (!query) return;
    this.router.navigate(['/search'], { queryParams: { q: query } });
  }

  goToNotifications(): void {
    this.router.navigate(['/notifications']);
  }
}
