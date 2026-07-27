import { Injectable, signal } from '@angular/core';

@Injectable({ providedIn: 'root' })
export class PageTitleService {
  title = signal('Tableau de bord');
  subtitle = signal<string | undefined>(undefined);

  set(title: string, subtitle?: string): void {
    this.title.set(title);
    this.subtitle.set(subtitle);
  }
}
