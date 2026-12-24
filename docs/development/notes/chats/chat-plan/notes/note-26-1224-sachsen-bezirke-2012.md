# Note: саксонские округа до 2012; Regierungsbezirk / Direktionsbezirk

**Дата:** 2026-12-24  
**План:** [chat-plan-26-1216-web-ui.md](../chat-plan-26-1216-web-ui.md) · узел **4.6.2.15** · задача **`0007`**  
**Разбор:** [Sachsen_26-1223.md](../../../../../examples/Sachsen_26-1223.md)  
**SQL:** [`047_org_name_form_bezirk_varieties.sql`](../../../../../scripts/sql/org/047_org_name_form_bezirk_varieties.sql) · applied `maps_db` 2026-12-24  
**Канон полок:** [26-1127_name_form_title_tree.md](../../../../../org/26-1127_name_form_title_tree.md)  
**Даты:** [ADR 005](../../../../../project/decisions/005-org-close-date-last-day.md)

## Решение

Саксонские округа Дрезден, Лейпциг и Хемниц — те же `org_real` с 1952-07-25 до простого закрытия. По ADR 005 последний день жизни **2012-02-29**. С 2012-03-01 крайсы под землёй. Landesdirektion — орган земли, не преемник округа.

Смена вывески не создаёт новое лицо:

| Период | Полка |
|--------|--------|
| с 1952-07-25 | `bezirk` |
| с 1991-01-01 | `regierungsbezirk` |
| с 2008-08-01 | `direktionsbezirk` |
| 2012-02-29 | простое закрытие территориального округа |

`regierungsbezirk` и `direktionsbezirk` — разновидности округа, дети полки `bezirk`. Это не земля и не `state`.

Бранденбургские округа в эту линию не входят: среднее звено там не сохранилось, закрытие 1990 ещё не seed.

Freistaat Sachsen 1990 при живых округах — надстройка, не merger трёх округов.

## Что внесено

Полки `047`:

```text
admin_unit
├─ province
└─ bezirk
   ├─ regierungsbezirk
   └─ direktionsbezirk
```

Периоды имён саксонских округов — **`048`**: [note-26-1224-sachsen-bezirke-names-048.md](note-26-1224-sachsen-bezirke-names-048.md).  
Слияние `050` снято. Простое закрытие 2012 — **`051`**: [note-26-1224-2012-sachsen-bezirke-end-simple.md](note-26-1224-2012-sachsen-bezirke-end-simple.md). Полка `landesdirektion` снята **`052`**. Бранденбургские округа по-прежнему без `trm`.

## Что сознательно не внесено

- закрытие бранденбургских округов 1990-10-02
- земли Freistaat Sachsen / Land Brandenburg 1990-10-03
- spin-off Лейпцига (Altenburg / Schmölln; Döbeln 2008)
- приём Дрезденом Hoyerswerda / Weißwasser
- `part_of`
