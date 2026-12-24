# Note: корень `admin_unit`, полки `province` и `bezirk`

**Дата:** 2026-12-24  
**План:** [chat-plan-26-1216-web-ui.md](../chat-plan-26-1216-web-ui.md) · узел **4.6.2.9.1** · задача **`0007`**  
**SQL:** [`041_org_name_form_bezirk.sql`](../../../../../scripts/sql/org/041_org_name_form_bezirk.sql) · applied `maps_db` 2026-12-24 (повтор: DAG исправлен)  
**Канон:** [26-1127_name_form_title_tree.md](../../../../../org/26-1127_name_form_title_tree.md)

Округ ГДР называет себя *Bezirk*, провинция — *Provinz*. Ни то ни другое не государство. Первая редакция `041` повесила `bezirk` на `state` — снято. Округ не производное от провинции: обе полки — соседи под корнем админединиц.

```text
admin_unit                 административная единица
├─ province                провинция / Provinz
└─ bezirk                  округ / Bezirk / district
```

| code | assignable | de / en / ru | ребро |
|------|------------|--------------|-------|
| `admin_unit` | нет (группировка) | Verwaltungseinheit / administrative unit / административная единица | корень, рядом со `state` |
| `province` | да | Provinz / province / провинция | `admin_unit` → `province` |
| `bezirk` | да | Bezirk / district / округ | `admin_unit` → `bezirk` |

Периоды `org_name_form`: `brandenburg_province` на `province` — **`042`**. Округа Дрезден / Лейпциг / Хемниц / Котбус на `bezirk` — **`043`**.  
Разновидности округа `regierungsbezirk` / `direktionsbezirk` — **`047`**, дети `bezirk`. Периоды саксонских округов — **`048`**.  
Полка `landesdirektion` снята **`052`**: орган земли, не полка этого среза.
