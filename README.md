# femaps

Оцифровка оперативных карт OKH (**Lage Ost** / **Lage West**) и справочник организаций в PostgreSQL/PostGIS (`maps_db`, schema `org`).

## Документация

- Карта ролей docs: [`docs/README.md`](docs/README.md)  
- Цель карт: [`docs/PROJECT.md`](docs/PROJECT.md)  
- Канон `org`: [`docs/org/README.md`](docs/org/README.md)  
- Окружение (WG / MCP): [`docs/development/remote-development.md`](docs/development/remote-development.md)  
- Правила документации: [`docs/project-documentation-rules.md`](docs/project-documentation-rules.md)

## Реестр работ

Project **`femaps`** в docs-registry (`10.7.0.1:5432`). CLI: `/home/alex/projects/docs-registry` → `npm run cli -- …`.

| Задача | Тема |
|--------|------|
| `0001` ✅ | Система документации |
| `0002` | ЖЦ org |
| `0003` | name_form / суверены |
| `0004` | Установка инструментария |
| `0005` ✅ | Housekeeping docs/scripts |
| `0006` | Структура org (лицо / должности / rel) |
| `0007` 🔶 | Веб-UI / край ontoline.ru ([план](docs/development/notes/chats/chat-plan/chat-plan-26-1216-web-ui.md)) |

## Каталоги

| Путь | Содержание |
|------|------------|
| `docs/` | Документация (см. карту ролей) |
| `scripts/` | Setup MCP, SQL, пилоты — [`scripts/README.md`](scripts/README.md) |
| `maps/` | Растры / georef / пилоты QGIS — [`maps/README.md`](maps/README.md) |
| `docker/` | Compose для локальной БД |
| `vectors/` | Векторные заготовки |

Секреты не в git: `.cursor/mcp.json`, пароли только локально.
