# Note: целевая схема лица — CTI real/temp + typed create/end (вариант A)

**Дата:** 2026-12-10  
**Задача:** `0006` · блок **1**  
**План:** [chat-plan-26-1210-org-structure.md](../chat-plan-26-1210-org-structure.md)  
**As-built:** [note-26-1210-org-lifecycle-asbuilt.md](note-26-1210-org-lifecycle-asbuilt.md) · [org-lifecycle-asbuilt.mmd](org-lifecycle-asbuilt.mmd)  
**Эскиз:** [Sweden_26-1210_er.jpeg](../../../../../archive/chats/Sweden_26-1210_er.jpeg) · [Sweden_26-1210.md](../../../../../archive/chats/Sweden_26-1210.md)  
**Целевая диаграмма:** [org-lifecycle-target-real-temp.mmd](org-lifecycle-target-real-temp.mmd) · preview [org-lifecycle-target-real-temp-er.md](org-lifecycle-target-real-temp-er.md)  

> Mermaid: в атрибутах **нельзя** `|` (парсер считает это COMMENT). Перечни значений — в §3 ниже, на схеме сжаты в `snake_case`.

**Статус:** вариант A **принят и applied**; канон — [26-1210_org_lifecycle_cti.md](../../../../../org/26-1210_org_lifecycle_cti.md). Note сохранён как история проектирования.

---

## 1. Различия (сжато)

| Аспект | As-built (`maps_db`) | Target (вариант A) |
|--------|----------------------|--------------------|
| Лицо | Одна таблица `org` | Суперкласс `org` + `org_real` / `org_temp` (CTI) |
| Создание / ликвидация | `frm_*` / `trm_*` + `org_reor_*` | typed create/end; FK ролей → **`org_real`** |
| Промежуточные id (2.6–2.9) | Строки `org` с кодами сочетаний | Явные `org_temp` |
| Иерархия пакетов (сделка) | не моделировалась | **`org_rel`**, не FK create→temp (§7) |
| Convert | same id; коды 2.1* на гос. обычно не ставим | дискриминатор / без пары id |
| Хвост Reor* под `org` | да | **нет** |

---

## 2. Решение: вариант A

1. Канон create/liquidate = typed-таблицы; роли spinning/divided/absorbing/merged/source → **`org_real`**.  
2. Суперкласс `org` — id/code/kind (+ на переход колонки frm/trm; целевой срез — VIEW, §8).  
3. `org_reor_*` — legacy → миграция в create/end → VIEW/DROP.  
4. Справочники `org_frm_method` / `org_trm_method` сохраняются.  
5. Seed id/code не ломаем; текущие лица → `kind=real`.  
6. ER блока 1 **без** `org_rel` на диаграмме; правило стыка create↔rel — в §7 (детализация rel — блок 3 плана).

Отклонены: **B** (дубль Reor+create) · **C** (откат CTI).

---

## 3. Соответствие create/end ↔ коды ↔ legacy Reor*

| Target create | `frm` | Legacy |
|---------------|-------|--------|
| `org_create_simple` | `1.0` | — |
| convert (тот же id) | `2.1` | — (нет Trans; на гос. часто не ставим) |
| `org_create_merge` | `2.2` | `org_reor_merge` |
| `org_create_divis` | `2.3` | `org_reor_divis` |
| `org_create_separ` | `2.4` | `org_reor_separ` |
| `org_create_divis_acqu` (temp) | `2.6` | `org_reor_divis_acqu` |
| `org_create_separ_acqu` (temp) | `2.7` | `org_reor_separ_acqu` |
| `org_create_divis_merg` (temp) | `2.8` | `org_reor_divis_merg` |
| `org_create_separ_merg` (temp) | `2.9` | `org_reor_separ_merg` |

| Target end | `trm` | Legacy |
|------------|-------|--------|
| `org_end_simple` | `0.0.0` | — |
| convert end | `2.1.0` | — |
| `org_end_merge` | `2.2.0` | `org_reor_merge` |
| `org_end_divis` | `2.3.0` | `org_reor_divis` |
| `org_end_acqui` | `2.5.0` | `org_reor_acqui` |
| закрытие temp | `2.6.2`…`2.9.0` | даты на create-temp / `date_absorbed` |

---

## 4. Миграция (черновик ★ 1.3)

1. CTI: `kind`, `org_real`, `org_temp`; backfill → `real` (кроме явных mid вроде `east_prussia_ussr` → `temp`).  
2. Typed create/end из `frm`/`trm` + `org_reor_*`.  
3. Витрина жизни лица (VIEW) вместо долгой ручной сводки на `org`.  
4. Целостность A → на typed-таблицы.  
5. Опц. VIEW `org_reor_*` → DROP physical после VERIFY.

---

## 5. Что сознательно не берём в ER блока 1

- Универсальный `org_reorg` / `org_reorg_item`.  
- `absorbing` / `merged` → `org_temp` в create (матрёшка чата).  
- Должности, персоналии, полный `rel_type` — блоки 2–3.  
- `legal_act` / группировка договоров — позже при боли отчётов.

---

## 6. Покрытие кейсов Sweden_26-1210 (ЖЦ)

| Кейс | Вердикт |
|------|---------|
| Simple / separ / divis / merge / acqui / temp 2.6–2.9 | ✅ create/end |
| Померания 1815 (целое юрлицо, уния≠состав) | ✅ `org_end_acqui` без temp |
| Померания 1720 / Саксония 1815 (отрезание) | ✅ корневой temp + состав в rel |
| Унии, DAG part_of, оккупация, релокация | ⬜ вне схемы блока 1 |
| Nested create temp→temp (чат) | ❌ не берём; замена — §7 |

---

## 7. Упаковка temp-иерархии (зафиксировано 2026-12-10)

**Правило:** create/end описывает **реорганизацию лица** (донор/приёмник = `org_real`).  
**Сборка и распаковка пакета** (в т.ч. «матрёшка» вниз) — через **`org_rel`**, не через FK create на temp.

### Эталон: Саксония → Пруссия 1815 + срезы Мейсена

```text
temp 42   create_separ_acqu { spinning: Саксония, absorbing: Пруссия }
├─ temp 421  { spinning: Мейсен, absorbing: пров. Саксония }   ⊂ 42  (org_rel)
│     └─ real амты…                                          ⊂ 421
├─ temp 422  { spinning: Мейсен, absorbing: Бранденбург }    ⊂ 42
│     └─ real амты…
└─ temp 423  { spinning: Мейсен, absorbing: Силезия }        ⊂ 42
      └─ real амты…
```

- Корень 42 — макросделка государств.  
- 421…423 — именованные срезы с **явным** конечным real-приёмником.  
- Мейсен (real) **жив** (`end_type` NULL): отрезание = уход детей в подпакеты, не второй end.  
- Целый округ без нарезки (Виттенберг) → сразу `⊂ 42`, без под-temp.  
- Глубже — тот же паттерн: новый temp только при осмысленной паре real→real; иначе единица просто `⊂` ближайшему temp.  
- Распаковка: закрыть связи к temp, открыть `part_of` к провинциям; у temp — `date_absorbed` (согласовать корень и подпакеты).

**Не делать:** `absorbing = org_temp` в create; плоские 42/43/44 от всей Саксонии, если нужен один договорный корень.

Стык с блоком 3: для транзита может понадобиться отличимый `rel_type` (напр. «в пакете» vs обычный `part_of`) — решить при taxonomy, не меняя create/end.

---

## 8. Даты/методы на суперклассе

Физические `frm_*` / `trm_*` на `org` при каноне create/end **избыточны** (выводятся из typed-таблиц).  
`GENERATED` из других таблиц в PostgreSQL **нельзя**. Для потребителей — **VIEW** (или на переход кэш-колонки + триггер).  
На ER пока могут оставаться как as-built; целевое решение — VIEW (§4 п.3).

---

## 9. Домен `maps_db` (факт на 2026-12-10) → target

| code | Сейчас | Target create/end |
|------|--------|-------------------|
| `germany` | frm 1.0, trm NULL | `create_simple`, end NULL |
| `austria` | 1.0 / acqui→DE | `create_simple` + `end_acqui`(DE) |
| `japan` | 1.0, trm NULL; convert без 2.1 | `create_simple`, end NULL (облики — имена) |
| `kiev` | 1.0 / acqui→moscow (упрощение) | то же; полный divis+acqu — позже |
| `vladimir` | separ←kiev / acqui→moscow | `create_separ` + `end_acqui` |
| `moscow` | separ←vladimir, trm NULL | `create_separ`, end NULL |
| `ussr` | 1.0 / 0.0.0 | `create_simple` + `end_simple` |
| `saxon_east` | 1.0 / acqui→brandenburg | `create_simple` + `end_acqui` |
| `brandenburg` | separ←saxon_east / 0.0.0 | `create_separ` + `end_simple` |
| `prussia_duchy` | 1.0 / 2.6.1 + ребро divis_acqu | `create_simple` + `end_divis`; пакет — строка temp |
| `east_prussia_ussr` | frm 2.6 / trm 2.6.2, mid | **`org_temp`** + `create_divis_acqu` {divided: prussia, absorbing: ussr} |
| `accept_num_demo` | 1.0 / 0.0.0 | simple + end_simple |
| `sweden` | 1.0, trm NULL | `create_simple`, end NULL |

Ребра в БД сейчас: **acqui** (4), **separ** (3), **divis_acqu** (1).  
Пусто: merge, divis (чистое), separ_acqu, *merg — типы в target есть, seed не блокирует.

---

## 10. Оставшиеся сомнения (покрытие)

| # | Тема | Оценка |
|---|------|--------|
| 1 | Упаковка temp↔temp в create | **снято** (§7) |
| 2 | VIEW жизни vs колонки на `org` | открыто до ★1.3; направление — VIEW |
| 3 | Отдельные таблицы convert vs только дискриминатор/имена | низкий риск; канон JP без 2.1 |
| 4 | Нужен ли `via_temp` на `end_acqui` | не нужен при §7; не вводить без прецедента |
| 5 | `rel_type` для «в пакете» | блок 3; create/end не ломает |
| 6 | Упрощения seed (kiev→moscow; бранденбургский end) | покрыты; уточнение истории = новые строки, не смена схемы |
| 7 | Нет seed на merge / separ_acqu / *merg | типы есть; прецедент — при появлении данных |
| 8 | Зомби / реставрация / кондоминиум | вне create/end (rel/имена) — блок 0/3 |
| 9 | Дубль дат на `org_temp` и на create-temp | косметика DDL: один источник правды |

**Вывод:** в пределах ЖЦ (create/end + CTI) известные кейсы сырья Sweden и текущий домен **покрываются**. Оставшееся — витрина дат, стык `rel_type` для пакетов, и формальное ★1.2.

---

## 11. Следующий шаг плана

★ **1.2** ✅ · ADR 002.  
★ **1.3** — сначала [план переноса](note-26-1210-org-cti-migration.md), затем DDL/backfill; ★ **1.4** — канон `docs/org`.
