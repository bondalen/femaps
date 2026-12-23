# Примеры институционального анализа

Разбор государств по методу корпоративно-правового / аппаратного легитимизма (непрерывность юрлица ≠ династия и ≠ смена вывески). Результаты используются как **кураторский** канон для seed в schema `org` (с явной меткой «отражено в БД»).

Сырые чаты сюда **не** кладём — только [`docs/archive/chats/`](../archive/chats/).

| Файл | Содержание | Отражение в БД |
|------|------------|----------------|
| [Sweden.md](Sweden.md) | Швеция с XII в.: одно юрлицо; политоним vs титул главы; унии / ЕС / Финляндия в таблицах 1–2 | v0: только `org` + имена — [`023_org_sweden_names.sql`](../../scripts/sql/org/023_org_sweden_names.sql); `org_rel` / Separ — позже |
| [Sachsen_26-1223.md](Sachsen_26-1223.md) | Мейсен → Саксония 965–1952: одно юрлицо; смена вывески без нового id. В конце файла — земля Бранденбург ГДР и вопрос 1815 | v0: `saxony` separ ← `saxon_east` 0965-05-20, имена, `end_simple` 1952-07-23 — [`037_org_saxony_seed.sql`](../../scripts/sql/org/037_org_saxony_seed.sql); округа 1952 / Бранденбург ГДР / `part_of` / 1815 `separ_acqu` — позже. Даты закрытия: [ADR 005](../project/decisions/005-org-close-date-last-day.md) |

**Сырьё (не канон):** [archive/chats/Sweden_26-1210.md](../archive/chats/Sweden_26-1210.md) (+ ER jpeg) — выжимка схемы: [note-26-1210-sweden-schema-candidates.md](../development/notes/chats/chat-plan/notes/note-26-1210-sweden-schema-candidates.md).

Модель имён и канон чтения периодов: [docs/org/26-1203_org_names.md](../org/26-1203_org_names.md).  
ЖЦ / Reor: [docs/org/26-1124_org_lifecycle_er.md](../org/26-1124_org_lifecycle_er.md).
