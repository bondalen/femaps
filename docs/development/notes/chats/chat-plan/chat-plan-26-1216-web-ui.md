# План: веб-UI и край ontoline.ru (VPS edge + nb-win data)

**Чат:** 26-1216_web_ui  
**Путь:** `docs/development/notes/chats/chat-plan/chat-plan-26-1216-web-ui.md`  
**Дата создания:** 2026-12-16  
**Последнее обновление:** 2026-12-16  
**Версия плана:** 0.1.4  
**Статус:** 🔶 in-progress — ★2.1 ✅; ★ **2.2** — SSH ок (`user1`); выбор edge

**Проект:** femaps  
**Задача registry:** `0007` (in-progress)  
**Стек (цель):** SPA Vue/Vite + MapLibre · edge Caddy/nginx на VPS · API/Martin/`maps_db` на nb-win  
**Архитектура:** [note-26-1216-web-edge-architecture.md](notes/note-26-1216-web-edge-architecture.md) · [ADR 004](../../../../project/decisions/004-web-edge-ontoline.md) ✅  
**Соседи:** [0006 org-structure](chat-plan-26-1210-org-structure.md) · [0004 install](chat-plan-26-0526-install.md) · [0001 docs-system](chat-plan-26-1210-docs-system.md) ✅ · `PROJECT.md` (Martin)

Легенда: ☐ pending · 🔶 in-progress · ✅ completed · ⏸ paused · ⛔ blocked.  
`★` — критический путь. `‖` — можно параллельно.

---

## 0. Цель

Дать **читаемый веб-доступ** к накопленным данным femaps под **ontoline.ru** (DNS → VPS), не перенося тяжёлое на слабую ВМ:

1. **Край** на VPS: TLS, ограничение доступа, статика SPA, reverse proxy.  
2. **Данные и тайлы** на nb-win: `maps_db`, Martin, тонкий read-only API.  
3. **UI:** org-прецеденты (список / дерево на дату) + **картография read** (MapLibre ← Martin).  
4. Postgres/Martin **не** в WAN.

### Критерий закрытия (черновик)

1. ADR: топология edge/data/auth принята. ✅ 2026-12-16  
2. `femaps.ontoline.ru` отдаёт SPA за auth. ☐  
3. Proxy `/tiles` → Martin на nb-win; MapLibre показывает ≥1 слой. ☐  
4. Proxy `/api` → RO API; экраны org list + composition на дату. ☐  
5. Runbook в `remote-development.md` / `project-docs.json` (без секретов). ☐  
6. Канон `docs/org` **не** меняется этим планом (кроме явных VIEW под API — отдельный узел). ☐

### Вне scope

| Область | Почему |
|---------|--------|
| Запись/редактирование `org` из UI | сначала чтение прецедентов |
| Полный стек femsq (Spring + Quasar + GraphQL) | тяжело; рано |
| Перенос `maps_db` на VPS | слабая VM; источник истины — nb-win |
| Растры Lage / COG | отдельный этап после MVT |
| Публичный анонимный доступ | только после явного решения |
| Изменение DDL структуры `org` (0006) | другой план |

---

## 1. Принципы

1. **VPS = витрина и замок**, не склад данных.  
2. **Один origin** (поддомен) для SPA + `/api` + `/tiles` — auth cookie работает везде.  
3. **Fail closed:** nb-win/WG down → 502, не «открытый» сайт без данных.  
4. **Auth до тайлов** — иначе MVT утечёт мимо логина.  
5. Стек ближе к «лёгкому Vite», не к femsq runtime.  
6. Секреты не в git; пароли/сертификаты — на хостах / `.env` вне репо.

---

## 2. Дерево работ

```text
0. Веб-UI и край ontoline.ru                          🔶 2026-12-16
│
├─ 1. Архитектура и документация                      ✅ 2026-12-16
│  ├─ ★1.1 ADR 004: edge VPS / data nb-win / auth       ✅ 2026-12-16
│  ├─ 1.2 note архитектуры v0                           ✅ 2026-12-16
│  ├─ 1.3 project-docs.json: роль VPS / public edge     ✅ 2026-12-16
│  ├─ 1.4 remote-development.md: раздел public edge     ✅ 2026-12-16
│  └─ 1.5 docs/README + ссылки планов                   ✅ 2026-12-16
│
├─ 2. DNS / TLS / edge на VPS                         🔶
│  ├─ ★2.1 femaps.ontoline.ru → VPS                     ✅ 2026-12-16
│  │  ├─ 2.1.1 Подтвердить: публичный IP VPS = apex A   ✅ 2026-12-16
│  │  ├─ 2.1.2 Selectel: A `femaps` → IP VPS            ✅ 2026-12-16
│  │  ├─ 2.1.3 dig: femaps.ontoline.ru → тот же IP      ✅ 2026-12-16
│  │  └─ 2.1.4 Закрыть ★2.1 / обновить project-docs     ✅ 2026-12-16
│  ├─ ★2.2 Edge: nginx + TLS (Caddy не ставим)          🔶
│  │  ├─ 2.2.1 Выбор: nginx (уже на VPS)                ✅ 2026-12-16
│  │  ├─ 2.2.2 Site femaps.*; не ломать apex/www        ☐  ← оператор (+агент конфиг)
│  │  ├─ 2.2.3 certbot/LE на femaps.ontoline.ru         ☐
│  │  └─ 2.2.4 Smoke: https://femaps… → 200/заглушка    ☐
│  ├─ ★2.3 Auth gate (Basic → oauth2-proxy/OIDC)        ☐
│  │  ├─ 2.3.1 Выбор v0: Basic Auth (nginx)             ☐
│  │  ├─ 2.3.2 Gate на `/`, `/api`, `/tiles`            ☐
│  │  └─ 2.3.3 Smoke: без логина → 401; с логином OK    ☐
│  └─ 2.4 Отдача заглушки SPA / health                  ☐
│
├─ 3. Backend на nb-win (тяжёлое)                     ☐
│  ├─ ★3.1 Martin: bind WG / доступ только с VPS        ☐
│  │  ├─ 3.1.1 Проверить docker Martin на nb-win        ☐  ← оператор
│  │  ├─ 3.1.2 Bind :3000 на 10.7.0.3 (не 0.0.0.0 WAN) ☐
│  │  └─ 3.1.3 С VPS: curl http://10.7.0.3:3000/…     ☐
│  ├─ ★3.2 PostgREST (или тонкий API) RO к maps_db      ☐
│  │  ├─ 3.2.1 Выбор: PostgREST vs тонкий Node          ☐
│  │  ├─ 3.2.2 Деплой на nb-win; слушать WG             ☐
│  │  └─ 3.2.3 Proxy /api с VPS → nb-win                ☐
│  ├─ 3.3 RO-роль Postgres + нужные VIEW                ☐ ‖
│  │  ├─ 3.3.1 Роль maps_ro (SELECT only)               ☐
│  │  └─ 3.3.2 VIEW под list/tree (без смены канона)    ☐
│  └─ 3.4 Smoke: VPS → WG → Martin/API                  ☐
│
├─ 4. SPA v0                                          ☐
│  ├─ ★4.1 Скелет Vue3+Vite (+ MapLibre)                ☐
│  ├─ 4.2 Экран карта: ≥1 слой /tiles                   ☐
│  ├─ 4.3 Org list + карточка на дату                   ☐
│  ├─ 4.4 Composition-дерево (срез даты)                ☐
│  └─ 4.5 Сборка → статика на VPS                       ☐
│
├─ 5. Безопасность и эксплуатация                     ☐
│  ├─ 5.1 Rate limit / заголовки                        ☐ ‖
│  ├─ 5.2 Чеклист «ничего в WAN кроме 443»              ☐
│  │  ├─ 5.2.1 Снаружи: 5434/3000 закрыты               ☐
│  │  └─ 5.2.2 С VPS: 10.7.0.3:5434/3000 доступны       ☐
│  └─ 5.3 Runbook: nb-win must be on                    ☐
│
└─ 6. Приёмка                                         ☐
   ├─ 6.1 Сценарий: логин → карта + org tree            ☐
   └─ 6.2 Task 0007 → completed / хвосты                ☐
```

### Чеклист оператора (Александр) — шаги, которые нельзя сделать из Cursor

Порядок по критическому пути. Агент даёт **одно** указание за раз и ждёт результат.

| # | Узел | Действие оператора | Критерий «готово» |
|---|------|--------------------|-------------------|
| O1 | 2.1.1 | На VPS или в панели Selectel Cloud: подтвердить публичный IPv4 сервера | ✅ IP = `176.108.244.252` (DNS A + WG Endpoint; Cloud-консоль не нужна) |
| O2 | 2.1.2 | DNS Selectel (зона `ontoline.ru`): создать **A** `femaps` → IP из O1; TTL по умолчанию ок | ✅ запись в панели |
| O3 | 2.1.3 | Сообщить агенту; либо самому: `dig +short femaps.ontoline.ru A` | ✅ `176.108.244.252` |
| O4 | 2.2.* | SSH на VPS: поставить Caddy (или nginx), конфиг site `femaps.ontoline.ru` | HTTPS открывается (после LE). Вход: `user1@176.108.244.252` (и WG `10.7.0.1`) |
| O5 | 2.3.* | Задать Basic Auth (htpasswd / Caddy `basicauth`) на весь origin | Без пароля — 401 |
| O6 | 3.1.* | На nb-win: Martin слушает WG `10.7.0.3:3000`, не публичный WAN | С VPS curl к Martin ок; с интернета — нет |
| O7 | 3.2–3.3 | RO API + роль Postgres (по согласованному выбору) | `/api` через proxy с VPS отдаёт JSON |
| O8 | 4.5 | Выложить статику SPA на VPS (после сборки) | UI за auth на `femaps.ontoline.ru` |

Секреты (пароли Basic, `.env` PostgREST) — только на хостах / вне git.

---

## 3. Решения (журнал)

| Дата | Решение |
|------|---------|
| 2026-12-16 | БД остаётся на nb-win; VPS — edge only. |
| 2026-12-16 | Карта read через Martin + MapLibre; org — таблицы рядом (геометрии org пока нет). |
| 2026-12-16 | Не тащить Spring/Quasar/GraphQL на VPS; v0 = Vite SPA + PostgREST/тонкий API. |
| 2026-12-16 | Auth обязателен на SPA+API+tiles; старт — Basic или oauth2-proxy, затем OIDC whitelist. |
| 2026-12-16 | **ADR 004 принят** (★1.1). Дописано: schema `org` без геометрии; карта — слои Martin; org в UI — list/tree. Поддомен, Caddy/nginx, механизм auth и PostgREST vs Node — узлы 2.1–2.3 и 3.2. |
| 2026-12-16 | Origin: **`femaps.ontoline.ru`** (★2.1, имя). A-записи нет (`dig` пустой). Apex `ontoline.ru` → `176.108.244.252`, NS Selectel. Узел не закрыт, пока A не укажет на VPS. |
| 2026-12-16 | Edge v0: предпочтительно **Caddy** (авто TLS + basicauth проще nginx); финальный выбор — узел 2.2.1. Auth v0 — **Basic** на весь origin (2.3.1). |
| 2026-12-16 | **2.2.1 ✅ nginx**: уже стоит (1.18), :80/:443 заняты; Caddy нет. `user1` sudo NOPASS. Auth v0 — Basic в nginx. Caddy на этот хост не ставим (конфликт портов). |

---

## 4. Журнал плана

| Дата | Событие |
|------|---------|
| 2026-12-16 | Создан план; task **`0007`** in-progress; note архитектуры; ADR 004 draft; `project-docs.json` + `remote-development.md` + `docs/README`. ★ → **1.1** утверждение ADR. |
| 2026-12-16 | ★1.1 закрыт: ADR 004 → ✅ принято (пункт 6: org / Martin). Блок 1 ✅. ★ → **2.1** поддомен. Journal CLI в docs-registry нет — запись здесь; description task `0007` обновлён. |
| 2026-12-16 | ★2.1: имя **`femaps.ontoline.ru`**. `dig` — нет A/AAAA; `maps.ontoline.ru` тоже пусто. Apex `176.108.244.252`. Узел 🔶, не ✅. |
| 2026-12-16 | В план: детализация ★2.1–2.3 / 3.1–3.3 / 5.2 + **чеклист оператора O1–O8**. Режим: одно указание → результат. Текущий шаг: **O1 / 2.1.1**. |
| 2026-12-16 | Selectel DNS: A `ontoline.ru` и `www` → **176.108.244.252** (скрин). 2.1.1 частично: DNS ок; осталось сверить IP сервера в Cloud. |
| 2026-12-16 | **2.1.1 ✅** без Cloud-консоли: WG Endpoint VPS = `176.108.244.252` (`upgrade_fix` + живой `vps-vpn` → `10.7.0.1`). = A apex. Следующий шаг **O2 / 2.1.2**. |
| 2026-12-16 | **★2.1 ✅**: A `femaps` → `176.108.244.252` (скрин); `dig` = тот же IP. ★ → **2.2**. Блокер: SSH на VPS (ключи root/alex с asus — denied; консоль Selectel — пока нет входа). |
| 2026-12-16 | SSH ✅: `user1@176.108.244.252` (Ubuntu 22.04; MOTD: enp3s0 = 176.108.244.252). root/alex с asus — не ходить. След. шаг: что слушает :80/:443 (2.2.1). |
| 2026-12-16 | Inventory: nginx ii; listen 80/443; java :8082. Caddy нет. ★2.2 → nginx. След.: inventory sites (2.2.2 prep). |
| 2026-12-16 | nginx sites: `default` + `ontoline.ru` (80→301, 443 ssl, LE live `ontoline.ru`, root `/var/www/html`). certbot есть. femaps — отдельный vhost, apex не менять. |
| 2026-12-16 | Шаблон apex: HSTS `includeSubDomains` → femaps тоже требует HTTPS в браузерах после визита apex. `/files`+PHP не копировать. Docroot план: `/var/www/femaps`. |
| 2026-12-16 | Сессия остановлена перед O4d (docroot stub). След.: `/var/www/femaps` + nginx vhost + certbot для `femaps.ontoline.ru`. |
