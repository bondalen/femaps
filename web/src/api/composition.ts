export type CompositionEdge = {
  id: number | string;
  part_id: number | string;
  part_code: string;
  whole_id: number | string;
  whole_code: string;
  composition_type: string | null;
  layer: string | null;
  eff_from: string | null;
  eff_to: string | null;
  note: string | null;
};

export type CompositionNode = {
  key: string;
  orgId: number;
  code: string;
  compositionType: string | null;
  layer: string | null;
  effFrom: string | null;
  effTo: string | null;
  note: string | null;
  leaf: boolean;
  children?: CompositionNode[];
};

function toNum(v: number | string): number {
  return typeof v === 'number' ? v : Number(v);
}

function parseDay(iso: string | null): string | null {
  if (!iso) return null;
  // PostgREST may return timestamptz; compare by YYYY-MM-DD
  return iso.slice(0, 10);
}

/** Inclusive day range on gregorian dates (variant A). */
export function edgeActiveOn(edge: CompositionEdge, onDate: string): boolean {
  const from = parseDay(edge.eff_from);
  const to = parseDay(edge.eff_to);
  if (from && onDate < from) return false;
  if (to && onDate > to) return false;
  return true;
}

export async function fetchCompositionEdges(): Promise<CompositionEdge[]> {
  const res = await fetch(
    '/api/org_rel_composition_effective?select=id,part_id,part_code,whole_id,whole_code,composition_type,layer,eff_from,eff_to,note&order=whole_id.asc,part_id.asc'
  );
  if (!res.ok) throw new Error(`composition HTTP ${res.status}`);
  return (await res.json()) as CompositionEdge[];
}

/**
 * Forest: whole → parts on `onDate`.
 * Roots = wholes that are not a part of another active edge that day.
 */
export function buildCompositionForest(
  edges: CompositionEdge[],
  onDate: string
): CompositionNode[] {
  const active = edges.filter((e) => edgeActiveOn(e, onDate));
  const childrenOf = new Map<number, CompositionEdge[]>();
  const partIds = new Set<number>();

  for (const e of active) {
    const w = toNum(e.whole_id);
    const p = toNum(e.part_id);
    partIds.add(p);
    const list = childrenOf.get(w) ?? [];
    list.push(e);
    childrenOf.set(w, list);
  }

  const codeById = new Map<number, string>();
  for (const e of active) {
    codeById.set(toNum(e.whole_id), e.whole_code);
    codeById.set(toNum(e.part_id), e.part_code);
  }

  function makeNode(orgId: number, via: CompositionEdge | null): CompositionNode {
    const kids = childrenOf.get(orgId) ?? [];
    const children = kids.map((e) => makeNode(toNum(e.part_id), e));
    return {
      key: via ? `e-${via.id}` : `o-${orgId}`,
      orgId,
      code: codeById.get(orgId) ?? String(orgId),
      compositionType: via?.composition_type ?? null,
      layer: via?.layer ?? null,
      effFrom: parseDay(via?.eff_from ?? null),
      effTo: parseDay(via?.eff_to ?? null),
      note: via?.note ?? null,
      leaf: children.length === 0,
      children: children.length ? children : undefined
    };
  }

  const roots: CompositionNode[] = [];
  for (const wholeId of childrenOf.keys()) {
    if (partIds.has(wholeId)) continue;
    roots.push(makeNode(wholeId, null));
  }
  roots.sort((a, b) => a.code.localeCompare(b.code));
  return roots;
}
