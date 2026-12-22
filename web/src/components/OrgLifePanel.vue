<template>
  <div class="org-life-panel fill-pane column">
    <q-banner v-if="error" class="bg-negative text-white q-mb-sm">{{ error }}</q-banner>
    <q-inner-loading :showing="loading" />
    <FemsqTreeList
      v-if="!loading && !error && timeline"
      class="col"
      fill
      :nodes="labeledNodes"
      node-key="key"
      children-key="children"
      leaf-key="leaf"
      :columns="columns"
      :expanded-keys="expandedKeys"
      expand-on-click
      show-filter
      show-filter-count
      filter-mode="roots-or-descendants"
      :filter-label="t('filterLabel')"
      @update:expanded-keys="expandedKeys = $event"
      @node-click="onNodeClick"
    >
      <template #empty>{{ t('orgLifeEmpty') }}</template>
    </FemsqTreeList>
    <div v-if="!loading && !error && timeline?.stillExists" class="org-life-still">
      {{ t('orgLifeStillExists') }}
    </div>
  </div>
</template>

<script setup lang="ts">
import { computed, ref, watch } from 'vue';
import { FemsqTreeList, type FemsqTreeKey, type FemsqTreeListColumn } from 'fequlib';

import {
  collectOrgLifeExpandedKeys,
  fetchOrgLifeTimeline,
  type OrgLifeNodeKind,
  type OrgLifeTimeline,
  type OrgLifeTreeNode
} from '@/api/orgLife';
import { useUiLang } from '@/i18n/uiLang';
import type { MessageKey } from '@/i18n/messages';

type LabeledLifeNode = OrgLifeTreeNode & { label: string; children?: LabeledLifeNode[] };

const props = defineProps<{
  orgId: number;
}>();

const emit = defineEmits<{
  'open-org': [id: number, code: string];
}>();

const { t } = useUiLang();
const loading = ref(false);
const error = ref('');
const timeline = ref<OrgLifeTimeline | null>(null);
const expandedKeys = ref<FemsqTreeKey[]>([]);
let requestSeq = 0;

const LABEL_KEYS: Record<OrgLifeNodeKind, MessageKey> = {
  create_simple: 'orgLifeCreateSimple',
  create_convert: 'orgLifeCreateConvert',
  create_merge: 'orgLifeCreateMerge',
  create_divis: 'orgLifeCreateDivis',
  create_separ: 'orgLifeCreateSepar',
  spun_child: 'orgLifeSpunChild',
  absorbed: 'orgLifeAbsorbed',
  end_simple: 'orgLifeEndSimple',
  end_convert: 'orgLifeEndConvert',
  end_merge: 'orgLifeEndMerge',
  end_divis: 'orgLifeEndDivis',
  end_divis_pack: 'orgLifeEndDivisPack',
  end_acqui: 'orgLifeEndAcqui',
  temp_pack: 'orgLifeTempPack',
  role_spinning: 'orgLifeRoleSpinning',
  role_divided: 'orgLifeRoleDivided',
  role_absorbing: 'orgLifeRoleAbsorbing',
  role_source: 'orgLifeRoleSource',
  role_merged: 'orgLifeRoleMerged',
  role_party: 'orgLifeRoleParty',
  role_acquired: 'orgLifeRoleAcquired',
  role_spun: 'orgLifeRoleSpun',
  role_share: 'orgLifeRoleShare',
  role_pack: 'orgLifeRolePack',
  role_closed: 'orgLifeRoleClosed'
};

const columns = computed<FemsqTreeListColumn<LabeledLifeNode>[]>(() => [
  { name: 'label', label: t('orgLifeEvent'), field: 'label' },
  { name: 'date', label: t('orgLifeDate'), field: 'date', width: '108px' },
  { name: 'type', label: t('orgLifeType'), field: 'type', width: '88px' },
  { name: 'method', label: t('orgLifeMethod'), field: 'method', width: '200px' },
  { name: 'party', label: t('orgLifeParty'), field: 'party', width: '120px' }
]);

function labelNode(node: OrgLifeTreeNode): LabeledLifeNode {
  const role = t(LABEL_KEYS[node.nodeKind] ?? 'orgLifeEvent');
  const label = node.orgCode ? `${role} · ${node.orgCode}` : role;
  return {
    ...node,
    label,
    children: node.children?.map(labelNode)
  };
}

const labeledNodes = computed(() => timeline.value?.nodes.map(labelNode) ?? []);

function onNodeClick(_evt: Event, node: LabeledLifeNode): void {
  if (node.orgKind === 'real' && node.orgId && node.orgCode) {
    emit('open-org', node.orgId, node.orgCode);
  }
}

async function load(orgId: number): Promise<void> {
  const seq = ++requestSeq;
  loading.value = true;
  error.value = '';
  try {
    const card = await fetchOrgLifeTimeline(orgId);
    if (seq !== requestSeq) return;
    timeline.value = card;
    expandedKeys.value = collectOrgLifeExpandedKeys(card.nodes);
  } catch (e) {
    if (seq !== requestSeq) return;
    timeline.value = null;
    expandedKeys.value = [];
    error.value = e instanceof Error ? e.message : t('orgLoadError');
  } finally {
    if (seq === requestSeq) loading.value = false;
  }
}

watch(
  () => props.orgId,
  (orgId) => {
    void load(orgId);
  },
  { immediate: true }
);
</script>

<style scoped>
.org-life-panel {
  position: relative;
  min-height: 8rem;
  height: 100%;
  min-width: 0;
}
.org-life-panel :deep(.femsq-tree-list) {
  --fequlib-tree-list-label-width: 248px !important;
  --fequlib-tree-list-nav-width: 276px !important;
}
.org-life-still {
  flex: 0 0 auto;
  padding: 6px 4px 0;
  color: var(--femsq-text-muted);
}
.fill-pane {
  min-width: 0;
  min-height: 0;
}
</style>
