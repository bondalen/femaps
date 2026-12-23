# Раздел `org`: организации, ЖЦ, основы имён

Канон модели данных schema **`org`** (`maps_db`). Геометрии в `org` нет.

Сырьё и незакрытые обсуждения — в [`docs/archive/chats/`](../archive/chats/), не здесь.

## Статусы артефактов

| Статус | Значение |
|--------|----------|
| **canon** | Действующая модель / ER / applied DDL |
| **legacy** | Предыстория или as-built до смены канона; не источник новых фактов |
| **draft** | Вынесено в archive (не канон) |

### Canon

| Артефакт | Назначение |
|----------|------------|
| [glossary.md](glossary.md) | Термины (имена + §G ЖЦ + §H структура) |
| [ADR 002 CTI A](../project/decisions/002-org-cti-real-temp.md) | Решение: real/temp + create/end |
| [ADR 003 structure](../project/decisions/003-org-structure-party-position.md) | Каркас party/condo/position · applied `028`–`031` |
| [ADR 005 close date](../project/decisions/005-org-close-date-last-day.md) | Дата закрытия = последний день жизни; если есть новое — крайний день без нового |
| [26-1210_org_lifecycle_cti.md](26-1210_org_lifecycle_cti.md) | **Канон ЖЦ** CTI · [org-lifecycle-cti.mmd](org-lifecycle-cti.mmd) |
| [26-1215_org_structure.md](26-1215_org_structure.md) | **Канон структуры** · [org-structure.mmd](org-structure.mmd) |
| [26-1102_presentation_sketch.md](26-1102_presentation_sketch.md) | Эскиз UI de/en/ru v0: имена, туннели |
| [26-1127_org_name.md](26-1127_org_name.md) | ER имён (база 1.8) |
| [26-1127_name_form_title_tree.md](26-1127_name_form_title_tree.md) | DAG самоназваний |
| [26-1203_org_names.md](26-1203_org_names.md) | ER имён 0.5: канон чтения = `org_name_matrix` |

### Legacy (в этом каталоге)

| Артефакт | Примечание |
|----------|------------|
| [26-1126_org_rel.md](26-1126_org_rel.md) | As-built `org_rel` v0; **канон состава** → [1215](26-1215_org_structure.md) `org_rel_composition` |
| [26-1124_org_lifecycle_iteration0.md](26-1124_org_lifecycle_iteration0.md) | Решения итерации 0 (закрыта); сменена CTI A |
| [26-1124_org_lifecycle_er.md](26-1124_org_lifecycle_er.md) | As-built лицо + `org_reor_*` (таблицы до P6) |
| [sovereign_transformation.md](sovereign_transformation.md) | Перечень трансформаций; ЖЦ — 1210 / 1124 |
| [sovereign_class_diagram.md](sovereign_class_diagram.md) (+ svg) | Class-sketch |

### Draft → archive

| Было в org | Теперь |
|------------|--------|
| `26-1101_presentation_sketch` | [archive](../archive/chats/26-1101_presentation_sketch.md) |
| `26-1106_sovereign_relation_discussion` | [archive](../archive/chats/26-1106_sovereign_relation_discussion.md) |

### SQL (apply)

Каталог: [`scripts/sql/org/`](../../scripts/sql/org/). Индекс: [`docs/development/notes/sql/`](../development/notes/sql/README.md).

| Пакет | Содержание |
|-------|------------|
| `010`–`012` | `name_form` + edge_label + seed v0 |
| `013`–`017` | ЖЦ as-built + Reor* + rel + линии seed |
| `018`–`023` | имена, matrix, accept, sweden |
| `024`–`027` | **CTI** tables, backfill, sync, `org_life` |
| `028`–`031` | **Структура:** position/head/уния; party/condo; composition/mgmt |
| `032` | **Таксономия** composition/management type (+ labels) |
| `033` | **Слои** de_jure/de_facto + периоды (EXCLUDE) |
| `034` | Seed brandenburg⊂germany |
| `037` | Seed saxony (separ ← saxon_east, имена, конец 1952) |

### Планы / примеры / сырьё

| Путь | Роль |
|------|------|
| [chat-plan-26-1210-org-structure](../development/notes/chats/chat-plan/chat-plan-26-1210-org-structure.md) | CTI / должности / rel · `0006` |
| [chat-plan-26-1216-web-ui](../development/notes/chats/chat-plan/chat-plan-26-1216-web-ui.md) | Веб-UI / ontoline (читает `org`, не канон DDL) · `0007` |
| [chat-plan-26-1124](../development/notes/chats/chat-plan/chat-plan-26-1124-org-lifecycle.md) | План ЖЦ итерации 0 · `0002` |
| [chat-plan-26-1029](../development/notes/chats/chat-plan/chat-plan-26-1029-states-orgs.md) | План name_form · `0003` |
| [examples/](../examples/README.md) | Кураторские прецеденты (Sweden → `023`, Sachsen → `037`) |
| [archive/chats/](../archive/chats/README.md) | Сырьё |

**БД:** PostgreSQL / PostGIS `maps_db`, schema **`org`**.

---

## 1. Цель

1. Учитывать **организации** (`org`) с ЖЦ и правопреемством (CTI).  
2. Отделить **лицо** от **формулы имени** (`empire`, `reich`, …).  
3. Строить **разные деревья представления** имён (de / en / …) из одного графа.  
4. Состав / должности / управление — [26-1215](26-1215_org_structure.md); ВС — отдельный контур.

---

## 2. Принципы

| # | Принцип |
|---|--------|
| P1 | Основа имени ≠ государство. |
| P2 | Код/`id` вершины языконезависимы. |
| P3 | На смысловом уровне допустимо: **`reich` уже, чем `empire`**. |
| P4 | Иерархия для UI **относительно языка** и **вычисляется**. |
| P5 | Один `org` — много периодов формулы. |
| P6 | Структурные номера (`1.1.#2`) только на уровне представления. |
| P7 | ЖЦ: create/end ≠ composition ≠ уния ≠ management (ADR 002/003). |

---

## 3. Логическая модель (сжато)

```text
org (+ kind) → org_party → org_real | org_temp
            → org_condominium
org_create_* / org_end_* · org_life (VIEW)
org_position / head / additional / position_name*
org_rel_composition · org_rel_management (+ org_mgmt_endpoint)
name_form* / org_name* / org_name_matrix
org_rel (legacy parallel)
```

Имена UI: [26-1102_presentation_sketch.md](26-1102_presentation_sketch.md).  
ЖЦ: [26-1210_org_lifecycle_cti.md](26-1210_org_lifecycle_cti.md).  
Структура: [26-1215_org_structure.md](26-1215_org_structure.md).

---

## 4. Статус apply (кратко)

| Тема | Статус |
|------|--------|
| Итерация 0: лицо + `Reor*` | ✅ `013` · **legacy** ER [1124](26-1124_org_lifecycle_er.md) |
| CTI create/end + `org_life` | ✅ `024`–`027` · **canon** [1210](26-1210_org_lifecycle_cti.md) |
| Структура party/position/rel | ✅ `028`–`034` · **canon** [1215](26-1215_org_structure.md) |
| `org_rel` / `part_of` v0 | ✅ `015` · **legacy** parallel [1126](26-1126_org_rel.md) |
| Имена + matrix | ✅ `018`–`022` · [26-1203](26-1203_org_names.md) |
| Seed Sweden (org+имена+уния) | ✅ `023` + `029` + [Sweden.md](../examples/Sweden.md) |
| Seed Saxony (лицо+имена, без part_of / 1815) | ✅ `037` + [Sachsen_26-1223.md](../examples/Sachsen_26-1223.md) |
