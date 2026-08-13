import { Routes } from '@angular/router';
import { LoginComponent } from './pages/login/login.component';
import { MainLayoutComponent } from './layout/main-layout/main-layout.component';
import { DashboardComponent } from './pages/dashboard/dashboard.component';
import { RolesComponent } from './pages/roles/roles.component';
import { DocumentsComponent } from './pages/documents/documents.component';
import { EmployeesComponent } from './pages/employees/employees.component';
import { PersonnelComponent } from './pages/personnel/personnel.component';
import { EmployeeFilesComponent } from './pages/employee-files/employee-files.component';
import { EmployeeFileDetailComponent } from './pages/employee-file-detail/employee-file-detail.component';
import { UploadComponent } from './pages/upload/upload.component';
import { OcrComponent } from './pages/ocr/ocr.component';
import { AiSearchComponent } from './pages/ai-search/ai-search.component';
import { ChatComponent } from './pages/chat/chat.component';
import { NotificationsComponent } from './pages/notifications/notifications.component';
import { AuditLogsComponent } from './pages/audit-logs/audit-logs.component';
import { HelpComponent } from './pages/help/help.component';
import { SearchComponent } from './pages/search/search.component';
import { authGuard } from './core/guards/auth.guard';
import { permissionGuard } from './core/guards/permission.guard';
import { ForgotPasswordComponent } from './pages/forgot-password/forgot-password.component';
import { ResetPasswordComponent } from './pages/reset-password/reset-password.component';

export const routes: Routes = [
  // App entry point — always land on the login page first.
  { path: '', pathMatch: 'full', redirectTo: 'login' },

  { path: 'login', component: LoginComponent },
  { path: 'forgot-password', component: ForgotPasswordComponent },
  { path: 'reset-password', component: ResetPasswordComponent },
  {
    path: '',
    component: MainLayoutComponent,
    canActivate: [authGuard],
    children: [
      {
        path: 'dashboard',
        component: DashboardComponent,
        canActivate: [permissionGuard],
        data: {
          title: 'Tableau de bord',
          subtitle: 'Aperçu de votre activité RH',
          permission: 'VOIR_DASHBOARD',
          minNiveau: 'LECTURE'
        }
      },
      {
        path: 'users',
        component: EmployeesComponent,
        canActivate: [permissionGuard],
        data: {
          title: 'Utilisateurs',
          subtitle: 'Gérez les comptes créés par l’administrateur',
          permission: 'GESTION_UTILISATEURS',
          minNiveau: 'LECTURE'
        }
      },
      {
        path: 'employees',
        component: PersonnelComponent,
        canActivate: [permissionGuard],
        data: {
          title: 'Employés',
          subtitle: 'Gérez le personnel de l’entreprise',
          // Dedicated code, separate from GESTION_DOSSIERS (employee
          // files/folders) and GESTION_UTILISATEURS (/users page).
          // Requires the V7 migration + EmployeController update.
          permission: 'GESTION_EMPLOYES',
          minNiveau: 'LECTURE'
        }
      },
      {
        path: 'employee-files',
        component: EmployeeFilesComponent,
        canActivate: [permissionGuard],
        data: {
          title: 'Dossiers employés',
          subtitle: 'Parcourez les fichiers organisés par employé',
          permission: 'GESTION_DOSSIERS',
          minNiveau: 'LECTURE'
        }
      },
      {
        path: 'employee-files/:id',
        component: EmployeeFileDetailComponent,
        canActivate: [permissionGuard],
        data: {
          title: 'Dossier employé',
          subtitle: 'Informations et documents du dossier administratif',
          permission: 'GESTION_DOSSIERS',
          minNiveau: 'LECTURE'
        }
      },
      {
        path: 'roles',
        component: RolesComponent,
        canActivate: [permissionGuard],
        data: {
          title: 'Rôles',
          subtitle: 'Gérez les rôles et permissions',
          permission: 'GESTION_ROLES',
          minNiveau: 'COMPLET'
        }
      },
      {
        path: 'documents',
        component: DocumentsComponent,
        canActivate: [permissionGuard],
        data: {
          title: 'Documents',
          subtitle: 'Parcourez, filtrez et gérez tous les documents RH',
          permission: 'VOIR_DOCUMENTS',
          minNiveau: 'LECTURE'
        }
      },

      {
        path: 'upload',
        component: UploadComponent,
        canActivate: [permissionGuard],
        data: {
          title: 'Importer des documents',
          subtitle: 'Ajoutez de nouveaux documents au système',
          permission: 'UPLOAD_DOCUMENTS',
          minNiveau: 'COMPLET'
        }
      },
      {
        path: 'ocr',
        component: OcrComponent,
        canActivate: [permissionGuard],
        data: {
          title: 'Traitement OCR',
          subtitle: 'Vérifiez et validez les résultats dextraction OCR',
          // GUESS — OCR review/correction mapped to MODIFIER_DOCUMENTS.
          // Could arguably be VALIDER_DOCUMENTS instead if this page is
          // purely a validation queue. VERIFY intent.
          permission: 'MODIFIER_DOCUMENTS',
          minNiveau: 'COMPLET'
        }
      },
      {
        path: 'ai-search',
        component: AiSearchComponent,
        canActivate: [permissionGuard],
        data: {
          title: 'Recherche IA',
          subtitle: 'Recherchez des documents en langage naturel',
          permission: 'ASSISTANT_IA',
          minNiveau: 'LECTURE'
        }
      },
      {
        path: 'search',
        component: SearchComponent,
        canActivate: [permissionGuard],
        data: {
          title: 'Recherche',
          subtitle: 'Recherche globale sur le site',
          permission: 'VOIR_DOCUMENTS',
          minNiveau: 'LECTURE'
        }
      },
      {
        path: 'chat',
        component: ChatComponent,
        canActivate: [permissionGuard],
        data: {
          title: 'Assistant GraphRAG',
          subtitle: 'Croisez le graphe RH et le contenu documentaire',
          permission: 'ASSISTANT_IA',
          minNiveau: 'LECTURE'
        }
      },
      {
        path: 'notifications',
        component: NotificationsComponent,
        data: {
          title: 'Notifications',
          subtitle: 'Alertes et messages système récents'
          // No permission gate — every authenticated user sees their own
          // notifications regardless of role/permissions.
        }
      },
      {
        path: 'audit-logs',
        component: AuditLogsComponent,
        canActivate: [permissionGuard],
        data: {
          title: 'Journaux d’audit',
          subtitle: 'Suivez l’historique des accès et modifications',
          permission: 'JOURNAL_AUDIT',
          minNiveau: 'LECTURE'
        }
      },
      {
        path: 'help',
        component: HelpComponent,
        data: {
          title: 'Aide',
          subtitle: 'Documentation et support'
          // No permission gate — static help content, open to all.
        }
      },
      { path: '', redirectTo: 'dashboard', pathMatch: 'full' }
    ]
  },
  { path: '**', redirectTo: 'login' }
];
