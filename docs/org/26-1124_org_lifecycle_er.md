# ER: жизненный цикл `org` и правопреемство (итерация 0)

**Статус:** **legacy as-built** (с 2026-12-10). Канон записи ЖЦ — [26-1210_org_lifecycle_cti.md](26-1210_org_lifecycle_cti.md) (CTI + create/end).  
Таблицы `org_reor_*` ещё в БД (read-only до P6 DROP); справочники frm/trm и seed лиц сохранены.  
**План чата (история):** [26-1124](../development/notes/chats/chat-plan/chat-plan-26-1124-org-lifecycle.md)  
**Канон решений итерации 0:** [26-1124_org_lifecycle_iteration0.md](26-1124_org_lifecycle_iteration0.md)  
**Источник каркаса:** MS SQL `FishEye_prod_noM6` / `ags.rgTax*` / `ags.rgTaxReor*` (снято 2026-11-24).  
**Прецеденты Русь:** [26-1125_google_org_chat.md](../archive/chats/26-1125_google_org_chat.md).

**Объём этого документа (архив модели):** лицо + frm/trm + `org_reor_*`.  
**Имена под `org`:** [26-1127_org_name.md](26-1127_org_name.md) · [26-1203_org_names.md](26-1203_org_names.md).  
**Вне объёма:** Membership ([26-1126_org_rel.md](26-1126_org_rel.md)); legacy `org.sovereign` не трогаем.

---

## 1. Решения по именованию

**Правило:** имена таблиц ЖЦ начинаются с префикса **`org_`** (плюс уточнение); лицо — `org` (полное имя `org.org`).  
Колонки: `snake_case`, без повторного префикса таблицы.

| Postgres (`org.*`) | Источник FishEye |
|--------------------|------------------|
| `org` | `rgTaxMnStRegNum` без налогов/региона/`og` |
| `org_frm_method` | `rgTaxLgEntFrmMtd` |
| `org_trm_method` | `rgTaxLgEntTrmMtd` |
| `org_reor_acqui` | `rgTaxReorAcqui` |
| `org_reor_merge` | `rgTaxReorMerge` |
| `org_reor_divis` | `rgTaxReorDivis` |
| `org_reor_separ` | `rgTaxReorSepar` |
| `org_reor_divis_acqu` | `rgTaxReorDivisAcqu` |
| `org_reor_separ_acqu` | `rgTaxReorSeparAcqu` |
| `org_reor_divis_merg` | `rgTaxReorDivisMerg` |
| `org_reor_separ_merg` | `rgTaxReorSeparMerg` |
| — (нет таблицы) | `rgTaxReorTrans` → у нас **convert = same id** |

- Суррогатный `org.id` (`bigint`), человеческий `org.code` (`text`, UNIQUE).  
- Сочетания 2.6–2.9 — **пустой каркас** таблиц сразу; наполнять по кейсам.  
- Согласовано 2026-11-25: префикс `org_` на таблицах-спутниках.

---

## 2. Снятая структура источника (сжато)

### 2.1. Лицо `ags.rgTaxMnStRegNum`

PK источника: `(SignYY, TaxRegion, RecNum)` → поле `rtmsrnCode` (ОГРН, 13).  
Для ЖЦ существенны: `FrmMtd`+`FrmDate` (NOT NULL), `TrmMtd`+`TrmDate` (NULL).  
Не переносим: TaxRegion, TaxType, `og`, DateAssign и пр.

### 2.2. Справочники (коды ФНС, как в FishEye)

| frm | смысл | trm | смысл |
|-----|--------|-----|--------|
| `1.0` | создание с нуля | `0.0.0` | ликвидация без преемника |
| `2.1` | преобразование (создание) | `2.1.0` | преобразование (прекращение) |
| `2.2` | слияние → новое | `2.2.0` | ушёл в слияние |
| `2.3` | разделение → новое | `2.3.0` | разделён |
| `2.4` | выделение → новое | `2.5.0` | присоединён |
| `2.6`…`2.9` | сочетания (промежуточные id) | `2.6.*`…`2.9.0` | сочетания |

Исторические коды `1.з` / `2.г` (до 01.07.2002) в seed итерации 0 **не обязательны**.

### 2.3. Базовые Reor* (колонки + DEFAULT method)

| Таблица | PK | Роли | DEFAULT method |
|---------|-----|------|----------------|
| `rgTaxReorAcqui` | `rAcquired` | acquired → acquiring | acquired_trm=`2.5.0` |
| `rgTaxReorMerge` | `rMergerable` | mergerable → merged | mergerable_trm=`2.2.0` |
| `rgTaxReorDivis` | (divisible, divided) | old dies / new born | divisible_trm=`2.3.0`, divided_frm=`2.3` |
| `rgTaxReorSepar` | (separable, separated) | parent жив / new born | separated_frm=`2.4` |

Паттерн целостности источника: составной FK `(id, method)` → `(MnStRegNum…, FrmMtd|TrmMtd)` плюс DEFAULT на колонке ребра. В Postgres — то же через `UNIQUE (id, frm_method)` / `UNIQUE (id, trm_method)` на `org.org`.

### 2.4. Сочетания (каркас)

| Таблица | Смысл | DEFAULT |
|--------|--------|---------|
| `DivisAcqu` | разделение + присоединение к существующему | 2.6 / 2.6.1 / 2.6.2 |
| `SeparAcqu` | выделение + присоединение | 2.7 / 2.7.0 |
| `DivisMerg` | разделение + слияние в новое | 2.8.* + merged frm `2.2` |
| `SeparMerg` | выделение + слияние в новое | 2.9.* + merged frm `2.2` |

---

## 3. ER Postgres (предложение)

```mermaid
erDiagram
  org_frm_method {
    text code PK
    text name
    text note
  }
  org_trm_method {
    text code PK
    text name
    text note
  }
  org {
    bigint id PK
    text code UK
    text note
    text frm_method FK
    date frm_date
    text trm_method FK "nullable"
    date trm_date "nullable"
  }

  org_reor_acqui {
    bigint acquired_id PK "FK org"
    text acquired_trm "DEF 2.5.0"
    bigint acquiring_id FK
  }
  org_reor_merge {
    bigint mergerable_id PK "FK org"
    text mergerable_trm "DEF 2.2.0"
    bigint merged_id FK
  }
  org_reor_divis {
    bigint divisible_id PK
    text divisible_trm "DEF 2.3.0"
    bigint divided_id PK
    text divided_frm "DEF 2.3"
  }
  org_reor_separ {
    bigint separable_id PK
    bigint separated_id PK
    text separated_frm "DEF 2.4"
  }

  org_reor_divis_acqu {
    bigint divisible_id PK
    text divisible_trm "DEF 2.6.1"
    bigint divided_acqu_id PK
    text divided_acqu_frm "DEF 2.6"
    text divided_acqu_trm "DEF 2.6.2"
    bigint acquiring_id FK
  }
  org_reor_separ_acqu {
    bigint separable_id PK
    bigint separated_acqu_id PK
    text separated_acqu_frm "DEF 2.7"
    text separated_acqu_trm "DEF 2.7.0"
    bigint acquiring_id FK
  }
  org_reor_divis_merg {
    bigint divisible_id PK
    text divisible_trm "DEF 2.8.1"
    bigint divided_merg_id PK
    text divided_merg_frm "DEF 2.8"
    text divided_merg_trm "DEF 2.8.2"
    bigint merged_id FK
    text merged_frm "DEF 2.2"
  }
  org_reor_separ_merg {
    bigint separable_id PK
    bigint separated_merg_id PK
    text separated_merg_frm "DEF 2.9"
    text separated_merg_trm "DEF 2.9.0"
    bigint merged_id FK
    text merged_frm "DEF 2.2"
  }

  org_frm_method ||--o{ org : frm
  org_trm_method ||--o{ org : trm

  org ||--o| org_reor_acqui : "acquired (trm=absorb)"
  org ||--o{ org_reor_acqui : acquiring

  org ||--o| org_reor_merge : "mergerable (trm=merge-out)"
  org ||--o{ org_reor_merge : merged

  org ||--o{ org_reor_divis : "divisible (trm=split)"
  org ||--o{ org_reor_divis : "divided (frm=split)"

  org ||--o{ org_reor_separ : "separable (жив)"
  org ||--o{ org_reor_separ : "separated (frm=spin-off)"

  org ||--o{ org_reor_divis_acqu : divisible
  org ||--o{ org_reor_divis_acqu : divided_acqu
  org ||--o{ org_reor_divis_acqu : acquiring

  org ||--o{ org_reor_separ_acqu : separable
  org ||--o{ org_reor_separ_acqu : separated_acqu
  org ||--o{ org_reor_separ_acqu : acquiring

  org ||--o{ org_reor_divis_merg : divisible
  org ||--o{ org_reor_divis_merg : divided_merg
  org ||--o{ org_reor_divis_merg : merged

  org ||--o{ org_reor_separ_merg : separable
  org ||--o{ org_reor_separ_merg : separated_merg
  org ||--o{ org_reor_separ_merg : merged
```

---

## 4. Правила на схеме

1. **convert** — таблицы `org_reor_trans` нет; тот же `org.id`, меняются только имена (итерация 0.5 / соседний `name_form`).  
2. **Составные FK** (как в `rgTax`): например `org_reor_acqui (acquired_id, acquired_trm) → org (id, trm_method)`.  
3. **DEFAULT method** на колонках рёбер — коды из §2.3–2.4.  
4. **UK на лице** для целей FK: `UNIQUE (id, frm_method)`, `UNIQUE (id, trm_method)`.  
5. **Сочетания** — пустой каркас сразу; наполнять по прецедентам.  
6. **`org.sovereign`** — не изменять; новый контур — с нуля.  
7. **Двусторонняя целостность method ↔ Reor** — вариант **A** (2026-11-25):  
   - ребро → лицо: составной FK + DEFAULT (как FishEye);  
   - лицо → ребро: `CONSTRAINT TRIGGER … DEFERRABLE INITIALLY DEFERRED` (см. §4.1);  
   - вариант B (method только из ребра) для итерации 0 **отклонён**;  
   - SQL-функции API (`org_absorb` / …) — позже, дополнением, не заменой ограничений.

DDL: [`scripts/sql/org/013_org_lifecycle.sql`](../../scripts/sql/org/013_org_lifecycle.sql).

### 4.1. Матрица «method требует ребра»

| Method на `org` | Обязательное ребро |
|-----------------|-------------------|
| frm `1.0` | — |
| frm `2.2` | `org_reor_merge` как **merged** |
| frm `2.3` | `org_reor_divis` как **divided** |
| frm `2.4` | `org_reor_separ` как **separated** |
| frm `2.6` | `org_reor_divis_acqu` как **divided_acqu** |
| frm `2.7` | `org_reor_separ_acqu` как **separated_acqu** |
| frm `2.8` | `org_reor_divis_merg` как **divided_merg** |
| frm `2.9` | `org_reor_separ_merg` как **separated_merg** |
| trm `0.0.0` | — |
| trm `2.2.0` | `org_reor_merge` как **mergerable** |
| trm `2.3.0` | `org_reor_divis` как **divisible** |
| trm `2.5.0` | `org_reor_acqui` как **acquired** |
| trm `2.6.1` | `org_reor_divis_acqu` как **divisible** |
| trm `2.6.2` | `org_reor_divis_acqu` как **divided_acqu** |
| trm `2.7.0` | `org_reor_separ_acqu` как **separated_acqu** |
| trm `2.8.1` | `org_reor_divis_merg` как **divisible** |
| trm `2.8.2` | `org_reor_divis_merg` как **divided_merg** |
| trm `2.9.0` | `org_reor_separ_merg` как **separated_merg** |
| trm `2.1.0` / frm `2.1` | — (convert = same id; Trans нет) |

Триггеры **DEFERRABLE INITIALLY DEFERRED**: в одной транзакции допустимы `INSERT org` затем `INSERT org_reor_*`; проверка — на `COMMIT`.  
DELETE/UPDATE ребра не должен оставлять method на лице без соответствующего ребра (и наоборот).

### 4.2. Календарь дат (`frm_date` / `trm_date`) — вариант A (2026-11-26)

| Правило | Содержание |
|---------|------------|
| Хранение | Колонки `date` = **всегда григорианский** календарь (в т.ч. **пролептический** до 1582) |
| Пересчёт | Юлиан → григориан при **вводе** seed/дока, не в runtime UI |
| Исходник | Юл./условная формулировка — в `note` (и позже опционально отдельные поля) |
| До 1582 / летописи | Допустимо класть **привычное историографическое** Y-M-D как ярлык в григорианской колонке (без сдвига), если нет устоявшейся пары дат |
| Парные даты | Если известны обе шкалы (напр. 13.04.1793 юл. = **24.04.1793** гр.) — в БД **григориан**, в `note` — юлианский исходник |
| Официальные якоря | Как у JP `11.02.0660 BC` и Руси `08.09.862` — условные национальные даты в той же колонке |

Смешивать юлианские и григорианские значения в одной колонке **нельзя**.

---

## 5. Прецеденты на данных (`maps_db`)

### 5.1. Absorb: Австрия → Германия

| факт | где |
|------|-----|
| AT: `trm_method = 2.5.0`, `trm_date = 1938-03-12` | `org.org` (`code=austria`) |
| DE живёт, `frm_method = 1.0`, `frm_date = 1871-01-18` | `org.org` (`code=germany`) |
| ребро acquired = AT → acquiring = DE | `org_reor_acqui` |

Критерий: прекращение выражено **присоединением с правопреемником**, а не только датой на лице.

### 5.2. Convert (ЖЦ id): Япония

| факт | где |
|------|-----|
| `japan`, `frm_method = 1.0`, `frm_date = 0660-02-11 BC`, trm NULL | `org.org` |
| нет ребра Reor | — |
| Мэйдзи / 1947 | тот же id; облики — соседний `name_form` / `sovereign_name_form` |

`frm_date` — **легендарный учётный якорь** (Дзимму / National Foundation Day), не научная дата основания. Коды `2.1` / `2.1.0` на лице для гос. convert **не ставим**.

Seed AT/DE/JP — в [`013_org_lifecycle.sql`](../../scripts/sql/org/013_org_lifecycle.sql).

### 5.3. Линия Киев → Владимир → Москва (к apply: `014`)

| code | frm | frm_date (гр. A) | trm | trm_date (гр. A) | Reor |
|------|-----|------------------|-----|------------------|------|
| `kiev` | `1.0` | `0862-09-08` | `2.5.0` | `1793-04-23` | Acqui → `moscow` (**упрощение**) |
| `vladimir` | `2.4` | `0988-07-01` | `2.5.0` | `1389-05-18` | Separ из `kiev`; Acqui → `moscow` |
| `moscow` | `2.4` | `1263-11-14` | null | null | Separ из `vladimir`; acquiring |

Закрытие `kiev`: исторически divis+acqu (поветы → КН и ИзГ); на этапе 0 сведено к **одному Absorb→`moscow`** с пометкой в `note` (cutoff, без ЖЦ принимающих).  
`part_of` / Орда / Литва / Польша — не в этом seed. SQL: [`014_org_precedents_kievan_line.sql`](../../scripts/sql/org/014_org_precedents_kievan_line.sql).

### 5.4. Бранденбургская линия (`017`)

Источник: [26-1126_google_org_chat.md](../archive/chats/26-1126_google_org_chat.md).

| code | frm | frm_date | trm | trm_date | Reor / rel |
|------|-----|----------|-----|----------|------------|
| `saxon_east` | `1.0` | `0929-07-01` | `2.5.0` | `1816-04-29` | Acqui → `brandenburg` |
| `brandenburg` | `2.4` | `0965-05-20` | `0.0.0` | `1947-02-24` | Separ из `saxon_east` |
| `prussia_duchy` | `1.0` | `1226-03-26` | `2.6.1` | `1945-08-01` | DivisAcqu → mid → `ussr`; `part_of` ⊂ `brandenburg` с 1701-01-18 |
| `east_prussia_ussr` | `2.6` | `1945-08-02` | `2.6.2` | `1945-08-02` | промежуточный DivisAcqu |

`frm` Восточной марки = середина ~929 (Legatio Зигфрида, тот же аппарат). Кенигсберг после 1701 — провинция (rel), не Absorb. Польская доля раздела — позже.  
SQL: [`017_org_brandenburg_line.sql`](../../scripts/sql/org/017_org_brandenburg_line.sql).


### 5.5. Sweden — только лицо + имена (`023`)

| факт | где |
|------|-----|
| `sweden`, `frm=1.0`, `frm_date=1164-08-05`, trm NULL | `org.org` |
| один период `name_form=kingdom` с frm | `org_name_form` |
| сквозной политоним full/short × sv/en/de/ru | `org_name` |
| без `org_rel` / Separ / уний в этом seed | — |

Канон разбора: [docs/examples/Sweden.md](../examples/Sweden.md). Титул главы до 1973 и унии — вне `org_name` / вне `023`. SQL: [`023_org_sweden_names.sql`](../../scripts/sql/org/023_org_sweden_names.sql).

---

## 6. Решения по открытым пунктам (2026-11-25…26)

| Тема | Решение |
|------|---------|
| Имена таблиц | лицо `org`; спутники `org_*` |
| Seed `1.з` / `2.г` | **нет** в итерации 0 |
| `org_type` / имена под id | **после** DDL ЖЦ+Reor (0.5+) |
| AT→DE | seed закрытие `1938-03-12` (`040`); codes `austria` / `germany` |
| Japan | seed `0660-02-11 BC`, `frm=1.0`; convert без Trans |
| Календарь | вариант **A** (§4.2): DATE = григориан; пересчёт при вводе |
| Горизонт / Separ | ствол `frm=1.0` обрезает регресс предков; Separ — точечно |
| Киев 1793 | упрощённо Absorb→`moscow`; полный divis+acqu — позже |
| Целостность method↔Reor | вариант **A** (§4.1); B отклонён |
| Apply `013` | ✅ `maps_db` 2026-11-25 |
| Apply `014` | ✅ `maps_db` 2026-11-26 |
| Бранденбург / Кенигсберг | `017`: Separ+Acqui+DivisAcqu→ussr; `part_of` с 1701-01-18 |
| Apply `017` | ✅ `maps_db` 2026-11-26 |
| Имена 1.8 база | ✅ `018`/`019` + 26-1127 (2026-11-27) |
| Имена 0.5 matrix/`valid_to` | ✅ `020`–`022` + 26-1203 (2026-12-03) |
| Sweden имена | ✅ `023` (org+kingdom сквозной; без rel); example Sweden.md |
