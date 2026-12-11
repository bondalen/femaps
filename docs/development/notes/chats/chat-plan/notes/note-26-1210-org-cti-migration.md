# Note: план переноса данных as-built → CTI A (до apply DDL)

**Дата:** 2026-12-10  
**Задача:** `0006` · ★ **1.3** (проектирование; apply — после приёмки этого note)  
**План:** [chat-plan-26-1210-org-structure.md](../chat-plan-26-1210-org-structure.md)  
**Решение:** [ADR 002](../../../../../project/decisions/002-org-cti-real-temp.md)  
**Target:** [note-26-1210-org-lifecycle-target.md](note-26-1210-org-lifecycle-target.md)  
**As-built DDL:** [`013_org_lifecycle.sql`](../../../../../../scripts/sql/org/013_org_lifecycle.sql)

**Статус:** ✅ §10 A–D приняты по умолчанию · **P1–P4 applied** на maps_db (2026-12-10): `024`–`027`. P6/P7 не делались.

---

## 1. Цели и ограничения

| Цель | Как |
|------|-----|
| Сохранить все `org.id` / `code` | Никаких DELETE/REPLACE id |
| Не сломать имена и `org_rel` | Они FK на `org(id)`; даты жизни пока читают `org.frm_date`/`trm_date` |
| Перенести семантику Reor* | В typed create/end + CTI |
| Откатываемость | Фазы аддитивные; DROP Reor* / колонок — только после VERIFY |

**Не в этом переносе:** смена упрощений seed (kiev→moscow), Швеция-унии, матрёшка Саксонии, смена `rel_type`.  
Инварианты упаковки (сверка Sax_Peus, без DDL): [note-26-1211-sax-peus-cti-invariants.md](note-26-1211-sax-peus-cti-invariants.md).

---

## 2. Объём данных (факт maps_db)

13 лиц; рёбра: **acqui×4**, **separ×3**, **divis_acqu×1**; merge / divis / *merg / separ_acqu — пусто.  
Потребители дат на `org`: VIEW имён (`effective_to` ← `trm_date`), `org_rel_effective` (frm/trm участников).  
Целостность A: составные FK Reor↔(id, method) + deferred `ct_org_reor_sync` / `ct_reor_*_sync`.

---

## 3. Стратегия фаз (рекомендуемая)

```text
P0  Инвентарь + снимок VERIFY-запросов (этот note)
P1  DDL аддитивный: kind, org_real, org_temp, org_create_*, org_end_*
P2  Backfill CTI + create/end из frm/trm + Reor*  (одна транзакция / скрипт)
P3  Целостность B: триггеры create/end ↔ create_type/end_type; пока оставить frm/trm на org
P4  VIEW org_life (вычисляемые frm/trm) — параллельно колонкам; потребители не трогать
P5  Опц. VIEW-совместимости org_reor_* поверх create/end  ИЛИ  dual-read в отчётах
P6  После стабилизации: отключить deferred Reor-триггеры; DROP physical org_reor_*
P7  Позже (отдельный узел): перевести name/rel effective на org_life; DROP frm/trm с org
```

**Почему не сразу DROP колонок:** `015`/`018` effective и канон 1124 завязаны на физические даты; P7 — после ★1.4 канона.

**Почему не dual-write forever:** после P2 канон записи ЖЦ = create/end; колонки на `org` синхронизировать триггером **из** create/end (P3), пока живы потребители.

---

## 4. Правила backfill (P2)

### 4.1. Класс лица

| Условие | `kind` | Подкласс |
|---------|--------|----------|
| `frm_method IN ('2.6','2.7','2.8','2.9')` | `temp` | `org_temp` |
| иначе | `real` | `org_real` |

Сейчас temp только: **`east_prussia_ussr`** (id=12).

### 4.2. `create_type` / строка create

| `frm_method` | Таблица | Роли / даты |
|--------------|---------|-------------|
| `1.0` | `org_create_simple` | `event_date = frm_date` |
| `2.4` | `org_create_separ` | `spinning_id` ← `org_reor_separ.separable_id` где `separated_id = this`; `event_date = frm_date` |
| `2.3` | `org_create_divis` | из `org_reor_divis` (пусто) |
| `2.2` | `org_create_merge` (+ sources) | из `org_reor_merge` (пусто) |
| `2.6` | `org_create_divis_acqu` | из `org_reor_divis_acqu`: divided←divisible, absorbing←acquiring; `date_spun=frm_date`, `date_absorbed=trm_date` |
| `2.7`…`2.9` | соответствующие `*_acqu`/`*_merg` | аналогично (пусто) |
| иначе | STOP / ручной разбор | не должно быть в seed |

### 4.3. `end_type` / строка end (только `org_real`)

| `trm_method` | Таблица | Роли |
|--------------|---------|------|
| NULL | — | `end_type` NULL |
| `0.0.0` | `org_end_simple` | `event_date = trm_date` |
| `2.5.0` | `org_end_acqui` | `absorbing_id` ← `org_reor_acqui.acquiring_id` |
| `2.3.0` | `org_end_divis` | (пусто в seed) |
| `2.2.0` | `org_end_merge` | (пусто) |
| `2.6.1` | `org_end_divis` | мать пакета divis_acqu (`prussia_duchy`); факт частей — в temp create |
| `2.6.2`… на **temp** | не `org_end_*` | закрытие через `date_absorbed` / поля create-temp |
| `2.1.0` | convert end | в seed нет |

### 4.4. Построчный план seed

| id | code | kind | create | end |
|----|------|------|--------|-----|
| 1 | germany | real | simple @ 1871-01-18 | — |
| 2 | austria | real | simple @ 1918-11-12 | acqui → germany @ 1938-03-13 |
| 4 | japan | real | simple @ 0660-02-11 BC | — |
| 5 | kiev | real | simple @ 0862-09-08 | acqui → moscow @ 1793-04-24 |
| 6 | vladimir | real | separ ← kiev @ 0988-07-01 | acqui → moscow @ 1389-05-19 |
| 7 | moscow | real | separ ← vladimir @ 1263-11-14 | — |
| 8 | ussr | real | simple @ 1922-12-30 | simple @ 1991-12-26 |
| 9 | saxon_east | real | simple @ 0929-07-01 | acqui → brandenburg @ 1816-04-30 |
| 10 | brandenburg | real | separ ← saxon_east @ 0965-05-20 | simple @ 1947-02-25 |
| 11 | prussia_duchy | real | simple @ 1226-03-26 | **divis** @ 1945-08-02 |
| 12 | east_prussia_ussr | **temp** | divis_acqu {divided:11, absorbing:8} spun=absorbed=1945-08-02 | (закрыт датами temp) |
| 13 | accept_num_demo | real | simple @ 1900-01-01 | simple @ 1920-01-01 |
| 14 | sweden | real | simple @ 1164-08-05 | — |

---

## 5. DDL-пакеты (черновик имён)

Предлагаемая нумерация (после `023`):

| Файл | Содержание |
|------|------------|
| `024_org_cti_tables.sql` | `kind` на `org`; `org_real`/`org_temp`; все `org_create_*` / `org_end_*`; FK; без DROP |
| `025_org_cti_backfill.sql` | P2 по §4; идемпотентный WHERE NOT EXISTS |
| `026_org_cti_integrity.sql` | P3: sync create_type/end_type; опц. триггер «create/end → frm/trm на org» |
| `027_org_life_view.sql` | P4: `org_life` / переопределение витрины |
| позже `02x_org_reor_legacy_views.sql` | P5–P6 |

Каждый пакет: шапка COMMENT, VERIFY SELECT в комментарии, без паролей.

---

## 6. Целостность после переноса

**На переход (P3):**

1. CHECK/триггер: ровно одна create-строка, согласованная с `create_type`.  
2. Не более одной end-строки; NULL end_type ↔ нет end-строки.  
3. Пока Reor* живы: либо (а) оставить deferred sync Reor↔frm/trm и **добавить** sync create/end↔frm/trm, либо (б) после VERIFY backfill считать Reor* read-only и отключить запись в них. Рекомендация: **(б)** сразу после успешного P2 — приложение/seed больше не пишет в `org_reor_*`.  
4. Составные FK Reor* на `(id, method)` остаются валидны, пока колонки method на `org` заполнены.

**Целевой контур (после P6):** целостность A переносится на пары (org_id, create_type) / (org_id, end_type) как в Sweden CTI — отдельный подпункт ★1.3/1.4.

---

## 7. Риски и митигация

| Риск | Митигация |
|------|-----------|
| Расхождение Reor vs frm/trm в данных | Перед P2: VERIFY «каждый 2.4 имеет separ», «каждый 2.5.0 имеет acqui», «2.6 имеет divis_acqu» |
| Двойная правда create vs колонки | Триггер sync из create/end → org; запрет прямого UPDATE method без create (позже) |
| `org_rel` / имена смотрят на даты org | Не DROP колонок до P7; VIEW life сначала параллельно |
| Temp без end-таблицы | Явно: закрытие temp только датами пакета |
| Идемпотентность re-apply | NOT EXISTS по PK create/end; kind UPDATE только NULL→value |

---

## 8. VERIFY (чеклист перед/после P2)

**До:**

```sql
-- методы без ребра (ожидание 0 для 2.4 / 2.5.0 / 2.6*)
SELECT o.code, o.frm_method FROM org.org o
WHERE o.frm_method = '2.4' AND NOT EXISTS (
  SELECT 1 FROM org.org_reor_separ s WHERE s.separated_id = o.id);
-- аналогично trm 2.5.0 ↔ acqui; frm 2.6 ↔ divis_acqu mid
```

**После:**

- COUNT org = COUNT (real∪temp); пересечение real∩temp = 0.  
- У каждого org ровно одна create-строка.  
- Число end_acqui = число строк org_reor_acqui (4).  
- Число create_separ = число org_reor_separ (3).  
- east_prussia_ussr ∈ org_temp; prussia_duchy.end_type = divis.  
- Поблек: `SELECT code, frm_date, trm_date FROM org.org` ≡ проекция из create/end.  
- Smoke: `org_name_form_effective` / `org_rel_effective` без ошибок.

---

## 9. Порядок работ агента (когда скажете «apply»)

1. Прогнать VERIFY «до» на maps_db.  
2. Apply `024` → `025` → `026` (в одной сессии или по пакету с фиксацией note).  
3. VERIFY «после»; при провале — ROLLBACK/не коммитить транзакцию пакета.  
4. Обновить note apply + план ★1.3 статус.  
5. **Не** делать P6/P7 в том же заходе без отдельного ок.

---

## 10. Решения (принято 2026-12-10)

| # | Вопрос | Решение |
|---|--------|---------|
| A | Даты temp | Только в `org_create_*`; на `org_temp` дат нет |
| B | Таблицы convert | DDL пустые (`org_create_convert` / `org_end_convert`) |
| C | VIEW `org_reor_*` | Не делали; physical Reor* read-only (COMMENT) до P6 |
| D | Sync org←create/end | Триггеры в `026` |

### Apply log

| Пакет | Результат |
|-------|-----------|
| `024_org_cti_tables.sql` | OK |
| `025_org_cti_backfill.sql` | OK · 12 real + 1 temp; create/end = seed |
| `026_org_cti_integrity.sql` | OK · sync triggers |
| `027_org_life_view.sql` | OK · `org.org_life`; mismatch vs org = 0 |

---

## 11. Связь с планом

После **принятия** этого note (и ответов §10 при необходимости) — писать `024`+ и apply.  
★ **1.4** — заменить канон ER 1124 на CTI; glossary уже §G.
