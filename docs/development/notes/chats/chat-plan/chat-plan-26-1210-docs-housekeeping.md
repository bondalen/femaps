# План: наведение порядка в docs/ и scripts/

**Чат:** 26-1210_docs_housekeeping  
**Путь:** `docs/development/notes/chats/chat-plan/chat-plan-26-1210-docs-housekeeping.md`  
**Дата создания:** 2026-12-10  
**Последнее обновление:** 2026-12-10  
**Версия плана:** 1.0.0  
**Статус:** ✅ completed — P0–P2 + приёмка; task `0005` → completed  

**Проект:** femaps  
**Задача registry:** `0005` (completed)  
**Предшественник:** [docs-system](chat-plan-26-1210-docs-system.md) `0001` ✅  

Легенда: ☐ pending · 🔶 in-progress · ✅ completed · ⏸ paused · ⛔ blocked.

---

## 0. Цель

Убрать бессистемные артефакты после docs-system: сырьё с корня `docs/`, смешение канона/черновиков в `org/`, плоский `scripts/`, отсутствие корневого и maps README.

### Критерий закрытия

1. Сырые чаты не лежат в корне `docs/` — только в `archive/chats/`. ✅  
2. В `org/README` явно разделены канон / legacy / draft. ✅  
3. Есть `docs/development/notes/sql/` с индексным README. ✅  
4. `scripts/` разнесён (sql org/maps, pilot) + `scripts/README.md`. ✅  
5. Корневой `README.md` + `maps/README.md`. ✅  

### Вне scope (остаётся)

| Область | Почему |
|---------|--------|
| ~~Удаление stubs `docs/chat/plan/`~~ | ✅ выполнено 2026-12-10 (каталог `docs/chat/` удалён) |
| Переписывание `sovereign_*` под новый ER | отдельный ADR |
| Абсолютные пути в `scripts/pilot/*.py` | правка на машине запуска |

---

## 2. Дерево работ

```text
0. Housekeeping docs/scripts                         ✅ 2026-12-10
│
├─ 1. P0 — сырьё и индексы                            ✅
│  ├─ 1.1 Перенос сырья docs/* → archive/chats/         ✅
│  ├─ 1.2 Баннеры + archive README                      ✅
│  └─ 1.3 Ссылки: org/README, планы, docs/README        ✅
│
├─ 2. P1 — канон org + notes/sql                      ✅
│  ├─ 2.1 org/README: статусы canon/legacy/draft        ✅
│  ├─ 2.2 26-1106 + 26-1101 → archive                   ✅
│  ├─ 2.3 Ярлыки legacy на sovereign_*                  ✅
│  └─ 2.4 docs/development/notes/sql/README             ✅
│
├─ 3. P2 — scripts и README репо                      ✅
│  ├─ 3.1 scripts/pilot/ + scripts/sql/{org,maps}/      ✅
│  ├─ 3.2 scripts/README.md + правка ссылок             ✅
│  ├─ 3.3 Корневой README.md                            ✅
│  └─ 3.4 maps/README.md                                ✅
│
└─ 4. Приёмка                                         ✅
   └─ 4.1 Чеклист §0 → task 0005 completed              ✅
```

**Сейчас ★:** нет (план закрыт).

---

## 4. Итог переносов

| Было | Стало |
|------|-------|
| `docs/26-0523_maps_chat.txt` | `archive/chats/` |
| `docs/26-1029_onto_and_db.md` | `archive/chats/` |
| `docs/26-1125_google_org_chat.md` | `archive/chats/` |
| `docs/26-1126_google_org_chat.md` | `archive/chats/` |
| `docs/org/26-1101_*` | `archive/chats/` |
| `docs/org/26-1106_*` | `archive/chats/` |
| `scripts/sql/001–004` | `scripts/sql/maps/` |
| `scripts/sql/010–023` | `scripts/sql/org/` |
| `scripts/pilot_*.py`, `check_rasters.py` | `scripts/pilot/` |

---

## 5. Журнал

| Дата | Событие |
|------|---------|
| 2026-12-10 | План 0.1.0; task `0005`; старт P0. |
| 2026-12-10 | P0–P2 выполнены; план **1.0.0** completed; task `0005` → completed. |
| 2026-12-10 | Удалён `docs/chat/` (stubs); канон планов только `…/chat-plan/`; правки README/rules/ADR. |
