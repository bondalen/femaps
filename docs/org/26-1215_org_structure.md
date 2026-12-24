# ER: оргструктура — party / position / composition / management

**Статус:** **canon** · DDL applied на `maps_db` 2026-12-15…16 (`028`–`034`) · VERIFY seed OK  
**Последнее обновление:** 2026-12-24 (derived `eff_to` состава = последний день; seed `040`)  
**Решение:** [ADR 003](../project/decisions/003-org-structure-party-position.md)  
**План:** [chat-plan-26-1210-org-structure.md](../development/notes/chats/chat-plan/chat-plan-26-1210-org-structure.md) · задача `0006` · блок 3 ✅  
**Диаграмма:** [org-structure.mmd](org-structure.mmd)  
**Накопление:** [note-26-1214 … P-3.1](../development/notes/chats/chat-plan/notes/note-26-1214-org-position-structure-context.md)  
**Глоссарий:** [glossary.md](glossary.md) §H  

**ЖЦ (не смешивать):** [26-1210_org_lifecycle_cti.md](26-1210_org_lifecycle_cti.md).  
**Legacy parallel:** [26-1126_org_rel.md](26-1126_org_rel.md) — as-built `org_rel`; канон состава = `org_rel_composition`.  
**Вне объёма:** person/hold; occupation; туннели типов; DROP `org_rel` / Reor*.

---

## 1. Модель

| Слой | Роль |
|------|------|
| `org.kind` | `real` \| `temp` \| **`condominium`** |
| `org_party` | Shared PK: real ∪ temp; **composition.part** только отсюда |
| `org_condominium` | ⊂ org, **не** party; без штата; управление через членство |
| `org_condominium_org` | Членство party↔condo (даты) |
| `org_position` | Штат под **`org_real`** (`ord`, `valid_*`); не у temp/condo |
| `org_position_head` | Sole head / ЕИО; **UNIQUE(`org_real_id`)** |
| `org_position_additional` | Уния и пр. (`personal_union` v1) |
| `org_position_name*` | Титулы должности (паттерн org_name; полка `name_form.king`) |
| `org_rel_composition` | Состав (дерево): part→party, whole→org; type → `org_composition_type` |
| `org_composition_type` | TREE кодов (+ label по языку); **не** туннели/matrix |
| `org_mgmt_endpoint` | Endpoint management: `real` \| `position`; **суррогатный** `id` + UK(`endpoint_kind`,`ref_id`) |
| `org_rel_management` | Управление (DAG); C010; type → `org_management_type` |
| `org_management_type` | TREE кодов (+ label); отдельно от composition |

Имена **лица** (`org_name*`) не трогаем — [26-1203](26-1203_org_names.md).

### 1.1. Таксономия типов (★3.1 / P-3.1)

На рёбрах — только **assignable** листья (триггер).

**Composition**

```text
internal (¬assignable)
  unit              -- провинция⊂гос = дивизия⊂корпус (ВС не отдельный тип)
external (¬assignable)
  fief              -- лён
transit (¬assignable)
  transit_pack
  transit_part
```

**Management (v0)**

```text
command
staff_func
```

Бывший seed `part_of` на composition → **`unit`**. Legacy `org_rel.rel_type=part_of` не меняли.

### 1.2. Слои и периоды (★3.2)

| | Правило |
|--|---------|
| **`layer`** | `de_jure` \| `de_facto` (DEFAULT `de_jure`) на composition и management |
| **UNIQUE** | `(…, type, layer, valid_from)` **NULLS NOT DISTINCT** — несколько периодов / оба слоя |
| **EXCLUDE** | GiST: нет пересечения `[valid_from, valid_to)` на той же паре+type+layer (`btree_gist`) |

Параллельно de_jure + de_facto на тех же датах — **допустимо**. Пересечение двух de_jure — **нет**.

Хранимый `valid_to` на ребре — машинный half-open `[valid_from, valid_to)` для EXCLUDE.  
Derived `eff_to` в `org_rel_composition_effective`: если `valid_to` NULL — `least(trm)` участников = **последний день** жизни ([ADR 005](../project/decisions/005-org-close-date-last-day.md)). UI состава читает `eff_to` inclusive. Явных `valid_to` в текущем seed нет.

---

## 2. Анти-микс

| Не смешивать | Почему |
|--------------|--------|
| composition ↔ management | Дерево состава ≠ DAG управления (C009) |
| composition ↔ membership condo | Равноправные хозяева — `org_condominium_org` |
| уния ↔ `part_of` / composition | Уния = `org_position_additional` (две head) |
| head ↔ management-ребро | Наличие строки head **означает** ЕИО (H13 V1); ребро org↔head не обязательно |
| титул ↔ новая head | Смена король↔император = `org_position_name*` (C004) |
| temp/condo ↔ management endpoint | Endpoints только real\|position |
| create/end ↔ composition | ЖЦ — [1210](26-1210_org_lifecycle_cti.md) |

---

## 3. Инварианты (кратко)

1. **Head:** одна head-должность на `org_real` (`org_position_head_real_uk`).  
2. **Штат:** `org_position.org_real_id` → `org_real`; UNIQUE(`org_real_id`,`ord`).  
3. **Composition:** part ∈ party (condo не part); whole ∈ org (в т.ч. condo).  
4. **Management:** `from` управляет `to`; `CHECK(from≠to)`; триггер C010 — нет цикла по рёбрам с **пересекающимися** интервалами.  
5. **Endpoint:** не равен `org.id`/`position.id` напрямую — суррогат (пересечение последовательностей).  
6. **Party sync:** INSERT в `org_real`/`org_temp` → `org_party`; INSERT real/position → endpoint.  
7. **Type assignable:** на composition/management рёбрах нельзя ставить non-assignable корень (`internal` и т.п.).  
8. **Периоды/слои:** см. §1.2 (не один вечный UK на пару без дат).

---

## 4. SQL (applied)

| Пакет | Содержание |
|-------|------------|
| [`028_org_position_tables.sql`](../../scripts/sql/org/028_org_position_tables.sql) | position / head / additional / names + VIEW |
| [`029_org_sweden_norway_position_seed.sql`](../../scripts/sql/org/029_org_sweden_norway_position_seed.sql) | SE/NO head; титул 1973; `personal_union` |
| [`030_org_structure_party_rel.sql`](../../scripts/sql/org/030_org_structure_party_rel.sql) | party / condo / composition / mgmt + C010 |
| [`031_org_structure_party_rel_backfill.sql`](../../scripts/sql/org/031_org_structure_party_rel_backfill.sql) | backfill party/endpoints; copy `org_rel`→composition |
| [`032_org_rel_type_taxonomy.sql`](../../scripts/sql/org/032_org_rel_type_taxonomy.sql) | composition/management type trees + labels; part_of→unit |
| [`033_org_rel_layer_unique.sql`](../../scripts/sql/org/033_org_rel_layer_unique.sql) | `layer` de_jure/de_facto; UNIQUE периодов; EXCLUDE overlap |
| [`034_org_brandenburg_germany_composition.sql`](../../scripts/sql/org/034_org_brandenburg_germany_composition.sql) | brandenburg⊂germany unit 1871…1947 |

Индекс: [notes/sql/README](../development/notes/sql/README.md).

---

## 5. Прецеденты на данных

| Факт | Кодировка |
|------|-----------|
| Король Швеции (один id) | `org_position_head` + names до/после 1973-09-15 |
| SE–NO 1814-11-04…1905-10-26 | `org_position_additional` `personal_union`; **нет** composition SE↔NO |
| Kalmar / ЕС как part_of SE | **отказ** (★3.5); уния/членство ≠ composition |
| moscow ⊂ vladimir / ussr; prussia_duchy ⊂ brandenburg | `org_rel_composition` **`unit`** |
| brandenburg ⊂ germany | `unit` de_jure · eff 1871-01-18…1947-02-24 (`034`) |

### 5.1. Листья taxonomy (★3.3)

Листья v0 (`unit`, `fief`, `transit_*`, `command`, `staff_func`) **достаточны**. Новый код — только если прецедент-seed невыразим текущими (lazy). Sax_Peus transit / польский лён — при появлении seed, не заранее.

---

## 6. Хвосты

| Тема | Статус |
|------|--------|
| Taxonomy ★3.1–3.3 · layer ★3.2 · seed ★3.4/3.5 | ✅ блок 3 |
| Exclusion UNIQUE head во времени (Q16) | deferred |
| Регенты (Q23); person/hold | позже |
| DROP legacy `org_rel` | по боли (после потребителей) |
| Канон чтения composition vs `org_rel` UI | пока dual-read допустим |
| Матрица границ ★0.1 | план 0006 |
