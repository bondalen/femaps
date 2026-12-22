export type OrgLifeNodeKind =
  | 'create_simple'
  | 'create_convert'
  | 'create_merge'
  | 'create_divis'
  | 'create_separ'
  | 'spun_child'
  | 'absorbed'
  | 'end_simple'
  | 'end_convert'
  | 'end_merge'
  | 'end_divis'
  | 'end_divis_pack'
  | 'end_acqui'
  | 'temp_pack'
  | 'role_spinning'
  | 'role_divided'
  | 'role_absorbing'
  | 'role_source'
  | 'role_merged'
  | 'role_party'
  | 'role_acquired'
  | 'role_spun'
  | 'role_share'
  | 'role_pack'
  | 'role_closed';

export type OrgLifeTreeNode = {
  key: string;
  nodeKind: OrgLifeNodeKind;
  date: string;
  type: string;
  method: string;
  party: string;
  orgId: number | null;
  orgCode: string;
  orgKind: string;
  leaf: boolean;
  children?: OrgLifeTreeNode[];
};

export type OrgLifeTimeline = {
  id: number;
  code: string;
  stillExists: boolean;
  nodes: OrgLifeTreeNode[];
};

type MethodRow = { code: string; name: string };
type OrgRef = { id: number; code: string; kind: string };
type LifeRow = {
  id: number;
  code: string;
  kind: string;
  frm_date: string | null;
  frm_method: string | null;
  trm_date: string | null;
  trm_method: string | null;
  real_create_type: string | null;
  real_end_type: string | null;
};
type SeparRow = { org_id: number; spinning_id: number; event_date: string };
type DivisCreateRow = { org_id: number; divided_id: number; event_date: string };
type MergeSourceRow = { merged_org_id: number; source_org_id: number };
type AcquiRow = { org_id: number; absorbing_id: number; event_date: string };
type MergeEndRow = { org_id: number; merged_into_id: number; event_date: string };
type TempAcqRow = {
  org_id: number;
  divided_id?: number;
  spinning_id?: number;
  absorbing_id: number;
  date_spun: string;
  date_absorbed: string | null;
};
type TempMergRow = {
  org_id: number;
  divided_id?: number;
  spinning_id?: number;
  merged_id: number;
  date_spun: string;
  date_absorbed: string | null;
};

type TempPack = {
  tempId: number;
  type: string;
  methodCode: string;
  closeMethodCode: string;
  donorRole: 'spinning' | 'divided';
  donorId: number;
  receiverRole: 'absorbing' | 'merged';
  receiverId: number;
  dateSpun: string;
  dateAbsorbed: string | null;
};

let frmMethods: Map<string, string> | null = null;
let trmMethods: Map<string, string> | null = null;

const TEMP_META: Record<
  string,
  { methodCode: string; closeMethodCode: string; donorRole: 'spinning' | 'divided'; receiverRole: 'absorbing' | 'merged' }
> = {
  divis_acqu: { methodCode: '2.6', closeMethodCode: '2.6.2', donorRole: 'divided', receiverRole: 'absorbing' },
  separ_acqu: { methodCode: '2.7', closeMethodCode: '2.7.0', donorRole: 'spinning', receiverRole: 'absorbing' },
  divis_merg: { methodCode: '2.8', closeMethodCode: '2.8.2', donorRole: 'divided', receiverRole: 'merged' },
  separ_merg: { methodCode: '2.9', closeMethodCode: '2.9.0', donorRole: 'spinning', receiverRole: 'merged' }
};

async function getJson<T>(path: string): Promise<T> {
  const res = await fetch(path);
  if (!res.ok) {
    throw new Error(`org life HTTP ${res.status}`);
  }
  return (await res.json()) as T;
}

async function loadMethods(): Promise<void> {
  if (frmMethods && trmMethods) return;
  const [frm, trm] = await Promise.all([
    getJson<MethodRow[]>('/api/org_frm_method?select=code,name'),
    getJson<MethodRow[]>('/api/org_trm_method?select=code,name')
  ]);
  frmMethods = new Map(frm.map((row) => [row.code, row.name]));
  trmMethods = new Map(trm.map((row) => [row.code, row.name]));
}

function methodLabel(code: string | null | undefined, side: 'frm' | 'trm'): string {
  if (!code) return '';
  const name = (side === 'frm' ? frmMethods : trmMethods)?.get(code);
  return name ? `${code} · ${name}` : code;
}

async function loadOrgRefs(ids: number[]): Promise<Map<number, OrgRef>> {
  const unique = [...new Set(ids.filter((id) => Number.isFinite(id)))];
  if (!unique.length) return new Map();
  const rows = await getJson<OrgRef[]>(`/api/org?id=in.(${unique.join(',')})&select=id,code,kind`);
  return new Map(rows.map((row) => [Number(row.id), { ...row, id: Number(row.id) }]));
}

function dateSortKey(raw: string): string {
  const bc = /\s+BC$/i.test(raw);
  const match = raw.match(/^(\d+)-(\d{2})-(\d{2})/);
  if (!match) return raw;
  const year = Number(match[1]);
  if (bc) {
    return `0-${String(999999 - year).padStart(6, '0')}-${match[2]}-${match[3]}`;
  }
  return `1-${match[1].padStart(6, '0')}-${match[2]}-${match[3]}`;
}

function eventRank(kind: OrgLifeNodeKind): number {
  if (kind.startsWith('create_')) return 1;
  if (kind.startsWith('end_')) return 3;
  return 2;
}

function partyNode(
  key: string,
  nodeKind: OrgLifeNodeKind,
  ref: OrgRef | undefined,
  date = ''
): OrgLifeTreeNode | null {
  if (!ref) return null;
  return {
    key,
    nodeKind,
    date,
    type: ref.kind,
    method: '',
    party: ref.code,
    orgId: ref.id,
    orgCode: ref.code,
    orgKind: ref.kind,
    leaf: true
  };
}

function packNode(pack: TempPack, refs: Map<number, OrgRef>, keyPrefix: string): OrgLifeTreeNode | null {
  const temp = refs.get(pack.tempId);
  if (!temp) return null;
  const children: OrgLifeTreeNode[] = [];
  const donor = partyNode(`${keyPrefix}-donor`, pack.donorRole === 'spinning' ? 'role_spinning' : 'role_divided', refs.get(pack.donorId));
  const receiver = partyNode(
    `${keyPrefix}-recv`,
    pack.receiverRole === 'absorbing' ? 'role_absorbing' : 'role_merged',
    refs.get(pack.receiverId)
  );
  if (donor) children.push(donor);
  if (receiver) children.push(receiver);
  if (pack.dateAbsorbed) {
    children.push({
      key: `${keyPrefix}-closed`,
      nodeKind: 'role_closed',
      date: pack.dateAbsorbed,
      type: '',
      method: methodLabel(pack.closeMethodCode, 'trm'),
      party: '',
      orgId: null,
      orgCode: '',
      orgKind: '',
      leaf: true
    });
  }
  return {
    key: keyPrefix,
    nodeKind: 'role_pack',
    date: pack.dateSpun,
    type: 'temp',
    method: methodLabel(pack.methodCode, 'frm'),
    party: temp.code,
    orgId: temp.id,
    orgCode: temp.code,
    orgKind: 'temp',
    leaf: children.length === 0,
    children
  };
}

function toTempPacks(
  type: string,
  rows: Array<TempAcqRow | TempMergRow>
): TempPack[] {
  const meta = TEMP_META[type];
  if (!meta) return [];
  return rows.map((row) => ({
    tempId: Number(row.org_id),
    type,
    methodCode: meta.methodCode,
    closeMethodCode: meta.closeMethodCode,
    donorRole: meta.donorRole,
    donorId: Number(meta.donorRole === 'spinning' ? row.spinning_id : row.divided_id),
    receiverRole: meta.receiverRole,
    receiverId: Number(meta.receiverRole === 'absorbing' ? (row as TempAcqRow).absorbing_id : (row as TempMergRow).merged_id),
    dateSpun: row.date_spun,
    dateAbsorbed: row.date_absorbed
  }));
}

export async function fetchOrgLifeTimeline(orgId: number): Promise<OrgLifeTimeline> {
  await loadMethods();
  const lifeRows = await getJson<LifeRow[]>(
    `/api/org_life?id=eq.${orgId}&select=id,code,kind,frm_date,frm_method,trm_date,trm_method,real_create_type,real_end_type`
  );
  const life = lifeRows[0];
  if (!life) {
    throw new Error('org life empty');
  }

  const [
    ownSepar,
    ownDivis,
    ownMergeSources,
    spunChildren,
    divisChildren,
    absorbed,
    mergeSourcesOfSelf,
    mergeEnds,
    divisAcq,
    separAcq,
    divisMerg,
    separMerg
  ] = await Promise.all([
    getJson<SeparRow[]>(`/api/org_create_separ?org_id=eq.${orgId}&select=org_id,spinning_id,event_date`),
    getJson<DivisCreateRow[]>(`/api/org_create_divis?org_id=eq.${orgId}&select=org_id,divided_id,event_date`),
    getJson<MergeSourceRow[]>(`/api/org_create_merge_source?merged_org_id=eq.${orgId}&select=merged_org_id,source_org_id`),
    getJson<SeparRow[]>(`/api/org_create_separ?spinning_id=eq.${orgId}&select=org_id,spinning_id,event_date`),
    getJson<DivisCreateRow[]>(`/api/org_create_divis?divided_id=eq.${orgId}&select=org_id,divided_id,event_date`),
    getJson<AcquiRow[]>(`/api/org_end_acqui?absorbing_id=eq.${orgId}&select=org_id,absorbing_id,event_date`),
    getJson<MergeSourceRow[]>(`/api/org_create_merge_source?source_org_id=eq.${orgId}&select=merged_org_id,source_org_id`),
    getJson<MergeEndRow[]>(`/api/org_end_merge?org_id=eq.${orgId}&select=org_id,merged_into_id,event_date`),
    getJson<TempAcqRow[]>(
      `/api/org_create_divis_acqu?or=(divided_id.eq.${orgId},absorbing_id.eq.${orgId})&select=org_id,divided_id,absorbing_id,date_spun,date_absorbed`
    ),
    getJson<TempAcqRow[]>(
      `/api/org_create_separ_acqu?or=(spinning_id.eq.${orgId},absorbing_id.eq.${orgId})&select=org_id,spinning_id,absorbing_id,date_spun,date_absorbed`
    ),
    getJson<TempMergRow[]>(
      `/api/org_create_divis_merg?or=(divided_id.eq.${orgId},merged_id.eq.${orgId})&select=org_id,divided_id,merged_id,date_spun,date_absorbed`
    ),
    getJson<TempMergRow[]>(
      `/api/org_create_separ_merg?or=(spinning_id.eq.${orgId},merged_id.eq.${orgId})&select=org_id,spinning_id,merged_id,date_spun,date_absorbed`
    )
  ]);

  const ownAcqui =
    life.real_end_type === 'acqui'
      ? await getJson<AcquiRow[]>(`/api/org_end_acqui?org_id=eq.${orgId}&select=org_id,absorbing_id,event_date`)
      : [];

  const packs = [
    ...toTempPacks('divis_acqu', divisAcq),
    ...toTempPacks('separ_acqu', separAcq),
    ...toTempPacks('divis_merg', divisMerg),
    ...toTempPacks('separ_merg', separMerg)
  ];

  const refIds = [
    orgId,
    ...ownSepar.map((row) => Number(row.spinning_id)),
    ...ownDivis.map((row) => Number(row.divided_id)),
    ...ownMergeSources.map((row) => Number(row.source_org_id)),
    ...spunChildren.map((row) => Number(row.org_id)),
    ...divisChildren.map((row) => Number(row.org_id)),
    ...absorbed.map((row) => Number(row.org_id)),
    ...ownAcqui.map((row) => Number(row.absorbing_id)),
    ...mergeEnds.map((row) => Number(row.merged_into_id)),
    ...mergeSourcesOfSelf.map((row) => Number(row.merged_org_id)),
    ...packs.flatMap((pack) => [pack.tempId, pack.donorId, pack.receiverId])
  ];
  const refs = await loadOrgRefs(refIds);

  const nodes: OrgLifeTreeNode[] = [];
  const createType = life.real_create_type;
  if (createType && life.frm_date) {
    const children: OrgLifeTreeNode[] = [];
    if (createType === 'separ' && ownSepar[0]) {
      const child = partyNode(`create-spin-${ownSepar[0].spinning_id}`, 'role_spinning', refs.get(Number(ownSepar[0].spinning_id)));
      if (child) children.push(child);
    }
    if (createType === 'divis' && ownDivis[0]) {
      const child = partyNode(`create-div-${ownDivis[0].divided_id}`, 'role_divided', refs.get(Number(ownDivis[0].divided_id)));
      if (child) children.push(child);
    }
    if (createType === 'merge') {
      for (const row of ownMergeSources) {
        const child = partyNode(`create-src-${row.source_org_id}`, 'role_source', refs.get(Number(row.source_org_id)));
        if (child) children.push(child);
      }
    }
    nodes.push({
      key: `create-${orgId}`,
      nodeKind: `create_${createType}` as OrgLifeNodeKind,
      date: life.frm_date,
      type: createType,
      method: methodLabel(life.frm_method, 'frm'),
      party: '',
      orgId: null,
      orgCode: '',
      orgKind: '',
      leaf: children.length === 0,
      children
    });
  }

  for (const row of spunChildren) {
    const childRef = refs.get(Number(row.org_id));
    const child = partyNode(`spun-${row.org_id}`, 'role_spun', childRef);
    nodes.push({
      key: `spun-event-${row.org_id}`,
      nodeKind: 'spun_child',
      date: row.event_date,
      type: 'separ',
      method: methodLabel('2.4', 'frm'),
      party: '',
      orgId: null,
      orgCode: '',
      orgKind: '',
      leaf: !child,
      children: child ? [child] : []
    });
  }

  for (const row of absorbed) {
    const child = partyNode(`acq-${row.org_id}`, 'role_acquired', refs.get(Number(row.org_id)));
    nodes.push({
      key: `absorbed-${row.org_id}`,
      nodeKind: 'absorbed',
      date: row.event_date,
      type: 'acqui',
      method: methodLabel('2.5.0', 'trm'),
      party: '',
      orgId: null,
      orgCode: '',
      orgKind: '',
      leaf: !child,
      children: child ? [child] : []
    });
  }

  const attachedPackIds = new Set<number>();
  const endType = life.real_end_type;
  const endDate = life.trm_date;
  if (endType && endDate) {
    const children: OrgLifeTreeNode[] = [];
    let nodeKind: OrgLifeNodeKind = `end_${endType}` as OrgLifeNodeKind;
    if (endType === 'acqui' && ownAcqui[0]) {
      const child = partyNode(`end-abs-${ownAcqui[0].absorbing_id}`, 'role_absorbing', refs.get(Number(ownAcqui[0].absorbing_id)));
      if (child) children.push(child);
    }
    if (endType === 'merge' && mergeEnds[0]) {
      const child = partyNode(`end-merg-${mergeEnds[0].merged_into_id}`, 'role_merged', refs.get(Number(mergeEnds[0].merged_into_id)));
      if (child) children.push(child);
    }
    if (endType === 'divis') {
      const ownPacks = packs.filter((pack) => pack.donorRole === 'divided' && pack.donorId === orgId);
      if (ownPacks.length || life.trm_method === '2.6.1' || life.trm_method === '2.8.1') {
        nodeKind = 'end_divis_pack';
        for (const pack of ownPacks) {
          const packChild = packNode(pack, refs, `end-pack-${pack.tempId}`);
          if (packChild) {
            children.push(packChild);
            attachedPackIds.add(pack.tempId);
          }
        }
      } else {
        for (const row of divisChildren) {
          const child = partyNode(`end-div-${row.org_id}`, 'role_share', refs.get(Number(row.org_id)));
          if (child) children.push(child);
        }
      }
    }
    nodes.push({
      key: `end-${orgId}`,
      nodeKind,
      date: endDate,
      type: endType,
      method: methodLabel(life.trm_method, 'trm'),
      party: '',
      orgId: null,
      orgCode: '',
      orgKind: '',
      leaf: children.length === 0,
      children
    });
  } else if (divisChildren.length) {
    const children = divisChildren
      .map((row) => partyNode(`div-child-${row.org_id}`, 'role_share', refs.get(Number(row.org_id))))
      .filter((item): item is OrgLifeTreeNode => item !== null);
    nodes.push({
      key: `divis-open-${orgId}`,
      nodeKind: 'end_divis',
      date: divisChildren[0]?.event_date ?? '',
      type: 'divis',
      method: methodLabel('2.3.0', 'trm'),
      party: '',
      orgId: null,
      orgCode: '',
      orgKind: '',
      leaf: children.length === 0,
      children
    });
  }

  for (const pack of packs) {
    if (attachedPackIds.has(pack.tempId)) continue;
    const packChild = packNode(pack, refs, `pack-${pack.tempId}`);
    if (!packChild) continue;
    nodes.push({
      key: `temp-${pack.tempId}`,
      nodeKind: 'temp_pack',
      date: pack.dateSpun,
      type: pack.type,
      method: methodLabel(pack.methodCode, 'frm'),
      party: '',
      orgId: null,
      orgCode: '',
      orgKind: '',
      leaf: false,
      children: [packChild]
    });
  }

  nodes.sort((a, b) => {
    const byDate = dateSortKey(a.date).localeCompare(dateSortKey(b.date));
    if (byDate) return byDate;
    return eventRank(a.nodeKind) - eventRank(b.nodeKind);
  });

  return {
    id: Number(life.id),
    code: life.code,
    stillExists: !life.trm_date && !life.real_end_type,
    nodes
  };
}

export function collectOrgLifeExpandedKeys(nodes: OrgLifeTreeNode[]): string[] {
  const keys: string[] = [];
  const walk = (items: OrgLifeTreeNode[]) => {
    for (const item of items) {
      if (!item.leaf) keys.push(item.key);
      if (item.children?.length) walk(item.children);
    }
  };
  walk(nodes);
  return keys;
}
