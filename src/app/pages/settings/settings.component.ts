import { Component, signal } from '@angular/core';
import { CommonModule } from '@angular/common';
import {
  LucideUsers,
  LucideShield,
  LucideScanLine,
  LucideSparkles,
  LucideHardDrive,
  LucidePaintbrush,
  LucideLock,
  LucideDatabaseBackup
} from '@lucide/angular';

interface SettingsUser {
  name: string;
  role: string;
}

type SettingsTab =
  | 'users'
  | 'roles'
  | 'ocr'
  | 'ai'
  | 'storage'
  | 'appearance'
  | 'security'
  | 'backup';

@Component({
  selector: 'app-settings',
  standalone: true,
  imports: [
    CommonModule,
    LucideUsers,
    LucideShield,
    LucideScanLine,
    LucideSparkles,
    LucideHardDrive,
    LucidePaintbrush,
    LucideLock,
    LucideDatabaseBackup
  ],
  templateUrl: './settings.component.html',
  styleUrl: './settings.component.css'
})
export class SettingsComponent {
  activeTab = signal<SettingsTab>('users');

  users: SettingsUser[] = [
    { name: 'Amine Dridi', role: 'Admin' },
    { name: 'Karim Gharbi', role: 'HR Manager' },
    { name: 'Sara Trabelsi', role: 'Reviewer' },
    { name: 'Nour Kilani', role: 'Viewer' }
  ];

  setTab(tab: SettingsTab): void {
    this.activeTab.set(tab);
  }

  onEditUser(user: SettingsUser): void {
    // hook up to your edit-user modal / route
    console.log('Edit user', user);
  }
}
