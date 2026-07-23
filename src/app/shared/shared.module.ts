import { NgModule } from '@angular/core';
import { CommonModule } from '@angular/common';
import { SidebarComponent } from './components/sidebar/sidebar.component';
import { TopbarComponent } from './components/topbar/topbar.component';

// Sidebar and Topbar are standalone components; this module simply
// re-exports them so any module-based (non-standalone) part of the app
// can import SharedModule and use <app-sidebar> / <app-topbar> directly.
@NgModule({
  imports: [CommonModule, SidebarComponent, TopbarComponent],
  exports: [SidebarComponent, TopbarComponent]
})
export class SharedModule {}
