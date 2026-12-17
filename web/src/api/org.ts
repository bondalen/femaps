export type OrgRow = {
  id: number;
  code: string;
  note: string | null;
  frm_method: string | null;
  frm_date: string | null;
  trm_method: string | null;
  trm_date: string | null;
  kind: string | null;
};

export async function fetchOrgs(limit = 50): Promise<OrgRow[]> {
  const res = await fetch(`/api/org?limit=${limit}&order=id.asc`);
  if (!res.ok) {
    throw new Error(`org list HTTP ${res.status}`);
  }
  return (await res.json()) as OrgRow[];
}
