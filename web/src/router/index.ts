import { createRouter, createWebHistory } from 'vue-router';

import MapPage from '@/views/MapPage.vue';
import OrgListPage from '@/views/OrgListPage.vue';
import CompositionPage from '@/views/CompositionPage.vue';

export const router = createRouter({
  history: createWebHistory(),
  routes: [
    { path: '/', name: 'map', component: MapPage },
    { path: '/org', name: 'org', component: OrgListPage },
    { path: '/composition', name: 'composition', component: CompositionPage }
  ]
});
