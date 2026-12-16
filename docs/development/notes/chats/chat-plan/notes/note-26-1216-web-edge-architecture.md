# Note: веб-край ontoline.ru — архитектура v0

**Дата:** 2026-12-16  
**План:** [chat-plan-26-1216-web-ui.md](../chat-plan-26-1216-web-ui.md) · задача **`0007`**  
**Статус:** архитектура v0; решение — [ADR 004](../../../../../project/decisions/004-web-edge-ontoline.md) ✅ 2026-12-16  
**Контекст:** после DBeaver/прецедентов `org` — нужен UI; ВМ VPS слабая; БД остаётся на nb-win.

## 1. Исходные ограничения

| Факт | Следствие |
|------|-----------|
| DNS/сайт **ontoline.ru** → публичный IP VPS (`10.7.0.1` в WG) | край (TLS, auth, static, reverse proxy) на VPS |
| VPS слабый | **не** Java/Spring, **не** PostGIS, **не** тяжёлый Node runtime |
| `maps_db` + Martin уже на **nb-win** (`10.7.0.3`) | данные и тайлы остаются там |
| schema `org` без геометрии (канон) | карта = слои PostGIS (railways…); org = таблицы/деревья рядом |
| femsq = Spring + Quasar + GraphQL | **не** копировать целиком на этом этапе |
| docs-registry = тонкий Node+pg на VPS | образец «лёгкого» сервиса, не шаблон продукта |

## 2. Целевая топология

```text
Браузер ──HTTPS──► femaps.ontoline.ru (VPS)
                     │  Caddy/nginx: TLS · auth · proxy
                     ├─ /            SPA (Vue + MapLibre) — статика
                     ├─ /api/*   ──WG──► nb-win: PostgREST / тонкий API
                     └─ /tiles/* ──WG──► nb-win: Martin :3000
                                            │
                                            └─ maps_db :5434 (не в WAN)
```

- Postgres и Martin **не** публикуются в интернет.  
- Браузер видит только `https://femaps.ontoline.ru` (same-origin → cookie-auth на `/`, `/api`, `/tiles`).  
- nb-win должен быть включён и WG Up; иначе сайт «живой», данные/тайлы — 502 (fail closed).

## 3. Стек v0 (зафиксировано ADR 004)

| Слой | Выбор | Почему |
|------|--------|--------|
| SPA | Vue 3 + Vite + **MapLibre GL JS** | лёгко; карта из коробки; без полного Quasar |
| API | **PostgREST** (или тонкий Node/`pg`) на nb-win, **read-only** | без Spring; VIEW `org` |
| Тайлы | **Martin** (уже в docker-compose) | MVT из PostGIS |
| Edge | Caddy или nginx на VPS | TLS + auth + reverse proxy |
| Auth (старт) | Basic / oauth2-proxy → позже OIDC whitelist | единый gate на SPA+API+tiles |

## 4. Доступ (слои)

1. TLS на VPS.  
2. Auth **перед** `/`, `/api`, `/tiles` (иначе тайлы утекут).  
3. RO-роль Postgres для API.  
4. Martin: без публичного WebUI; bind на WG / только с VPS.  
5. Rate limit на краю.  
6. `5434` / `3000` не в WAN.

## 5. URL

Origin: **`femaps.ontoline.ru`** (решение ★2.1, 2026-12-16). A-запись на VPS ещё не создана (`dig` пустой; apex `ontoline.ru` → `176.108.244.252`).  
Один origin — cookie-сессия на `/`, `/api`, `/tiles`.

## 6. Экраны v0

1. Карта (read): слой(и) из Martin.  
2. Org: список + карточка на дату.  
3. Composition-дерево (срез даты).  
4. (опц.) head / личная уния — если данные уже есть.

## 7. Вне scope v0

- Запись в `org` из UI  
- Полный стек femsq (Spring/GraphQL/Quasar)  
- Перенос `maps_db` на VPS  
- Растровые COG Lage (отдельный этап)  
- Публичный анонимный доступ

## 8. Связь с соседями

| Сосед | Связь |
|-------|--------|
| `0006` org-structure | потребители VIEW/прецедентов; UI не меняет канон DDL |
| `0004` install | Martin/PostGIS docker уже заложены |
| `PROJECT.md` | оцифровка карт; веб — витрина чтения |
| femsq | только ориентир UI-паттернов, не runtime на VPS |
