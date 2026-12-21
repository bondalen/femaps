/**
 * Темы femaps: те же id и геометрия, что FEMSQ UI (Kimbie Dark / VS Light).
 * Ключ хранения свой, чтобы не пересекаться с femsq на одном origin.
 */

export type FemsqThemeId = 'kimbie-dark' | 'vs-light';

export const FEMSQ_THEME_STORAGE_KEY = 'femaps.theme';

export const DEFAULT_FEMSQ_THEME: FemsqThemeId = 'kimbie-dark';

export function isFemsqThemeId(value: string | null | undefined): value is FemsqThemeId {
  return value === 'kimbie-dark' || value === 'vs-light';
}

export function readStoredFemsqTheme(): FemsqThemeId {
  try {
    const stored = localStorage.getItem(FEMSQ_THEME_STORAGE_KEY);
    if (isFemsqThemeId(stored)) return stored;
  } catch {
    /* private mode */
  }
  return DEFAULT_FEMSQ_THEME;
}

export function persistFemsqTheme(theme: FemsqThemeId): void {
  try {
    localStorage.setItem(FEMSQ_THEME_STORAGE_KEY, theme);
  } catch {
    /* ignore */
  }
}

export function applyFemsqThemeToDocument(theme: FemsqThemeId): void {
  if (typeof document === 'undefined') return;
  document.documentElement.dataset.femsqTheme = theme;
}

export function toggleFemsqThemeId(theme: FemsqThemeId): FemsqThemeId {
  return theme === 'kimbie-dark' ? 'vs-light' : 'kimbie-dark';
}

export function themeToggleIcon(theme: FemsqThemeId): 'light_mode' | 'dark_mode' {
  return theme === 'kimbie-dark' ? 'light_mode' : 'dark_mode';
}
