import { ApplicationConfig } from '@angular/core';
import { provideRouter } from '@angular/router';
import { provideHttpClient, withInterceptors } from '@angular/common/http'; // CHANGED: added withInterceptors
import { provideAnimations } from '@angular/platform-browser/animations';
import { routes } from './app.routes';
import { authInterceptor } from './core/interceptors/auth.interceptor'; // ADDED
import {
  provideLucideIcons,
  LucideLayoutDashboard, LucideBarChart2, LucideUsers,
  LucideFolderOpen, LucideGraduationCap, LucideFileText, LucideUpload, LucideScanLine,
  LucideSearch, LucideMessageSquare, LucideBell, LucideScrollText, LucideSettings,
  LucideCircleHelp, LucideCircleCheckBig, LucideClock, LucideTriangleAlert, LucideTimer,
  LucideUserCheck, LucideUserCog, LucideSparkles, LucideExternalLink, LucideZap
} from '@lucide/angular';

export const appConfig: ApplicationConfig = {
  providers: [
    provideRouter(routes),
    provideHttpClient(withInterceptors([authInterceptor])), // CHANGED: was provideHttpClient()
    provideAnimations(),
    provideLucideIcons(
      LucideLayoutDashboard, LucideBarChart2, LucideUsers,
      LucideFolderOpen, LucideGraduationCap, LucideFileText, LucideUpload, LucideScanLine,
      LucideSearch, LucideMessageSquare, LucideBell, LucideScrollText, LucideSettings,
      LucideCircleHelp, LucideCircleCheckBig, LucideClock, LucideTriangleAlert, LucideTimer,
      LucideUserCheck, LucideUserCog, LucideSparkles, LucideExternalLink, LucideZap
    )
  ]
};
