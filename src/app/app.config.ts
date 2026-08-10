import { ApplicationConfig } from '@angular/core';
import { provideRouter } from '@angular/router';
import { provideHttpClient, withInterceptors } from '@angular/common/http';
import { provideAnimations } from '@angular/platform-browser/animations';
import { routes } from './app.routes';
import { authInterceptor } from './core/interceptors/auth.interceptor';
import {
  provideLucideIcons,
  LucideUserPlus,
  LucideCircleCheck,
  LucideCircleMinus,
  LucideCircleX,
  LucideTrash2,
  LucideCircleAlert,
  LucideLayoutDashboard, LucideBarChart2, LucideUsers,
  LucideFolderOpen, LucideGraduationCap, LucideFileText, LucideUpload, LucideScanLine,
  LucideSearch, LucideMessageSquare, LucideBell, LucideScrollText, LucideSettings,
  LucideCircleHelp, LucideCircleCheckBig, LucideClock, LucideTriangleAlert, LucideTimer,
  LucideUserCheck, LucideUserCog, LucideSparkles, LucideExternalLink, LucideZap,
  LucideUserX
} from '@lucide/angular';

export const appConfig: ApplicationConfig = {
  providers: [
    provideRouter(routes),
    provideHttpClient(withInterceptors([authInterceptor])),
    provideAnimations(),
    provideLucideIcons(
      LucideLayoutDashboard, LucideBarChart2, LucideUsers,
      LucideFolderOpen, LucideGraduationCap, LucideFileText, LucideUpload, LucideScanLine,
      LucideSearch, LucideMessageSquare, LucideBell, LucideScrollText, LucideSettings,
      LucideCircleHelp, LucideCircleCheckBig, LucideClock, LucideTriangleAlert, LucideTimer,
      LucideUserCheck, LucideUserCog, LucideSparkles, LucideExternalLink, LucideZap,
      LucideFileText,
      LucideTriangleAlert,
      LucideBell, LucideUserPlus,
      LucideCircleCheck,
      LucideCircleMinus,
      LucideFileText,
      LucideCircleX,
      LucideTrash2,
      LucideTriangleAlert,
      LucideCircleAlert,
      LucideBell,
      LucideUserX
    )
  ]
};
