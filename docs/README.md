# Документация femaps

Карта ролей. Полные правила: [`project-documentation-rules.md`](project-documentation-rules.md) · ADR [`001-docs-registry-lite`](project/decisions/001-docs-registry-lite.md).  
Задачи: **`0001`** docs-system ✅ · **`0005`** housekeeping ✅ · **`0007`** web-ui / ontoline edge 🔶

## Три слоя (не смешивать)

| Слой | Где | Что |
|------|-----|-----|
| **Работы** | docs-registry @ `10.7.0.1:5432`, project `femaps` | tasks / journal (CLI: `/home/alex/projects/docs-registry`) |
| **Нарратив** | этот каталог `docs/` (git) | канон, планы, ADR, examples, archive |
| **Данные** | `maps_db` schema `org` | факты в БД — не документация |

## Куда класть

| Путь | Роль | Не сюда |
|------|------|---------|
| [`PROJECT.md`](PROJECT.md) | Цель оцифровки карт Lage Ost/West | Модель `org` |
| [`project-documentation-rules.md`](project-documentation-rules.md) | Роли docs + sync с registry | История задач |
| [`project/project-docs.json`](project/project-docs.json) | Машины, DSN-шаблоны (без паролей) | Пароли, журнал работ |
| [`project/decisions/`](project/decisions/) | ADR | WBS и сырые чаты |
| [`org/`](org/) | **Канон** модели `org` | Альтернативы «а что если» |
| [`development/remote-development.md`](development/remote-development.md) | WG / MCP / CLI | |
| [`development/notes/chats/chat-plan/`](development/notes/chats/chat-plan/) | Планы чатов (`chat-plan-YY-MMDD-*.md`) | Сырой транскрипт |
| `…/chat-plan/notes/` | Выжимки узлов плана | Дубль всего канона |
| [`development/notes/sql/`](development/notes/sql/README.md) | Индекс SQL-пакетов (apply/VERIFY) | DDL — в `scripts/sql/org/` · `maps/` |
| [`examples/`](examples/) | Кураторские прецеденты + «что в БД» | Сырые чаты |
| [`archive/chats/`](archive/chats/) | Сырьё (транскрипты) | Действующий канон |

Планы — **только** в `development/notes/chats/chat-plan/` (каталог `docs/chat/` удалён 2026-12-10).

## Активные планы (registry)

| Задача | План |
|--------|------|
| `0001` ✅ | [docs-system](development/notes/chats/chat-plan/chat-plan-26-1210-docs-system.md) (закрыт) |
| `0002` | [org lifecycle](development/notes/chats/chat-plan/chat-plan-26-1124-org-lifecycle.md) |
| `0003` | [states / name_form](development/notes/chats/chat-plan/chat-plan-26-1029-states-orgs.md) |
| `0004` | [install](development/notes/chats/chat-plan/chat-plan-26-0526-install.md) |
| `0005` ✅ | [housekeeping](development/notes/chats/chat-plan/chat-plan-26-1210-docs-housekeeping.md) (закрыт) |
| `0006` | [org structure](development/notes/chats/chat-plan/chat-plan-26-1210-org-structure.md) — лицо / должности / `org_rel` |
| `0007` 🔶 | [web-ui / ontoline edge](development/notes/chats/chat-plan/chat-plan-26-1216-web-ui.md) — VPS край · nb-win data/Martin · Quasar+fequlib+MapLibre |

## Быстрые ссылки

- Окружение: [`remote-development.md`](development/remote-development.md) · machines в `project-docs.json`  
- Канон org: [`org/README.md`](org/README.md)  
- SQL индекс: [`development/notes/sql/`](development/notes/sql/README.md) · скрипты: [`../scripts/README.md`](../scripts/README.md)  
- Прецедент Sweden: [`examples/Sweden.md`](examples/Sweden.md) (сырьё → [`archive/chats/`](archive/chats/))  
- Правила агента: корневой `.cursorrules` · `.cursor/rules/docs-sync.mdc`
