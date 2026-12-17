<template>
  <q-layout view="hHh LpR fFf" class="page-fill">
    <q-header elevated class="bg-primary text-white">
      <q-toolbar>
        <q-toolbar-title shrink class="text-weight-bold">femaps</q-toolbar-title>
        <q-tabs align="left" dense stretch active-color="white" indicator-color="white">
          <q-route-tab to="/" label="Карта" />
          <q-route-tab to="/org" label="Организации" />
          <q-route-tab to="/composition" label="Composition" />
        </q-tabs>
        <q-space />
        <q-badge outline color="white">v0</q-badge>
      </q-toolbar>
    </q-header>

    <q-page-container class="page-fill">
      <router-view />
    </q-page-container>
  </q-layout>
</template>

<script setup lang="ts"></script>
