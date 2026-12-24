# Note: seed `saxony` (Мейсен → Саксония)

**Дата:** 2026-12-23  
**План:** [chat-plan-26-1216-web-ui.md](../chat-plan-26-1216-web-ui.md) · задача **`0007`**  
**Разбор:** [Sachsen_26-1223.md](../../../../../examples/Sachsen_26-1223.md)  
**SQL:** [`037_org_saxony_seed.sql`](../../../../../scripts/sql/org/037_org_saxony_seed.sql) · applied `maps_db` 2026-12-23  
**Канон ЖЦ:** [26-1210_org_lifecycle_cti.md](../../../../../org/26-1210_org_lifecycle_cti.md) — не менялся

## Что внесено

Одно лицо `saxony` (id 18).

| Факт | Значение |
|------|----------|
| create | `separ` ← `saxon_east`, 0965-05-20 |
| end | после `043`: `divis` `2.3.0`, 1952-07-24 (акт 1952-07-23; `040`) |
| имена | 7 периодов × de/en/ru × full/short |
| convert | не ставили: смена вывески = имена |

Периоды формы: `mark` 965 · `electorate` 1423 · `duchy` 1485 · `electorate` 1547 · `kingdom` 1806 · `freistaat` 1918-11-13 · `state` 1934-01-30.

`saxon_east` в тот же день отдаёт и `brandenburg`, и `saxony`; мать жива до `acqui` 1816-04-29.

## Что сознательно не внесено

- `part_of` (нет лиц Империи / союзов / ГДР; `saxony ⊂ germany` — следующий состав)
- пакет 1815 `separ_acqu`
- Виттенберг 1423/1547 и эрнестинский спин-офф 1485 (нет вторых лиц)
- округа 1952 — **`043`** (`divis`); Котбус и пакеты — **`045`** (`divis_merg` + `create_merge`)
- земля Бранденбург ГДР: отдельно `042` как `brandenburg_province` 1815–1952; текущий `brandenburg` — Пруссия до 1947
- даты закрытия выровнены `040` под [ADR 005](../../../../../project/decisions/005-org-close-date-last-day.md)

## Apply

Канон записи — CTI. Пока жив deferred `ct_org_reor_sync`, `037` пишет и зеркало `org_reor_separ`. `org_party` вставляется до `org_real` (FK не DEFERRABLE).
