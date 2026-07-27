import { Component, OnInit, inject } from '@angular/core';
import { CommonModule } from '@angular/common';
import { Router } from '@angular/router';
import {
  LucideDynamicIcon,
  LucideUpload,
  LucideSparkles
} from '@lucide/angular';
import { AuthService } from '../../core/services/auth.service';
import { DashboardService } from '../../core/services/dashboard.service';

type StatKey =
  | 'totalEmployees' | 'totalDocuments' | 'scannedToday' | 'ocrSuccess'
  | 'pendingValidation' | 'missingDocs' | 'expired' | 'activeUsers';

interface StatCard {
  key: StatKey;
  label: string;
  value: string;
  delta: string;
  positive: boolean;
  icon: string;
  color: 'blue' | 'purple' | 'green' | 'amber' | 'red' | 'indigo';
  available: boolean;
}

interface RecentDocument {
  name: string;
  meta: string;
  status: 'expired' | 'valid' | 'pending' | null;
}

interface ActivityItem {
  actor: string;
  action: string;
  subject: string;
  time: string;
}

interface MonthlyData {
  month: string;
  documents: number;
}

@Component({
  selector: 'app-dashboard',
  standalone: true,
  imports: [CommonModule, LucideDynamicIcon, LucideUpload, LucideSparkles],
  templateUrl: './dashboard.component.html',
  styleUrl: './dashboard.component.css'
})
export class DashboardComponent implements OnInit {
  private router = inject(Router);
  private dashboardService = inject(DashboardService);

  constructor(public auth: AuthService) {}

  loadingStats = false;
  statsErrorMessage = '';

  stats: StatCard[] = [
    { key: 'totalEmployees',    label: 'Employés total',      value: '0', delta: '',           positive: true,  icon: 'users',            color: 'blue',   available: true },
    { key: 'totalDocuments',    label: 'Documents total',     value: '—', delta: 'Pas de données', positive: true,  icon: 'file-text',        color: 'purple', available: false },
    { key: 'scannedToday',      label: 'Numérisé aujourd\'hui', value: '—', delta: 'Pas de données', positive: true,  icon: 'scan-line',        color: 'green',  available: false },
    { key: 'ocrSuccess',        label: 'Succès OCR',          value: '—', delta: 'Pas de données', positive: true,  icon: 'circle-check-big', color: 'green',  available: false },
    { key: 'pendingValidation', label: 'En attente',          value: '—', delta: 'Pas de données', positive: false, icon: 'clock',            color: 'amber',  available: false },
    { key: 'missingDocs',       label: 'Documents manquants', value: '—', delta: 'Pas de données', positive: false, icon: 'triangle-alert',   color: 'red',    available: false },
    { key: 'expired',           label: 'Expiré',              value: '—', delta: 'Pas de données', positive: false, icon: 'timer',            color: 'red',    available: false },
    { key: 'activeUsers',       label: 'Utilisateurs actifs', value: '0', delta: '',           positive: true,  icon: 'user-check',       color: 'indigo', available: true }
  ];

  recentDocuments: RecentDocument[] = [];

  activityFeed: ActivityItem[] = [];

  monthlyData: MonthlyData[] = [
    { month: 'Jan', documents: 0 },
    { month: 'Fév', documents: 0 },
    { month: 'Mar', documents: 0 },
    { month: 'Avr', documents: 0 },
    { month: 'Mai', documents: 0 },
    { month: 'Jun', documents: 0 },
    { month: 'Jul', documents: 0 }
  ];

  ngOnInit(): void {
    this.loadStats();
  }

  private loadStats(): void {
    this.loadingStats = true;
    this.statsErrorMessage = '';
    this.dashboardService.getStats().subscribe({
      next: (data) => {
        const total = this.stats.find(s => s.key === 'totalEmployees');
        if (total) total.value = String(data.totalEmployees);

        const active = this.stats.find(s => s.key === 'activeUsers');
        if (active) active.value = String(data.activeEmployees);

        this.loadingStats = false;
      },
      error: (err) => {
        this.statsErrorMessage = 'Impossible de charger les statistiques du tableau de bord.';
        this.loadingStats = false;
        console.error('Dashboard stats error:', err);
      }
    });
  }

  goTo(route: string): void {
    this.router.navigate([route]);
  }

  getBarHeight(value: number, max: number = 420): number {
    return (value / max) * 100;
  }
}
