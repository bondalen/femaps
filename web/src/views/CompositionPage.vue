<template>
  <q-page class="composition-page q-pa-md column page-fill">
    <div class="composition-toolbar row items-center q-gutter-md q-mb-md">
      <div class="femsq-page-title">{{ t('compositionTitle') }}</div>
      <q-input
        v-model="onDate"
        type="date"
        dense
        outlined
        :label="t('compositionDate')"
        class="composition-date"
      />
      <q-space />
      <div class="text-caption text-grey-7 composition-caption">
        {{ t('compositionCaption') }}
      </div>
    </div>

    <q-banner v-if="error" class="bg-negative text-white q-mb-md">{{ error }}</q-banner>

    <FemsqTreeList
      v-if="!loading && !error"
    class="col composition-tree"
    fill
      :title="t('compositionTree')"
      :nodes="nodes"
      node-key="key"
      children-key="children"
      leaf-key="leaf"
      :columns="columns"
      v-model:expanded-keys="expandedKeys"
      expand-on-click
      show-filter
      show-filter-count
      filter-mode="roots-or-descendants"
      :filter-label="t('filterLabel')"
    >
      <template #empty>{{ t('compositionEmpty') }}</template>
    </FemsqTreeList>
    <q-inner-loading :showing="loading" />
  </q-page>
</template>

<script setup lang="ts">
import { computed, onMounted, ref, watch } from 'vue';
import {
  FemsqTreeList,
  type FemsqTreeListColumn,
  type FemsqTreeKey
} from 'fequlib';

import {
  buildCompositionForest,
  fetchCompositionEdges,
  type CompositionEdge,
  type CompositionNode
} from '@/api/composition';
import { useUiLang } from '@/i18n/uiLang';

const { t } = useUiLang();

const onDate = ref('1939-09-01');
const edges = ref<CompositionEdge[]>([]);
const loading = ref(true);
const error = ref('');
const expandedKeys = ref<FemsqTreeKey[]>([]);

const columns = computed<FemsqTreeListColumn<CompositionNode>[]>(() => [
  { name: 'code', label: 'code', field: 'code' },
  { name: 'compositionType', label: 'type', field: 'compositionType' },
  { name: 'layer', label: 'layer', field: 'layer' },
  { name: 'effFrom', label: 'eff_from', field: 'effFrom' },
  { name: 'effTo', label: 'eff_to', field: 'effTo' }
]);

const nodes = computed(() => buildCompositionForest(edges.value, onDate.value));

watch(nodes, (forest) => {
  expandedKeys.value = forest.map((n) => n.key);
});

onMounted(async () => {
  try {
    edges.value = await fetchCompositionEdges();
  } catch (e) {
    error.value = e instanceof Error ? e.message : String(e);
  } finally {
    loading.value = false;
  }
});
</script>

<style scoped>
.composition-date {
  max-width: 180px;
}
.composition-tree {
  min-width: 0;
  overflow: auto;
}
@media (max-width: 599px), (max-height: 499px) and (max-width: 899px) {
  .composition-page {
    padding: 8px;
  }
  .composition-toolbar {
    gap: 8px;
  }
  .composition-caption {
    flex: 1 1 100%;
  }
}
</style>
