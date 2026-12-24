# Note: VIEW имён под ADR 005 (`038`)

**Дата:** 2026-12-24  
**План:** [chat-plan-26-1216-web-ui.md](../chat-plan-26-1216-web-ui.md) · узел **4.6.2.8.1** · задача **`0007`**  
**Решение:** [ADR 005](../../../../../project/decisions/005-org-close-date-last-day.md)  
**SQL:** [`038_org_close_date_inclusive_names.sql`](../../../../../scripts/sql/org/038_org_close_date_inclusive_names.sql) · applied `maps_db` 2026-12-24

## Что сделано

`org.trm_date` читается как последний день жизни. Машинный half-open конец = `org.life_exclusive_end(trm_date)` = `trm_date + 1`.

Пересозданы: `org_name_form_effective` / `org_name_effective` / `org_num_effective`, `org_name_matrix`, `org_name_matrix_all`, `org_real_name_search`.

Stored `trm_date` и seed **не** менялись.

## VERIFY

| code | `trm_date` | `period_to_inclusive` после `038` |
|------|------------|-----------------------------------|
| `saxony` | 1952-07-23 | 1952-07-23 |
| `austria` | 1938-03-13 | 1938-03-13 |
| `brandenburg` | 1947-02-25 | 1947-02-25 |
| `accept_num_demo` | 1920-01-01 | 1920-01-01 |

До `038` inclusive был на день раньше. Срез Саксонии на 1952-07-23 даёт «Земля Саксония»; на 1952-07-24 имени нет.

Живые `germany` / `sweden` / `japan` — открытый конец. `org_rel_composition_effective.eff_to` не сдвигали: UI уже inclusive.

## Дальше

- **4.6.2.8.2** формулировки `eff_to` в каноне rel/состава  
- **4.6.2.8.3** пересмотр stored `trm` (день акта vs последний день)  
- **4.6.2.9** seed 1952  
