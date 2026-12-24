# Примеры институционального анализа

Разбор государств по методу корпоративно-правового / аппаратного легитимизма (непрерывность юрлица ≠ династия и ≠ смена вывески). Результаты используются как **кураторский** канон для seed в schema `org` (с явной меткой «отражено в БД»).

Сырые чаты сюда **не** кладём — только [`docs/archive/chats/`](../archive/chats/).

| Файл | Содержание | Отражение в БД |
|------|------------|----------------|
| [Sweden.md](Sweden.md) | Швеция с XII в.: одно юрлицо; политоним vs титул главы; унии / ЕС / Финляндия в таблицах 1–2 | v0: только `org` + имена — [`023_org_sweden_names.sql`](../../scripts/sql/org/023_org_sweden_names.sql); `org_rel` / Separ — позже |
| [Sachsen_26-1223.md](Sachsen_26-1223.md) | Мейсен → Саксония 965–1952: одно юрлицо; смена вывески без нового id. В конце файла — Бранденбург-Провинция 1815–1952 и разбор округов 1990–2012 | v0: `saxony` [`037`](../../scripts/sql/org/037_org_saxony_seed.sql)+[`040`](../../scripts/sql/org/040_org_close_date_last_day_seed.sql); `brandenburg_province` [`042`](../../scripts/sql/org/042_org_brandenburg_province_seed.sql); раздел 1952 и округа [`043`](../../scripts/sql/org/043_org_1952_divis_bezirke.sql); Котбус `create_merge` и пакеты `divis_merg` [`045`](../../scripts/sql/org/045_org_1952_cottbus_divis_merg.sql) (`044` `separ_acqu` снят); округа Потсдам и Франкфурт [`046`](../../scripts/sql/org/046_org_1952_brandenburg_bezirke.sql). Решение: саксонские округа живут до 2012; Regierungsbezirk / Direktionsbezirk — разновидности округа, полки [`047`](../../scripts/sql/org/047_org_name_form_bezirk_varieties.sql); имена 1990–2008 [`048`](../../scripts/sql/org/048_org_sachsen_bezirke_names_1990.sql); закрытие 2012 [`051`](../../scripts/sql/org/051_org_2012_sachsen_bezirke_end_simple.sql) `end_simple`; полка Landesdirektion снята [`052`](../../scripts/sql/org/052_org_name_form_drop_landesdirektion.sql) (`049`/`050` сняты). Земли 1990, `part_of` / 1815 `separ_acqu` — позже. Даты: [ADR 005](../project/decisions/005-org-close-date-last-day.md) |

**Сырьё (не канон):** [archive/chats/Sweden_26-1210.md](../archive/chats/Sweden_26-1210.md) (+ ER jpeg) — выжимка схемы: [note-26-1210-sweden-schema-candidates.md](../development/notes/chats/chat-plan/notes/note-26-1210-sweden-schema-candidates.md).

Модель имён и канон чтения периодов: [docs/org/26-1203_org_names.md](../org/26-1203_org_names.md).  
ЖЦ / Reor: [docs/org/26-1124_org_lifecycle_er.md](../org/26-1124_org_lifecycle_er.md).
