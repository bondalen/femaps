<template>
  <div class="org-pane fill-pane q-pa-sm">
    <q-banner v-if="searchError" class="bg-negative text-white q-mb-sm">{{ searchError }}</q-banner>
    <FemsqTable
      class="fit"
      fill
      mode="server"
      row-key="search_key"
      :rows="searchRows"
      :columns="searchColumns"
      :title="t('orgSearchTitle')"
      :caption="t('orgSearchCaption')"
      :filter-label="t('filterLabel')"
      :column-filter-placeholder="t('columnFilterPlaceholder')"
      v-model:pagination="pagination"
      v-model:filters-visible="searchFiltersVisible"
      v-model:filter="searchFilter"
      v-model:column-filters="searchColumnFilters"
      @request="emit('request', $event)"
      @row-click="onRowClick"
    />
    <q-inner-loading :showing="searchLoading" />
  </div>
</template>

<script setup lang="ts">
import {
  FemsqTable,
  type FemsqTableColumn,
  type FemsqTableRequest
} from 'fequlib';

import type { OrgNameSearchRow } from '@/api/org';
import { useUiLang } from '@/i18n/uiLang';

defineProps<{
  searchError: string;
  searchLoading: boolean;
  searchRows: OrgNameSearchRow[];
  searchColumns: FemsqTableColumn<OrgNameSearchRow>[];
}>();

const emit = defineEmits<{
  request: [req: FemsqTableRequest];
  'row-click': [evt: Event, row: OrgNameSearchRow];
}>();

const pagination = defineModel<{
  page: number;
  rowsPerPage: number;
  rowsNumber: number;
  sortBy: string;
  descending: boolean;
}>('pagination', { required: true });
const searchFiltersVisible = defineModel<boolean>('filtersVisible', { required: true });
const searchFilter = defineModel<string>('filter', { required: true });
const searchColumnFilters = defineModel<Record<string, string>>('columnFilters', {
  required: true
});

const { t } = useUiLang();

function onRowClick(evt: Event, row: OrgNameSearchRow): void {
  emit('row-click', evt, row);
}
</script>

<style scoped>
.org-pane,
.fill-pane {
  position: relative;
  height: 100%;
  min-height: 0;
  overflow: hidden;
}
</style>
