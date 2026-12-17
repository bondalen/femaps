# Удалённая разработка: Cursor на asus-kubuntu, БД через WireGuard

**Версия:** 0.1.4  
**Последнее обновление:** 2026-12-17  
**Источник параметров:** [`docs/project/project-docs.json`](../project/project-docs.json)  
**План:** [chat-plan-26-1210-docs-system.md](notes/chats/chat-plan/chat-plan-26-1210-docs-system.md) · задача **`0001`**  
**Веб-край (план):** [chat-plan-26-1216-web-ui.md](notes/chats/chat-plan/chat-plan-26-1216-web-ui.md) · задача **`0007`** · ADR [004](../project/decisions/004-web-edge-ontoline.md) ✅ принято (контур ещё не as-built)

## Схема

```text
Удалённая станция                 WireGuard (vps-vpn)              Хосты данных
  asus-kubuntu 10.7.0.2  ──────┬── TCP 10.7.0.3:5434 ──────────►  nb-win → maps_db (PostGIS)
  Cursor / DBHub / CLI         ├── TCP 10.7.0.1:5432 ──────────►  VPS → docs_registry
                               └── TCP 10.7.0.3:1433 (опц.) ───►  nb-win → FishEye (FEMSQ)
```

**Три контура — не смешивать:**

| Контур | Адрес | Назначение |
|--------|-------|------------|
| **maps_db** | `10.7.0.3:5434` / schema `org` | Доменные данные femaps |
| **docs_registry** | `10.7.0.1:5432` / DB `docs_registry` | Задачи и журнал (project `femaps`) |
| **FishEye** (опц.) | `10.7.0.3:1433` / `FishEye_prod_noM6` | Сверка `ags.rgTax*` — не канон femaps |

Источник `maps_db` **не переносится** на asus-kubuntu: тот же Docker на nb-win. nb-win должен быть включён.

## Машины

| Код | Hostname | Роль | WG | maps_db | docs_registry |
|-----|----------|------|----|---------|---------------|
| `nb-win` | `nb-win` | хост Docker PostGIS | `10.7.0.3` (`nb-win-cloud-ru`) | `localhost:5434` | через WG к VPS |
| `asus-kubuntu` | `asus-kubuntu` | remote-dev | клиент `10.7.0.2` (`vps-vpn`) | `10.7.0.3:5434` | `10.7.0.1:5432` |

Канон полей — в `project-docs.json` → `development.environments.machines`.

## Проверки сети

На remote-dev (после `wg-quick up` / активного `vps-vpn`):

```bash
hostname
ip -br a | grep -E 'vps-vpn|10\.7\.0'

# maps_db
timeout 3 bash -c 'cat < /dev/null > /dev/tcp/10.7.0.3/5434' && echo maps_db:OK || echo maps_db:FAIL

# docs_registry
timeout 3 bash -c 'cat < /dev/null > /dev/tcp/10.7.0.1/5432' && echo registry:OK || echo registry:FAIL

# опционально FishEye
timeout 3 bash -c 'cat < /dev/null > /dev/tcp/10.7.0.3/1433' && echo fisheye:OK || echo fisheye:FAIL
```

Если WG Down — сообщить в чате; не считать «живой» MCP maps_db (иным путём) заменой registry.

## Быстрый старт после `git pull` (asus-kubuntu)

```bash
cd /home/alex/projects/java/spring/vue/femaps/femaps

# 1. DBHub + MCP → maps_db remote
chmod +x scripts/setup-dbhub.sh scripts/setup-cursor-mcp.sh
./scripts/setup-dbhub.sh
./scripts/setup-cursor-mcp.sh maps-db-remote
# или без аргумента: на asus-kubuntu / fedora скрипт сам выберет remote

# 2. Секреты: отредактировать .cursor/mcp.json (gitignore), если в шаблоне плейсхолдер
#    DSN: postgresql://maps_user:<password>@10.7.0.3:5434/maps_db?sslmode=disable

# 3. docs-registry CLI (соседний клон, пароль в его .env)
test -d /home/alex/projects/docs-registry || git clone <url-docs-registry> /home/alex/projects/docs-registry
cd /home/alex/projects/docs-registry && npm run cli -- project get --code femaps

# 4. Перезапустить Cursor / Reload MCP
```

### nb-win (локально)

```bash
./scripts/setup-cursor-mcp.sh maps-db-local
# DSN: postgresql://maps_user:<password>@localhost:5434/maps_db?sslmode=disable
```

## MCP / DBHub

| Файл | Когда |
|------|--------|
| `.cursor/mcp.maps-db.remote.json.example` | remote-dev → `10.7.0.3:5434` |
| `.cursor/mcp.maps-db.local.json.example` | nb-win → `localhost:5434` |
| `.cursor/mcp.fisheye.remote.json.example` | сверка FEMSQ |
| `.cursor/mcp.json` | **рабочий** профиль (gitignore) |

```bash
./scripts/setup-cursor-mcp.sh              # авто по hostname
./scripts/setup-cursor-mcp.sh maps-db-remote
./scripts/setup-cursor-mcp.sh maps-db-local
./scripts/setup-cursor-mcp.sh fisheye      # пароль: FEMAPS_FISHEYE_PASSWORD или ~/.femsq/database.properties
```

**Правило:** активный MCP обычно указывает на **maps_db**. DSN docs-registry в глобальный `~/.cursor/mcp.json` не класть без явной смены профиля (конфликт с другими проектами). Работы по задачам — через CLI клона docs-registry.

## docs-registry

| Параметр | Значение |
|----------|----------|
| Host | `10.7.0.1:5432` |
| Database | `docs_registry` |
| User | `docs` |
| Контейнер на VPS | `fedoc-postgres-age` |
| Клон | `/home/alex/projects/docs-registry` |
| Пароль | только в `docs-registry/.env` (не в git femaps) |

```bash
cd /home/alex/projects/docs-registry
npm run cli -- task list --project femaps
npm run cli -- project get --code femaps
```

## Параметры maps_db (кратко)

| Среда | Host | Port | DB | User | Schema |
|-------|------|------|----|------|--------|
| remote (asus-kubuntu) | `10.7.0.3` | `5434` | `maps_db` | `maps_user` | `org` |
| local (nb-win) | `localhost` | `5434` | `maps_db` | `maps_user` | `org` |

Пароли **не** хранить в git. Шаблоны — в `.cursor/*.example`; рабочий DSN — в `.cursor/mcp.json`.

## Публичный край (ontoline.ru) — целевой контур

> Статус: топология **принята** ([ADR 004](../project/decisions/004-web-edge-ontoline.md)); развёртывание — план `0007`, не as-built. Детали: [note-26-1216](notes/chats/chat-plan/notes/note-26-1216-web-edge-architecture.md).

```text
Интернет ──HTTPS──► femaps.ontoline.ru (VPS 10.7.0.1)
                      TLS · auth · static SPA · reverse proxy
                         │
                         ├── /api/*    ──WG──► nb-win 10.7.0.3 (RO API)
                         └── /tiles/*  ──WG──► nb-win Martin :3000
                                                └── maps_db :5434 (не в WAN)
```

| Роль | Хост | Что крутится |
|------|------|----------------|
| **Edge** | VPS (`10.7.0.1`) | nginx, статика SPA (Quasar+fequlib build), auth; **не** PostGIS/JVM |
| **Data** | nb-win (`10.7.0.3`) | `maps_db`, Martin, тонкий RO API |
| **Dev** | asus-kubuntu (`10.7.0.2`) | Cursor, Quasar/Vite dev → WG к nb-win; feQuLib соседним клоном |

Правила: Postgres/Martin не публиковать в WAN; auth покрывает SPA+API+tiles; при выключенном nb-win — fail closed (502).

## Сообщение агенту на старте сессии

Кратко проверить и сообщить пользователю (без паролей):

1. hostname / машина из `project-docs.json`
2. WG (`vps-vpn` / порты maps + registry)
3. maps_db MCP (OK / fail)
4. docs-registry CLI (OK / skip / fail)
5. какой профиль MCP активен (maps vs fisheye)

Подробный чеклист — в корневом `.cursorrules`.
