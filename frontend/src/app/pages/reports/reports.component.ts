import { Component } from '@angular/core';
import { CommonModule } from '@angular/common';
import {
  LucideFileText,
  LucideDownload,
  LucideChartLine,
  LucideChartPie,
  LucideChartColumn
} from '@lucide/angular';

@Component({
  selector: 'app-reports',
  standalone: true,
  imports: [CommonModule, LucideFileText, LucideDownload, LucideChartLine, LucideChartPie, LucideChartColumn],
  templateUrl: './reports.component.html',
  styleUrls: ['./reports.component.css']
})
export class ReportsComponent {
  exportPdf(): void {
    // TODO: Connecter au point d'accès d'export du backend une fois qu'il existe.
  }

  exportExcel(): void {
    // TODO: Connecter au point d'accès d'export du backend une fois qu'il existe.
  }
}
