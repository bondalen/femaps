import { computed, ref } from 'vue';
import { defineStore } from 'pinia';
import type { QVueGlobals } from 'quasar';

import {
  applyFemsqThemeToDocument,
  persistFemsqTheme,
  readStoredFemsqTheme,
  toggleFemsqThemeId,
  type FemsqThemeId
} from '@/theme/femsq-theme';

export const useThemeStore = defineStore('theme', () => {
  const themeId = ref<FemsqThemeId>(readStoredFemsqTheme());
  let quasar: QVueGlobals | null = null;

  const isDark = computed(() => themeId.value === 'kimbie-dark');

  function bindQuasar(instance: QVueGlobals): void {
    quasar = instance;
    quasar.dark.set(isDark.value);
  }

  function applyTheme(theme: FemsqThemeId): void {
    themeId.value = theme;
    persistFemsqTheme(theme);
    applyFemsqThemeToDocument(theme);
    quasar?.dark.set(theme === 'kimbie-dark');
  }

  function toggleTheme(): void {
    applyTheme(toggleFemsqThemeId(themeId.value));
  }

  return {
    themeId,
    isDark,
    bindQuasar,
    applyTheme,
    toggleTheme
  };
});
