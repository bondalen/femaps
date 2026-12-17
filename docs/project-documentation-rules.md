# Правила ведения проектной документации femaps

**Версия:** 0.1.0  
**Дата создания:** 2026-12-10  
**Последнее обновление:** 2026-12-16  
**Автор:** Александр  
**План:** [chat-plan-26-1210-docs-system.md](development/notes/chats/chat-plan/chat-plan-26-1210-docs-system.md) · задача registry **`0001`**  
**Шаблон:** FEMSQ `docs/project-documentation-rules.md` (lite) · ADR 008 (docs-registry)

## Обзор

Документация femaps разделена на **три слоя**, которые нельзя смешивать:

1. **Реестр работ** — Postgres **docs-registry** (project `femaps`): задачи, элементы WBS, журнал.  
2. **Нарратив в git** — markdown: канон модели, планы чатов, ADR, примеры, архив сырья.  
3. **Доменные данные** — PostGIS **`maps_db`**, schema **`org`** (и далее геоданные карт). Это не документация.

Локальные JSON-реестры задач/журнала в стиле FEMSQ (`project-development.json`, `project-journal.json`) **не заводим**: канон работ — БД docs-registry (как feQuLib).

---

## Роли документов

| Артефакт | Роль | Чего в нём **не** ведём |
|----------|------|-------------------------|
| **docs-registry** `tasks` / `task_items` / `journal_*` | Статусы направлений работ, журнал сессий | Текст ER, длинные разборы, SQL DDL |
| План чата `development/notes/chats/chat-plan/chat-plan-YY-MMDD-*.md` | Цель, WBS-дерево, ★, решения, журнал правок плана | Полный канон модели; сырой транскрипт чата |
| Заметки `…/chat-plan/notes/` | Детали узла плана без раздувания дерева | Дублирование всего канона |
| SQL-пакет `development/notes/sql/<slug>/` + `scripts/sql/` | README: стенд, дата apply, VERIFY; скрипты apply | История обсуждений |
| `docs/org/*` | **Канон** модели `org` (ER, статусы applied, ссылки на SQL) | Альтернативы «а что если», длинные чаты |
| `docs/project/decisions/*` | ADR — одно устойчивое решение | Журнал итераций и WBS |
| `docs/project/project-docs.json` | Описание системы: стек, **машины**, DSN-шаблоны (без паролей) | История работ |
| `docs/examples/*` | Прецеденты / институциональные разборы + «что в БД» | Молчаливое изменение канона |
| `docs/archive/chats/*` | Сырые транскрипты (Google, длинные LLM-разборы) | Действующий канон |
| `docs/PROJECT.md` | Цель оцифровки карт | Модель `org` |

Значки в планах: ☐ `pending` · 🔶 `in-progress` · ⏸ `paused` · ⛔ `blocked` · ✅ `completed`.  
Словарь статусов registry/планов: `pending` · `in-progress` · `paused` · `blocked` · `completed` · `cancelled` (без `in_progress` / `active`).

---

## Точки синхронизации

| Событие | Что обновить |
|---------|--------------|
| **Создан план чата** | Task в docs-registry (`in-progress`/`pending`); в description или attributes — путь к плану; шапка плана: **Задача:** `NNNN` |
| **Завершён блок плана** | Статус узла в дереве плана; journal entry (или краткая строка журнала плана); при необходимости коммит |
| **Закрыт план** | Task → `completed`; хвосты — новые задачи / бэклог, не «открытые» узлы в закрытом плане |
| **Смена модели `org`** | Канон `docs/org/*` и/или ADR; SQL в `scripts/sql` + note в `notes/sql` при apply |
| **Новый прецедент-разбор** | `examples/` (или archive) + строка «отражено в БД» / ссылка на seed; канон — только через план+ADR |
| **Смена окружения БД** | `project-docs.json` → machines; runbook `development/remote-development.md` |

---

## Связь с docs-registry

| Операция | CLI (из `/home/alex/projects/docs-registry`) |
|----------|-----------------------------------------------|
| Список проектов | `npm run cli -- project list` |
| Проект femaps | `npm run cli -- project get --code femaps` |
| Задачи | `npm run cli -- task list --project femaps` |
| Создать задачу | `npm run cli -- task create --project femaps --code NNNN --name "…" --status in-progress` |
| Обновить статус | `npm run cli -- task update --project femaps --code NNNN --status completed` |

**DSN канон:** `postgresql://docs:***@10.7.0.1:5432/docs_registry` (WireGuard → VPS `fedoc-postgres-age`).  
Не путать с **`maps_db`** (`10.7.0.3:5434`) и **FishEye** (`10.7.0.3:1433`) — это другие системы.

Идентификаторы задач: `0001`, `0002`, … в рамках project `femaps`.

---

## Структура каталогов (целевая)

```text
docs/
  project-documentation-rules.md     ← этот файл
  PROJECT.md
  project/
    project-docs.json                # machines, стек
    decisions/                       # ADR
    glossary.md                      # корневой указатель; домен — org/glossary.md
  development/
    remote-development.md            # WG / MCP
    notes/chats/chat-plan/           # планы + notes/
    notes/sql/                       # индекс SQL-пакетов
  org/                               # канон модели
  examples/                          # прецеденты
  archive/chats/                     # сырьё
```

Канон планов: только `development/notes/chats/chat-plan/` (старый `docs/chat/` удалён).  
DDL: `scripts/sql/org/`, `scripts/sql/maps/` — см. [`scripts/README.md`](../scripts/README.md).

---

## Правила для агента (кратко)

Полный текст — в `.cursorrules` (узел плана 2.2). Минимум:

1. Старт сессии: hostname; WG; доступность maps_db и при работах по задачам — docs_registry.  
2. Не менять канон `docs/org` из сырого example/archive без узла плана и (при спорном решении) ADR.  
3. Закрывая блок — обновить дерево плана и task/journal в registry.  
4. Секреты не коммитить (`.cursor/mcp.json` в `.gitignore`).

---

## Вне scope этого документа (пока)

- Полный `check-docs` / pre-commit как в FEMSQ.  
- `modules.json`, builds-manifest, business-processes.  
- Зеркалирование всего FEMSQ JSON в registry.

---

## Журнал версий

| Версия | Дата | Изменение |
|--------|------|-----------|
| 0.1.0 | 2026-12-10 | Первый lite-канон ролей; registry вместо JSON-задач. |
| 0.1.1 | 2026-12-10 | Корневой `project/glossary.md`; org §G (CTI); ADR 002. |
| 0.1.2 | 2026-12-16 | План `0007` web-ui / ontoline edge; ADR 004 draft; VPS в `project-docs.json`. |
| 0.1.3 | 2026-12-17 | ADR 004: SPA Quasar+fequlib+MapLibre; Spring runtime не на VPS. |
