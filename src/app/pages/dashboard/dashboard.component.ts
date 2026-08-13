import { Component, OnInit, inject } from '@angular/core';
import { CommonModule } from '@angular/common';
import { Router } from '@angular/router';
import {
  LucideDynamicIcon,
  LucideUpload,
  LucideSparkles
} from '@lucide/angular';
import { AuthService } from '../../core/services/auth.service';
import {
  DashboardService,
  RecentDocumentDto,
  ActivityItemDto,
  TypeDistributionDto
} from '../../core/services/dashboard.service';

type StatKey =
  | 'totalEmployees' | 'totalDocuments' | 'scannedToday' | 'ocrSuccess'
  | 'pendingValidation' | 'missingDocs' | 'expired' | 'activeUsers';

type Period = 'week' | 'month' | 'year';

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

interface TypeDistributionItem {
  label: string;
  value: number;
  color: string;
}

interface PeriodSeries {
  labels: string[];
  uploads: number[];
  ocr: number[];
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

  // ---- Per-section loading flags, drive the loading animations ----
  loadingRecentDocuments = true;
  loadingActivityFeed = true;
  loadingTypeDistribution = true;
  loadingMonthlyData = true;
  private seriesLoaded: Record<Period, boolean> = { week: false, month: false, year: false };

  get currentSeriesLoading(): boolean {
    return !this.seriesLoaded[this.activePeriod];
  }

  // ---- Stat cards: backed by real DashboardService.getStats() ----
  stats: StatCard[] = [
    { key: 'totalEmployees',    label: 'Employés total',        value: '0', delta: '',                positive: true,  icon: 'users',            color: 'blue',   available: true },
    { key: 'totalDocuments',    label: 'Documents total',       value: '0', delta: '',                positive: true,  icon: 'file-text',        color: 'purple', available: true },
    { key: 'scannedToday',      label: "Numérisé aujourd'hui",  value: '0', delta: '',                positive: true,  icon: 'scan-line',        color: 'green',  available: true },
    { key: 'ocrSuccess',        label: 'Succès OCR',            value: '0', delta: '',                positive: true,  icon: 'circle-check-big', color: 'green',  available: true },
    { key: 'pendingValidation', label: 'En attente',            value: '0', delta: '',                positive: false, icon: 'clock',            color: 'amber',  available: true },
    { key: 'missingDocs',       label: 'Documents manquants',   value: '0', delta: '',                positive: false, icon: 'triangle-alert',   color: 'red',    available: true },
    { key: 'expired',           label: 'Expiré',                value: '0', delta: '',                positive: false, icon: 'timer',            color: 'red',    available: true },
    { key: 'activeUsers',       label: 'Utilisateurs actifs',   value: '0', delta: '',                positive: true,  icon: 'user-check',       color: 'indigo', available: true }
  ];

  recentDocuments: RecentDocument[] = [];
  activityFeed: ActivityItem[] = [];
  typeDistribution: TypeDistributionItem[] = [];

  activePeriod: Period = 'week';

  periodData: Record<Period, PeriodSeries> = {
    week: {
      labels: ['Lun', 'Mar', 'Mer', 'Jeu', 'Ven', 'Sam', 'Dim'],
      uploads: [0, 0, 0, 0, 0, 0, 0],
      ocr: [0, 0, 0, 0, 0, 0, 0]
    },
    month: {
      labels: ['Jan', 'Fév', 'Mar', 'Avr', 'Mai', 'Jun', 'Jul', 'Aoû', 'Sep', 'Oct', 'Nov', 'Déc'],
      uploads: new Array(12).fill(0),
      ocr: new Array(12).fill(0)
    },
    year: {
      labels: this.buildYearLabels(),
      uploads: new Array(5).fill(0),
      ocr: new Array(5).fill(0)
    }
  };

  monthlyData: MonthlyData[] = this.periodData.month.labels.map((month) => ({ month, documents: 0 }));

  private buildYearLabels(): string[] {
    const current = new Date().getFullYear();
    return [4, 3, 2, 1, 0].map((offset) => String(current - offset));
  }

  ngOnInit(): void {
    this.loadStats();
    this.loadRecentDocuments();
    this.loadActivityFeed();
    this.loadTypeDistribution();
    this.loadSeries('week');
    this.loadSeries('month');
    this.loadSeries('year');
    this.loadMonthlyDocuments();
  }

  private loadStats(): void {
    this.loadingStats = true;
    this.statsErrorMessage = '';
    this.dashboardService.getStats().subscribe({
      next: (data) => {
        const mapping: Partial<Record<StatKey, number>> = {
          totalEmployees: data.totalEmployees,
          totalDocuments: data.totalDocuments,
          scannedToday: data.scannedToday,
          ocrSuccess: data.ocrSuccess,
          pendingValidation: data.pendingValidation,
          missingDocs: data.missingDocs,
          expired: data.expired,
          activeUsers: data.activeEmployees
        };

        this.stats.forEach((stat) => {
          const value = mapping[stat.key];
          if (typeof value === 'number') {
            stat.value = String(value);
            stat.available = true;
            stat.delta = value > 0 ? '+ ' + value : '0';
            stat.positive = stat.key !== 'pendingValidation' && stat.key !== 'missingDocs' && stat.key !== 'expired';
          }
        });

        this.loadingStats = false;
      },
      error: (err) => {
        this.statsErrorMessage = 'Impossible de charger les statistiques du tableau de bord.';
        this.loadingStats = false;
        console.error('Dashboard stats error:', err);
      }
    });
  }

  private loadRecentDocuments(): void {
    this.loadingRecentDocuments = true;
    this.dashboardService.getRecentDocuments().subscribe({
      next: (docs: RecentDocumentDto[]) => {
        this.recentDocuments = docs;
        this.loadingRecentDocuments = false;
      },
      error: (err) => {
        console.error('Recent documents error:', err);
        this.loadingRecentDocuments = false;
      }
    });
  }

  private loadActivityFeed(): void {
    this.loadingActivityFeed = true;
    this.dashboardService.getActivityFeed().subscribe({
      next: (items: ActivityItemDto[]) => {
        this.activityFeed = items;
        this.loadingActivityFeed = false;
      },
      error: (err) => {
        console.error('Activity feed error:', err);
        this.loadingActivityFeed = false;
      }
    });
  }

  private loadTypeDistribution(): void {
    this.loadingTypeDistribution = true;
    this.dashboardService.getTypeDistribution().subscribe({
      next: (items: TypeDistributionDto[]) => {
        this.typeDistribution = items;
        this.loadingTypeDistribution = false;
      },
      error: (err) => {
        console.error('Type distribution error:', err);
        this.loadingTypeDistribution = false;
      }
    });
  }

  private loadSeries(period: Period): void {
    this.dashboardService.getUploadsOcrSeries(period).subscribe({
      next: (series) => {
        this.periodData[period].uploads = series.uploads;
        this.periodData[period].ocr = series.ocr;
        this.seriesLoaded[period] = true;
      },
      error: (err) => {
        console.error(`Series (${period}) error:`, err);
        this.seriesLoaded[period] = true;
      }
    });
  }

  private loadMonthlyDocuments(): void {
    this.loadingMonthlyData = true;
    this.dashboardService.getMonthlyDocuments().subscribe({
      next: (data) => {
        this.monthlyData = this.periodData.month.labels.map((month, i) => ({
          month,
          documents: data.documents[i] ?? 0
        }));
        this.loadingMonthlyData = false;
      },
      error: (err) => {
        console.error('Monthly documents error:', err);
        this.loadingMonthlyData = false;
      }
    });
  }

  goTo(route: string): void {
    this.router.navigate([route]);
  }

  setPeriod(period: Period): void {
    this.activePeriod = period;
  }

  get currentSeries(): PeriodSeries {
    return this.periodData[this.activePeriod];
  }

  // ---- Chart helpers (unchanged) ----

  getBarHeight(value: number, max: number = 450): number {
    return max ? (value / max) * 100 : 0;
  }

  getMonthlyValues(): number[] {
    return this.monthlyData.map((d) => d.documents);
  }

  getTypeDistributionTotal(): number {
    return this.typeDistribution.reduce((sum, item) => sum + item.value, 0);
  }

  getTypeShare(value: number): string {
    const total = this.getTypeDistributionTotal();
    return total ? `${Math.round((value / total) * 100)}%` : '0%';
  }

  getDonutGradient(items: TypeDistributionItem[]): string {
    const total = items.reduce((sum, item) => sum + item.value, 0);
    if (!total) {
      return '#e5e7eb';
    }
    let cumulative = 0;
    const stops = items.map((item) => {
      const start = (cumulative / total) * 100;
      cumulative += item.value;
      const end = (cumulative / total) * 100;
      return `${item.color} ${start}% ${end}%`;
    });
    return `conic-gradient(${stops.join(', ')})`;
  }

  getLinePoints(values: number[], width: number = 700, height: number = 200): string {
    if (!values.length) {
      return '';
    }
    const max = Math.max(...values, 1);
    const step = values.length > 1 ? width / (values.length - 1) : 0;
    return values
      .map((v, i) => `${(i * step).toFixed(1)},${(height - (v / max) * height).toFixed(1)}`)
      .join(' ');
  }

  getAreaPath(values: number[], width: number = 700, height: number = 200): string {
    if (!values.length) {
      return '';
    }
    const points = this.getLinePoints(values, width, height);
    return `M0,${height} L${points} L${width},${height} Z`;
  }
}
