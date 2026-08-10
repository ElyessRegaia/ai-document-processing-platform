import { Component, inject } from '@angular/core';
import { CommonModule } from '@angular/common';
import { RouterOutlet, Router, NavigationEnd, ActivatedRoute } from '@angular/router';
import { filter, map, switchMap } from 'rxjs/operators';
import { PageTitleService } from '../../core/services/page-title.service';
import { TopbarComponent } from '../../shared/components/topbar/topbar.component';
import { SidebarComponent } from '../../shared/components/sidebar/sidebar.component';
import { GraphRagWidgetComponent } from '../../shared/components/graphrag-widget/graphrag-widget.component';

@Component({
  selector: 'app-main-layout',
  standalone: true,
  imports: [
    CommonModule,
    RouterOutlet,
    TopbarComponent,
    SidebarComponent,
    GraphRagWidgetComponent
  ],
  templateUrl: './main-layout.component.html',
  styleUrl: './main-layout.component.css'
})
export class MainLayoutComponent {
  private router = inject(Router);
  private route = inject(ActivatedRoute);
  private pageTitleService = inject(PageTitleService);

  constructor() {
    this.router.events
      .pipe(
        filter((event): event is NavigationEnd => event instanceof NavigationEnd),
        map(() => {
          let active = this.route;
          while (active.firstChild) {
            active = active.firstChild;
          }
          return active;
        }),
        switchMap(active => active.data)
      )
      .subscribe(data => {
        this.pageTitleService.set(
          data['title'] ?? 'Tableau de bord',
          data['subtitle']
        );
      });
  }
}
