<template>
  <q-page class="q-pa-md">
    <div class="text-h6 q-mb-md">Организации</div>
    <q-banner v-if="error" class="bg-negative text-white q-mb-md">{{ error }}</q-banner>
    <q-inner-loading :showing="loading" />
    <FemsqTable
      v-if="!loading && !error"
      title="org"
      :rows="rows"
      :columns="columns"
    />
  </q-page>
</template>

<script setup lang="ts">
import { onMounted, ref } from 'vue';
import { FemsqTable, type FemsqTableColumn } from 'fequlib';

import { fetchOrgs, type OrgRow } from '@/api/org';

const rows = ref<OrgRow[]>([]);
const loading = ref(true);
const error = ref('');

const columns: FemsqTableColumn<OrgRow>[] = [
  { name: 'id', label: 'id', field: 'id', align: 'right' },
  { name: 'code', label: 'code', field: 'code' },
  { name: 'kind', label: 'kind', field: 'kind' },
  { name: 'frm_date', label: 'frm', field: 'frm_date' },
  { name: 'trm_date', label: 'trm', field: 'trm_date' },
  { name: 'note', label: 'note', field: 'note' }
];

onMounted(async () => {
  try {
    rows.value = await fetchOrgs(100);
  } catch (e) {
    error.value = e instanceof Error ? e.message : String(e);
  } finally {
    loading.value = false;
  }
});
</script>
