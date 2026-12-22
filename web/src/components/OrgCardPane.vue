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
          <div class="org-card-rest fill-pane column">
            <q-tabs
              v-model="cardTab"
              dense
              no-caps
              :align="phoneLayout ? 'justify' : 'left'"
              class="org-card-tabs"
              active-color="primary"
              indicator-color="primary"
              outside-arrows
              mobile-arrows
            >
              <q-tab name="life" :label="t('orgTabLife')" data-test="org-tab-life" />
              <q-tab name="composition" :label="t('orgTabComposition')" data-test="org-tab-composition" />
              <q-tab name="positions" :label="t('orgTabPositions')" data-test="org-tab-positions" />
            </q-tabs>
            <q-tab-panels v-model="cardTab" class="col org-card-panels">
              <q-tab-panel name="life" class="org-card-panel org-card-panel-life">
                <OrgLifePanel v-if="selectedOrgId" :org-id="selectedOrgId" @open-org="onOpenOrg" />
              </q-tab-panel>
              <q-tab-panel name="composition" class="org-card-panel">
                <div class="text-grey-7">{{ t('orgTabCompositionPending') }}</div>
              </q-tab-panel>
              <q-tab-panel name="positions" class="org-card-panel">
                <div class="text-grey-7">{{ t('orgTabPositionsPending') }}</div>
              </q-tab-panel>
            </q-tab-panels>
          </div>
        </template>
      </q-splitter>
    </template>
  </div>
</template>

<script setup lang="ts">
import { ref } from 'vue';
import {
  FemsqTreeList,
  type FemsqTreeKey,
  type FemsqTreeListColumn
} from 'fequlib';

import type { OrgNameTreeNode } from '@/api/org';
import OrgLifePanel from '@/components/OrgLifePanel.vue';
import { usePhoneLayout } from '@/composables/usePhoneLayout';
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
  'open-org': [id: number, code: string];
}>();

function onOpenOrg(id: number, code: string): void {
  emit('open-org', id, code);
}

const { t } = useUiLang();
const phoneLayout = usePhoneLayout();
const cardTab = ref<'life' | 'composition' | 'positions'>('life');
</script>

<style scoped>
.org-pane,
.fill-pane {
  position: relative;
  width: 100%;
  max-width: 100%;
  height: 100%;
  min-width: 0;
  min-height: 0;
  overflow: hidden;
}
.org-card-head,
.org-card-back,
.org-card-split {
  width: 100%;
  max-width: 100%;
  min-width: 0;
  min-height: 0;
}
.org-card-split :deep(.q-splitter__panel) {
  min-width: 0;
  min-height: 0;
  overflow: hidden;
}
.org-names-pane {
  position: relative;
  overflow: hidden;
}
.org-card-rest {
  min-width: 0;
  overflow: hidden;
}
.org-card-tabs {
  flex: 0 0 auto;
  min-width: 0;
  max-width: 100%;
  border-bottom: 1px solid var(--femsq-border);
}
.org-card-panels {
  min-height: 0;
  background: transparent;
}
.org-card-panel {
  height: 100%;
  overflow: auto;
}
.org-card-panel-life {
  overflow: hidden;
  display: flex;
  flex-direction: column;
  min-height: 0;
}
.org-card-back :deep(.q-btn) {
  min-height: 36px;
}
</style>
