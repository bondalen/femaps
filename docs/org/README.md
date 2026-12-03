# Раздел `org`: суверены и основы официальных имён

Документация модели данных и уровня представления для учёта **государств (суверенов)** и **основ их официальных наименований** (республика, королевство, рейх, empire…).  

Геопривязка, полосы обороны и полный оргграф ВС/коалиций — **вне** этого контура (см. план чата). Онтологии OWL — только если реляционная модель упрётся.

| Артефакт | Назначение |
|----------|------------|
| [glossary.md](glossary.md) | Термины раздела |
| [26-1101_presentation_sketch.md](26-1101_presentation_sketch.md) | Эскиз de/en (ранний; историографические полки DE) |
| [26-1102_presentation_sketch.md](26-1102_presentation_sketch.md) | Эскиз UI de/en/ru v0: официальные имена, AT/RU, туннели |
| [sovereign_transformation.md](sovereign_transformation.md) | Закрытый перечень трансформаций суверена (аналог реорганизации ЮЛ) |
| [sovereign_class_diagram.md](sovereign_class_diagram.md) | Схема классов: жизненный цикл `sovereign` и `sovereign_link` |
| [26-1106_sovereign_relation_discussion.md](26-1106_sovereign_relation_discussion.md) | Черновик: `SovereignRelation` (вертикаль/горизонталь), Membership, оккупация |
| [26-1124_org_lifecycle_iteration0.md](26-1124_org_lifecycle_iteration0.md) | Канон итерации 0 (**закрыта**): `org` + ЖЦ + `Reor*`; convert = same id |
| [26-1124_org_lifecycle_er.md](26-1124_org_lifecycle_er.md) | ER Postgres: лицо + frm/trm + Reor*; прецеденты AT→DE, Japan |
| [26-1127_org_name.md](26-1127_org_name.md) | ER имён под `org` (база 1.8): периоды формулы, опц. строки, `org_num` |
| [26-1127_name_form_title_tree.md](26-1127_name_form_title_tree.md) | DAG самоназваний: княжество/герцогство/марка/Freistaat |
| [26-1203_org_names.md](26-1203_org_names.md) | ER имён 0.5: **канон чтения = `org_name_matrix`**; `valid_to` |
| `scripts/sql/018_org_name.sql` | DDL `org_name_*` + effective VIEW + seed DE/AT/JP |
| `scripts/sql/019_name_form_titles_brandenburg.sql` | Seed DAG титулов + периоды/имена brandenburg |
| `scripts/sql/020`–`023` | `valid_to` + matrix + accept_num + `sweden` |
| [docs/examples/](../examples/README.md) | Институциональные разборы → seed (Sweden → `023`) |
| `scripts/sql/010_org_name_forms.sql` | DDL `name_form` / legacy sovereign |
| `scripts/sql/013_org_lifecycle.sql` | DDL ЖЦ `org` + Reor* + seed AT/DE/JP |
| `scripts/sql/014_org_precedents_kievan_line.sql` | Seed kiev→vladimir→moscow (Separ/Absorb); календарь A |
| `scripts/sql/017_org_brandenburg_line.sql` | Seed Восточная марка / Бранденбург / герцогство Пруссия + rel + DivisAcqu→ussr |
| [26-1126_org_rel.md](26-1126_org_rel.md) | ER длящихся связей `org_rel` / `part_of` v0 |
| `scripts/sql/015_org_rel.sql` | DDL `org_rel` + VIEW effective + seed moscow⊂vladimir |
| [26-1125_google_org_chat.md](../26-1125_google_org_chat.md) | Транскрипт: непрерывность JP / Киев–Владимир–Москва |
| [26-1126_google_org_chat.md](../26-1126_google_org_chat.md) | Транскрипт: аппаратный легитимизм Бранденбург–Пруссия |
| `docs/chat/plan/26-1124_01_org_lifecycle.md` | План: жизненный цикл `org` / правопреемство |
| `docs/chat/plan/26-1029_01_states_orgs.md` | План: суверены и `name_form` (фаза A) |
| `docs/26-1029_onto_and_db.md` | Предыстория: состав vs управление, KStN, государство |

**БД:** PostgreSQL / PostGIS `maps_db` (`localhost:5434`), schema **`org`**.  
**Геометрии в `org` нет.**

---

## 1. Цель

1. Отделить **суверена** (Япония, Германия…) от **формулы имени** (`empire`, `reich`, `republic`…).  
2. Хранить формулы как абстрактные вершины с ярлыками по языкам.  
3. Связывать суверена с формулой **по времени**.  
4. Строить **разные деревья представления** (de / en / …) из одного смыслового графа рёбер — без дублирования «немецкой» и «английской» онтологии и без введения англичанам сущностей reich/kaiserreich.

Позже на тех же суверенах наращиваются структуры ВС и коалиций (состав = дерево, управление = DAG) — отдельными таблицами.

---

## 2. Принципы

| # | Принцип |
|---|--------|
| P1 | Основа имени ≠ государство. Франция не «ребёнок» типа `republic` в таксономии типов; она **связана** с `republic` на интервале дат. |
| P2 | Код/`id` вершины языконезависимы. Переводы — в ярлыках; немецкое словосложение (*Königreich* / *Kaiserreich*) не задаёт глобальную таксономию смыслов. |
| P3 | На смысловом уровне допустимо: **`reich` уже, чем `empire`** (ребро `empire → reich`). Отдельное ребро `state → reich` для de **не обязательно**, если алгоритм туннелей даёт нужную проекцию. |
| P4 | Иерархия для UI **существует относительно языка** и **вычисляется**; учёт суверена всегда к `name_form`, не к пути `1.1.2`. |
| P5 | Один суверен — много периодов формулы (Япония: empire → state; Германия: kaiserreich / reich / …). Лист представления = период (`sovereign_name_form`), не вся сущность. |
| P6 | Структурные номера (`1.1.#2`) только на уровне представления, не первичные ключи. |

---

## 3. Логическая модель (целевая)

Целевая модель рёбер и UI: [26-1102_presentation_sketch.md](26-1102_presentation_sketch.md).  
DDL: `010` (базовые таблицы) → `011` (edge + edge_label) → `012` (seed v0).

### 3.1. Сущности

```text
language                 — язык UI/ярлыков (de, en, ru, …)
name_form                — абстрактная основа имени (state, reich, empire, …)
name_form_label          — name_form × language → строка (Staat, empire, рейх)
name_form_edge           — смысловое ребро parent → child (один раз)
name_form_edge_label     — какие языки делают ребро «явным» в UI
sovereign                — государство / суверен учёта
sovereign_name_form      — суверен × name_form × [valid_from, valid_to]
```

Позже: `sovereign_name` — полное официальное / картографическое имя × язык × роль × даты.

### 3.2. Таблицы в Postgres (`010`+`011`)

| Таблица | Содержание |
|--------|------------|
| `org.language` | языки (seed: de, en, ru, fr, ja) |
| `org.name_form` | вершины (`code`, `assignable`) |
| `org.name_form_label` | ярлыки вершин |
| `org.name_form_edge` | смысловые рёбра **без** `language_code` |
| `org.name_form_edge_label` | метки языков явного шага UI |
| `org.sovereign` | суверены |
| `org.sovereign_name_form` | периоды формулы имени |

---

## 4. Уровень представления (алгоритм)

Вход: язык L (и опционально дата-срез).  
Выход: дерево с ветками `name_form` и листьями-периодами суверенов (`#n`).

### 4.1. Явное ребро и туннель

- Ребро **явное в L**, если есть строка в `name_form_edge_label` для языка L.  
- Иначе ребро при обходе — **туннель**: путь не обрывается, промежуточный узел в UI может не рисоваться.

### 4.2. Правила

1. Обход потомков от корня (`state` / `Staat`) по всему DAG; туннели разрешены.  
2. Узел V **показан как ветка** в L, если есть `name_form_label(L)` и существует путь от корня, где **последнее** ребро перед V явное в L (корень — исключение).  
3. Parent в UI = ближайший **показанный** предок.  
4. Лист периода вешается на ближайшего показанного предка своего `name_form` (если form показан — на него).  
5. Несколько путей → меньше туннелей, затем короче путь / `sort_order` (прямой `state → kingdom` для en предпочтительнее длинного через `reich`).

### 4.3. Эталонный эффект без ребра `state → reich`

Цепочка: `state → empire` (явно en) → `reich` (явно de).

| Язык | Видимая ветка | Куда падает период с `name_form = reich` (напр. Großdeutsches Reich) |
|------|---------------|---------------------------------------------------------------------|
| en | `state → empire` | под `empire` (`reich` скрыт туннелем) |
| de | `Staat → Reich` | под `reich` (`empire` скрыт туннелем) |

Смысл: на независимом уровне reich уже empire; UI языка выбирает, какой этаж показать.

Эскиз UI de/en/ru v0: [26-1102_presentation_sketch.md](26-1102_presentation_sketch.md).  
Ранний эскиз (архив): [26-1101_presentation_sketch.md](26-1101_presentation_sketch.md).

---

## 5. Чего раздел сознательно не делает

- не моделирует режим (диктатура, демократия) и не равен «форме правления» в политологическом смысле;  
- не подменяет официальное полное имя государства ярлыком типа (`Reich` ≠ «Großdeutsches Reich»);  
- не хранит геометрий и оперативную обстановку карт;  
- не смешивает коалиции (SHAEF) с суверенами.

---

## 6. Статус и следующие шаги

| Шаг | Статус |
|-----|--------|
| Schema `org` + таблицы `010` | сделано |
| Документы `docs/org` | сделано |
| Миграция ребра → `edge` + `edge_label` (`011`) | сделано |
| Seed v0 (`012`, канон 1102) | сделано |
| VIEW / функция «дерево для языка L» | планируется |
| Словарь трансформаций (аналог ЮЛ) | зафиксирован в [sovereign_transformation.md](sovereign_transformation.md) |
| Итерация 0: DDL лица + `Reor*` | ✅ applied `maps_db` 2026-11-25; seed AT→DE + `japan`; [канон](26-1124_org_lifecycle_iteration0.md) · [ER](26-1124_org_lifecycle_er.md) · [`013`](../../scripts/sql/013_org_lifecycle.sql) |
| `org_rel` / `part_of` v0 | ✅ [`015`](../../scripts/sql/015_org_rel.sql) · [26-1126](26-1126_org_rel.md) |
| Brandenburg линия + имена | ✅ `017` + `019` (applied `maps_db`) |
| Итерация 0.5: `valid_to` + matrix | ✅ закрыта 2026-12-03 (`020`–`022`, [26-1203](26-1203_org_names.md)); канон чтения — **только** `org_name_matrix` |
| Seed Sweden (org+имена, без rel) | ✅ `023` + [Sweden.md](../examples/Sweden.md); язык `sv` |
| Таблицы ВС / коалиций | позже, тот же schema `org` (`org_type`); ЖЦ общий |

---

## 7. Связь с проектом карт

Оцифровка Lage Ost/West опирается на привязку объектов обстановки к **структуре сил**. Стабильные `sovereign` и (далее) организации ВС — справочник для атрибутов полос и знаков **без** смешения состава и оперативного подчинения. Раздел `org` — первый камень этого справочника.
