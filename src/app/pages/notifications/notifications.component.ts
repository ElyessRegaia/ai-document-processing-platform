import { CommonModule } from '@angular/common';
import { Component, OnInit } from '@angular/core';
import { LucideDynamicIcon } from '@lucide/angular';
import { NotificationService } from '../../core/services/notification.service';
import { AppNotification } from '../../core/models/notification.model';

interface IconSpec {
  icon: string;
  colorClass: string;
}

const ICON_MAP: Record<string, IconSpec> = {
  CREATION_EMPLOYE: { icon: 'user-plus', colorClass: 'blue' },
  ACTIVATION_COMPTE: { icon: 'circle-check', colorClass: 'green' },
  DESACTIVATION_COMPTE: { icon: 'circle-minus', colorClass: 'red' },
  NOUVEAU_DOCUMENT: { icon: 'file-text', colorClass: 'indigo' },
  DOCUMENT_VALIDE: { icon: 'circle-check', colorClass: 'green' },
  DOCUMENT_REFUSE: { icon: 'circle-x', colorClass: 'red' },
  DOCUMENT_SUPPRIME: { icon: 'trash-2', colorClass: 'red' },
  DOCUMENT_EXPIRE_BIENTOT: { icon: 'triangle-alert', colorClass: 'amber' },
  ECHEC_OCR: { icon: 'circle-alert', colorClass: 'red' },
  SUPPRESSION_UTILISATEUR: { icon: 'user-x', colorClass: 'red' },
  CREATION_UTILISATEUR_DEPUIS_EMPLOYE: { icon: 'user-check', colorClass: 'purple' }, // NOUVEAU
};

const DEFAULT_ICON: IconSpec = { icon: 'bell', colorClass: 'purple' };

@Component({
  selector: 'app-notifications',
  standalone: true,
  imports: [CommonModule, LucideDynamicIcon],
  templateUrl: './notifications.component.html',
  styleUrls: ['./notifications.component.css']
})
export class NotificationsComponent implements OnInit {
  notifications: AppNotification[] = [];
  loading = false;
  errorMessage: string | null = null;
  page = 0;
  size = 15;
  totalPages = 0;
  totalElements = 0;
  selected: AppNotification | null = null;

  constructor(private notificationService: NotificationService) {}

  ngOnInit(): void {
    this.loadNotifications();
  }

  loadNotifications(): void {
    this.loading = true;
    this.errorMessage = null;
    this.notificationService.getAll(this.page, this.size).subscribe({
      next: (response) => {
        this.notifications = response.content;
        this.totalPages = response.totalPages;
        this.totalElements = response.totalElements;
        this.loading = false;
      },
      error: () => {
        this.errorMessage = 'Impossible de charger les notifications.';
        this.loading = false;
      },
    });
  }

  goToPage(newPage: number): void {
    if (newPage < 0 || newPage >= this.totalPages) return;
    this.page = newPage;
    this.loadNotifications();
  }

  openDetail(notification: AppNotification): void {
    this.selected = notification;
    if (!notification.lu) {
      this.notificationService.markAsRead(notification.id).subscribe({
        next: () => {
          notification.lu = true;
          notification.dateLecture = new Date().toISOString();
        },
        error: () => {},
      });
    }
  }

  closeDetail(): void {
    this.selected = null;
  }

  markAllAsRead(): void {
    this.notificationService.markAllAsRead().subscribe(() => {
      const now = new Date().toISOString();
      this.notifications.forEach((n) => {
        n.lu = true;
        n.dateLecture = n.dateLecture ?? now;
      });
    });
  }

  iconName(type: string): string {
    return (ICON_MAP[type] ?? DEFAULT_ICON).icon;
  }

  iconColorClass(type: string): string {
    return (ICON_MAP[type] ?? DEFAULT_ICON).colorClass;
  }

  relativeTime(isoDate: string): string {
    const date = new Date(isoDate);
    const diffMs = Date.now() - date.getTime();
    const diffMin = Math.floor(diffMs / 60000);
    if (diffMin < 1) return "à l'instant";
    if (diffMin < 60) return `il y a ${diffMin} min`;
    const diffH = Math.floor(diffMin / 60);
    if (diffH < 24) return `il y a ${diffH} h`;
    const diffDays = Math.floor(diffH / 24);
    if (diffDays === 1) return 'hier';
    if (diffDays < 7) return `il y a ${diffDays} jours`;
    return date.toLocaleDateString('fr-FR', {
      day: '2-digit',
      month: '2-digit',
      year: 'numeric',
    });
  }

  get unreadCount(): number {
    return this.notifications.filter((n) => !n.lu).length;
  }
}
