import { createApp } from 'vue';
import { Dark, Quasar, Notify } from 'quasar';
import { createPinia } from 'pinia';
import quasarRu from 'quasar/lang/ru';

import App from './App.vue';
import { router } from './router';
import { applyFemsqThemeToDocument, readStoredFemsqTheme } from '@/theme/femsq-theme';

import 'quasar/dist/quasar.css';
import '@quasar/extras/material-icons/material-icons.css';
import './styles/femsq-theme-tokens.css';
import './styles/femsq-app-shell.css';
import './styles/app.scss';

const initialTheme = readStoredFemsqTheme();
applyFemsqThemeToDocument(initialTheme);

const app = createApp(App);
app.use(createPinia());
app.use(router);
app.use(Quasar, {
  plugins: { Notify, Dark },
  lang: quasarRu,
  config: {
    dark: initialTheme === 'kimbie-dark'
  }
});
app.mount('#app');
