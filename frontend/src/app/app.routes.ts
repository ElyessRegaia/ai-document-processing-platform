import { Routes } from '@angular/router';

import { LoginComponent } from './pages/login/login.component';
import { MainLayoutComponent } from './layout/main-layout/main-layout.component';

import { DashboardComponent } from './pages/dashboard/dashboard.component';
import { RolesComponent } from './pages/roles/roles.component';
import { DocumentsComponent } from './pages/documents/documents.component';
import { TypesDocumentComponent } from './pages/types-document/types-document.component';
import { ReportsComponent } from './pages/reports/reports.component';
import { EmployeesComponent } from './pages/employees/employees.component';
import { EmployeeFilesComponent } from './pages/employee-files/employee-files.component';
import { UploadComponent } from './pages/upload/upload.component';
import { OcrComponent } from './pages/ocr/ocr.component';
import { AiSearchComponent } from './pages/ai-search/ai-search.component';
import { ChatComponent } from './pages/chat/chat.component';
import { NotificationsComponent } from './pages/notifications/notifications.component';
import { AuditLogsComponent } from './pages/audit-logs/audit-logs.component';
import { HelpComponent } from './pages/help/help.component';

import { authGuard } from './core/guards/auth.guard';
import { roleGuard } from './core/guards/role.guard';


export const routes: Routes = [

  // =====================================================
  // LOGIN
  // =====================================================

  {
    path: 'login',
    component: LoginComponent
  },


  // =====================================================
  // ROOT URL
  // http://localhost:4200/
  //
  // Always redirect to LOGIN first.
  // =====================================================

  {
    path: '',
    redirectTo: 'login',
    pathMatch: 'full'
  },


  // =====================================================
  // PROTECTED APPLICATION
  // =====================================================

  {
    path: '',
    component: MainLayoutComponent,
    canActivate: [authGuard],

    children: [

      // =================================================
      // DASHBOARD
      // =================================================

      {
        path: 'dashboard',
        component: DashboardComponent,
        data: {
          title: 'Tableau de bord',
          subtitle: 'Aperçu de votre activité RH',
          roles: [
            'SUPER_ADMIN',
            'RH',
            'DIRECTION',
            'MANAGER'
          ]
        }
      },


      // =================================================
      // REPORTS
      // =================================================

      {
        path: 'reports',
        component: ReportsComponent,
        canActivate: [roleGuard],
        data: {
          title: 'Rapports',
          subtitle: 'Analyses et rapports générés',
          roles: [
            'SUPER_ADMIN',
            'RH',
            'DIRECTION'
          ]
        }
      },


      // =================================================
      // EMPLOYEES
      // =================================================

      {
        path: 'employees',
        component: EmployeesComponent,
        canActivate: [roleGuard],
        data: {
          title: 'Employés',
          subtitle: 'Gérez les profils et dossiers des employés',
          roles: [
            'SUPER_ADMIN',
            'RH'
          ]
        }
      },


      // =================================================
      // EMPLOYEE FILES
      // =================================================

      {
        path: 'employee-files',
        component: EmployeeFilesComponent,
        canActivate: [roleGuard],
        data: {
          title: 'Dossiers employés',
          subtitle: 'Parcourez les fichiers organisés par employé',
          roles: [
            'SUPER_ADMIN',
            'RH',
            'DIRECTION',
            'MANAGER'
          ]
        }
      },



      // =================================================
      // ROLES
      // =================================================

      {
        path: 'roles',
        component: RolesComponent,
        canActivate: [roleGuard],
        data: {
          title: 'Rôles',
          subtitle: 'Gérez les rôles et permissions',
          roles: [
            'SUPER_ADMIN'
          ]
        }
      },


      // =================================================
      // DOCUMENTS
      // =================================================

      {
        path: 'documents',
        component: DocumentsComponent,
        canActivate: [roleGuard],
        data: {
          title: 'Documents',
          subtitle: 'Parcourez, filtrez et gérez tous les documents RH',
          roles: [
            'SUPER_ADMIN',
            'RH',
            'DIRECTION',
            'MANAGER'
          ]
        }
      },


      // =================================================
      // DOCUMENT TYPES
      // =================================================

      {
        path: 'types-document',
        component: TypesDocumentComponent,
        canActivate: [roleGuard],
        data: {
          title: 'Types de documents',
          subtitle: 'Gérez les définitions des types de documents',
          roles: [
            'SUPER_ADMIN',
            'RH'
          ]
        }
      },


      // =================================================
      // UPLOAD
      // =================================================

      {
        path: 'upload',
        component: UploadComponent,
        canActivate: [roleGuard],
        data: {
          title: 'Importer des documents',
          subtitle: 'Ajoutez de nouveaux documents au système',
          roles: [
            'SUPER_ADMIN',
            'RH'
          ]
        }
      },


      // =================================================
      // OCR
      // =================================================

      {
        path: 'ocr',
        component: OcrComponent,
        canActivate: [roleGuard],
        data: {
          title: 'Traitement OCR',
          subtitle: 'Vérifiez et validez les résultats d’extraction OCR',
          roles: [
            'SUPER_ADMIN',
            'RH'
          ]
        }
      },


      // =================================================
      // AI SEARCH
      // =================================================

      {
        path: 'ai-search',
        component: AiSearchComponent,
        data: {
          title: 'Recherche IA',
          subtitle: 'Recherchez des documents en langage naturel',
          roles: [
            'SUPER_ADMIN',
            'RH',
            'DIRECTION',
            'MANAGER'
          ]
        }
      },


      // =================================================
      // CHAT
      // =================================================

      {
        path: 'chat',
        component: ChatComponent,
        data: {
          title: 'Assistant de chat',
          subtitle: 'Interrogez l’assistant sur vos données RH',
          roles: [
            'SUPER_ADMIN',
            'RH',
            'DIRECTION',
            'MANAGER'
          ]
        }
      },


      // =================================================
      // NOTIFICATIONS
      // =================================================

      {
        path: 'notifications',
        component: NotificationsComponent,
        data: {
          title: 'Notifications',
          subtitle: 'Alertes et messages système récents',
          roles: [
            'SUPER_ADMIN',
            'RH',
            'DIRECTION',
            'MANAGER'
          ]
        }
      },


      // =================================================
      // AUDIT LOGS
      // =================================================

      {
        path: 'audit-logs',
        component: AuditLogsComponent,
        canActivate: [roleGuard],
        data: {
          title: 'Journaux d’audit',
          subtitle: 'Suivez l’historique des accès et modifications',
          roles: [
            'SUPER_ADMIN',
            'RH'
          ]
        }
      },

      // =================================================
      // HELP
      // =================================================

      {
        path: 'help',
        component: HelpComponent,
        data: {
          title: 'Aide',
          subtitle: 'Documentation et support',
          roles: [
            'SUPER_ADMIN',
            'RH',
            'DIRECTION',
            'MANAGER'
          ]
        }
      },


      // =================================================
      // DEFAULT PAGE INSIDE MAIN LAYOUT
      //
      // If authenticated user goes to:
      // http://localhost:4200/
      //
      // The root redirect above should send them to /login.
      // This route is a fallback inside MainLayout.
      // =================================================

      {
        path: '',
        redirectTo: 'dashboard',
        pathMatch: 'full'
      }

    ]
  },


  // =====================================================
  // UNKNOWN URL
  // =====================================================

  {
    path: '**',
    redirectTo: 'login'
  }

];
