import type { FemsqTableRequest } from 'fequlib';

export type OrgNameSearchRow = {
  search_key: string;
  org_id: number;
  org_code: string;
  name_role: 'display' | 'short' | 'code' | string;
  language_code: string | null;
  period_from: string | null;
  period_to_inclusive: string | null;
  name_form_code: string | null;
  name_text: string;
};

export type OrgNameMatrixRow = {
  org_id: number;
  org_code: string;
  period_from: string;
  period_to_exclusive: string | null;
  period_to_inclusive: string | null;
  org_name_form_id: number;
  name_form_code: string;
  name_form_label: string;
  language_code: string;
  num_value: number | null;
  full_name: string | null;
  short_name: string | null;
  display_line: string | null;
};

export type OrgNameTreeNode = {
  key: string;
  label: string;
  language: string | null;
  nameRole: string | null;
  nameText: string | null;
  periodFrom: string | null;
  periodTo: string | null;
  nameForm: string | null;
  leaf: boolean;
  children?: OrgNameTreeNode[];
};

const SEARCH_SELECT =
  'search_key,org_id,org_code,name_role,language_code,period_from,period_to_inclusive,name_form_code,name_text';

const SEARCH_SORTABLE = new Set([
  'name_text',
  'org_code',
  'name_role',
  'language_code',
  'period_from',
  'period_to_inclusive',
  'name_form_code'
]);

function parseDay(iso: string | null | undefined): string | null {
  if (!iso) return null;
  return iso.slice(0, 10);
}

function pgrstContains(raw: string): string {
  const cleaned = raw.trim().replace(/[%*,()]/g, ' ').replace(/\s+/g, ' ').trim();
  return `*${cleaned}*`;
}

function appendFilter(params: URLSearchParams, column: string, value: string): void {
  const needle = value.trim();
  if (!needle) return;
  params.append(column, `ilike.${pgrstContains(needle)}`);
}

export async function fetchOrgNameSearch(
  req: FemsqTableRequest
): Promise<{ rows: OrgNameSearchRow[]; total: number }> {
  const params = new URLSearchParams();
  params.set('select', SEARCH_SELECT);

  const global = req.filter.trim();
  if (global) {
    const like = pgrstContains(global);
    params.set(
      'or',
      `(name_text.ilike.${like},org_code.ilike.${like},language_code.ilike.${like},name_role.ilike.${like})`
    );
  }

  const cols = req.columnFilters ?? {};
  for (const [column, value] of Object.entries(cols)) {
    if (!SEARCH_SORTABLE.has(column) && column !== 'name_text') continue;
    appendFilter(params, column, value);
  }

  const sortBy = req.sortBy && SEARCH_SORTABLE.has(req.sortBy) ? req.sortBy : 'org_code';
  const dir = req.descending ? 'desc' : 'asc';
  params.set('order', `${sortBy}.${dir},search_key.asc`);

  const page = Math.max(1, req.page || 1);
  const size = req.rowsPerPage > 0 ? req.rowsPerPage : 50;
  const from = (page - 1) * size;
  const to = from + size - 1;

  const res = await fetch(`/api/org_real_name_search?${params.toString()}`, {
    headers: {
      Prefer: 'count=exact',
      Range: `${from}-${to}`
    }
  });
  if (!res.ok) {
    throw new Error(`org search HTTP ${res.status}`);
  }

  const rows = ((await res.json()) as OrgNameSearchRow[]).map((row) => ({
    ...row,
    org_id: Number(row.org_id),
    period_from: parseDay(row.period_from),
    period_to_inclusive: parseDay(row.period_to_inclusive)
  }));

  const contentRange = res.headers.get('Content-Range') ?? res.headers.get('content-range');
  let total = rows.length;
  if (contentRange) {
    const m = /\/(\d+|\*)\s*$/.exec(contentRange);
    if (m && m[1] !== '*') total = Number(m[1]);
  }

  return { rows, total };
}

export async function fetchOrgNameMatrix(orgId: number): Promise<OrgNameMatrixRow[]> {
  const params = new URLSearchParams();
  params.set(
    'select',
    'org_id,org_code,period_from,period_to_exclusive,period_to_inclusive,org_name_form_id,name_form_code,name_form_label,language_code,num_value,full_name,short_name,display_line'
  );
  params.set('org_id', `eq.${orgId}`);
  params.set('order', 'period_from.asc,language_code.asc');

  const res = await fetch(`/api/org_name_matrix_all?${params.toString()}`);
  if (!res.ok) {
    throw new Error(`org names HTTP ${res.status}`);
  }
  return ((await res.json()) as OrgNameMatrixRow[]).map((row) => ({
    ...row,
    org_id: Number(row.org_id),
    org_name_form_id: Number(row.org_name_form_id),
    period_from: parseDay(row.period_from) ?? row.period_from,
    period_to_exclusive: parseDay(row.period_to_exclusive),
    period_to_inclusive: parseDay(row.period_to_inclusive)
  }));
}

export function buildOrgNameTree(rows: OrgNameMatrixRow[]): OrgNameTreeNode[] {
  const byPeriod = new Map<string, OrgNameMatrixRow[]>();
  for (const row of rows) {
    const key = `${row.org_name_form_id}:${row.period_from}`;
    const list = byPeriod.get(key) ?? [];
    list.push(row);
    byPeriod.set(key, list);
  }

  const periods: OrgNameTreeNode[] = [];
  for (const [periodKey, periodRows] of byPeriod) {
    const first = periodRows[0];
    const byLang = new Map<string, OrgNameMatrixRow[]>();
    for (const row of periodRows) {
      const list = byLang.get(row.language_code) ?? [];
      list.push(row);
      byLang.set(row.language_code, list);
    }

    const langNodes: OrgNameTreeNode[] = [];
    for (const lang of [...byLang.keys()].sort()) {
      const langRows = byLang.get(lang) ?? [];
      const sample = langRows[0];
      const leaves: OrgNameTreeNode[] = [];
      const display = sample.display_line || sample.full_name;
      if (display) {
        leaves.push({
          key: `d:${periodKey}:${lang}`,
          label: display,
          language: lang,
          nameRole: 'display',
          nameText: display,
          periodFrom: sample.period_from,
          periodTo: sample.period_to_inclusive,
          nameForm: sample.name_form_code,
          leaf: true
        });
      }
      const short = sample.short_name?.trim() ?? '';
      if (short && short !== display && short !== sample.full_name) {
        leaves.push({
          key: `s:${periodKey}:${lang}`,
          label: short,
          language: lang,
          nameRole: 'short',
          nameText: short,
          periodFrom: sample.period_from,
          periodTo: sample.period_to_inclusive,
          nameForm: sample.name_form_code,
          leaf: true
        });
      }

      langNodes.push({
        key: `l:${periodKey}:${lang}`,
        label: lang,
        language: lang,
        nameRole: null,
        nameText: display ?? short ?? null,
        periodFrom: sample.period_from,
        periodTo: sample.period_to_inclusive,
        nameForm: sample.name_form_label || sample.name_form_code,
        leaf: leaves.length === 0,
        children: leaves.length ? leaves : undefined
      });
    }

    const from = first.period_from;
    const to = first.period_to_inclusive ?? '…';
    periods.push({
      key: `p:${periodKey}`,
      label: `${from} — ${to}`,
      language: null,
      nameRole: null,
      nameText: null,
      periodFrom: first.period_from,
      periodTo: first.period_to_inclusive,
      nameForm: first.name_form_code,
      leaf: langNodes.length === 0,
      children: langNodes.length ? langNodes : undefined
    });
  }

  periods.sort((a, b) => (a.periodFrom ?? '').localeCompare(b.periodFrom ?? ''));
  return periods;
}
