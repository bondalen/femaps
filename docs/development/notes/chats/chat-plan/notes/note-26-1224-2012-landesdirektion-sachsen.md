# Note: слияние саксонских округов в Landesdirektion Sachsen, 2012

**Дата:** 2026-12-24  
**План:** [chat-plan-26-1216-web-ui.md](../chat-plan-26-1216-web-ui.md) · узел **4.6.2.15.4** · задача **`0007`**  
**Снято:** [`049`](../../../../../scripts/sql/org/049_org_name_form_landesdirektion.sql) пакетом [`052`](../../../../../scripts/sql/org/052_org_name_form_drop_landesdirektion.sql); [`050`](../../../../../scripts/sql/org/050_org_2012_landesdirektion_sachsen.sql) пакетом [`051`](../../../../../scripts/sql/org/051_org_2012_sachsen_bezirke_end_simple.sql)  
**Действующее закрытие:** [note-26-1224-2012-sachsen-bezirke-end-simple.md](note-26-1224-2012-sachsen-bezirke-end-simple.md)

## Что снято

Пакет `049` сеял полку `admin_unit` → `landesdirektion`. Пакет `050` сеял три округа `end_merge` 2012-02-29 в `landesdirektion_sachsen` и само лицо `create_merge` 2012-03-01.

Landesdirektion — орган земли, не территориальный округ и не полка этого среза. Действующая модель: простое закрытие округов (`051`), полка снята (`052`). Повтор `049` / `050` ничего не пишет.
