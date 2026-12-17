# Решение 004: Веб-край ontoline.ru на VPS; данные и тайлы на nb-win

**Дата:** 2026-12-16  
**Последнее обновление:** 2026-12-17  
**Статус:** ✅ Принято · ★1.1 · 2026-12-16 · поправка стека UI 2026-12-17  
**Участники:** Александр  
**Задача:** `0007` (project `femaps`)  
**План:** [chat-plan-26-1216-web-ui.md](../../development/notes/chats/chat-plan/chat-plan-26-1216-web-ui.md)  
**Детали:** [note-26-1216-web-edge-architecture.md](../../development/notes/chats/chat-plan/notes/note-26-1216-web-edge-architecture.md)

## Проблема

Накопились прецеденты в `maps_db` / schema `org`; без веб-UI их трудно удерживать. Домен **ontoline.ru** указывает на слабый VPS (корень WireGuard). Перенос PostGIS на VPS нежелателен. Нужна устойчивая топология: публичный вход + ограничение доступа + чтение org и (хотя бы) векторной карты.

## Рассмотренные варианты

1. **Только локальный UI на asus-kubuntu**  
   - Плюсы: ноль нагрузки на VPS.  
   - Минусы: нет доступа под ontoline.ru; не закрывает цель «сайт».

2. **Полный стек на VPS (Spring / PostGIS+Martin / тяжёлый runtime)**  
   - Плюсы: один хост.  
   - Минусы: слабая VM; риск для docs_registry; дублирование БД.

3. **Публичный туннель с nb-win в обход VPS**  
   - Плюсы: меньше hop.  
   - Минусы: ломает модель «ontoline.ru → VPS»; сложнее единый auth/DNS.

4. **Edge на VPS + data/tiles/API на nb-win через WG** (выбрано)  
   - Плюсы: DNS/TLS/auth на известном краю; тяжёлое там, где уже крутится `maps_db`/Martin; Postgres не в WAN.  
   - Минусы: сайт зависит от включения nb-win и WG; нужен аккуратный proxy.

### Клиентский стек (уточнение 2026-12-17)

| Вариант | Суть | Вердикт |
|---------|------|---------|
| A | SPA **Quasar + fequlib** + MapLibre (статика на VPS); RO API тонкий на nb-win | **принято** |
| B | Полный runtime femsq (Spring+GraphQL) на nb-win с первого дня | отложено (избыточно для RO v0; JVM рядом с PostGIS/Martin) |
| C | Сначала A, при боли API — Spring/GraphQL только на nb-win | запасной путь |
| «Голый» Vite без Quasar/fequlib | быстрее старт, но дублирует деревья/таблицы | отвергнуто в пользу reuse fequlib |

## Решение

Принят **вариант 4** топологии (чат плана `0007`, узел ★1.1, 2026-12-16) и **вариант A** клиентского стека (2026-12-17).

1. **VPS:** TLS, auth gate, раздача **собранной** статики SPA, reverse proxy `/api` и `/tiles` → `10.7.0.3`. **Не** Java/Spring, **не** PostGIS, **не** Martin.  
2. **nb-win:** `maps_db`, Martin, тонкий RO API (PostgREST или аналог). Spring/GraphQL на nb-win — не обязателен для v0 (путь C при необходимости).  
3. **Клиент:** Vue 3 + **Quasar** + **fequlib** (`file:` на соседний клон, как в femsq) + **MapLibre**. После `build` — статика; тяжесть Quasar/fequlib на VPS не ложится. Компоненты fequlib **не копировать** в femaps.  
4. **Auth** покрывает SPA, API и тайлы (один origin / поддомен). При недоступности nb-win или WG — fail closed (502).  
5. Порты БД и Martin **не** публиковать в интернет.  
6. **Карта и org раздельно:** schema `org` без геометрии; карта — векторные слои PostGIS через Martin; в UI org — список и дерево рядом с картой (в т.ч. `FemsqTreeList`). Канон `docs/org` этим решением не меняется.

**Запрет на VPS** касается **runtime** femsq (JVM/GraphQL/dev-server), а не UI-kit’а. Доработки fequlib из femaps допустимы и желательны (польза соседним проектам).

Origin: **`femaps.ontoline.ru`** (★2.1). Edge: **nginx** (уже на VPS; Caddy не ставим). Auth v0: Basic в nginx. PostgREST vs тонкий Node — узел **3.2**.

## Последствия

| Плюс | Минус / работа |
|------|----------------|
| Соответствует «ontoline.ru на VPS» | Runbook: nb-win must be on |
| Слабый VPS не держит PostGIS/JVM | Нужны WG-маршруты и health/502 |
| Карта + org; reuse fequlib (деревья/таблицы) | Quasar+MapLibre склеить аккуратно; бандл больше «голого» Vite |
| Канон `org` не обязан меняться | VIEW под API — по узлам плана |
| Улучшения fequlib → femsq и др. | Держать соседний клон feQuLib в sync |

## Статус принятия

- Принято 2026-12-16 в чате плана `0007` (★1.1), Александр: топология edge/data/auth, пункт 6 (org / Martin).  
- Поправка 2026-12-17: клиент = Quasar + fequlib + MapLibre (вариант A); Spring не на VPS; тонкий RO API на nb-win для v0.
