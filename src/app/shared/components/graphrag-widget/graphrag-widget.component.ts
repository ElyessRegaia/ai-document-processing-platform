import { CommonModule } from '@angular/common';
import { Component, OnDestroy, OnInit } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { NavigationEnd, Router, RouterLink } from '@angular/router';
import {
  LucideBot,
  LucideExternalLink,
  LucideMessageCircle,
  LucideRotateCcw,
  LucideSend,
  LucideSparkles,
  LucideX
} from '@lucide/angular';
import { filter, Subscription } from 'rxjs';
import { GraphRagMessage } from '../../../core/models/graphrag.model';
import { GraphRagService } from '../../../core/services/graphrag.service';

@Component({
  selector: 'app-graphrag-widget',
  standalone: true,
  imports: [
    CommonModule,
    FormsModule,
    RouterLink,
    LucideBot,
    LucideExternalLink,
    LucideMessageCircle,
    LucideRotateCcw,
    LucideSend,
    LucideSparkles,
    LucideX
  ],
  templateUrl: './graphrag-widget.component.html',
  styleUrl: './graphrag-widget.component.css'
})
export class GraphRagWidgetComponent implements OnInit, OnDestroy {
  open = false;
  visible = true;
  loading = false;
  question = '';
  errorMessage = '';
  messages: GraphRagMessage[];

  private routeSubscription?: Subscription;

  constructor(
    private router: Router,
    private graphRagService: GraphRagService
  ) {
    this.messages = this.graphRagService.conversation;
  }

  ngOnInit(): void {
    this.updateVisibility(this.router.url);
    this.routeSubscription = this.router.events
      .pipe(filter((event): event is NavigationEnd => event instanceof NavigationEnd))
      .subscribe(event => this.updateVisibility(event.urlAfterRedirects));
  }

  ngOnDestroy(): void {
    this.routeSubscription?.unsubscribe();
  }

  toggle(): void {
    this.open = !this.open;
  }

  close(): void {
    this.open = false;
  }

  resetConversation(): void {
    if (this.loading) return;
    this.graphRagService.resetConversation();
    this.errorMessage = '';
    this.question = '';
  }

  useSuggestion(suggestion: string): void {
    if (this.loading) return;
    this.question = suggestion;
    this.send();
  }

  send(): void {
    const question = this.question.trim();
    if (question.length < 3 || this.loading) return;
    const history = this.messages.slice(-20).map(message => ({
      role: message.role,
      content: message.text
    }));
    this.messages.push({ role: 'user', text: question });
    this.question = '';
    this.loading = true;
    this.errorMessage = '';
    this.graphRagService.ask(question, history).subscribe({
      next: response => {
        this.messages.push({
          role: 'assistant',
          text: response.answer,
          response
        });
        this.loading = false;
      },
      error: error => {
        this.errorMessage = error?.error?.message
          ?? 'L’assistant est temporairement indisponible.';
        this.loading = false;
      }
    });
  }

  onKeydown(event: Event): void {
    const keyboardEvent = event as KeyboardEvent;
    if (!keyboardEvent.shiftKey) {
      keyboardEvent.preventDefault();
      this.send();
    }
  }

  private updateVisibility(url: string): void {
    this.visible = !url.startsWith('/chat');
    if (!this.visible) this.open = false;
  }
}
