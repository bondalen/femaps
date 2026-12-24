# Скрипты femaps

| Путь | Роль |
|------|------|
| `setup-dbhub.sh` | Установка локального `@bytebase/dbhub` в `.cursor/dbhub` |
| `setup-cursor-mcp.sh` | Профиль MCP maps/fisheye → `.cursor/mcp.json` (gitignore) |
| [`sql/org/`](sql/org/) | DDL/seed schema `org` (`010`–`052`) |
| [`sql/maps/`](sql/maps/) | railways / archaeotrace (`001`–`004`) |
| [`pilot/`](pilot/) | Пилоты цветовой маски / HSV / check rasters |

Индекс SQL для docs: [`docs/development/notes/sql/README.md`](../docs/development/notes/sql/README.md).  
Окружение: [`docs/development/remote-development.md`](../docs/development/remote-development.md).

Пилотные скрипты могут содержать абсолютные пути под nb-win (`/mnt/d/projects/...`) — править под свою машину перед запуском.
