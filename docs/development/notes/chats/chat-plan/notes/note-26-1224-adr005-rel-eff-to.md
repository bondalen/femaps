# Note: derived `eff_to` rel/состав под ADR 005

**Дата:** 2026-12-24  
**План:** [chat-plan-26-1216-web-ui.md](../chat-plan-26-1216-web-ui.md) · узел **4.6.2.8.2** · задача **`0007`**  
**Решение:** [ADR 005](../../../../../project/decisions/005-org-close-date-last-day.md)  
**SQL:** [`039_org_rel_eff_to_inclusive_comment.sql`](../../../../../scripts/sql/org/039_org_rel_eff_to_inclusive_comment.sql) · applied `maps_db` 2026-12-24

## Вывод

Когда `valid_to` NULL, `eff_to` = `least(trm)` участников. Это **последний день** связи, тот же день, что дата закрытия. Сдвигать на `+ 1` нельзя: UI `edgeActiveOn` уже проверяет `onDate > eff_to`.

Stored `valid_to` на composition остаётся half-open `[from, to)` для EXCLUDE. В текущем seed явных `valid_to` нет (0 из 4 composition, 0 из 3 `org_rel`).

## VERIFY

| part ⊂ whole | `eff_to` | `trm` закрытого участника |
|--------------|----------|---------------------------|
| brandenburg ⊂ germany | 1947-02-25 | brandenburg 1947-02-25 |
| moscow ⊂ ussr | 1991-12-26 | ussr 1991-12-26 |
| moscow ⊂ vladimir | 1389-05-19 | vladimir 1389-05-19 |
| prussia_duchy ⊂ brandenburg | 1945-08-02 | prussia_duchy 1945-08-02 |

Логику VIEW не меняли. Комментарии `039`.

## Дальше

**4.6.2.8.3** — пересмотр stored `trm` seed.  
