# Решение 003: каркас оргструктуры — party / condominium / position / composition|management

**Дата:** 2026-12-15  
**Последнее обновление:** 2026-12-15  
**Статус:** ✅ Принято · DDL `028`–`031` · канон [26-1215_org_structure.md](../../org/26-1215_org_structure.md)  
**Участники:** Александр  
**Задача:** `0006` (project `femaps`)  
**План:** [chat-plan-26-1210-org-structure.md](../../development/notes/chats/chat-plan/chat-plan-26-1210-org-structure.md) · ★ **2.1**  
**Контекст:** [note-26-1214-org-position-structure-context.md](../../development/notes/chats/chat-plan/notes/note-26-1214-org-position-structure-context.md) (C001–C010 · P-mgmt)  
**ER draft:** [note-26-1214-org-position-structure-er.md](../../development/notes/chats/chat-plan/notes/note-26-1214-org-position-structure-er.md) · [org-position-structure-draft.mmd](../../development/notes/chats/chat-plan/notes/org-position-structure-draft.mmd)  
**Предшественник:** [ADR 002](002-org-cti-real-temp.md) (CTI real/temp)

## Проблема

После CTI (ADR 002) нужны должности и длящиеся связи так, чтобы не смешивать: штат, состав (дерево), управление (DAG), равноправные союзы/кондоминиумы, личные унии и ЖЦ temp-пакетов. Обстоятельства накоплены в living note; нужен зафиксированный каркас до DDL.

## Рассмотренные варианты

1. **Оставить единый `org_rel` + ad-hoc position** — смешивает состав/управление/унию; condo ломает дерево.  
2. **Каркас draft ER v1** (выбрано) — см. Решение.  
3. **Сразу DDL без ADR** — отвергнуто дисциплиной docs.

## Решение

Принят **каркас ER v1**; applied SQL `028`–`031`; канон: [26-1215_org_structure.md](../../org/26-1215_org_structure.md) · [org-structure.mmd](../../org/org-structure.mmd).

### Оси модели

| Ось | Содержание |
|-----|------------|
| **org** | Суперкласс; подклассы **`org_party`** (real∪temp), **`org_condominium`** |
| **Штат** | `org_position` → `org_real` (FK + `ord`); не у temp/condo |
| **Состав** | `org_rel_composition`: part→party, whole→org; **TREE**; condo ≠ part |
| **Членство condo** | `org_condominium_org` (даты; member→party); управление condo через участие |
| **Управление** | `org_rel_management`: endpoints **`org_mgmt_endpoint`** = real\|position only; **DAG** + ацикличность (C010) |
| **Имена должности** | Параллель `org_position_name*` (паттерн org_name) |
| **Head / уния** | `org_position_head` **UNIQUE(org_real_id)** (P-2.1b); уния = `additional` (`personal_union`); ЕИО = факт head, management-ребро отложено |

### Анти-микс (кратко)

- composition ≠ management ≠ membership ≠ уния (additional) ≠ occupation (блок 4) ≠ person.  
- Личная уния ≠ part_of государств.  
- Temp/condo не endpoints management.

## Последствия

**Положительные:** стабильная точка для DDL или сегмента ЕИО/уния; согласованы Sweden / Sax_Peus / ACC / 1029.

**Хвосты:**

- ✅ P-2.1b / Q15 v1; `028`–`029` (position + SE–NO).  
- ✅ ★2.3: `030`–`031` party/condo/composition/mgmt + C010 P1t; org_rel legacy параллельно.  
- ⚠️ Endpoint = суррогатный id (`endpoint_kind`,`ref_id`) — org.id ∩ position.id.  
- ✅ Блок 3: taxonomy ★3.1–3.3 · layer ★3.2 · seed ★3.4 (`034`) · ★3.5 отказ SE-composition.  
- ⚠️ Q16 exclusion head; Q23 регенты.  
- ⚠️ Person/hold; occupation (Q21).  
- ✅ Канон `docs/org` [26-1215](../../org/26-1215_org_structure.md).  
- ⚠️ Матрица ★0.1; DROP legacy org_rel / Reor* — по боли.

## Связанные артефакты

- Living note C001–C010 · P-mgmt ✅  
- Канон [26-1215](../../org/26-1215_org_structure.md) · ADR 002 · CTI 26-1210 · legacy org_rel 26-1126 · names 26-1203 
