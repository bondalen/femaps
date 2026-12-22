<template>
  <q-page class="org-real-page page-fill">
    <div v-if="phoneLayout" class="page-fill">
      <OrgSearchPane
        v-show="!phoneCardOpen"
        v-model:pagination="pagination"
        v-model:filters-visible="searchFiltersVisible"
        v-model:filter="searchFilter"
        v-model:column-filters="searchColumnFilters"
        :search-error="searchError"
        :search-loading="searchLoading"
        :search-rows="searchRows"
        :search-columns="searchColumns"
        @request="onSearchRequest"
        @row-click="onSearchRowClick"
      />
      <OrgCardPane
        v-show="phoneCardOpen"
        show-back
        :selected-org-id="selectedOrgId"
        :selected-code="selectedCode"
        :names-error="namesError"
        :names-loading="namesLoading"
        :name-nodes="nameNodes"
        :name-columns="nameColumns"
        :expanded-keys="expandedKeys"
        :card-split="cardSplit"
        @back="phoneCardOpen = false"
        @update:card-split="cardSplit = $event"
        @update:expanded-keys="expandedKeys = $event"
        @open-org="openOrg"
      />
    </div>

    <q-splitter
      v-else
      v-model="split"
      class="page-fill"
      :limits="[22, 55]"
      :separator-aria-label="t('orgSplitSearch')"
    >
      <template #before>
        <OrgSearchPane
          v-model:pagination="pagination"
          v-model:filters-visible="searchFiltersVisible"
          v-model:filter="searchFilter"
          v-model:column-filters="searchColumnFilters"
          :search-error="searchError"
          :search-loading="searchLoading"
          :search-rows="searchRows"
          :search-columns="searchColumns"
          @request="onSearchRequest"
          @row-click="onSearchRowClick"
        />
      </template>
      <template #after>
        <OrgCardPane
          :show-back="false"
          :selected-org-id="selectedOrgId"
          :selected-code="selectedCode"
          :names-error="namesError"
          :names-loading="namesLoading"
          :name-nodes="nameNodes"
          :name-columns="nameColumns"
          :expanded-keys="expandedKeys"
          :card-split="cardSplit"
          @update:card-split="cardSplit = $event"
          @update:expanded-keys="expandedKeys = $event"
          @open-org="openOrg"
        />
      </template>
    </q-splitter>
  </q-page>
</template>

<script setup lang="ts">
import { computed, ref, watch } from 'vue';
import { type FemsqTableColumn, type FemsqTableRequest, type FemsqTreeKey, type FemsqTreeListColumn } from 'fequlib';

import OrgCardPane from '@/components/OrgCardPane.vue';
import OrgSearchPane from '@/components/OrgSearchPane.vue';
import { usePhoneLayout } from '@/composables/usePhoneLayout';
import {
  buildOrgNameTree,
  fetchOrgNameMatrix,
  fetchOrgNameSearch,
  type OrgNameSearchRow,
  type OrgNameTreeNode
} from '@/api/org';
import { useUiLang } from '@/i18n/uiLang';

const { t } = useUiLang();
const phoneLayout = usePhoneLayout();
const phoneCardOpen = ref(false);

const split = ref(52);
const cardSplit = ref(phoneLayout.value ? 62 : 33);
const searchRows = ref<OrgNameSearchRow[]>([]);
const searchLoading = ref(false);
const searchError = ref('');
const searchFilter = ref('');
const searchFiltersVisible = ref(true);
const searchColumnFilters = ref<Record<string, string>>({});
let searchRequestSeq = 0;
const pagination = ref({
  page: 1,
  rowsPerPage: 25,
  rowsNumber: 0,
  sortBy: 'org_code',
  descending: false
});

const selectedOrgId = ref<number | null>(null);
const selectedCode = ref('');
const nameNodes = ref<OrgNameTreeNode[]>([]);
const namesLoading = ref(false);
const namesError = ref('');
const expandedKeys = ref<FemsqTreeKey[]>([]);

const searchColumns = computed<FemsqTableColumn<OrgNameSearchRow>[]>(() => [
  { name: 'name_text', label: t('orgColName'), field: 'name_text', align: 'left', sortable: true },
  { name: 'org_code', label: t('orgColCode'), field: 'org_code', align: 'left', sortable: true },
  {
    name: 'name_role',
    label: t('orgColRole'),
    field: 'name_role',
    align: 'left',
    sortable: true,
    format: (value: unknown) => roleLabel(String(value ?? ''))
  },
  { name: 'language_code', label: t('orgColLang'), field: 'language_code', align: 'left', sortable: true },
  { name: 'period_from', label: t('orgColFrom'), field: 'period_from', align: 'left', sortable: true },
  {
    name: 'period_to_inclusive',
    label: t('orgColTo'),
    field: 'period_to_inclusive',
    align: 'left',
    sortable: true
  },
  { name: 'name_form_code', label: t('orgColForm'), field: 'name_form_code', align: 'left', sortable: true }
]);

const nameColumns = computed<FemsqTreeListColumn<OrgNameTreeNode>[]>(() => [
  { name: 'label', label: t('orgColName'), field: 'label' },
  { name: 'language', label: t('orgColLang'), field: 'language' },
  {
    name: 'nameRole',
    label: t('orgColRole'),
    field: 'nameRole',
    format: (value: unknown) => (value ? roleLabel(String(value)) : '')
  },
  { name: 'nameForm', label: t('orgColForm'), field: 'nameForm' }
]);

function roleLabel(role: string): string {
  if (role === 'display') return t('orgRoleDisplay');
  if (role === 'short') return t('orgRoleShort');
  if (role === 'code') return t('orgRoleCode');
  return role;
}

async function onSearchRequest(req: FemsqTableRequest): Promise<void> {
  const seq = ++searchRequestSeq;
  searchLoading.value = true;
  searchError.value = '';
  try {
    const { rows, total } = await fetchOrgNameSearch(req);
    if (seq !== searchRequestSeq) return;
    searchRows.value = rows;
    pagination.value = {
      ...pagination.value,
      page: req.page,
      rowsPerPage: req.rowsPerPage,
      rowsNumber: total,
      sortBy: req.sortBy ?? 'org_code',
      descending: req.descending
    };
  } catch (e) {
    if (seq !== searchRequestSeq) return;
    searchError.value = e instanceof Error ? e.message : t('orgLoadError');
    searchRows.value = [];
  } finally {
    if (seq === searchRequestSeq) searchLoading.value = false;
  }
}

let namesRequestSeq = 0;

async function loadNames(orgId: number): Promise<void> {
  const seq = ++namesRequestSeq;
  namesLoading.value = true;
  namesError.value = '';
  try {
    const rows = await fetchOrgNameMatrix(orgId);
    if (seq !== namesRequestSeq) return;
    nameNodes.value = buildOrgNameTree(rows);
    expandedKeys.value = nameNodes.value.flatMap((period) => [
      period.key,
      ...(period.children ?? []).map((langNode) => langNode.key)
    ]);
  } catch (e) {
    if (seq !== namesRequestSeq) return;
    namesError.value = e instanceof Error ? e.message : t('orgLoadError');
    nameNodes.value = [];
  } finally {
    if (seq === namesRequestSeq) namesLoading.value = false;
  }
}

function openOrg(id: number, code: string): void {
  selectedOrgId.value = id;
  selectedCode.value = code;
  if (phoneLayout.value) phoneCardOpen.value = true;
  void loadNames(id);
}

function onSearchRowClick(_evt: Event, row: OrgNameSearchRow): void {
  openOrg(row.org_id, row.org_code);
}

watch(phoneLayout, (phone) => {
  if (!phone) {
    phoneCardOpen.value = false;
    if (cardSplit.value === 62) cardSplit.value = 33;
  } else {
    if (selectedOrgId.value) phoneCardOpen.value = true;
    if (cardSplit.value === 33) cardSplit.value = 62;
  }
});
</script>

<style scoped>
.org-real-page {
  min-width: 0;
  min-height: 0;
}
</style>
