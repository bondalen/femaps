# План: структура `org` — лицо, должности, `org_rel` (после Sweden_26-1210)

**Чат:** 26-1210_org_structure  
**Путь:** `docs/development/notes/chats/chat-plan/chat-plan-26-1210-org-structure.md`  
**Дата создания:** 2026-12-10  
**Последнее обновление:** 2026-12-10  
**Версия плана:** 0.1.8  
**Статус:** 🔶 in-progress — блок 1 лицо ✅; ★ → **0.1** матрица границ / далее **2.1**

**Проект:** femaps  
**Задача registry:** `0006` (in-progress)  
**Стек:** `maps_db` / schema `org`  
**Сырьё:** [Sweden_26-1210](../../../../archive/chats/Sweden_26-1210.md) · [ER jpeg](../../../../archive/chats/Sweden_26-1210_er.jpeg) · [note schema-candidates](notes/note-26-1210-sweden-schema-candidates.md)  
**Куратор Sweden (имена):** [examples/Sweden.md](../../../../examples/Sweden.md) · `023` — **имена вне scope этого плана**  
**ADR:** [002-org-cti-real-temp](../../../../project/decisions/002-org-cti-real-temp.md) ✅  
**Соседи:** [1124 / `0002`](chat-plan-26-1124-org-lifecycle.md) (ЖЦ, `part_of` seed) · [1029 / `0003`](chat-plan-26-1029-states-orgs.md) (полки `name_form`)  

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

1. ADR: границы Reor / `org_rel` / должность / персоналия; решение CTI. 🔶 (ADR 002 + канон 1210; матрица 0.1 добить)  
2. Минимальный DDL должностей (+ связь с персоналией) + 1 прецедент личной унии на данных. ☐  
3. Справочник/дерево `rel_type` (корни) + ≥2 листа от прецедентов; снят или уточнён UNIQUE v0 при необходимости. ☐  
4. ≥1 seed Sweden по связям/унии (не только имена) **или** явный отказ с причиной в каноне. ☐  
5. Канон `docs/org` обновлён; сырьё не правит канон напрямую. ✅ (ЖЦ CTI · ★1.4)  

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
| Лицо | **Решение:** CTI A (ADR 002); в БД пока as-built `org` + Reor* до ★1.3 |
| Имена | `018`–`023` ✅ |
| `org_rel` | v0: только `part_of`; UNIQUE(part, whole, type); effective VIEW |
| Должности / лица | **нет** в DDL |
| Sweden | org+имена; унии / ЕС / Финляндия — в example-таблицах, **не** в `org_rel` |
| Глоссарий | [`docs/project/glossary.md`](../../../../project/glossary.md) + [`docs/org/glossary.md`](../../../../org/glossary.md) §G |

---

## 1. Принципы

1. Сырьё Sweden → note/ADR/канон; не reverse-engineer канон из чата.  
2. Lazy taxonomy: новый `rel_type` только от конфликта в прецеденте.  
3. Личная уния ≠ `part_of` (аппарат раздельный).  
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
│  ├─ 0.1 Матрица: Reor / rel / position / person       ☐ ★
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
├─ 2. Должности, унии, персоналии                     ☐
│  ├─ 2.1 ER: org_position (+ additional / hold)        ☐ ★
│  ├─ 2.2 Персоналия: минимальная сущность person       ☐
│  ├─ 2.3 DDL + VIEW effective                          ☐
│  ├─ 2.4 Прецедент унии (Sweden–Norway и/или Померания) ☐ ★
│  └─ 2.5 Анти-микс: уния ↛ part_of                     ☐
│
├─ 3. org_rel и типизация                             ☐
│  ├─ 3.1 Корни taxonomy (напр. состав / в пакете)      ☐ ★
│  ├─ 3.2 Снять/ослабить UNIQUE; слои de_jure/de_facto  ☐
│  ├─ 3.3 Листья от прецедентов (lazy)                  ☐
│  ├─ 3.4 Seed: brandenburg⊂germany ‖ с 0002            ☐ ‖
│  └─ 3.5 Seed: Sweden part_of / уния-через-position    ☐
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
блок 1 ✅ → ★ 0.1 матрица границ → ★ 2.1 + 3.1 → прецеденты → ★ 5.1
(P6 DROP Reor* — по боли)
```

**Сейчас ★:** **`0.1`** — добить матрицу границ (ADR 002 черновик → note/канон) **или** старт ★ **2.1** ER должностей.

---

## 3. Артефакты (ожидаемые)

| Путь | Роль |
|------|------|
| этот файл | план |
| [ADR 002](../../../../project/decisions/002-org-cti-real-temp.md) | CTI A + границы |
| [`docs/project/glossary.md`](../../../../project/glossary.md) | корневой glossary |
| [`docs/org/glossary.md`](../../../../org/glossary.md) §G | термины ЖЦ/CTI |
| [26-1210_org_lifecycle_cti.md](../../../../org/26-1210_org_lifecycle_cti.md) | канон ER ЖЦ CTI ✅ |
| `scripts/sql/org/02x+` | DDL + seed миграции |
| [note target](notes/note-26-1210-org-lifecycle-target.md) | детали ER / упаковка |
| [note migration](notes/note-26-1210-org-cti-migration.md) | план переноса данных P0–P7 |

---

## 4. Следующий конкретный шаг

★ **0.1** — матрица Reor/create-end · rel · position · person (расширить ADR 002) **или** ★ **2.1** ER `org_position`.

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
