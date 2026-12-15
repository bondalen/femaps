# Черновик ER: оргструктура `org_unit` + `position` + composition / management

**Дата:** 2026-12-14  
**Последнее обновление:** 2026-12-15 (канон [26-1215](../../../../../org/26-1215_org_structure.md) ✅)  
**Статус:** ✅ накопление · **superseded by canon** [26-1215](../../../../../org/26-1215_org_structure.md) · [org-structure.mmd](../../../../../org/org-structure.mmd)  
**Задача:** `0006` · ★ **2.1** / **2.1b** / **2.3** / **2.4**  
**ADR:** [003](../../../../../project/decisions/003-org-structure-party-position.md)  
**Контекст:** [note-26-1214-…-context.md](note-26-1214-org-position-structure-context.md)  
**Диаграмма (working):** [org-position-structure-draft.mmd](org-position-structure-draft.mmd)  
**SQL:** [`028`](../../../../../../scripts/sql/org/028_org_position_tables.sql)–[`031`](../../../../../../scripts/sql/org/031_org_structure_party_rel_backfill.sql)  
**Хвост:** taxonomy ★3.1; Q16/Q23; DROP legacy `org_rel`

---

## 1. Прецеденты → требования к схеме

| Прецедент | Источник | Что кодируем | Куда в ER |
|-----------|----------|--------------|-----------|
| Состав = дерево; управление = DAG (Роммель: Heer-tree vs OKW/двойное подчинение) | [26-1029](../../../../../archive/chats/26-1029_onto_and_db.md) | Разные контуры рёбер | `org_rel_composition` vs `org_rel_management` |
| `moscow` ⊂ `vladimir` / `ussr`; `prussia_duchy` ⊂ `brandenburg` | [26-1126](../../../../../org/26-1126_org_rel.md) | Длящийся part_of аппаратов | composition, type≈`part_of` (миграция с as-built `org_rel`) |
| Sweden–Norway 1814–1905: два юрлица, общий монарх, аппараты раздельно | [Sweden.md](../../../../../examples/Sweden.md) | Уния **не** part_of государств | `org_position_additional` (heads SE↔NO); два `org_real` + два `position_head` |
| Кальмарская уния: три королевства, один монарх; в example «Таблица 2» ошибочно как part_of | Sweden.md | **Анти-прецедент записи:** унию не класть в composition | additional между heads; composition NULL между SE/DK/NO как «членство в унии» |
| Регенты `riksföreståndare` при разрыве с датским королём | Sweden.md | Временная «голова» без смены юрлица | тот же `position_head` или смена holder (person позже); не новый org |
| Титул короля 1973: смена вывески должности, тот же id | Sweden.md | C004 | `org_position_name*` периоды |
| Политоним королевства ≠ титул главы | Sweden.md · seed `023` | Имена org и position раздельно | H06 = B |
| Канцлер, фогты, коллегии 1634 — штат под королевством | Sweden.md | Много position под одним real, один слой | `org_position` + `ord`; не position⊂position в composition |
| ЕИО/король один на королевство | C006 · чат | 1∶1 head | `org_position_head` (H13 V1) |
| Померания / уния≠состав | migration / target notes | Absorb/Separ ≠ уния | create/end vs additional |
| Temp-пакет Sax_Peus | note-26-1211 | Иерархия temp; доли/кондоминиумы в пакете | H05; membership temp (C007); transit Q12 |
| Коалиция ≠ государство | [glossary](../../../../../org/glossary.md) | Равноправный пучок без «госштата» | `org_condominium` |
| Кандидаты Sweden chat | [sweden-schema-candidates](note-26-1210-sweden-schema-candidates.md) | `org_position` / additional отдельно от состава | этот draft |

---

## 2. Решения черновика (зафиксированы для ER)

| Тема | Выбор в draft | Опирается на |
|------|---------------|--------------|
| Суперкласс management | **`org_mgmt_endpoint`**: real \| position (P-mgmt ✅) | C003 · C009 · C010 |
| Суперкласс composition.part | **`org_party`** = `org_real` ∪ `org_temp` (раб. имя; Q19) | **C007** |
| Штат | FK `org_position.org_real_id` → `org_real` NOT NULL | H09 · C001 |
| Порядок | `ord` UNIQUE `(org_real_id, ord)` | C001 |
| Глава | `org_position_head` 1∶1 + **UNIQUE(org_real_id)**; без management-ребра (V1) | H13 · P-2.1b |
| Уния | `org_position_additional` | C006 |
| Состав | TREE; **part** → `org_party`; **whole** → `org` (не position); типы свои | C003 · **C007** |
| Управление | DAG; endpoints → **real\|position** (P-mgmt); **ацикличность** (C010); типы другие | C003 · C009 · P-mgmt |
| Кондоминиум | **`org_condominium` ⊂ `org`** (не real); без штата; члены — **`org_condominium_org`** | **C007** |
| Имена должности | `org_position_name*` параллель | H06 B |
| Person | нет | scope |

**Не в этом draft:** occupation; полный taxonomy seed; DROP as-built `org_rel`; person/hold; обязательный `org_position_name_matrix`.

---

## 3. Таблицы (текст ER)

```text
org                          -- суперкласс лиц учёта (как сейчас + condominium)
org_party                    -- C007 / Q19: shared PK с org_real|org_temp
  id → org(id) PK
org_real     id → org_party
org_temp     id → org_party
org_condominium              -- C007: ⊂ org, НЕ ⊂ org_party/real; без position
  id → org(id) PK

org_condominium_org
  id bigserial PK
  condominium_id → org_condominium
  member_id      → org_party          -- real или temp (доля в передаче)
  valid_from / valid_to date
  -- инвариант: на срезе ≥2 member kind=real (Q17 ослабление при transfer)

org_mgmt_endpoint            -- P-mgmt / C010: только real|position (не temp, не condo)
  id BIGSERIAL PK            -- суррогат (org.id ∩ position.id)
  endpoint_kind text         -- 'real' | 'position'
  ref_id BIGINT              -- org_real.org_id | org_position.id; UK(kind,ref)

org_position → …; org_real_id → org_real NOT NULL; ord …
org_position_head …          -- H13 V1; ЕИО↔государство — позже
org_position_additional …    -- C006

org_rel_composition
  part_id  → org_party NOT NULL
  whole_id → org NOT NULL
  composition_type …
  -- TREE; condo не part

org_rel_management
  id bigserial PK
  from_id → org_mgmt_endpoint NOT NULL   -- кто управляет / выше в DAG
  to_id   → org_mgmt_endpoint NOT NULL   -- кем / ниже
  management_type text NOT NULL
  valid_from date NULL
  valid_to   date NULL
  CHECK (from_id <> to_id)              -- не сам собой (петля 1)
  -- ацикличность на пересекающихся интервалах — C010 / §3.2
```

### 3.1. Composition vs membership vs уния

| Факт | Кодировка |
|------|-----------|
| Территория/аппарат ⊂ государство | composition (party → party) |
| Территория ⊂ кондоминиум (один parent) | composition (party → condominium) |
| Равноправные хозяева кондоминиума | **`org_condominium_org`**, не composition |
| Передача доли участия | смена строк membership: real→temp→real |
| Личная уния корон | `org_position_additional` (C006) |
| Штат должностей | FK на `org_real`, не composition |
| Нач. связи → бат. / нач. связи бригад | management position→real / position→position (C009); ≠ composition |
| Запрет «рулить собой» | C010: нет петель и циклов в management |

### 3.2. Ацикличность management (предложение в схему · C010)

**Зачем:** management — DAG поперёк состава (C009); без защиты легко получить A→…→A («руководит сам собой»).

| Слой | Механизм | Статус draft |
|------|----------|--------------|
| **P0** | `CHECK (from_id <> to_id)` | обязательно |
| **P1** | BEFORE INSERT/UPDATE **триггер**: из `to_id` идти по исходящим management-рёбрам; если достижим `from_id` — REJECT | обязательно |
| **P1t** | Учитывать только рёбра, чьи `[valid_from, valid_to)` **пересекаются** с интервалом вставляемого (иначе смена командования во времени ложно даст «цикл») | обязательно при наличии дат |
| **P2** (опц.) | Таблица замыкания `org_rel_management_path (ancestor, descendant, eff_from, eff_to)` + отказ при `ancestor=descendant` | если триггер P1 станет дорогим |
| **P3** (не делать без прецедента) | Запрет «position управляет своим owner `org_real`» | слишком сильно для будущей главы/ЕИО; ЕИО отложено |

**Семантика стрелки (зафиксировать в DDL-комментарии):** `from` управляет `to` (from выше в DAG). Цикл = путь from ⇝ to ⇝ … ⇝ from.

**Псевдокод P1t:**

```text
on insert/update edge E(from, to, from_d, to_d):
  if from = to: reject
  walk queue from `to` along edges F where intervals_overlap(E, F)
  if visit `from`: reject
```

**Не смешивать:** циклы **composition** (там TREE / один parent) — отдельный инвариант; cycle-check management **не** смотрит composition-рёбра (нач. связи → батальон ⊂ дивизии — это не цикл management).

**Связь с org_unit:** вместо широкого `org_unit` = org|position для management — узкий **`org_mgmt_endpoint`** = real|position (P-mgmt). Старый `org_unit` с temp/condo — снять с management.

---

## 4. Карты прецедентов (seed-заготовки, не SQL)

### 4.1. Sweden–Norway уния

```text
org_real sweden, norway
position_head P_se (sweden, ord=1), P_no (norway, ord=1)
additional: primary=P_se, additional=P_no, type=personal_union,
            valid 1814-11-04 … 1905-10-26
composition между sweden и norway: НЕТ (вопреки Table 2 в example)
```

### 4.2. Титул короля SE 1973

```text
P_se тот же id
position_name: … «Sveriges, Götes och Vendes konung» valid_to 1973-09-15
               «Sveriges konung» valid_from 1973-09-15
```

### 4.3. As-built part_of → composition

```text
moscow ⊂ vladimir / ussr; prussia_duchy ⊂ brandenburg
→ строки org_rel_composition (миграция с org_rel)
```

### 4.4. Кондоминиум (C007; без конкретного seed)

```text
org_condominium C
org_real A, B          -- хозяева
org_condominium_org (C,A,…), (C,B,…)   -- ≥2 real
org_real H_holding
composition: part=H_holding, whole=C     -- одна связь вверх территории
-- НЕ: A part_of C, B part_of C
передача доли B→D: membership B|temp|D по датам (Q17)
```

---

## 5. Напряжения / развилки на следующем круге

| ID | Тема |
|----|------|
| Q08 / Q19 | `org_mgmt_endpoint` vs `org_party` vs бывший `org_unit` |
| C010 | Триггер P1t vs closure P2 при реализации DDL |
| Q16 | Смена head во времени |
| V2/V3 | head ∈ management без UNION |
| Q12 | Transit temp⊂temp vs membership temp |
| Q15 | Симметрия additional / Kalmar |
| Q17 | ≥2 real при transfer window |
| Q18 | Секретариат союза |
| Sweden Table 2 | Legacy: уния ≠ part_of |

---

## 6. Связь с as-built

| Сейчас | Draft |
|--------|-------|
| `org_rel` + `part_of` | → `org_rel_composition`; management с нуля |
| нет position | новые таблицы; person нет |
| `org_name*` | без изменения; рядом `org_position_name*` |
| CTI 024–027 | без изменения |

Миграция и ADR — после ревью draft, не в этом файле.
