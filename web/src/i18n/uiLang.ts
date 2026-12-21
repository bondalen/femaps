import { computed, ref, watch } from 'vue';
import { Quasar } from 'quasar';
import quasarRu from 'quasar/lang/ru';
import quasarEn from 'quasar/lang/en-US';

import { messages, type MessageKey, type UiLang, UI_LANGS } from './messages';

const STORAGE_KEY = 'femaps.uiLang';

function readStoredLang(): UiLang {
  try {
    const raw = localStorage.getItem(STORAGE_KEY);
    if (raw === 'ru' || raw === 'en') return raw;
  } catch {
    /* private mode */
  }
  return 'ru';
}

const lang = ref<UiLang>(readStoredLang());

function applyQuasarLang(next: UiLang): void {
  Quasar.lang.set(next === 'en' ? quasarEn : quasarRu);
}

applyQuasarLang(lang.value);

watch(lang, (next) => {
  applyQuasarLang(next);
  try {
    localStorage.setItem(STORAGE_KEY, next);
  } catch {
    /* ignore */
  }
});

export function useUiLang() {
  const t = (key: MessageKey): string => messages[lang.value][key];

  function setLang(next: string): void {
    if (next === 'ru' || next === 'en') lang.value = next;
  }

  return {
    lang,
    langs: UI_LANGS,
    t,
    setLang,
    isEn: computed(() => lang.value === 'en')
  };
}
