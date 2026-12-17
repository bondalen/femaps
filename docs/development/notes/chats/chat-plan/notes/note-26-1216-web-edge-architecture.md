# Note: веб-край ontoline.ru — архитектура v0

**Дата:** 2026-12-16  
**Обновлено:** 2026-12-17  
**План:** [chat-plan-26-1216-web-ui.md](../chat-plan-26-1216-web-ui.md) · задача **`0007`**  
**Статус:** архитектура v0; решение — [ADR 004](../../../../../project/decisions/004-web-edge-ontoline.md) ✅ (поправка UI-стека 2026-12-17)  
**Контекст:** после DBeaver/прецедентов `org` — нужен UI; ВМ VPS слабая; БД остаётся на nb-win; reuse UI-kit femsq (fequlib).

## 1. Исходные ограничения

| Факт | Следствие |
|------|-----------|
| DNS/сайт **ontoline.ru** → публичный IP VPS (`10.7.0.1` в WG) | край (TLS, auth, static, reverse proxy) на VPS |
| VPS слабый | **не** Java/Spring, **не** PostGIS, **не** Martin, **не** тяжёлый Node runtime |
| `maps_db` + Martin уже на **nb-win** (`10.7.0.3`) | данные и тайлы остаются там |
| schema `org` без геометрии (канон) | карта = слои PostGIS (railways…); org = таблицы/деревья рядом |
| fequlib = Quasar UI kit (деревья/таблицы) | **использовать** в SPA; после build — статика на VPS |
| femsq = Spring + Quasar + GraphQL | **не** копировать **runtime** (JVM/GraphQL) на VPS; UI-паттерны и fequlib — да |
| docs-registry = тонкий Node+pg на VPS | образец «лёгкого» сервиса на краю, не шаблон продукта |

## 2. Целевая топология

```text
Браузер ──HTTPS──► femaps.ontoline.ru (VPS)
                     │  nginx: TLS · auth · proxy
                     ├─ /            SPA (Quasar + fequlib + MapLibre) — статика
                     ├─ /api/*   ──WG──► nb-win: PostgREST / тонкий API
                     └─ /tiles/* ──WG──► nb-win: Martin :3000
                                            │
                                            └─ maps_db :5434 (не в WAN)
```

- Postgres и Martin **не** публикуются в интернет.  
- Браузер видит только `https://femaps.ontoline.ru` (same-origin → cookie-auth на `/`, `/api`, `/tiles`).  
- nb-win должен быть включён и WG Up; иначе сайт «живой», данные/тайлы — 502 (fail closed).

## 3. Стек v0 (ADR 004 + поправка 2026-12-17)

| Слой | Выбор | Почему |
|------|--------|--------|
| SPA | Vue 3 + **Quasar** + **fequlib** + **MapLibre** | reuse деревьев/таблиц; карта отдельно; build → статика |
| API | **PostgREST** (или тонкий Node/`pg`) на nb-win, **read-only** | без Spring на v0; VIEW `org` |
| Тайлы | **Martin** (уже в docker-compose) | MVT из PostGIS |
| Edge | **nginx** на VPS (Caddy не ставим) | уже есть TLS/apex; auth Basic |
| Auth (старт) | Basic → позже oauth2-proxy/OIDC whitelist | единый gate на SPA+API+tiles |
| feQuLib | соседний клон `…/feQuLib`, dep `file:` как в femsq | не копировать компоненты в femaps |

Запасной путь (C): при боли RO API — Spring/GraphQL **только на nb-win**, не на VPS.

## 4. Доступ (слои)

1. TLS на VPS.  
2. Auth **перед** `/`, `/api`, `/tiles` (иначе тайлы утекут).  
3. RO-роль Postgres для API.  
4. Martin: без публичного WebUI; bind на WG / только с VPS.  
5. Rate limit на краю.  
6. `5434` / `3000` не в WAN.

## 5. URL

Origin: **`femaps.ontoline.ru`** (★2.1). A → `176.108.244.252` (VPS).  
Один origin — cookie-сессия на `/`, `/api`, `/tiles`.  
HSTS apex с `includeSubDomains` → для femaps HTTPS обязателен.

## 6. Экраны v0

1. Карта (read): слой(и) из Martin / MapLibre.  
2. Org: список + карточка на дату (`FemsqTable` / аналоги).  
3. Composition-дерево на дату (`FemsqTreeList`).  
4. (опц.) head / личная уния — если данные уже есть.

## 7. Вне scope v0

- Запись в `org` из UI  
- Spring/GraphQL **runtime** на VPS (и полный femsq-backend на старте)  
- Перенос `maps_db` на VPS  
- Растровые COG Lage (отдельный этап)  
- Публичный анонимный доступ  
- Копирование исходников fequlib в репо femaps

## 8. Связь с соседями

| Сосед | Связь |
|------|--------|
| `0006` org-structure | потребители VIEW/прецедентов; UI не меняет канон DDL |
| `0004` install | Martin/PostGIS docker уже заложены |
| `PROJECT.md` | оцифровка карт; веб — витрина чтения |
| femsq / feQuLib | UI-kit и паттерны; runtime femsq не на VPS; правки fequlib — в клон feQuLib |
