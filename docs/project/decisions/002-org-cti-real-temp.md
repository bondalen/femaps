# Решение 002: CTI `org_real` / `org_temp` + typed create/end (вариант A)

**Дата:** 2026-12-10  
**Последнее обновление:** 2026-12-11  
**Статус:** ✅ Принято  
**Участники:** Александр  
**Задача:** `0006` (project `femaps`)  
**План:** [chat-plan-26-1210-org-structure.md](../../development/notes/chats/chat-plan/chat-plan-26-1210-org-structure.md)  
**Детали ER:** [note-26-1210-org-lifecycle-target.md](../../development/notes/chats/chat-plan/notes/note-26-1210-org-lifecycle-target.md) · [org-lifecycle-target-real-temp.mmd](../../development/notes/chats/chat-plan/notes/org-lifecycle-target-real-temp.mmd)  
**As-built:** [note-26-1210-org-lifecycle-asbuilt.md](../../development/notes/chats/chat-plan/notes/note-26-1210-org-lifecycle-asbuilt.md)

## Проблема

As-built итерации 0: одно лицо `org.org` + коды `frm`/`trm` + рёбра `org_reor_*` на суперкласс. Сырьё Sweden_26-1210 предлагает CTI (`org_real` / `org_temp`) и нормализованные typed create/end. Гибрид «CTI + хвост Reor* под `org`» дублирует семантику и ослабляет типизацию ролей. Нужно решение **направления** до DDL.

## Рассмотренные варианты

1. **Status quo** — один `org` + `org_reor_*`  
   - Плюсы: уже в `maps_db`, seed жив.  
   - Минусы: нет явного класса temp; сочетания 2.6–2.9 как обычные строки; роли на суперклассе.

2. **Гибрид** — CTI + сохранить physical `org_reor_*` на `org`  
   - Минусы: две правды; «комета» под суперклассом.

3. **CTI вариант A** (выбрано) — суперкласс + `org_real`/`org_temp`; канон ЖЦ = typed create/end; FK ролей только на **`org_real`**; `org_reor_*` → миграция → VIEW/DROP.  
   - Иерархия транзитных пакетов (Саксония/Мейсен) — через **`org_rel`**, не через `absorbing → org_temp`.

4. **Универсальный `org_reorg`** — отвергнут ещё в сырье в пользу typed CTI.

## Решение

Принят **вариант 3 (A)**. Узел плана ★ **1.2** закрыт.

### Границы контуров (анти-микс)

| Контур | Что фиксирует | Не путать с |
|--------|---------------|-------------|
| **create / end** (бывш. Reor*) | Рождение/ликвидация **лица**, правопреемство ролей | состав, уния, оккупация |
| **`org_rel`** | Длящиеся связи (состав, позже «в пакете», …) | Absorb/Separ как событие ЖЦ |
| **должность / уния** | Совмещение первых лиц (блок 2) | `part_of` |
| **персоналия** | Физическое лицо (блок 2, минимум) | `org` |
| **имена** | `name_form` / `org_name*` | новый `org_id` при convert |

### Ключевые правила

1. `kind` ∈ {real, temp}; текущий seed (кроме явных mid) → `real`.  
2. Роли spinning / divided / absorbing / merged / source → FK на **`org_real`**.  
3. Temp-матрёшка: create описывает пару real→real; вложение пакетов и распаковка — **`org_rel`**.  
4. Интервал жизни лица для потребителей — **VIEW** из create/end (колонки `frm_*`/`trm_*` на `org` на переходе).  
5. Convert = тот же `org_id`; на гос. прецедентах коды 2.1* часто не ставим (как `japan`).  
6. DDL/миграция — ★ **1.3** ✅ (`024`–`027`); канон — ★ **1.4** ✅ ([26-1210_org_lifecycle_cti.md](../../org/26-1210_org_lifecycle_cti.md)).  
7. Инварианты упаковки сделок (Sax_Peus): уникальность донора в ветке; целые real без лишнего temp; изоляция транзакций — [note-26-1211](../../development/notes/chats/chat-plan/notes/note-26-1211-sax-peus-cti-invariants.md) · канон §1.1.

## Последствия

**Положительные:**

- ✅ Согласованы Sweden CTI и сохранённый функционал as-built через миграцию.  
- ✅ Нет дубля Reor* + create на суперклассе.  
- ✅ Кейсы домена и упаковка Мейсена покрываются без FK temp→temp.  
- ✅ Канон ER CTI в `docs/org`; 1124 — legacy.

**Отрицательные / хвосты:**

- ⚠️ DROP `org_reor_*` (P6) и колонок frm/trm (P7) — позже.  
- ⚠️ `rel_type` для транзита («в пакете») — блок 3.  
- ⚠️ Матрица границ 0.1 — черновик в note-26-1211 §3; довести до полной таблицы.  
- ⚠️ `rel_type` transit_* — при seed Sax_Peus (блок 3).

## Связанные артефакты

- [26-1210_org_lifecycle_cti.md](../../org/26-1210_org_lifecycle_cti.md) · [org-lifecycle-cti.mmd](../../org/org-lifecycle-cti.mmd)  
- [note-26-1211-sax-peus-cti-invariants](../../development/notes/chats/chat-plan/notes/note-26-1211-sax-peus-cti-invariants.md) · [Sax_Peus_26-1211](../../archive/chats/Sax_Peus_26-1211.md)  
- Migration note · plan `0006`  
- Глоссарий: [`docs/org/glossary.md`](../../org/glossary.md) · [`docs/project/glossary.md`](../glossary.md)  
- Legacy as-built: [`26-1124_org_lifecycle_er.md`](../../org/26-1124_org_lifecycle_er.md)
