# Note: имена саксонских округов 1990–2008

**Дата:** 2026-12-24  
**План:** [chat-plan-26-1216-web-ui.md](../chat-plan-26-1216-web-ui.md) · узел **4.6.2.15.2** · задача **`0007`**  
**SQL:** [`048_org_sachsen_bezirke_names_1990.sql`](../../../../../scripts/sql/org/048_org_sachsen_bezirke_names_1990.sql) · applied `maps_db` 2026-12-24  
**Полки:** [`047`](../../../../../scripts/sql/org/047_org_name_form_bezirk_varieties.sql)  
**Даты:** [ADR 005](../../../../../project/decisions/005-org-close-date-last-day.md)

## Что внесено

Те же `org_real` Дрезден / Лейпциг / Хемниц. Convert не писали: смена вывески = новые периоды имён.

| Лицо | Период | Полка | Имя de |
|------|--------|-------|--------|
| `bezirk_dresden` | 1952-07-25 — 1990-12-31 | `bezirk` | Bezirk Dresden |
| | 1991-01-01 — 2008-07-31 | `regierungsbezirk` | Regierungsbezirk Dresden |
| | 2008-08-01 — 2012-02-29 | `direktionsbezirk` | Direktionsbezirk Dresden |
| `bezirk_leipzig` | то же | то же | Leipzig |
| `bezirk_chemnitz` | 1952-07-25 — 1953-05-09 | `bezirk` | Bezirk Chemnitz |
| | 1953-05-10 — 1990-05-31 | `bezirk` | Bezirk Karl-Marx-Stadt |
| | 1990-06-01 — 1990-12-31 | `bezirk` | Bezirk Chemnitz |
| | 1991-01-01 — 2008-07-31 | `regierungsbezirk` | Regierungsbezirk Chemnitz |
| | 2008-08-01 — 2012-02-29 | `direktionsbezirk` | Direktionsbezirk Chemnitz |

Серая зона 03.10–31.12.1990 оставлена на полке `bezirk`. Закрытие лиц — пакет `051`.

Повтор `048` идемпотентен. Повтор `043` после `048` не затирает note саксонских округов.

## Осмотр `/org`

Desktop `http://localhost:5176/org`. Поиск находит Regierungsbezirk Dresden, Direktionsbezirk Leipzig, периоды Хемница. Карточки трёх округов показывают новые полки. ЖЦ по-прежнему «лицо ещё существует». Потсдам без изменений: одна полка `bezirk` с 1952-07-25.

## Что сознательно не внесено

- земли 1990
- закрытие бранденбургских округов
- spin-off Лейпцига, приём Дрезденом крайсов Котбуса
- `part_of`
