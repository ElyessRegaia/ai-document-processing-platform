import { Component, OnInit } from '@angular/core';
import { CommonModule } from '@angular/common';
import { RouterLink, RouterLinkActive } from '@angular/router';
import { LucideDynamicIcon, LucideMenu, LucideX, LucideSparkles, LucideLogOut } from '@lucide/angular';
import { PermissionService } from '../../../core/services/permission.service';
import { AuthService } from '../../../core/services/auth.service';
import { NiveauAcces } from '../../../core/models/user.model';

interface NavItem {
  label: string;
  icon: string;
  route: string;
  permissionCode?: string;
  minNiveau?: NiveauAcces;
}

interface NavSection {
  label: string;
  items: NavItem[];
}

@Component({
  selector: 'app-sidebar',
  standalone: true,
  imports: [
    CommonModule,
    RouterLink,
    RouterLinkActive,
    LucideDynamicIcon,
    LucideMenu,
    LucideX,
    LucideSparkles,
    LucideLogOut
  ],
  templateUrl: './sidebar.component.html',
  styleUrl: './sidebar.component.css'
})
export class SidebarComponent implements OnInit {
  open = false;

  private allSections: NavSection[] = [
    {
      label: 'Vue d’ensemble',
      items: [
        { label: 'Tableau de bord', icon: 'layout-dashboard', route: '/dashboard', permissionCode: 'VOIR_DASHBOARD' },
      ]
    },
    {
      label: 'Gestion RH',
      items: [
        { label: 'Utilisateurs', icon: 'user-cog', route: '/users', permissionCode: 'GESTION_UTILISATEURS' },
        { label: 'Employés', icon: 'users', route: '/employees', permissionCode: 'GESTION_EMPLOYES' },
        { label: 'Dossiers employés', icon: 'folder-open', route: '/employee-files', permissionCode: 'GESTION_DOSSIERS' },
      ]
    },
    {
      label: 'Documents',
      items: [
        { label: 'Documents', icon: 'file-text', route: '/documents', permissionCode: 'VOIR_DOCUMENTS' },
        { label: 'Importer des documents', icon: 'upload', route: '/upload', permissionCode: 'UPLOAD_DOCUMENTS' },
        { label: 'Traitement OCR', icon: 'scan-line', route: '/ocr', permissionCode: 'MODIFIER_DOCUMENTS' }
      ]
    },
    {
      label: 'Assistant IA',
      items: [
        { label: 'Recherche IA', icon: 'search', route: '/ai-search', permissionCode: 'ASSISTANT_IA' },
        { label: 'Assistant GraphRAG', icon: 'message-square', route: '/chat', permissionCode: 'ASSISTANT_IA' }
      ]
    },
    {
      label: 'Système',
      items: [
        { label: 'Notifications', icon: 'bell', route: '/notifications' },
        { label: 'Journaux d’audit', icon: 'scroll-text', route: '/audit-logs', permissionCode: 'JOURNAL_AUDIT' },
        { label: 'Aide et support', icon: 'circle-help', route: '/help' }
      ]
    }
  ];

  navSections: NavSection[] = [];

  constructor(
    private auth: AuthService,
    private permissionService: PermissionService
  ) {}

  ngOnInit(): void {
    // Refresh from the backend on every layout initialization. This prevents
    // a stale localStorage permission list from hiding a newly deployed menu
    // item (for example GESTION_EMPLOYES after a database migration).
    this.permissionService.loadMyPermissions().subscribe({
      next: () => this.buildNav(),
      error: () => this.buildNav()
    });
  }

  private buildNav(): void {
    this.navSections = this.allSections
      .map(section => ({
        label: section.label,
        items: section.items.filter(item =>
          !item.permissionCode || this.permissionService.has(item.permissionCode, item.minNiveau ?? 'LECTURE')
        )
      }))
      .filter(section => section.items.length > 0);
  }

  openMenu(): void {
    this.open = true;
  }

  closeMenu(): void {
    this.open = false;
  }

  logout(): void {
    this.closeMenu();
    this.auth.logout();
  }
}
