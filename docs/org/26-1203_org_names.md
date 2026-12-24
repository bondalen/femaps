# ER: имена под `org.id` (итерация 0.5)

**Статус:** итерация **0.5 закрыта** (1.8.5–1.8.9 ✅, 2026-12-03); seed **Sweden** (`023`).  
**База 1.8:** [26-1127_org_name.md](26-1127_org_name.md) · DDL [`018`](../../scripts/sql/org/018_org_name.sql) / [`019`](../../scripts/sql/org/019_name_form_titles_brandenburg.sql).  
**План:** [26-1124_01_org_lifecycle.md](../development/notes/chats/chat-plan/chat-plan-26-1124-org-lifecycle.md).  
**Инкремент 0.5:** [`020`](../../scripts/sql/org/020_org_names_valid_to.sql) `valid_to` · [`021`](../../scripts/sql/org/021_org_name_matrix.sql) matrix · [`022`](../../scripts/sql/org/022_org_accept_num.sql) accept · [`023`](../../scripts/sql/org/023_org_sweden_names.sql) sweden.  
**Полки UI:** соседний контур [`name_form`](README.md) / план 26-1029 ★1.1.3 — **не** эта матрица титулов.  
**ЖЦ / Reor:** [26-1124_org_lifecycle_er.md](26-1124_org_lifecycle_er.md). **Связи:** [26-1126_org_rel.md](26-1126_org_rel.md) (образец сужения границ).  
**Примеры анализа:** [docs/examples/](../examples/README.md).

### Сводка работ 2026-12-03 (имена)

| Тема | Результат |
|------|-----------|
| База в git | `018`/`019` (+ линия `017`); applied `maps_db` |
| Инкремент 0.5 | `020`–`023`; applied на `maps_db` |
| `valid_to` | сужение на `org_name` / `org_num`; effective = `LEAST(LEAD, valid_to)` |
| Матрица | `org_name_matrix`: периоды × языки; `name_form_label`; `period_to_exclusive` / `period_to_inclusive`; открытый конец NULL |
| Канон чтения | периоды/срезы имён — **только** matrix (§7) |
| Brandenburg | convert+бренд; 5 формул; VERIFY 15 строк (`017`/`019`) |
| accept_num_demo | отмена номера без смены имени (`022`) |
| Sweden | сквозной `kingdom` + sv; политоним ≠ титул главы ([Sweden.md](../examples/Sweden.md)) |

---

## 1. Объём

| Входит | Не входит |
|--------|-----------|
| период формулы `org_name_form` | дерево полок UI (туннели) |
| `org_name` full/short × язык | `org_reor_*` / `org_rel` |
| `org_num` (опционально) | языковое склонение номера (`5th`) — позже |
| VIEW `*_effective` (кирпичи) | `org_name_form.valid_to` (⏸ 1.8.2.3) |
| `valid_to` на `org_name` / `org_num` | |
| `org_name_matrix` / `org_name_matrix_all` | |

---

## 2. Таблицы

```text
org_name_kind          code PK  (full, short)
org_name_form
  id, org_id → org, name_form_id → name_form
  valid_from DATE NOT NULL
  UNIQUE (org_id, valid_from)
  -- valid_to пока нет (1.8.2.3 ⏸)

org_name
  org_name_form_id → org_name_form ON DELETE CASCADE
  language_code → language, kind_code → org_name_kind
  valid_from DATE NOT NULL
  valid_to   DATE NULL          -- явное сужение; NULL = по цепочке
  name
  UNIQUE (org_name_form_id, language_code, kind_code, valid_from)
  CHECK (valid_to IS NULL OR valid_to > valid_from)

org_num
  org_name_form_id → org_name_form ON DELETE CASCADE
  valid_from DATE NOT NULL
  valid_to   DATE NULL          -- отмена номера без смены имени
  value INT NOT NULL
  UNIQUE (org_name_form_id, valid_from)
  CHECK (valid_to IS NULL OR valid_to > valid_from)
```

Календарь дат — **вариант A** (ER ЖЦ §4.2): григорианские `DATE`.

---

## 3. Effective-интервал

Half-open **`[valid_from, effective_to)`**.

### 3.1. Цепочка по умолчанию (`valid_to` IS NULL)

| Слой | `chain_to` |
|------|------------|
| `org_name_form` | `LEAD(valid_from)` по `org_id`, иначе `org.life_exclusive_end(trm_date)` = `trm_date + 1` (ADR 005, `038`) |
| `org_name` | `LEAD(valid_from)` в `(form, lang, kind)`, иначе конец формы |
| `org_num` | `LEAD(valid_from)` в форме, иначе конец формы |

### 3.2. Явное сужение (`valid_to` NOT NULL)

Как у `org_rel`: хранимая граница **укорачивает** интервал, не удлиняет.

```text
effective_to = COALESCE( LEAST(chain_to, valid_to), parent_cap )
```

В Postgres `LEAST` / `GREATEST` **игнорируют NULL**: при `valid_to IS NULL` остаётся `chain_to`; при отсутствии следующего ряда — `valid_to` или потолок родителя.

| Правило | Смысл |
|---------|--------|
| `valid_to > valid_from` | CHECK; иначе пустой интервал |
| `valid_to` после `LEAD` | **зажимается** `LEAST` до `LEAD` (не удлиняет) |
| Отмена номера | `org_num.valid_to = дата снятия`; имя/форма без изменений |
| Смена 5→6 | новый ряд `valid_from`; у старого `valid_to` **не писать** |

Пробел `[valid_to, next)` по номеру — норма: склейка = полка ± `org_name` без num.

### 3.3. VIEW `*_effective` — внутренние кирпичи

`org_name_effective` / `org_num_effective` отдают `valid_from`, хранимый `valid_to`, вычисленный `effective_to` (**exclusive**).  
`org_name_form_effective` — без `valid_to` (пока).

**Не витрина:** для отчётов, UI и срезов «кто на дату» эти VIEW **не канон**. См. §7 (только matrix).

### 3.4. Зерно DATE и день события

Событие в календарный день D → `valid_from = D` у нового облика; последний день прежнего = **D − 1** (inclusive) = **D** (exclusive). Время суток на `DATE` не моделируем.

Дата закрытия лица — тот же последний день жизни: [ADR 005](../project/decisions/005-org-close-date-last-day.md) · [26-1210](26-1210_org_lifecycle_cti.md) §2.1. С `038` exclusive-конец жизни = `trm_date + 1`, `period_to_inclusive` последнего периода = `trm_date`.

---

## 4. Принципы

1. **convert = same id** — смена формулы/бренда = новый ряд `org_name_form` (+ имена), не новый `org`.  
2. **`org_name` не обязательна**, если хватает полки + `org_num`.  
3. **short** — не композит «полка+num»; полные титулы вроде *Königreich Preußen* — в `full`.  
4. **Номер** — целое; оформление `5.` / `5th` — правило языка при склейке (матрица).  
5. **`valid_to` — сужение**, не обязательный конец каждого ряда.  
6. **Чтение периодов имён/номеров — только `org_name_matrix`** (или обёртка над тем же ядром).  
7. Legacy `sovereign` / `sovereign_name_form` — **не трогать**.

---

## 5. Прецеденты в seed

| Seed | Содержание |
|------|------------|
| `018` | `austria` / `germany` / `japan` — full × языки |
| `017`+`019` | `saxon_east` → Separ `brandenburg`; Acqui; `prussia_duchy` ⊂ `brandenburg`; DivisAcqu → `ussr`; 5 периодов формул + имена Brandenburg |
| `022` | `accept_num_demo` — fixture: num=5 до 1910, имя без смены |
| `023` | `sweden` — сквозной `kingdom` + sv/en/de/ru; без org_rel ([Sweden.md](../examples/Sweden.md)) |
| `037` | `saxony` — mark→…→state; separ ← `saxon_east` ([Sachsen](../examples/Sachsen_26-1223.md)) |
| `042` | `brandenburg_province` — `province` 1815 / 1945, `state` 1947; не путать с `brandenburg` |
| `043` | округа 1952 на `bezirk`; Хемниц → Карл-Маркс-Штадт 1953 — имена |
| `047` | полки `regierungsbezirk` / `direktionsbezirk` ⊂ `bezirk` |
| `048` | саксонские округа: Chemnitz 1990-06-01; Regierungsbezirk 1991-01-01; Direktionsbezirk 2008-08-01 |
| `051` | саксонские округа: последний день Direktionsbezirk = 2012-02-29 |

Эталон сквозного политонима (`sweden`): один `kingdom` с 1164-08-05; matrix × sv/en/de/ru; `period_to_*` NULL (жив).

Эталон convert+бренда (`brandenburg`):

| valid_from | name_form | de full (кратко) |
|------------|-----------|------------------|
| 0965-05-20 | `mark` | Nordmark |
| 1157-06-11 | `mark` | Mark Brandenburg |
| 1356-01-10 | `electorate` | Kurfürstentum Brandenburg |
| 1701-01-18 | `kingdom` | Königreich Preußen |
| 1918-11-09 | `freistaat` | Freistaat Preußen → trm 1947-02-24 |

---

## 7. Матрица представления (`021`) — канон чтения

### 7.1. Правило проекта

| Задача | API |
|--------|-----|
| Периоды, срезы, отчёты, DBeaver «кто на дату», UI | **`org.org_name_matrix` / `org_name_matrix_all`** |
| Ввод фактов, отладка LEAD/LEAST | `org_name*` + `*_effective` (не витрина) |

Новый потребитель с тем же смыслом → расширить matrix или обёртку над тем же ядром; **не** плодить SELECT по сырым таблицам.  
Обязательный `valid_to` на каждом ряду **не** вводится: конец по цепочке + optional сужение (§3).

### 7.2. Контракт

```text
org.org_name_matrix(p_org text DEFAULT NULL)
  → org_id, org_code,
    period_from,
    period_to_exclusive,             -- half-open конец (машинный)
    period_to_inclusive,             -- exclusive - 1 day (для людей/отчётов)
    org_name_form_id,
    name_form_code,                  -- стабильный ключ
    name_form_label,                 -- COALESCE(ярлык L, code)
    language_code,
    num_value,
    full_name, short_name,
    display_line

org.org_name_matrix_all  =  SELECT * FROM org.org_name_matrix(NULL)
```

`p_org`: `code` | numeric `id` | `NULL`.

**Срез на дату D:**

```text
period_from <= D
AND (period_to_exclusive IS NULL OR period_to_exclusive > D)
-- эквивалент при закрытом конце:
-- period_from <= D AND period_to_inclusive >= D
```

Открытый конец (живой org без `trm`, нет следующей границы): `period_to_exclusive` / `period_to_inclusive` = NULL.

В отчётах показывать **`period_from` … `period_to_inclusive`** — стык соседних периодов не разделяет одну календарную дату.

**Полка × язык:** ярлык для `language_code` ряда; нет ярлыка → `name_form_code`.

### 7.3. VERIFY

**Brandenburg:** 5 периодов × de/en/ru = 15 строк.  
Курфюршество: `period_to_inclusive = 1701-01-17`; королевство с `1701-01-18`.  
Срез `1701-01-18` de: `kingdom` / Königreich / Königreich Preußen.

**accept_num_demo:**

| period_from … period_to_inclusive | num | de display |
|-----------------------------------|-----|------------|
| 1900-01-01 … 1909-12-31 | 5 | `5. Demoarmee` |
| 1910-01-01 … 1919-12-31 | — | `Demoarmee` |

---

## 8. Отложено

| Узел | Содержание |
|------|------------|
| 1.8.2.3 | `org_name_form.valid_to` — только при кейсе |
| дальше | ★ план → **3.3+** `brandenburg`⊂`germany` / 2.4 class sync |
