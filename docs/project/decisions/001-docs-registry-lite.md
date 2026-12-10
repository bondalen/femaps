# Решение 001: Канон работ — docs-registry; нарратив — markdown lite

**Дата:** 2026-12-10  
**Последнее обновление:** 2026-12-10  
**Статус:** ✅ Принято  
**Участники:** Александр  
**Задача:** `0001` (project `femaps`)  
**План:** [chat-plan-26-1210-docs-system.md](../../development/notes/chats/chat-plan/chat-plan-26-1210-docs-system.md)  
**Шаблон / прецедент:** FEMSQ ADR 008 `docs/project/decisions/008-fequlib-and-docs-registry.md` (реестр) — без feQuLib и без полного FEMSQ-стека docs

## Проблема

В femaps уже есть канон модели (`docs/org`), SQL apply, сырые разборы (`examples/`, `archive/`) и планы в markdown. Управление **работами** (статусы направлений, журнал сессий) либо жило только в тексте планов, либо грозило повторить локальные JSON FEMSQ (`project-development.json` / `project-journal.json`), которые в FEMSQ уже признаны устаревающими в пользу Postgres-реестра.

Нужно зафиксировать один устойчивый контур для задач **до** следующей доменной волны (org / Sweden), не раздувая стек документации.

## Рассмотренные варианты

1. **Только markdown-планы** (status quo)  
   - Плюсы: ноль инфраструктуры.  
   - Минусы: нет единого списка задач между чатами/машинами; статусы легко расходятся; нет CLI/smoke «проект жив».

2. **Локальные JSON задач/журнала как в раннем FEMSQ**  
   - Плюсы: знакомый шаблон.  
   - Минусы: дублирует то, от чего FEMSQ уходит (миграция 0062); конфликт «канон в git vs канон в БД»; лишняя синхронизация.

3. **Полный стек FEMSQ docs** (`modules.json`, `check-docs`, pre-commit, GraphQL-исключения, business-processes)  
   - Плюсы: максимальная дисциплина.  
   - Минусы: рано для стадии справочника `org` + карт; высокая стоимость без UI/модулей продукта.

4. **docs-registry (Postgres) + markdown lite** (выбрано)  
   - Плюсы: общий сервис уже на VPS; CLI; project `femaps`; роли документов без копирования FEMSQ JSON.  
   - Минусы: нужен WireGuard к `10.7.0.1`; дисциплина «не смешивать» с `maps_db`.

## Решение

Принят **вариант 4**.

### Три слоя (жёсткая граница)

| Слой | Где | Что хранит |
|------|-----|------------|
| **Работы** | docs-registry @ `10.7.0.1:5432`, project `femaps` | tasks, journal; одна задача ≈ одно направление / план чата |
| **Нарратив** | git markdown | канон `docs/org`, планы, ADR, examples, archive |
| **Доменные данные** | `maps_db` @ `10.7.0.3:5434` schema `org` | факты организаций/геоданных — **не** документация |

### Lite-канон документации (что берём / что нет)

**Берём:**

- `docs/project-documentation-rules.md` — роли и точки sync  
- `.cursorrules` + `.cursor/rules/docs-sync.mdc` — старт сессии, слои  
- `docs/project/project-docs.json` — machines / DSN-шаблоны **без паролей**  
- `docs/development/remote-development.md` — WG / MCP / CLI  
- ADR в `docs/project/decisions/`  
- Планы в `docs/development/notes/chats/chat-plan/`

**Не берём (пока, вне scope):**

- `project-development.json` / `project-journal.json`  
- полный `check-docs` + pre-commit как в FEMSQ  
- `modules.json`, builds-manifest, business-processes  
- зеркалирование истории FEMSQ JSON → registry (это задача FEMSQ 0062)

### Правила поведения

1. Создан план чата → task в registry; в шапке плана **Задача:** `NNNN`.  
2. Сырые `examples/` / `archive/` **не** правят канон `docs/org` без узла плана (+ ADR при спорном решении).  
3. Активный MCP Cursor обычно = **maps_db**; registry — через CLI клона `/home/alex/projects/docs-registry`, без подмены DSN maps без явной смены профиля.  
4. Секреты только в gitignored файлах (`.cursor/mcp.json`, `docs-registry/.env`).

## Последствия

**Положительные:**

- ✅ Единый канон работ для femaps рядом с feQuLib/FEMSQ на том же registry.  
- ✅ Планы и канон модели остаются в git (review, diff, архив).  
- ✅ Меньше риска «агент правил org из сырого чата» — роли зафиксированы.

**Отрицательные / хвосты:**

- ⚠️ Нужен WG к VPS для task/journal; offline — только локальный журнал плана.  
- Сырьё: `docs/archive/chats/`. Планы только в `development/notes/chats/chat-plan/` (`docs/chat/` удалён). Tasks org: `0002`–`0004`.  
- ⚠️ Лёгкий check-docs (пути / task↔plan) — хвост 5.1, не блокер закрытия 0001.

## Связанные артефакты

- [`docs/project-documentation-rules.md`](../../project-documentation-rules.md)  
- [`docs/project/project-docs.json`](../project-docs.json)  
- [`docs/development/remote-development.md`](../../development/remote-development.md)  
- `.cursorrules` · `.cursor/rules/docs-sync.mdc`  
- Клон: `/home/alex/projects/docs-registry`  
- FEMSQ ADR 008 (прецедент реестра; feQuLib в femaps не применяется)
