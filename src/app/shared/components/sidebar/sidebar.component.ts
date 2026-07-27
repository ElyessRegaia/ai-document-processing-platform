import { Component, OnInit } from '@angular/core';
import { CommonModule } from '@angular/common';
import { RouterLink, RouterLinkActive } from '@angular/router';
import { LucideDynamicIcon, LucideMenu, LucideX, LucideSparkles, LucideLogOut } from '@lucide/angular';
import { AuthService } from '../../../core/services/auth.service';

interface NavItem {
  label: string;
  icon: string;
  route: string;
  roles: string[];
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
        { label: 'Tableau de bord', icon: 'layout-dashboard', route: '/dashboard', roles: ['SUPER_ADMIN', 'RH', 'DIRECTION', 'MANAGER'] },
        { label: 'Rapports', icon: 'bar-chart-2', route: '/reports', roles: ['SUPER_ADMIN', 'RH', 'DIRECTION'] }
      ]
    },
    {
      label: 'Gestion RH',
      items: [
        { label: 'Utilisateurs', icon: 'user-cog', route: '/users', roles: ['SUPER_ADMIN', 'RH'] },
        { label: 'Employés', icon: 'users', route: '/employees', roles: ['SUPER_ADMIN', 'RH'] },
        { label: 'Dossiers employés', icon: 'folder-open', route: '/employee-files', roles: ['SUPER_ADMIN', 'RH', 'DIRECTION', 'MANAGER'] },
        { label: 'Classes', icon: 'graduation-cap', route: '/classes', roles: ['SUPER_ADMIN', 'RH'] }
      ]
    },
    {
      label: 'Documents',
      items: [
        { label: 'Documents', icon: 'file-text', route: '/documents', roles: ['SUPER_ADMIN', 'RH', 'DIRECTION', 'MANAGER'] },
        { label: 'Importer des documents', icon: 'upload', route: '/upload', roles: ['SUPER_ADMIN', 'RH'] },
        { label: 'Traitement OCR', icon: 'scan-line', route: '/ocr', roles: ['SUPER_ADMIN', 'RH'] }
      ]
    },
    {
      label: 'Assistant IA',
      items: [
        { label: 'Recherche IA', icon: 'search', route: '/ai-search', roles: ['SUPER_ADMIN', 'RH', 'DIRECTION', 'MANAGER'] },
        { label: 'Assistant de chat', icon: 'message-square', route: '/chat', roles: ['SUPER_ADMIN', 'RH', 'DIRECTION', 'MANAGER'] }
      ]
    },
    {
      label: 'Système',
      items: [
        { label: 'Notifications', icon: 'bell', route: '/notifications', roles: ['SUPER_ADMIN', 'RH', 'DIRECTION', 'MANAGER'] },
        { label: 'Journaux d’audit', icon: 'scroll-text', route: '/audit-logs', roles: ['SUPER_ADMIN', 'RH'] },
        { label: 'Paramètres', icon: 'settings', route: '/settings', roles: ['SUPER_ADMIN', 'RH', 'DIRECTION', 'MANAGER'] },
        { label: 'Aide et support', icon: 'circle-help', route: '/help', roles: ['SUPER_ADMIN', 'RH', 'DIRECTION', 'MANAGER'] }
      ]
    }
  ];

  navSections: NavSection[] = [];

  constructor(private auth: AuthService) {}

  ngOnInit(): void {
    const role = this.auth.currentUser()?.role;

    this.navSections = this.allSections
      .map(section => ({
        label: section.label,
        items: section.items.filter(item => !role || item.roles.includes(role))
      }))
      .filter(section => section.items.length > 0); // drop empty sections entirely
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
