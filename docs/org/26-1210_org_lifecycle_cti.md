# ER: жизненный цикл `org` — CTI real/temp + typed create/end

**Статус:** **canon** · DDL applied на `maps_db` 2026-12-10 (`024`–`027`) · VERIFY seed OK  
**Последнее обновление:** 2026-12-24 (§2.1: stored `trm` seed `040`; конец `divis` матери пакета `2.8.1`)  
**Решение:** [ADR 002](../project/decisions/002-org-cti-real-temp.md) · даты [ADR 005](../project/decisions/005-org-close-date-last-day.md)  
**План:** [chat-plan-26-1210-org-structure.md](../development/notes/chats/chat-plan/chat-plan-26-1210-org-structure.md) · задача `0006` · ★1.4  
**Диаграмма:** [org-lifecycle-cti.mmd](org-lifecycle-cti.mmd)  
**Миграция:** [note-26-1210-org-cti-migration.md](../development/notes/chats/chat-plan/notes/note-26-1210-org-cti-migration.md)  
**Упаковка:** [note-26-1211-sax-peus-cti-invariants.md](../development/notes/chats/chat-plan/notes/note-26-1211-sax-peus-cti-invariants.md)  
**Глоссарий:** [glossary.md](glossary.md) §G  

**Предшественник (legacy as-built):** [26-1124_org_lifecycle_er.md](26-1124_org_lifecycle_er.md) — лицо + `org_reor_*` (таблицы ещё в БД до P6 DROP).  
**Вне объёма этого файла:** структура / должности — [26-1215](26-1215_org_structure.md); legacy `org_rel` — [26-1126](26-1126_org_rel.md); имена — [26-1203](26-1203_org_names.md).

---

## 1. Модель

| Слой | Роль |
|------|------|
| `org` | Суперкласс: `id`, `code`, `kind` ∈ {real, temp}; на переходе ещё `frm_*`/`trm_*` |
| `org_real` / `org_temp` | CTI-подклассы; дискриминаторы `create_type` / `end_type` (real) |
| `org_create_*` / `org_end_*` | **Канон записи** ЖЦ; роли FK → **`org_real`** |
| `org_life` | VIEW жизни из create/end (параллельно колонкам на `org`) |
| `org_frm_method` / `org_trm_method` | Справочники кодов ФНС (как в итерации 0) |
| `org_reor_*` | **Legacy read-only** до P6; не писать новые факты |

Упаковка иерархии temp-пакетов (сделки) — через **composition / `org_rel`** (канон состава: [1215](26-1215_org_structure.md); legacy `org_rel` ещё в БД), не через `absorbing → org_temp` в create (ADR 002 · migration note §7).

### 1.1. Инварианты упаковки (Sax_Peus / Sweden)

Детали и матрица границ: [note-26-1211-sax-peus-cti-invariants.md](../development/notes/chats/chat-plan/notes/note-26-1211-sax-peus-cti-invariants.md). Сырьё: [Sax_Peus_26-1211.md](../archive/chats/Sax_Peus_26-1211.md).

1. **Create/end:** spinning / divided / absorbing / … → только `org_real`.  
2. **Матрёшка temp:** только `org_rel` (не FK create на temp).  
3. **Один донор — одна ветка** create-temp в сделке; целые аппараты без своего temp — только rel под корнем.  
4. **Корень сделки:** absorbing = макро-реципиент (государство); срезы — leaf-temp с absorbing = провинция/уезд **или** раздача целых real через rel.  
5. **Изоляция дат:** распаковка сделки ≠ поздние адм. реформы (отдельные create/end).  
6. **Separ vs divis:** центр донора жив → `separ_*`; мать умирает → `divis_*` + `org_end_divis`.

---

## 2. Дискриминаторы и коды

| create_type (real) | frm | Таблица |
|--------------------|-----|--------|
| `simple` | `1.0` | `org_create_simple` |
| `convert` | `2.1` | `org_create_convert` |
| `merge` | `2.2` | `org_create_merge` (+ `org_create_merge_source`) |
| `divis` | `2.3` | `org_create_divis` |
| `separ` | `2.4` | `org_create_separ` |

| create_type (temp) | frm | Таблица |
|--------------------|-----|--------|
| `divis_acqu` | `2.6` | `org_create_divis_acqu` |
| `separ_acqu` | `2.7` | `org_create_separ_acqu` |
| `divis_merg` | `2.8` | `org_create_divis_merg` |
| `separ_merg` | `2.9` | `org_create_separ_merg` |

| end_type (real, 0..1) | trm | Таблица |
|-----------------------|-----|--------|
| `simple` | `0.0.0` | `org_end_simple` |
| `convert` | `2.1.0` | `org_end_convert` |
| `merge` | `2.2.0` | `org_end_merge` |
| `divis` | `2.3.0` или `2.6.1` / `2.8.1` (мать пакета) | `org_end_divis` |
| `acqui` | `2.5.0` | `org_end_acqui` |

Закрытие **temp:** `date_absorbed` (+ зеркало `trm` на `org` триггером `026`); отдельных `org_end_*` для temp нет.  
Даты temp хранятся **только** в строке create (на `org_temp` колонок дат нет).

**Convert** = тот же `org.id` (как итерация 0); на гос. прецедентах коды 2.1* часто не ставим (`japan` — имена).

### 2.1. Даты открытия и закрытия (ADR 005)

Квант — календарный день. Время суток не храним.

| Дата | Смысл |
|------|--------|
| Открытие (`event_date` create, `date_spun`, `frm_date`) | Первый день жизни |
| Закрытие (`event_date` end, `date_absorbed`, `trm_date`) | Последний день жизни |
| Если есть новое | Закрытие старого = крайний день, когда нового ещё нет |

Смена среди дня D: старое закрыто в D − 1, новое открыто в D.

Лицо существует на дату D:

```text
frm_date <= D AND (trm_date IS NULL OR trm_date >= D)
```

Имена: то же зерно — [26-1203](26-1203_org_names.md) §3.4. Машинный half-open допустим: исключительный конец = дата закрытия + 1 день.

VIEW имён с `038` читают `trm_date` как последний день жизни. Derived `eff_to` состава/`org_rel` при пустом `valid_to` — тот же последний день. Stored `trm` seed записаны `040` 2026-12-24 ([note](../development/notes/chats/chat-plan/notes/note-26-1224-trm-seed-review.md)).

---

## 3. SQL (applied)

| Пакет | Содержание |
|-------|------------|
| [`024_org_cti_tables.sql`](../../scripts/sql/org/024_org_cti_tables.sql) | `kind`, подклассы, create/end |
| [`025_org_cti_backfill.sql`](../../scripts/sql/org/025_org_cti_backfill.sql) | перенос seed из frm/trm + Reor* |
| [`026_org_cti_integrity.sql`](../../scripts/sql/org/026_org_cti_integrity.sql) | sync create/end → `org.frm/trm` |
| [`027_org_life_view.sql`](../../scripts/sql/org/027_org_life_view.sql) | VIEW `org.org_life` |
| [`040_org_close_date_last_day_seed.sql`](../../scripts/sql/org/040_org_close_date_last_day_seed.sql) | stored даты закрытия seed = последний день (ADR 005) |

Базовые справочники и seed лиц: `013`–`017`, `022`–`023` (без отмены).

---

## 4. Целостность (переходный контур)

1. Ровно одна create-строка на лицо; `create_type` согласован с подклассом.  
2. Не более одной end-строки на `org_real`; `end_type` NULL ↔ нет end-строки.  
3. Роли spinning/divided/absorbing/merged/source → только `org_real`.  
4. Пока живы потребители имён/rel: физические `frm_*`/`trm_*` на `org` синхронизируются из create/end (`026`).  
5. `org_reor_*` + deferred sync итерации 0 — **не источник правды** для новых записей; DROP — отдельный шаг P6.

Целевой Sweden-стиль составных FK `(org_id, create_type)` уже в DDL `024`.

---

## 5. Прецеденты на данных (после backfill)

| code | kind | create | end |
|------|------|--------|-----|
| `germany`, `japan`, `sweden`, … | real | simple / separ | см. seed |
| `austria` и др. с `2.5.0` | real | + | `end_acqui` |
| `prussia_duchy` | real | simple | `end_divis` (`2.6.1`) |
| `east_prussia_ussr` | **temp** | `divis_acqu` → ussr | закрыт `date_absorbed` |

Полная таблица: migration note §4.4.

---

## 6. Хвосты (не в этом каноне)

| Тема | Куда |
|------|------|
| DROP `org_reor_*` | migration P6 |
| DROP колонок `frm/trm` с `org`; потребители → `org_life` | P7 |
| `rel_type` transit_pack / transit_part | блок 3 плана `0006` (seed Sax_Peus) |
| Триггер I3 (уникальность донора) | по боли при seed |
| Должности / унии | блок 2 |
