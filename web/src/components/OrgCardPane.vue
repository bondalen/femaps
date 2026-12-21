<template>
  <div class="org-pane fill-pane column q-pa-sm">
    <div v-if="showBack" class="org-card-back q-mb-sm">
      <q-btn
        flat
        dense
        no-caps
        icon="arrow_back"
        :label="t('orgCardBack')"
        data-test="org-card-back"
        @click="emit('back')"
      />
    </div>
    <div v-if="!selectedOrgId" class="text-grey-7 q-pa-md">{{ t('orgCardEmpty') }}</div>
    <template v-else>
      <div class="org-card-head q-mb-sm">
        <div class="femsq-page-title">{{ selectedCode }}</div>
        <div class="femsq-page-subtitle">org_real · id {{ selectedOrgId }}</div>
      </div>
      <q-banner v-if="namesError" class="bg-negative text-white q-mb-sm">{{ namesError }}</q-banner>
      <q-splitter
        :model-value="cardSplit"
        horizontal
        class="col org-card-split"
        :limits="[18, 78]"
        :separator-aria-label="t('orgSplitNames')"
        @update:model-value="emit('update:cardSplit', $event)"
      >
        <template #before>
          <div class="org-names-pane fill-pane">
            <FemsqTreeList
              v-if="!namesLoading && !namesError"
              class="fit"
              fill
              :title="t('orgNamesTitle')"
              :nodes="nameNodes"
              node-key="key"
              children-key="children"
              leaf-key="leaf"
              :columns="nameColumns"
              :expanded-keys="expandedKeys"
              expand-on-click
              show-filter
              show-filter-count
              filter-mode="roots-or-descendants"
              :filter-label="t('filterLabel')"
              @update:expanded-keys="emit('update:expandedKeys', $event)"
            >
              <template #empty>{{ t('orgNamesEmpty') }}</template>
            </FemsqTreeList>
            <q-inner-loading :showing="namesLoading" />
          </div>
        </template>
        <template #after>
          <div class="org-card-rest fill-pane q-pa-sm text-grey-7">{{ t('orgCardRest') }}</div>
        </template>
      </q-splitter>
    </template>
  </div>
</template>

<script setup lang="ts">
import {
  FemsqTreeList,
  type FemsqTreeKey,
  type FemsqTreeListColumn
} from 'fequlib';

import type { OrgNameTreeNode } from '@/api/org';
import { useUiLang } from '@/i18n/uiLang';

defineProps<{
  showBack: boolean;
  selectedOrgId: number | null;
  selectedCode: string;
  namesError: string;
  namesLoading: boolean;
  nameNodes: OrgNameTreeNode[];
  nameColumns: FemsqTreeListColumn<OrgNameTreeNode>[];
  expandedKeys: FemsqTreeKey[];
  cardSplit: number;
}>();

const emit = defineEmits<{
  back: [];
  'update:cardSplit': [value: number];
  'update:expandedKeys': [value: FemsqTreeKey[]];
}>();

const { t } = useUiLang();
</script>

<style scoped>
.org-pane,
.fill-pane {
  position: relative;
  height: 100%;
  min-height: 0;
  overflow: hidden;
}
.org-card-split {
  min-height: 0;
}
.org-names-pane {
  position: relative;
  overflow: hidden;
}
.org-card-rest {
  overflow: auto;
}
.org-card-back :deep(.q-btn) {
  min-height: 36px;
}
</style>
