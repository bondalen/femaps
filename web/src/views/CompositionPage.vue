<template>
  <q-page class="q-pa-md column page-fill">
    <div class="row items-center q-gutter-md q-mb-md">
      <div class="text-h6">Composition</div>
      <q-input
        v-model="onDate"
        type="date"
        dense
        outlined
        label="На дату"
        style="max-width: 180px"
      />
      <q-space />
      <div class="text-caption text-grey-7">
        org_rel_composition_effective · part ⊂ whole
      </div>
    </div>

    <q-banner v-if="error" class="bg-negative text-white q-mb-md">{{ error }}</q-banner>

    <FemsqTreeList
      v-if="!loading && !error"
      class="col"
      fill
      title="дерево"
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
    >
      <template #empty>Нет рёбер composition на эту дату</template>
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

const onDate = ref('1939-09-01');
const edges = ref<CompositionEdge[]>([]);
const loading = ref(true);
const error = ref('');
const expandedKeys = ref<FemsqTreeKey[]>([]);

const columns: FemsqTreeListColumn<CompositionNode>[] = [
  { name: 'code', label: 'code', field: 'code' },
  { name: 'compositionType', label: 'type', field: 'compositionType' },
  { name: 'layer', label: 'layer', field: 'layer' },
  { name: 'effFrom', label: 'eff_from', field: 'effFrom' },
  { name: 'effTo', label: 'eff_to', field: 'effTo' }
];

const nodes = computed(() => buildCompositionForest(edges.value, onDate.value));

watch(nodes, (forest) => {
  // expand all roots by default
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
