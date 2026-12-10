# План: жизненный цикл `org` и правопреемство (от `rgTax`)

**Чат:** 26-1124_01_org_lifecycle  
**Путь:** `docs/development/notes/chats/chat-plan/chat-plan-26-1124-org-lifecycle.md`  
**Дата создания:** 2026-11-24  
**Последнее обновление:** 2026-12-10  
**Версия плана:** 0.5.5  
**Статус:** 🔶 in-progress — ★ **3.3+** `part_of`; итер. **0.5 ✅** (1.8); `023` sweden ✅; связи v0 ✅; 2.4 ⏸  

**Проект:** femaps  
**Задача registry:** `0002` (in-progress)  
**Стек:** PostgreSQL 16 / PostGIS — `maps_db`, schema **`org`**, порт **5434** (геометрия не используется).  
**Источник каркаса:** MS SQL `FishEye` / `FishEye_prod_noM6`, `ags.rgTax*` / `rgTaxReor*` (Cursor DBHub).  
**Канон решений:** [docs/org/26-1124_org_lifecycle_iteration0.md](../../../../org/26-1124_org_lifecycle_iteration0.md)  
**ER ЖЦ:** [docs/org/26-1124_org_lifecycle_er.md](../../../../org/26-1124_org_lifecycle_er.md)  
**ER имён (1.8 база):** [docs/org/26-1127_org_name.md](../../../../org/26-1127_org_name.md)  
**ER имён (0.5 закрытие):** [docs/org/26-1203_org_names.md](../../../../org/26-1203_org_names.md) — `valid_to`, matrix  
**DAG титулов:** [docs/org/26-1127_name_form_title_tree.md](../../../../org/26-1127_name_form_title_tree.md)  
**DDL:** [scripts/sql/013_org_lifecycle.sql](../../../../../scripts/sql/org/013_org_lifecycle.sql)  
**Предыстория форм:** [sovereign_transformation.md](../../../../org/sovereign_transformation.md) · [sovereign_class_diagram.md](../../../../org/sovereign_class_diagram.md)  
**Соседний контур имён (полки):** [chat-plan-26-1029](chat-plan-26-1029-states-orgs.md) (задача `0003`) — фаза A `name_form` / ★1.1.3; **не** матрица титулов лица  
**Структура / должности / rel_type:** [chat-plan-26-1210-org-structure](chat-plan-26-1210-org-structure.md) (задача `0006`) — после Sweden_26-1210; имена вне того плана

Остальные разделы (§1, §3–§5) — **детализация** дерева §2. Правки **порядка и состава** сначала в §2.

---

## 0. Цель

Построить в schema `org` **реляционный жизненный цикл организации** (государство, позже соединения ВС и др.) по образцу `rgTax` / `rgTaxReor*`, с минимальной адаптацией:

- лицо `org` + способы создания/прекращения;  
- таблицы **правопреемства** (`org_reor_*`) как основа основ;  
- **преобразование не меняет id**;  
- **двусторонняя** целостность method↔Reor (вариант A);  
- расширение: ЖЦ+Reor → прецеденты **параллельно с** именами и длящимися связями → оккупация;  
  class-диаграмму синхронизировать **после** появления DDL имён/связей (не сразу после Reor).

### Критерий закрытия итерации 0

1. DDL лица, справочников и `org_reor_*` **применён** в `maps_db.org`. ✅  
2. Convert = same id зафиксирован в доке и схеме (нет `org_reor_trans`). ✅  
3. На данных: Австрия → Германия через `org_reor_acqui` (не только дата на лице). ✅  
4. Нет Membership / occupation / налоговых полей в этом DDL. ✅  

### Критерий закрытия итерации 0.5 (узел ★ 1.8) — ✅ 2026-12-03

1. База: периоды формулы + имена × язык × kind + опц. номер; стык с `name_form` (`018`/`019`, 26-1127). ✅  
2. Интервалы: `valid_to` NULL → LEAD + потолок; `valid_to` NOT NULL → явное сужение (`020`). ✅  
3. Представление: `org_name_matrix` / `org_name_matrix_all` (`021`). ✅  
4. Приёмка: `brandenburg` + `accept_num_demo` (`022`); seed `sweden` (`023`). ✅  
5. Канон чтения периодов имён — только matrix ([26-1203](../../../../org/26-1203_org_names.md) §7). ✅  

### Вне scope

| Область | Почему |
|---------|--------|
| Геопривязка, Martin | другой контур |
| VIEW `name_form` (26-1029) | соседний план |
| OWL как хранилище фактов | словарь позже; факты — SQL |
| ИНН/ИФНС/`rgTaxInd` | налоговый шум |
| `org.sovereign` | устаревшая; не трогать |

---

## 1. Стенд и доступ (детализация §2 / 1.9.1)

| Что | Где | Статус (2026-11-25) |
|-----|-----|---------------------|
| PostGIS | `10.7.0.3:5434` / `maps_db` / `maps_user` | ✅ TCP+auth OK (WG `vps-vpn`) |
| Localhost `:5434` | эта машина | ❌ нет контейнера |
| Schema `org` после apply | `org`, `org_*_method`, `org_reor_*` + прежние | ✅ 013 + seed JP |
| FishEye (образец) | `10.7.0.3:1433` / DBHub | ✅; переключение `./scripts/setup-cursor-mcp.sh fisheye` |
| DBHub → maps_db | `.cursor/mcp.json` remote | ✅ `setup-cursor-mcp.sh maps-db-remote` |
| `psql` на хосте | — | ❌; apply/seed через `node`+`pg` или DBeaver (nb-win) |

DSN remote: `postgresql://maps_user:maps_pass@10.7.0.3:5434/maps_db`.

---

## 2. Дерево работ

Легенда: ☐ не начато · 🔶 в работе · ✅ готово · ⏸ пауза.  
`★` — узел критического пути. `‖` — допустимо параллельно с соседним.

```text
1. Жизненный цикл org + правопреемство                         🔶
│
├─ 0. Решения и документы                                      ✅ 2026-11-24…25
│  ├─ 0.1 Канон итерации 0 (26-1124_org_lifecycle_iteration0)  ✅
│  ├─ 0.2 План чата (этот файл)                                ✅
│  ├─ 0.3 Извлечение rgTax* / Reor* через DBHub                ✅
│  ├─ 0.4 Связь с sovereign_* / эскизом org / 26-1106          ✅
│  ├─ 0.5 ER Postgres (26-1124_org_lifecycle_er)               ✅
│  ├─ 0.6 Именование: лицо `org`, спутники `org_*`             ✅ 2026-11-25
│  └─ 0.7 Целостность method↔Reor = вариант A                  ✅ 2026-11-25
│        · FK+DEFAULT как rgTax; deferred triggers лицо→ребро
│        · вариант B отклонён; API-функции — позже
│
├─ 1. Итерация 0 — DDL и apply                                 ✅ 2026-11-25
│  │   скрипт: scripts/sql/org/013_org_lifecycle.sql
│  ├─ 1.1 Справочники org_frm_method / org_trm_method          ✅
│  ├─ 1.2 Таблица org.org (frm/trm + даты + UK id+method)       ✅
│  ├─ 1.3 org_reor_acqui / merge / divis / separ               ✅
│  ├─ 1.4 Каркас сочетаний (*_acqu / *_merg)                   ✅
│  ├─ 1.5 Convert = same id (без Trans)                        ✅
│  ├─ 1.6 Deferred triggers assert_org_reor_consistency        ✅
│  ├─ 1.7 Seed AT→DE в 013 (1938-03-13, reor_acqui)            ✅
│  ├─ 1.8 Имена под org.id + матрица                           ✅ 2026-12-03 → итер. 0.5
│  │  │   стык name_form; ≠ дерево полок (26-1029 / 1.1.3)
│  │  │   база: 26-1127; закрытие: 26-1203
│  │  ├─ 1.8.1 ER org_name_form / org_name / org_num           ✅ 2026-11-27
│  │  │        · 26-1127; valid_from-only v0
│  │  ├─ 1.8.2 DDL + VIEW effective + seed DE/AT/JP            ✅ 2026-11-27
│  │  │        · 018_org_name.sql
│  │  ├─ 1.8.3 DAG титулов (княз./герц./mark/freistaat)        ✅ 2026-11-27
│  │  │        · 019: name_form + labels + edges
│  │  ├─ 1.8.4 Имена brandenburg на DAG                        ✅ 2026-11-27
│  │  │        · mark→electorate→kingdom→freistaat; full+short
│  │  ├─ 1.8.5 optional valid_to + *_effective                 ✅ 2026-12-03
│  │  │        · 020; LEAST(LEAD, valid_to); form.valid_to ⏸
│  │  ├─ 1.8.6 Матрица имён                                    ✅ 2026-12-03
│  │  │        · 021: org_name_matrix + matrix_all; открытый to NULL
│  │  ├─ 1.8.7 Приёмка num-revoke                              ✅ 2026-12-03
│  │  │        · 022 accept_num_demo; VERIFY brandenburg
│  │  ├─ 1.8.8 Seed sweden (org+имена, без rel)                ✅ 2026-12-03
│  │  │        · 023 + docs/examples/Sweden.md; язык sv
│  │  └─ 1.8.9 Документы / план                                ✅ 2026-12-03
│  │        · ★ → 3.3+
│  ├─ 1.9 Apply 013 на maps_db + VERIFY                        ✅ 2026-11-25
│  │  ├─ 1.9.1 TCP/auth maps_db @ 10.7.0.3:5434                ✅
│  │  ├─ 1.9.2 node/pg apply 013_org_lifecycle.sql             ✅
│  │  ├─ 1.9.3 VERIFY: austria trm=2.5.0 + acqui→germany       ✅
│  │  └─ 1.9.4 Негатив: сирота method без ребра → ошибка       ✅
│  └─ 1.10 Документы после apply (план/ER/канон)               ✅ 2026-11-25
│
├─ 2. Прецеденты на каркасе 0                                  🔶 ‖ копят
│  ├─ 2.1 Absorb AT→DE                                         ✅ 2026-11-25
│  ├─ 2.2 Convert: Япония — ЖЦ id                              ✅ 2026-11-25
│  │      · org.org japan frm=1.0, frm_date=0660-02-11 BC
│  ├─ 2.3 Линия kiev→vladimir→moscow                           ✅ 2026-11-26
│  │      · apply 014 OK; separ×2; acqui kiev/vladimir→moscow
│  ├─ 2.3b Бранденбургская линия (017)                         ✅ 2026-11-26
│  │      · saxon_east(929) Separ→brandenburg; Acqui Лужицы 1816
│  │      · prussia_duchy part_of brandenburg с 1701-01-18
│  │      · DivisAcqu север ВП → ussr 1945-08-02 (Польша позже)
│  ├─ 2.3+ Далее прецеденты (по мере имён/связей)              🔶 ‖
│  │      · brandenburg линия/имена — ✅ 017/019
│  │      · sweden имена — ✅ 023
│  └─ 2.4 Sync sovereign_class_diagram ↔ DDL                   ⏸ рано
│        · после закрытия 1.8 и org_rel / Membership
│
├─ 3. Длящиеся связи между org                                 🔶 v0 ✅
│  │   Membership / org_rel (часть–целое); ≠ Reor
│  ├─ 3.0 ER org_rel (26-1126_org_rel)                         ✅ 2026-11-26
│  ├─ 3.1 DDL 015 + apply; moscow ⊂ vladimir                   ✅ 2026-11-26
│  │      · valid_from/to NULL → effective из frm/trm
│  │      · VIEW org_rel_effective
│  ├─ 3.2 Анти-смешение absorb ≠ membership (в ER)             ✅
│  ├─ 3.3 prussia_duchy ⊂ brandenburg (в 017)                  ✅ 2026-11-26
│  └─ 3.3+ Далее: brandenburg⊂DE, Орда/ВКЛ, жёсткие CHECK      ☐ ‖
│
└─ 4. Оккупация / вертикаль контроля                           ⏸
   └─ 4.1 После связей; см. 26-1106                            ☐
```

**Ось дальше (не class sync):**

```text
ЖЦ Reor ✅  →  связи v0 ✅  →  имена ✅ (DDL+DAG+brandenburg)  →  ‖ num / 3.3+  →  2.4…
```

**Сейчас:** ‖ **1.8.5** `org_num` и/или **3.3+** `brandenburg`⊂`germany`.

---

## 3. Принципы (кратко)

1. **Правопреемство ≠ состав.** `org_reor_*` — смена ЖЦ; `org_rel` `part_of` — пока оба в составе (effective из ЖЦ при NULL дат).  
2. **Основа — Reor* + method на лице**; kind без ребра для absorb/merge/… недостаточен.  
3. **Двусторонняя целостность** — вариант A (ER §4.1).  
4. **`org` шире суверена**; `org_type` — позже.  
5. **convert = same id.**  
6. **`name_form`** — соседний контур полок UI, не кодирует absorb; **титулы лица** — `org_name*` (1.8).  
7. **Горизонт:** `frm=1.0` обрезает регресс предков; Separ — когда нужны два живых id.  
8. **Календарь A:** `frm_date`/`trm_date` только григориан (пролептический); исходник в `note`.  
9. **Интервалы имён/номеров:** `valid_to` — явное сужение; без него — цепочка LEAD + потолок.  
10. **Чтение периодов имён** — только `org_name_matrix` ([26-1203](../../../../org/26-1203_org_names.md) §7); `*_effective` — внутренние.  
11. Правки порядка — сначала дерево §2.

---

## 4. Артефакты

| Путь | Роль |
|------|------|
| [26-1124_org_lifecycle_iteration0.md](../../../../org/26-1124_org_lifecycle_iteration0.md) | канон итерации 0 (закрыта) |
| [26-1124_org_lifecycle_er.md](../../../../org/26-1124_org_lifecycle_er.md) | ER + матрица + прецеденты |
| [013_org_lifecycle.sql](../../../../../scripts/sql/org/013_org_lifecycle.sql) | DDL + triggers + seed AT/DE/JP |
| [014_org_precedents_kievan_line.sql](../../../../../scripts/sql/org/014_org_precedents_kievan_line.sql) | seed kiev/vladimir/moscow + Reor |
| [017_org_brandenburg_line.sql](../../../../../scripts/sql/org/017_org_brandenburg_line.sql) | seed saxon_east / brandenburg / prussia_duchy + rel + DivisAcqu→ussr |
| [26-1125_google_org_chat.md](../../../../archive/chats/26-1125_google_org_chat.md) | обсуждение непрерывности JP/Русь |
| [26-1126_google_org_chat.md](../../../../archive/chats/26-1126_google_org_chat.md) | аппаратный легитимизм: Бранденбург / Кенигсберг / Восточная марка |
| [sovereign_transformation.md](../../../../org/sovereign_transformation.md) | перечень форм |
| [sovereign_class_diagram.md](../../../../org/sovereign_class_diagram.md) | классы сегментов 1–3 |
| [26-1106_sovereign_relation_discussion.md](../../../../archive/chats/26-1106_sovereign_relation_discussion.md) | черновик Membership/оккупация |
| [26-1126_org_rel.md](../../../../org/26-1126_org_rel.md) | ER связей v0 |
| [015_org_rel.sql](../../../../../scripts/sql/org/015_org_rel.sql) | DDL `org_rel` + VIEW + seed |
| [26-1127_org_name.md](../../../../org/26-1127_org_name.md) | ER имён: форма × num × опц. строки; valid_from-only |
| [26-1127_name_form_title_tree.md](../../../../org/26-1127_name_form_title_tree.md) | DAG самоназваний: княз./герц./марка/Freistaat |
| [018_org_name.sql](../../../../../scripts/sql/org/018_org_name.sql) | DDL имён + VIEW + seed DE/AT/JP |
| [019_name_form_titles_brandenburg.sql](../../../../../scripts/sql/org/019_name_form_titles_brandenburg.sql) | seed DAG титулов + имена brandenburg |
| [26-1203_org_names.md](../../../../org/26-1203_org_names.md) | ER имён 0.5: valid_to + matrix |
| [020_org_names_valid_to.sql](../../../../../scripts/sql/org/020_org_names_valid_to.sql) | `valid_to` + `*_effective` |
| [021_org_name_matrix.sql](../../../../../scripts/sql/org/021_org_name_matrix.sql) | `org_name_matrix` + `org_name_matrix_all` |
| [022_org_accept_num.sql](../../../../../scripts/sql/org/022_org_accept_num.sql) | приёмка: `accept_num_demo` |
| [023_org_sweden_names.sql](../../../../../scripts/sql/org/023_org_sweden_names.sql) | Sweden: org+имена (без rel) |
| [docs/examples/Sweden.md](../../../../examples/Sweden.md) | канон разбора Швеции |

---

## 5. Следующий конкретный шаг

★ **3.3+** — `brandenburg` ⊂ `germany` (и др. `part_of`; жёсткие CHECK по мере нужды).  
**2.4** class sync — после накопления прецедентов связей.  
‖ **2.3+** — дальнейшие прецеденты ЖЦ по мере надобности.

---

## 6. Журнал

| Дата | Событие |
|------|---------|
| 2026-11-24 | Итерации; Reor* в 0; convert = same id; план 0.1.0 + канон; DBHub. |
| 2026-11-24 | ER-черновик; `sovereign` устаревший; план 0.1.1. |
| 2026-11-25 | Имена `org_*`; целостность A; DDL `013` + seed AT→DE; план 0.2.0. |
| 2026-11-25 | Postgres @ 10.7.0.3:5434 доступен; apply `013` OK; VERIFY AT→DE. |
| 2026-11-25 | §2 **Дерево работ** как в femsq; план 0.3.2. |
| 2026-11-25 | DBHub → maps_db; seed `japan` (660-02-11 BC); горизонт/Separ; итерация 0 закрыта; план 0.4.0. |
| 2026-11-26 | Календарь A; SQL `014` kiev/vladimir/moscow (kiev close упрощён); план 0.4.1. |
| 2026-11-26 | Apply `014` OK; VERIFY separ/acqui/assert; план 0.4.2. |
| 2026-11-26 | 2.4 отложен: сначала имена ‖ связи + прецеденты; план 0.4.3. |
| 2026-11-26 | `org_rel` v0: ER 26-1126 + apply `015`; moscow⊂vladimir effective OK; план 0.4.4; ★ → 1.8. |
| 2026-11-26 | Seed `ussr` + `moscow`⊂`ussr` (`016`); даты связи NULL → eff 1922–1991. |
| 2026-11-26 | Apply `017`: saxon_east/brandenburg/prussia_duchy; part_of 1701; DivisAcqu→ussr; план 0.4.5. |
| 2026-11-27 | ER имён 1.8 (26-1127): org_name_form→name/num; valid_from; num INT для ВС и гражданских; план 0.4.6. |
| 2026-11-27 | Apply `018` OK; seed full DE/AT/JP; план 0.4.7; ★ → 1.8.3 / 3.3+. |
| 2026-11-27 | Эскиз DAG титулов (+герцогства); покрытие brandenburg; план 0.4.8. |
| 2026-11-27 | Apply `019` OK; DAG + имена brandenburg 965…1947; план 0.4.9. |
| 2026-12-03 | ★**1.8.5–1.8.9 ✅**: `020` valid_to; `021` matrix; `022` accept_num; `023` sweden; итер. **0.5 закрыта**; план **0.5.5**; ★ → 3.3+. |
| 2026-12-03 | Matrix: `name_form_label`; `period_to_exclusive`/`inclusive`; открытый `to_*` NULL для живых org. |
| 2026-12-03 | Нумерация SQL сверена с origin: база имён = `018`/`019`; инкремент 0.5 = `020`–`023` (без коллизий с `017` brandenburg). |
| 2026-12-03 | Документация в git: 26-1203, examples/; план 0.5.5. |
