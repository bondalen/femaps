<template>
  <q-layout view="hHh LpR fFf" class="page-fill">
    <q-header bordered class="femsq-app-header">
      <q-toolbar class="femsq-top-bar">
        <q-toolbar-title shrink class="text-weight-bold">{{ t('appTitle') }}</q-toolbar-title>
        <q-tabs
          v-if="!phoneLayout"
          align="left"
          dense
          stretch
          active-color="primary"
          indicator-color="primary"
        >
          <q-route-tab to="/" :label="t('navMap')" />
          <q-route-tab to="/org" :label="t('navOrg')" />
          <q-route-tab to="/composition" :label="t('navComposition')" />
        </q-tabs>
        <q-space />
        <q-btn-toggle
          :model-value="lang"
          dense
          unelevated
          toggle-color="primary"
          color="transparent"
          text-color="inherit"
          :options="[
            { label: 'RU', value: 'ru' },
            { label: 'EN', value: 'en' }
          ]"
          :aria-label="t('langLabel')"
          @update:model-value="setLang"
        />
        <q-btn
          flat
          dense
          round
          class="q-ml-sm"
          :icon="themeIcon"
          :aria-label="themeToggleLabel"
          :title="themeToggleLabel"
          data-test="theme-toggle"
          @click="themeStore.toggleTheme()"
        />
        <q-badge v-if="!phoneLayout" outline class="q-ml-sm">v0</q-badge>
      </q-toolbar>
      <q-tabs
        v-if="phoneLayout"
        class="femsq-phone-tabs"
        dense
        align="justify"
        active-color="primary"
        indicator-color="primary"
      >
        <q-route-tab to="/" :label="t('navMap')" />
        <q-route-tab to="/org" :label="t('navOrg')" />
        <q-route-tab to="/composition" :label="t('navComposition')" />
      </q-tabs>
    </q-header>

    <q-page-container class="page-fill">
      <router-view />
    </q-page-container>
  </q-layout>
</template>

<script setup lang="ts">
import { computed, onMounted } from 'vue';
import { useQuasar } from 'quasar';

import { usePhoneLayout } from '@/composables/usePhoneLayout';
import { useUiLang } from '@/i18n/uiLang';
import { useThemeStore } from '@/stores/theme';
import { themeToggleIcon } from '@/theme/femsq-theme';

const { lang, t, setLang } = useUiLang();
const themeStore = useThemeStore();
const phoneLayout = usePhoneLayout();
const $q = useQuasar();

const themeIcon = computed(() => themeToggleIcon(themeStore.themeId));
const themeToggleLabel = computed(() =>
  themeStore.isDark ? t('themeToLight') : t('themeToDark')
);

onMounted(() => {
  themeStore.bindQuasar($q);
});
</script>
