# План: структура `org` — лицо, должности, `org_rel` (после Sweden_26-1210)

**Чат:** 26-1210_org_structure  
**Путь:** `docs/development/notes/chats/chat-plan/chat-plan-26-1210-org-structure.md`  
**Дата создания:** 2026-12-10  
**Последнее обновление:** 2026-12-15  
**Версия плана:** 0.1.19  
**Статус:** 🔶 in-progress — блок **3** ✅ (`032`–`034`); ★ → **0.1** матрица · ★ **5.1**

**Проект:** femaps  
**Задача registry:** `0006` (in-progress)  
**Стек:** `maps_db` / schema `org`  
**Сырьё:** [Sweden_26-1210](../../../../archive/chats/Sweden_26-1210.md) · [ER jpeg](../../../../archive/chats/Sweden_26-1210_er.jpeg) · [Sax_Peus_26-1211](../../../../archive/chats/Sax_Peus_26-1211.md) · [note schema-candidates](notes/note-26-1210-sweden-schema-candidates.md)  
**Куратор Sweden (имена):** [examples/Sweden.md](../../../../examples/Sweden.md) · `023` — **имена вне scope этого плана**  
**ADR:** [002-org-cti-real-temp](../../../../project/decisions/002-org-cti-real-temp.md) ✅ · [003-org-structure-party-position](../../../../project/decisions/003-org-structure-party-position.md) ✅ (draft ER v1)  
**Соседи:** [1124 / `0002`](chat-plan-26-1124-org-lifecycle.md) (ЖЦ, `part_of` seed) · [1029 / `0003`](chat-plan-26-1029-states-orgs.md) (полки `name_form`) · [1216 / `0007`](chat-plan-26-1216-web-ui.md) (веб-UI / ontoline — потребляет `org`, не меняет DDL)  

Легенда: ☐ pending · 🔶 in-progress · ✅ completed · ⏸ paused · ⛔ blocked.  
`★` — критический путь. `‖` — можно параллельно.

---

## 0. Цель

Зафиксировать и внедрить **следующий слой** модели после ЖЦ+имена:

1. **Лицо** — CTI `org_real` / `org_temp` + typed create/end (**принято**, ADR 002).  
2. **Должности и персоналии** — личные унии и учёт лиц отдельно от состава (`org_rel`).  
3. **`org_rel` + типизация** — lazy taxonomy `rel_type` от прецедентов, не схоластика заранее.

Имена (`org_name*` / matrix / `name_form`) считаем **работоспособными** — в этот план не входят (развитие UI-дерева — `0003`).

### Критерий закрытия (черновик)

1. ADR: границы Reor / rel / должность; CTI + каркас структуры. 🔶 (ADR 002 ✅ · ADR 003 ✅; матрица 0.1 — добить)  
2. Минимальный DDL должностей + composition/management (+ уния на данных). ✅ (`028`–`031`; org_rel legacy параллельно)  
3. Справочник/дерево type composition vs management (lazy) + UNIQUE v0. ✅ (★3.1–3.3 · `032`/`033`)  
4. ≥1 seed Sweden по связям/унии (не только имена) **или** явный отказ. ✅ (`029` уния; ★3.5 отказ SE-composition)  
5. Канон `docs/org` обновлён; сырьё не правит канон напрямую. ✅ (ЖЦ [1210](../../../../org/26-1210_org_lifecycle_cti.md) · структура [1215](../../../../org/26-1215_org_structure.md))  

### Вне scope

| Область | Почему |
|---------|--------|
| Доработка `org_name*` / matrix | признано достаточным |
| Полное дерево `name_form` UI (`1.1.3`) | задача `0003` |
| Полный классификатор всех возможных `rel_type` | только от прецедентов |
| OWL / отдельная онтология | как в итерации 0 |
| Геометрии / карта | другой контур |

---

## 0.1. Исходное состояние (факты)

| Контур | Сейчас |
|--------|--------|
| Лицо | CTI A applied (`024`–`027`); Reor* legacy до P6 |
| Имена | `018`–`023` ✅ |
| `org_rel` | v0: только `part_of`; UNIQUE(part, whole, type); effective VIEW |
| Должности / лица | **нет** в DDL |
| Sweden / Sax_Peus | имена ✅; унии/ЕС — examples; Sax_Peus → инварианты упаковки (без seed) |
| Глоссарий | [`docs/project/glossary.md`](../../../../project/glossary.md) + [`docs/org/glossary.md`](../../../../org/glossary.md) §G |

---

## 1. Принципы

1. Сырьё Sweden → note/ADR/канон; не reverse-engineer канон из чата.  
2. Lazy taxonomy: новый `rel_type` только от конфликта в прецеденте.  
3. Уния = связь **должностей** (`position_additional` и т.п.), не person и не `part_of` аппаратов (C006).  
4. Convert = same id; create/end не подменять должностями.  
5. Имена не трогаем в этом плане.  
6. Temp-иерархия сделок — через `org_rel` (note §7); absorbing только `org_real`.  
7. Правки порядка/состава — сначала дерево §2.

---

## 2. Дерево работ

```text
0. Структура org после Sweden_26-1210                 🔶
│
├─ 0. Границы контуров                                🔶 ★
│  ├─ 0.1 Матрица: Reor / rel / position / person       🔶 ★ (черновик note-26-1211 §3)
│  ├─ 0.2 ADR-002 CTI A + анти-микс                     ✅
│  └─ 0.3 Связь с 0002/0003 (что остаётся там)          ☐
│
├─ 1. Лицо: org vs org_real/org_temp                  ✅
│  ├─ 1.1 As-built ER (maps_db) + сверка со Sweden jpeg ✅
│  ├─ 1.2 Решение: принять target CTI A                 ✅
│  ├─ 1.3 Миграция CTI                                  ✅
│  │     · 1.3.1 План переноса данных (note)              ✅
│  │     · 1.3.2 DDL 024–027 / backfill / VERIFY          ✅
│  │     · 1.3.3 Legacy Reor* DROP (P6, отдельно)         ☐
│  └─ 1.4 Канон docs/org (26-1210 CTI)                  ✅
│
├─ 2. Должности, унии, персоналии                     🔶
│  ├─ 2.1 Контекст+схема: org+position (каркас)         ✅ ★ (ADR 003 · draft ER v1)
│  │     · living note C001–C010 · P-mgmt ✅                 ✅
│  │     · ER note+mmd · P-2.1b                             ✅
│  │     · person / hold — не в этом шаге                 ⏸
│  ├─ 2.1b Семантика ЕИО ↔ org + дожим унии             ✅ ★ (P-2.1b; Q15 v1; mgmt отложено)
│  ├─ 2.2 Персоналия: минимальная сущность person       ⏸ (позже)
│  ├─ 2.3 DDL + VIEW effective                          ✅ ★ (`028`–`031`; C010 P1t; org_rel legacy)
│  ├─ 2.4 Прецедент унии (Sweden–Norway)                ✅ ★ (`029` personal_union)
│  └─ 2.5 Анти-микс: уния ↛ part_of                     ✅ (ADR 003 + seed; 0 part_of SE↔NO)
│
├─ 3. org_rel и типизация                             ✅
│  ├─ 3.1 Корни taxonomy (напр. состав / в пакете)      ✅ ★ (`032` · P-3.1)
│  ├─ 3.2 Снять/ослабить UNIQUE; слои de_jure/de_facto  ✅ ★ (`033`)
│  ├─ 3.3 Листья от прецедентов (lazy)                  ✅ ★ (v0 достаточны; новые — только от конфликта seed)
│  ├─ 3.4 Seed: brandenburg⊂germany ‖ с 0002            ✅ ‖ (`034` unit 1871…1947)
│  └─ 3.5 Seed: Sweden part_of / уния-через-position    ✅ (уния=`029`; composition SE для унии/ЕС — отказ)
│
├─ 4. Оккупация / контроль                            ⏸
│  └─ 4.1 После стабилизации 2–3; кейс SCAP или AT      ☐
│
└─ 5. Приёмка                                         ☐
   ├─ 5.1 Чеклист §0                                    ☐ ★
   └─ 5.2 Task 0006 → completed; хвосты → новые задачи  ☐
```

**Ось:**

```text
блок 1–3 ✅ → 028–034 · канон 1215
         → ★ 0.1 матрица · ★ 5.1 · (блок 4 occupation ⏸)
(P6 DROP Reor*/org_rel legacy — по боли; person — позже)
```

**Сейчас ★:** ★ **0.1** матрица границ **или** ★ **5.1** приёмка.

---

## 3. Артефакты (ожидаемые)

| Путь | Роль |
|------|------|
| этот файл | план |
| [ADR 002](../../../../project/decisions/002-org-cti-real-temp.md) | CTI A + границы |
| [ADR 003](../../../../project/decisions/003-org-structure-party-position.md) | каркас · applied · канон 1215 ✅ |
| [`docs/project/glossary.md`](../../../../project/glossary.md) | корневой glossary |
| [`docs/org/glossary.md`](../../../../org/glossary.md) §G·§H | ЖЦ/CTI · структура |
| [26-1210_org_lifecycle_cti.md](../../../../org/26-1210_org_lifecycle_cti.md) | канон ER ЖЦ CTI ✅ |
| [26-1215_org_structure.md](../../../../org/26-1215_org_structure.md) | канон ER структуры ✅ · [org-structure.mmd](../../../../org/org-structure.mmd) |
| `scripts/sql/org/02x+` | DDL + seed миграции |
| [note target](notes/note-26-1210-org-lifecycle-target.md) | детали ER / упаковка |
| [note migration](notes/note-26-1210-org-cti-migration.md) | план переноса данных P0–P7 |
| [note Sax_Peus invariants](notes/note-26-1211-sax-peus-cti-invariants.md) | I1–I7 · без ALTER |
| [note position structure context](notes/note-26-1214-org-position-structure-context.md) | C### · чеклист ★2.1 |
| [note position structure ER](notes/note-26-1214-org-position-structure-er.md) | draft ER v1 ✅ |
| [org-position-structure-draft.mmd](notes/org-position-structure-draft.mmd) | Mermaid draft |

---

## 4. Следующий конкретный шаг

★ **0.1** матрица границ (Reor / rel / position / person) **или** ★ **5.1** чеклист приёмки.

---

## 5. Журнал

| Дата | Событие |
|------|---------|
| 2026-12-10 | План 0.1.0; task `0006`; стержень: лицо / должности / rel_type; имена вне scope; ★ → 0.1. |
| 2026-12-10 | Старт с блока **1**: as-built Mermaid с maps_db → `notes/note-26-1210-org-lifecycle-asbuilt.md`; план **0.1.1**; ★ → 1.1/1.2. |
| 2026-12-10 | Target ER: CTI real/temp + create/end без org_rel, Reor* сохранены → `org-lifecycle-target-real-temp.mmd`; план **0.1.2**; ★ → 1.2. |
| 2026-12-10 | Вариант **A**: с target снята «комета» `org_reor_*`; канон = create/end с FK на подклассы; Reor* → миграция; план **0.1.3**. |
| 2026-12-10 | Note §7: иерархия temp через `org_rel`; сверка Sweden + seed; план **0.1.4**. |
| 2026-12-10 | ★**1.2** ✅; ADR **002**; glossary project + org §G; ★ → **1.3**; план **0.1.5**. |
| 2026-12-10 | План переноса данных → `note-26-1210-org-cti-migration.md` (P0–P7, построчный seed); ★ → **1.3.2**; план **0.1.6**. |
| 2026-12-10 | Applied `024`–`027` на maps_db; VERIFY life≡org, 12+1 CTI; ★ → **1.4**; план **0.1.7**. |
| 2026-12-10 | ★**1.4** ✅: канон `26-1210_org_lifecycle_cti` + mmd; 1124 → legacy; ★ → **0.1**/2.1; план **0.1.8**. |
| 2026-12-11 | Сверка Sax_Peus: DDL без изменений; инварианты I1–I7 → note-26-1211 + канон §1.1 + ADR 002; ★0.1 🔶 черновик; план **0.1.9**. |
| 2026-12-11 | Приоритет: сначала ★**2.1**/2.2 (должность+персоналия в ER); ★0.1 закрывать после эскиза; план **0.1.10**. |
| 2026-12-14 | ★**2.1**: living note контекста org+position; person позже; C001 композиция/один слой; план **0.1.11**. |
| 2026-12-14 | C002: имена должностей по логике org_name*/matrix/туннели; reuse таблиц = Q06 (A\|B\|C). |
| 2026-12-14 | C003: `org_unit`; `org_rel` → composition(tree) / management(DAG); condominium; разные type-таксономии. |
| 2026-12-14 | C004: имена должности меняются во времени; тот же position id. |
| 2026-12-14 | C005: глава/суверен/ЕИО — management org↔head; не composition. |
| 2026-12-14 | C006: уния = должности (`position_additional`); подкласс sole head на интервале; не person. |
| 2026-12-14 | H: Q05 нет position у temp; Q06=B на эскиз; Q08 на чертеже; Q09 FK 0..1—0..*; Q13 head 1∶1 ± V1–V3. |
| 2026-12-14 | Черновик ER: note-26-1214-…-er + mmd (прецеденты Sweden/1029/rel); план **0.1.12**. |
| 2026-12-14 | C007: `org_condominium`⊂org; `org_condominium_org`; composition part=`org_party`; ревью целесоообразности — принято. |
| 2026-12-14 | C008: condo без composition-вышестоящего; управление через участие; management снаружи допустим. |
| 2026-12-14 | P-mgmt (proposed): management endpoints только org_real\|position; temp/condo вне; схема не менялась. |
| 2026-12-14 | C009: нач. связи дивизии → бат. связи + нач. связи бригад; management ≠ composition; ЕИО↔государство позже. |
| 2026-12-14 | C010: ацикличность management (CHECK + триггер по пересеч. датам); org_mgmt_endpoint в ER draft. |
| 2026-12-15 | ★**2.1** каркас: P-mgmt ✅; draft ER v1 принят; **ADR 003**; ★ → 2.1b или 2.3 DDL; план **0.1.13**. |
| 2026-12-15 | Разбор ★**2.1b**: P-2.1b — UNIQUE head на org_real; титулы=имена; уния=additional; DDL+seed SE/SE–NO; регенты=Q23. |
| 2026-12-15 | ★**2.1b** ✅ P-2.1b; applied **`028`**/`**029`**: head UK, SE 1973 names, norway, SE–NO personal_union; ★ → хвост 2.3/3.1; план **0.1.14**. |
| 2026-12-15 | ★**2.3** ✅ applied **`030`**/`**031`**: party/condo/composition/mgmt+C010; backfill; org_rel→composition copy; ★ → 3.1/канон; план **0.1.15**. |
| 2026-12-15 | Канон структуры: **`26-1215_org_structure`** + mmd; glossary §H; 1126→legacy; ★ → 3.1/0.1; план **0.1.16**. |
| 2026-12-15 | ★**3.1** предложения **P-3.1**: 2 дерева типов (не НАГ); composition internal/external(+fief)/transit; management command/staff_func. |
| 2026-12-15 | P-3.1 уточнение: типы ≠ name-контур (без туннелей); ВС состав = `unit`; labels по языкам опц. |
| 2026-12-15 | ★**3.1** ✅ P-3.1 accepted; applied **`032`**; part_of→unit; канон 1215 §1.1; ★ → 0.1/3.2; план **0.1.17**. |
| 2026-12-15 | ★**3.2** ✅ applied **`033`**: layer de_jure/de_facto; UNIQUE периодов; EXCLUDE overlap; ★ → 3.3/0.1; план **0.1.18**. |
| 2026-12-16 | Блок **3** ✅: ★3.3 lazy (без новых листьев); ★3.4 **`034`** brandenburg⊂germany; ★3.5 отказ SE-composition; ★ → 0.1/5.1; план **0.1.19**. |
