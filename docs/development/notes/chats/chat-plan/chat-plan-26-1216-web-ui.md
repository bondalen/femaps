# План: веб-UI и край ontoline.ru (VPS edge + nb-win data)

**Чат:** 26-1216_web_ui  
**Путь:** `docs/development/notes/chats/chat-plan/chat-plan-26-1216-web-ui.md`  
**Дата создания:** 2026-12-16  
**Последнее обновление:** 2026-12-23  
**Версия плана:** 0.1.19  
**Статус:** 🔶 in-progress — ★ → **4.6.2.6.6** осмотр ленты ЖЦ; seed `saxony` `037`; принято ADR 005 (дата закрытия = последний день жизни); состав сдвинут; дата на карточке отложена

**Проект:** femaps  
**Задача registry:** `0007` (in-progress)  
**Стек (цель):** SPA Vue3 + **Quasar + fequlib** + MapLibre · edge **nginx** на VPS · RO API/Martin/`maps_db` на nb-win  
**Архитектура:** [note-26-1216-web-edge-architecture.md](notes/note-26-1216-web-edge-architecture.md) · [ADR 004](../../../../project/decisions/004-web-edge-ontoline.md) ✅  
**UI kit:** соседний клон `/home/alex/projects/java/spring/vue/feQuLib` (`file:` как в femsq; не копировать)  
**Соседи:** [0006 org-structure](chat-plan-26-1210-org-structure.md) · [0004 install](chat-plan-26-0526-install.md) · [0001 docs-system](chat-plan-26-1210-docs-system.md) ✅ · femsq / feQuLib · `PROJECT.md` (Martin)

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

1. ADR: топология edge/data/auth принята. ✅ 2026-12-16 · UI-стек A (Quasar+fequlib) ✅ 2026-12-17  
2. `femaps.ontoline.ru` отдаёт SPA за auth. ✅ 2026-12-17 (OpenLayers+org list)  
3. Proxy `/tiles` → Martin; слой railways в UI. ✅ OpenLayers Canvas (без WebGL)  
4. Proxy `/api` → RO API; экраны org list + composition (`FemsqTreeList`) на дату. 🔶 list ✅; tree → 4.4  
5. Runbook в `remote-development.md` / `project-docs.json` (без секретов). ☐ (3.0.5)  
6. Устойчивый ops-доступ asus → nb-win по WG (SSH; без Docker TCP API). ✅ 2026-12-17  
7. Канон `docs/org` **не** меняется этим планом (кроме явных VIEW под API — отдельный узел). 🔶 `036` search VIEW · даты закрытия — [ADR 005](../../../../project/decisions/005-org-close-date-last-day.md) ✅ 2026-12-23

### Вне scope

| Область | Почему |
|---------|--------|
| Запись/редактирование `org` из UI | сначала чтение прецедентов |
| Spring/GraphQL **runtime** на VPS | слабая VM; запрет ADR 004 |
| Полный femsq-backend на старте v0 | избыточно для RO; запасной путь C на nb-win |
| Копирование исходников fequlib в femaps | только соседний клон + `file:` |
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
5. **UI-kit femsq (Quasar+fequlib) — да;** runtime femsq (JVM/GraphQL) на VPS — **нет**. SPA после build = статика.  
6. Секреты не в git; пароли/сертификаты — на хостах / `.env` вне репо.  
7. Правки fequlib — в клон feQuLib (польза femsq и др.), не форк внутрь femaps.  
8. **Ops к nb-win только по WG:** SSH (ключ) для shell/docker; сервисы по портам WG; Docker API (`2375`) не открывать.

---

## 2. Дерево работ

```text
0. Веб-UI и край ontoline.ru                          🔶 2026-12-16
│
├─ 1. Архитектура и документация                      ✅ 2026-12-17
│  ├─ ★1.1 ADR 004: edge VPS / data nb-win / auth       ✅ 2026-12-16
│  ├─ ★1.6 Стек UI: Quasar + fequlib + MapLibre (A)     ✅ 2026-12-17
│  ├─ 1.2 note архитектуры v0                           ✅ 2026-12-17
│  ├─ 1.3 project-docs.json: роль VPS / public edge     ✅ 2026-12-16
│  ├─ 1.4 remote-development.md: раздел public edge     ✅ 2026-12-17
│  └─ 1.5 docs/README + ссылки планов                   ✅ 2026-12-16
│
├─ 2. DNS / TLS / edge на VPS                         ✅ 2026-12-17
│  ├─ ★2.1 femaps.ontoline.ru → VPS                     ✅ 2026-12-16
│  │  ├─ 2.1.1 Подтвердить: публичный IP VPS = apex A   ✅ 2026-12-16
│  │  ├─ 2.1.2 Selectel: A `femaps` → IP VPS            ✅ 2026-12-16
│  │  ├─ 2.1.3 dig: femaps.ontoline.ru → тот же IP      ✅ 2026-12-16
│  │  └─ 2.1.4 Закрыть ★2.1 / обновить project-docs     ✅ 2026-12-16
│  ├─ ★2.2 Edge: nginx + TLS (Caddy не ставим)          ✅ 2026-12-17
│  │  ├─ 2.2.1 Выбор: nginx (уже на VPS)                ✅ 2026-12-16
│  │  ├─ 2.2.2 Site femaps.*; не ломать apex/www        ✅ HTTP stub 2026-12-17
│  │  ├─ 2.2.3 certbot/LE на femaps.ontoline.ru         ✅ 2026-12-17 (до 2027-03-17)
│  │  └─ 2.2.4 Smoke: https://femaps… → 200/заглушка    ✅ 2026-12-17
│  ├─ ★2.3 Auth gate (Basic → oauth2-proxy/OIDC)        ✅ 2026-12-17
│  │  ├─ 2.3.1 Выбор v0: Basic Auth (nginx)             ✅ htpasswd femaps
│  │  ├─ 2.3.2 Gate на `/`, `/api`, `/tiles`            ✅ server-level auth_basic
│  │  └─ 2.3.3 Smoke: без логина → 401; с логином OK    ✅ браузер stub
│  └─ 2.4 Отдача заглушки SPA / health                  ✅ (stub; SPA → 4.5)
│
├─ 3. Backend на nb-win (тяжёлое)                     🔶
│  ├─ ★3.0 Ops-доступ asus → nb-win по WG (SSH)         ✅ 2026-12-17
│  │  ├─ 3.0.1 OpenSSH на nb-win (Win32 Preview 10.4)   ✅ winget; WSL portproxy отклонён
│  │  ├─ 3.0.2 Ключ asus → administrators_authorized_keys ✅ + FW 10.7.0.0/24
│  │  ├─ ★3.0.3 Smoke: asus `ssh nb-win` → nb-win\admin ✅
│  │  ├─ 3.0.4 `~/.ssh/config` Host nb-win (User Admin) ✅
│  │  ├─ 3.0.5 Runbook + project-docs (SSH по WG)       ☐
│  │  └─ 3.0.6 Запрет: Docker TCP API 2375/2376         ✅ принцип
│  ├─ ★3.1 Martin: bind WG / доступ только с VPS        ✅ 2026-12-17
│  │  ├─ 3.1.1 Проверить docker Martin на nb-win        ✅ отвечает с VPS
│  │  ├─ 3.1.2 Bind :3000 (docker 3000:3000; WAN VPS закрыт) ⚠ ужесточить на nb-win позже
│  │  ├─ 3.1.3 С VPS: curl + nginx `/tiles/` → catalog  ✅ + Basic
│  ├─ ★3.2 PostgREST RO к maps_db                       ✅ 2026-12-17
│  │  ├─ 3.2.1 Выбор: PostgREST (не Node)               ✅ 2026-12-17
│  │  ├─ 3.2.2 Деплой на nb-win; слушать WG :3001       ✅ 2026-12-17 /org JSON
│  │  └─ 3.2.3 Proxy /api с VPS → nb-win                ✅ Basic → germany (asus+nb-win)
│  ├─ 3.3 RO-роль Postgres + нужные VIEW                🔶 ‖
│  │  ├─ 3.3.1 Роль maps_ro (SELECT only)               ✅ 035 applied 2026-12-17
│  │  └─ 3.3.2 VIEW под list/tree (без смены канона)    🔶 `036` org_real_name_search
│  ├─ 3.5 Ужесточить bind портов к `10.7.0.3`           ☐ ‖ с 5.2
│  │  └─ (5434 / 3000 / 3001 — не 0.0.0.0 на nb-win)
│  └─ 3.4 Smoke: VPS → WG → Martin/API                  ✅ 2026-12-17
│
├─ 4. SPA v0 (Quasar + fequlib + MapLibre)            🔶
│  ├─ ★4.1 Скелет Quasar + file:fequlib + MapLibre      ✅ 2026-12-17
│  │  ├─ 4.1.1 Клон/sync feQuLib; check экспортов       ✅ feQuLib@3597e29; FemsqTable/TreeList
│  │  ├─ 4.1.2 Каркас приложения (layout, роуты)        ✅ web/ Quasar+Vite
│  │  └─ 4.1.3 Dev: asus → WG → API/Martin на nb-win    ✅ proxy :5176 → 3001/3000
│  ├─ 4.2 Экран карта: ≥1 слой /tiles                   ✅ OpenLayers+railways (FF/Chrome/Cursor)
│  ├─ 4.3 Org list + карточка (FemsqTable…)             🔶 поиск имён + верх карточки; дата на карточке ⏸
│  ├─ 4.4 Composition-дерево (FemsqTreeList, дата)      ✅ 2026-12-17 smoke OK
│  ├─ 4.6 UI-дизайн v1 (обсуждение → узлы)              🔶 ← сейчас
│  │     note: [note-26-1218-web-ui-design.md](notes/note-26-1218-web-ui-design.md)
│  │  ├─ 4.6.1 Осмотр `/org` (desktop + телефон)         ✅ 2026-12-22
│  │  ├─ 4.6.2 Низ карточки `org_real`: вкладки          🔶 ← сейчас
│  │  │  ├─ ★4.6.2.1 Каркас: ЖЦ / состав / должности    ✅ 2026-12-22 пустые состояния, сплиттер, телефон
│  │  │  ├─ 4.6.2.2 Вкладка «Жизненный цикл»             ✅ 2026-12-22 `org_life` + роли create/end
│  │  │  ├─ ★4.6.2.6 ЖЦ: все виды, присоединения, выделения 🔶
│  │  │  │     note: [note-26-1222-org-life-variants.md](notes/note-26-1222-org-life-variants.md)
│  │  │  │  ├─ 4.6.2.6.1 Матрица видов + поиск прецедентов ✅ 2026-12-22 БД, тексты проекта, внешние кандидаты
│  │  │  │  ├─ 4.6.2.6.2 Макет ленты `FemsqTreeList`         ✅ 2026-12-22 согласован реализацией
│  │  │  │     note: [note-26-1222-org-life-tree-mockup.md](notes/note-26-1222-org-life-tree-mockup.md)
│  │  │  │  ├─ 4.6.2.6.3 Отбор прецедентов для seed       ☐ решение; канон `docs/org` не менять
│  │  │  │  ├─ 4.6.2.6.4 Дерево ЖЦ на текущих данных      ✅ 2026-12-22 обратные роли + пакет 1945
│  │  │  │  ├─ 4.6.2.6.5 Seed выбранных прецедентов       🔶 2026-12-23 `saxony` `037`; `separ_acqu` 1815 ещё нет
│  │  │  │  │     note: [note-26-1223-saxony-seed.md](notes/note-26-1223-saxony-seed.md)
│  │  │  │  ├─ ★4.6.2.6.6 Осмотр дерева всех видов        ☐ desktop + телефон
│  │  │  │  └─ 4.6.2.6.7 Note + журнал                    ☐
│  │  │  ├─ 4.6.2.3 Вкладка «Состав»                     ☐ effective-рёбра; клик → карточка
│  │  │  ├─ 4.6.2.4 Вкладка «Должности»                  ☐ штат / head / титулы / уния
│  │  │  └─ 4.6.2.5 Note + журнал плана по сегменту     ☐
│  │  ├─ 4.6.3 Дата на карточке                          ⏸ ход `/org` показывает, что может не понадобиться
│  │  ├─ 4.6.4 Вкладка «Управление»                      ☐ после seed `org_rel_management`
│  │  └─ 4.6.5 Выкладка этого UI на прод                 ☐ только по явной просьбе
│  └─ 4.5 Сборка → статика на VPS (`/var/www/femaps`)   ✅ 2026-12-17 femaps.ontoline.ru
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
| O4 | 2.2.* | SSH `user1`: docroot `/var/www/femaps`, vhost `femaps.ontoline.ru`, certbot | HTTPS → stub/SPA. Не ломать apex `ontoline.ru` |
| O5 | 2.3.* | Basic Auth (htpasswd) на весь origin femaps в nginx | ✅ anon 401; с паролем stub в браузере |
| O6 | 3.1.* | На nb-win: Martin слушает WG `10.7.0.3:3000`, не публичный WAN | ✅ VPS→Martin + `/tiles/catalog` за auth; bind ужесточить позже |
| O9a–c | ★3.0 | Win32-OpenSSH Preview; ключ в `administrators_authorized_keys`; `ssh nb-win` = `Admin` | ✅ 2026-12-17 |
| O7 | 3.2.2–3.2.3 | PostgREST + nginx `/api` + Basic smoke | ✅ germany с asus и nb-win |
| O8 | 4.5 | Выложить **сборку Quasar+fequlib** в `/var/www/femaps` | ✅ карта+org на `femaps.ontoline.ru` |
| O10 | 4.4 | Smoke composition-дерево (после реализации) | дерево на дату за auth |

Секреты (пароли Basic, `.env` PostgREST) — только на хостах / вне git.

---

## 3. Решения (журнал)

| Дата | Решение |
|------|---------|
| 2026-12-16 | БД остаётся на nb-win; VPS — edge only. |
| 2026-12-16 | Карта read через Martin + MapLibre; org — таблицы рядом (геометрии org пока нет). |
| 2026-12-16 | Не тащить Spring/GraphQL **runtime** на VPS; (устарело) черновик «голый Vite» — см. 2026-12-17. |
| 2026-12-17 | **Стек A:** SPA = Quasar + fequlib + MapLibre (статика на VPS); RO API тонкий на nb-win; Spring на VPS запрещён; путь C (Spring на nb-win) — запасной. ADR 004 поправлен; ★1.6 ✅. |
| 2026-12-16 | Auth обязателен на SPA+API+tiles; старт — Basic или oauth2-proxy, затем OIDC whitelist. |
| 2026-12-16 | **ADR 004 принят** (★1.1). Дописано: schema `org` без геометрии; карта — слои Martin; org в UI — list/tree. Поддомен, Caddy/nginx, механизм auth и PostgREST vs Node — узлы 2.1–2.3 и 3.2. |
| 2026-12-16 | Origin: **`femaps.ontoline.ru`** (★2.1, имя). A-записи нет (`dig` пустой). Apex `ontoline.ru` → `176.108.244.252`, NS Selectel. Узел не закрыт, пока A не укажет на VPS. |
| 2026-12-16 | Edge v0: предпочтительно **Caddy** (авто TLS + basicauth проще nginx); финальный выбор — узел 2.2.1. Auth v0 — **Basic** на весь origin (2.3.1). |
| 2026-12-16 | **2.2.1 ✅ nginx**: уже стоит (1.18), :80/:443 заняты; Caddy нет. `user1` sudo NOPASS. Auth v0 — Basic в nginx. Caddy на этот хост не ставим (конфликт портов). |
| 2026-12-17 | **Ops к nb-win:** только WG. SSH (ключ) для shell/docker; сервисы по портам; **не** Docker TCP API. SMB — файлы. Узел ★3.0 / O9a–O9c. |
| 2026-12-22 | Низ карточки `org_real`: три вкладки **Жизненный цикл / Состав / Должности**; старт — ЖЦ. Фильтра «на дату» на карточке нет: видны все периоды лица. Язык шапки — подписи вкладок, колонок и ярлыки типов; имена org и титулы должностей — все языки. Состав: оба направления, `eff_*`, клик по коду `org_real` открывает карточку. Должности: штат, head, титулы, уния. Управление — отдельный узел после seed. Дата на карточке ⏸. Канон `docs/org` не менять. Прод не выкладывать. |
| 2026-12-22 | ЖЦ на карточке расширяется на присоединения и выделения: лента `FemsqTreeList`, прямые и обратные роли, temp-пакет. Нужны все виды канона, включая пустой seed; недостающие прецеденты ищем в текстах проекта и вне их. Состав **4.6.2.3** после блока **4.6.2.6**. Seed — только после отбора. Канон не менять. Прод не выкладывать. |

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
| 2026-12-17 | ★1.6 / ADR 004 поправка: Quasar+fequlib+MapLibre; не Spring на VPS. Блок 1 ✅. Операционно ★ → **2.2** / O4d. |
| 2026-12-17 | O4d ✅: `/var/www/femaps/index.html` stub. След.: HTTP vhost femaps (O4e). |
| 2026-12-17 | O4e: nginx -t OK, но `Host: femaps` → Welcome default (не stub). Диагностика server_name / sites-enabled. |
| 2026-12-17 | O4e ✅ HTTP: stub 248 B по Host femaps; vhost в nginx -T. След.: certbot (2.2.3). |
| 2026-12-17 | ★2.2 ✅: LE `femaps.ontoline.ru` (live, expiry 2027-03-17); HTTPS stub. ★ → **2.3** Basic Auth. |
| 2026-12-17 | auth_basic включён. С asus: anon/bad → 401 + realm femaps. На VPS curl без -u дал 200 (вероятно локальный netrc/кэш) — ориентир внешний. |
| 2026-12-17 | ★2.3 ✅: браузер — stub за Basic. Блок **2** ✅. ★ → **3.1** Martin (доступ VPS→nb-win). |
| 2026-12-17 | Martin: VPS→`10.7.0.3:3000` OPEN/200; WAN VPS:3000 закрыт. Catalog: есть `railways` (+ tiger…). docker `3000:3000` — ужесточить bind позже. |
| 2026-12-17 | nginx `/tiles/` → Martin; anon=401. Smoke catalog по HTTPS с паролем — ещё раз (HTTP 127.0.0.1 дал 301). |
| 2026-12-17 | ★3.1 ✅: `/tiles/catalog` за Basic → JSON Martin. ★ → **3.2** RO API (PostgREST предпочт. для v0). |
| 2026-12-17 | ★3.2.1 PostgREST; ★3.3.1 ✅ `maps_ro` (`035`); docker-compose + `maps-postgrest` :3001. Деплой ждёт SSH (★3.0). |
| 2026-12-17 | v0.1.6: узел **★3.0** Ops SSH по WG (O9a–O9c). ★ → **3.0.1**. После smoke — 3.2.2 compose. |
| 2026-12-17 | O9a Windows OpenSSH: `Add-WindowsCapability` → «исходные файлы не найдены»; sshd нет. WG `10.7.0.3` OK. Pivot → **sshd в WSL**. |
| 2026-12-17 | O9a″: openssh-server в Ubuntu WSL; sshd Listen :22; eth0 `172.17.34.15`. След.: ключ + portproxy `10.7.0.3:22`→WSL. |
| 2026-12-17 | portproxy WG→WSL: баннер локально OK, с asus reset. Pivot: **Win32-OpenSSH Preview 10.4** (winget) — sshd Running. |
| 2026-12-17 | ★3.0 ✅: `ssh nb-win` → `nb-win\admin` (ключ asus). ★ → **3.2.2** PostgREST. |
| 2026-12-17 | ★3.2.2 ✅: `maps-postgrest` :3001; `/org?limit=1` → germany. ★ → **3.2.3** `/api` nginx. |
| 2026-12-17 | nginx `/api/` → `10.7.0.3:3001/`; anon `/api` = 401. Ждём curl с Basic → JSON. |
| 2026-12-17 | ★3.2 + 3.4 ✅: Basic `/api/org` → germany (asus + nb-win). Блок 3 (крит. путь) ✅. ★ → **4.1** SPA. |
| 2026-12-17 | ★4.1: каталог `web/` — Quasar+Vite+fequlib+MapLibre; proxy `/api`→:3001, `/tiles`→:3000. |
| 2026-12-17 | Карта: Chrome GPU disabled в settings → MapLibre/WebGL fail. v0 → **OpenLayers Canvas** (MVT railways); MapLibre — опция при WebGL. |
| 2026-12-17 | Chrome починен: HW accel off + `--disable-gpu`; карта OK. ★4.2 ✅. ★ → **4.3** org UI. |
| 2026-12-17 | Org list smoke ✅ (FemsqTable, ~14 строк). ★ → **4.5** выкладка SPA на VPS. |
| 2026-12-17 | 4.5: `web/dist` → `/var/www/femaps`; nginx `try_files` → SPA. Smoke: https://femaps.ontoline.ru/ |
| 2026-12-17 | ★4.5 ✅ production: карта railways + UI. ★ → **4.4** FemsqTreeList composition. |
| 2026-12-17 | 4.4: вкладка Composition + FemsqTreeList на дату (org_rel_composition_effective). |
| 2026-12-17 | ★4.4 ✅ composition на проде. Пауза реализации UI → **обсуждение элементов** (4.6). |
| 2026-12-18 | Handoff: UI-дизайн → **новый чат** (task `0007` / ★4.6). Note `notes/note-26-1218-web-ui-design.md`. Ops-чат: `186946a7-b92d-49e6-a3a9-f4611ffcfc69`. |
| 2026-12-21 | ★4.6: согласован первый объём `org_real` — поиск всех имён (server) + дерево имён сверху; хром ru/en. Остальное после осмотра. Реализация + VIEW `036`. |
| 2026-12-21 | Осмотр: UI и фильтр OK. Темы FEMSQ (Kimbie Dark / VS Light) + сплиттер под именами на карточке `org_real`. Прод не выкладывать. |
| 2026-12-21 | Кнопка фильтров поиска: `v-model:filters-visible`. Телефон в UI: шапка в два ряда; `/org` список или карточка. Прод не выкладывать. |
| 2026-12-22 | Осмотр `/org` на dev: каркас desktop/телефон держится. Согласованы вкладки низа карточки. В план: **4.6.1 ✅**, **4.6.2** ЖЦ/состав/должности, дата **4.6.3 ⏸**. ★ → **4.6.2.1** каркас вкладок. Прод не выкладывать. |
| 2026-12-22 | **4.6.2.1 ✅**: на карточке вкладки ЖЦ / состав / должности, пустые состояния, хром ru/en, сплиттер и телефон. Данные вкладок — следующие узлы. ★ → **4.6.2.2**. Прод не выкладывать. |
| 2026-12-22 | **4.6.2.2 ✅**: вкладка ЖЦ — `org_life`, способы из справочников, роли separ/divis/merge и acqui/merge; клик по связанному `org_real` открывает карточку. Дата BC как в API. ★ → **4.6.2.3**. Прод не выкладывать. |
| 2026-12-22 | В план: **4.6.2.6** расширение ЖЦ на все виды канона. **4.6.2.6.1 ✅**: матрица видов, текущий seed, кандидаты из текстов проекта и внешний поиск. Note `note-26-1222-org-life-variants.md`. ★ → **4.6.2.6.2** макет ленты. Состав сдвинут. Seed и канон не трогали. Прод не выкладывать. |
| 2026-12-22 | **4.6.2.6.2 🔶**: макет ленты `FemsqTreeList` — все виды канона, обратные роли, temp-пакет. Note `note-26-1222-org-life-tree-mockup.md`. Код вкладки не меняли. Ждёт согласования. Seed и канон не трогали. Прод не выкладывать. |
| 2026-12-22 | Макет принят к реализации, правки позже при необходимости. **4.6.2.6.2 ✅**, **4.6.2.6.4 ✅**: вкладка ЖЦ — лента `FemsqTreeList` на текущем seed, обратные выделения/присоединения, пакет 1945. Seed не расширяли. ★ → **4.6.2.6.6** осмотр. Прод не выкладывать. |
| 2026-12-22 | Осмотр **4.6.2.6.6**: на карточке `brandenburg` у «Присоединил» был ребёнок «лицо», без явного «что». Обратные роли: присоединение — «присоединённое», выделение — «выделенное», доли раздела — «доля». В подписи участника рядом с ролью стоит `code`. Seed и канон не меняли. ★ остаётся **4.6.2.6.6**. Прод не выкладывать. |
| 2026-12-23 | Seed `saxony` по [Sachsen_26-1223.md](../../../../examples/Sachsen_26-1223.md): `037` applied. Create `separ` ← `saxon_east` 0965-05-20, имена, `end_simple` 1952-07-23. Пакет 1815 / `part_of` / округа не вносили. Канон не меняли. **4.6.2.6.5** 🔶. ★ остаётся **4.6.2.6.6**. Прод не выкладывать. |
| 2026-12-23 | Принято **ADR 005**: дата закрытия = последний день жизни; если есть новое — крайний день, когда нового ещё нет. Канон `26-1210` §2.1. SQL/VIEW и seed 1952 не применяли. В файл Саксонии добавлен разбор земли Бранденбург ГДР: текущий `brandenburg` в БД — линия Пруссии до 1947, не это лицо. Прод не выкладывать. |
