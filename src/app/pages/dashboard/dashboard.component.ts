import { Component, OnInit, inject } from '@angular/core';
import { CommonModule } from '@angular/common';
import { Router } from '@angular/router';
import { LucideDynamicIcon, LucideUpload, LucideSparkles, LucideExternalLink, LucideZap } from '@lucide/angular';
import { AuthService } from '../../core/services/auth.service';

interface StatCard {
  label: string;
  value: string;
  delta: string;
  positive: boolean;
  icon: string;
  color: 'indigo' | 'blue' | 'green' | 'amber' | 'orange' | 'red' | 'pink' | 'purple';
  roles: string[]; // which roles see this card
}

interface RecentDocument {
  name: string;
  person: string;
  size: string;
  version: string;
  status: 'Approved' | 'Pending' | 'Expired';
}

interface ActivityItem {
  text: string;
  time: string;
}

interface QuickAction {
  label: string;
  icon: string;
  color: 'blue' | 'purple' | 'green' | 'orange';
  route: string;
  roles: string[]; // which roles see this action
}

@Component({
  selector: 'app-dashboard',
  standalone: true,
  imports: [CommonModule, LucideDynamicIcon, LucideUpload, LucideSparkles, LucideExternalLink, LucideZap],
  templateUrl: './dashboard.component.html',
  styleUrl: './dashboard.component.css'
})
export class DashboardComponent implements OnInit {
  private router = inject(Router);

  constructor(public auth: AuthService) {}

  chartRange: 'week' | 'month' | 'year' = 'week';

  /**
   * Only cards backed by a real data concept in the schema are kept.
   * "Validation en attente", "Expirés" and "Documents manquants" were removed —
   * there's no approval-status or expiration column on `documents` yet, so
   * those would only ever show a fake, permanent 0.
   */
  private allStats: StatCard[] = [
    { label: 'Total employés', value: '0', delta: '0 % vs la semaine dernière', positive: true, icon: 'users', color: 'blue', roles: ['SUPER_ADMIN', 'RH'] },
    { label: 'Total documents', value: '0', delta: '0 % vs la semaine dernière', positive: true, icon: 'file-text', color: 'purple', roles: ['SUPER_ADMIN', 'RH', 'DIRECTION', 'MANAGER'] },
    { label: 'Numérisés aujourd’hui', value: '0', delta: '0 % vs la semaine dernière', positive: true, icon: 'scan-line', color: 'green', roles: ['SUPER_ADMIN', 'RH'] },
    { label: 'Réussite OCR', value: '0%', delta: '0 % vs la semaine dernière', positive: true, icon: 'circle-check-big', color: 'green', roles: ['SUPER_ADMIN', 'RH'] },
    { label: 'Utilisateurs actifs', value: '0', delta: '0 % vs la semaine dernière', positive: true, icon: 'user-check', color: 'indigo', roles: ['SUPER_ADMIN'] }
  ];

  stats: StatCard[] = [];

  recentDocuments: RecentDocument[] = [
    { name: 'Contrat de travail — Ahmed Ben Salem.pdf', person: 'Ahmed Ben Salem', size: '0.4 MB', version: 'v1', status: 'Approved' },
    { name: 'Carte d’identité — Sara Mansour.pdf', person: 'Sara Mansour', size: '0.6 MB', version: 'v2', status: 'Approved' },
    { name: 'Passeport — Ali Gharbi.pdf', person: 'Ali Gharbi', size: '0.7 MB', version: 'v3', status: 'Pending' },
    { name: 'Diplôme — Mona Hamdi.pdf', person: 'Mona Hamdi', size: '0.9 MB', version: 'v1', status: 'Approved' },
    { name: 'Certificat de formation — Youssef Jaziri.pdf', person: 'Youssef Jaziri', size: '1.1 MB', version: 'v2', status: 'Expired' }
  ];

  recentActivity: ActivityItem[] = [
    { text: 'Sara Trabelsi a importé le contrat de travail', time: 'il y a 2 min' },
    { text: 'Le système OCR a traité le passeport — Ahmed B.', time: 'il y a 5 min' },
    { text: 'Karim G. a validé le diplôme — Mona J.', time: 'il y a 12 min' },
    { text: 'Nour K. a partagé un certificat de formation', time: 'il y a 2 h' },
    { text: 'L’assistant IA a répondu à une question sur la date d’embauche d’Ali', time: 'il y a 3 h' }
  ];

  private allQuickActions: QuickAction[] = [
    { label: 'Importer un document', icon: 'upload', color: 'blue', route: '/upload', roles: ['SUPER_ADMIN', 'RH'] },
    { label: 'Lancer l’OCR', icon: 'scan-line', color: 'purple', route: '/ocr', roles: ['SUPER_ADMIN', 'RH'] },
    { label: 'Demander à l’assistant IA', icon: 'sparkles', color: 'green', route: '/chat', roles: ['SUPER_ADMIN', 'RH', 'DIRECTION', 'MANAGER'] },
    { label: 'Ajouter un utilisateur', icon: 'users', color: 'orange', route: '/users', roles: ['SUPER_ADMIN'] }
  ];

  quickActions: QuickAction[] = [];

  ngOnInit(): void {
    const role = this.auth.currentUser()?.role;
    this.stats = this.allStats.filter(s => !role || s.roles.includes(role));
    this.quickActions = this.allQuickActions.filter(a => !role || a.roles.includes(role));
  }

  setChartRange(range: 'week' | 'month' | 'year'): void {
    this.chartRange = range;
  }

  statusClass(status: RecentDocument['status']): string {
    return status.toLowerCase();
  }

  goTo(route: string): void {
    this.router.navigate([route]);
  }
}
