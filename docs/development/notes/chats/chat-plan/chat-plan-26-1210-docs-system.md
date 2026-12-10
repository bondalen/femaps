# План: система правил и документации femaps (docs-registry + шаблон FEMSQ)

**Чат:** 26-1210_docs_system  
**Дата создания:** 2026-12-10  
**Последнее обновление:** 2026-12-10  
**Версия плана:** 1.0.0  
**Статус:** ✅ completed — приёмка **4.1** OK; task `0001` → completed; хвосты §5 ⏸

**Проект:** femaps  
**Задача registry:** `0001` (completed) — docs-registry project `femaps`  
**Шаблон:** FEMSQ `docs/project-documentation-rules.md` + ADR 008 (docs-registry)  
**Реестр:** Postgres `docs_registry` @ `10.7.0.1:5432` (VPS, `fedoc-postgres-age`)  
**Доменные данные:** `maps_db` @ `10.7.0.3:5434` schema `org` — **не** смешивать с реестром  
**Связанные планы:** [26-1124](chat-plan-26-1124-org-lifecycle.md) · [26-1029](chat-plan-26-1029-states-orgs.md) · [26-0526](chat-plan-26-0526-install.md)

Легенда: ☐ pending · 🔶 in-progress · ✅ completed · ⏸ paused · ⛔ blocked.  
`★` — критический путь. `‖` — можно параллельно.

Остальные разделы — детализация дерева §2. Правки порядка/состава — сначала в §2.

---

## 0. Цель

Развернуть в femaps дисциплину документации и правил агента:

1. **Работы** (задачи, WBS-элементы, журнал) — в **docs-registry** (project `femaps`).  
2. **Канон модели и планы** — в git (markdown), по ролям FEMSQ lite.  
3. **Окружения / WG / MCP** — в `project-docs.json` + `.cursorrules`, по образцу FEMSQ.  
4. **Не** копировать полный стек FEMSQ (`modules.json`, Maven `check-docs`, GraphQL-исключения).

### Критерий закрытия плана

1. Project `femaps` + задача `0001` в docs-registry; CLI smoke OK. ✅  
2. `docs/project-documentation-rules.md` + `.cursorrules` + `docs-sync` rule. ✅  
3. `docs/project/project-docs.json` с machines (asus-kubuntu, nb-win) + DSN maps_db / docs_registry. ✅  
4. `remote-development.md` + ADR «registry = канон работ». ✅  
5. Старые планы перенесены/пролинкованы в `development/notes/chats/chat-plan/`; сырой Sweden_26-1210 отделён от канона. ✅  
6. Следующая доменная работа (org) открывается уже по новым правилам. ✅ (`0002`/`0003`/`0004` + шапки)  

### Вне scope

| Область | Почему |
|---------|--------|
| Изменение schema `org` / SQL 020+ | другие планы (1124…) |
| Полный `check-docs` + pre-commit | фаза позже |
| Миграция истории FEMSQ JSON → registry | задача FEMSQ 0062 |
| UI продукта / business-processes | рано |

---

## 1. Принципы

1. **Три слоя:** registry (работы) ≠ markdown-канон ≠ `maps_db` (данные).  
2. **Одна задача registry ≈ одно направление** (обычно = один план чата).  
3. **Сырые чаты** (`examples/`, `archive/`) не правят канон `docs/org` напрямую.  
4. **Закрытие блока:** статус в плане + `task`/`journal` в registry (+ ADR/канон при смене модели).  
5. **Секреты** только в `.cursor/mcp.json` (gitignore).  
6. Правки порядка — сначала дерево §2.

---

## 2. Дерево работ

```text
0. Развёртывание системы документации femaps          ✅ 2026-12-10
│
├─ 1. Docs-registry (доступ и проект)                 ✅ 2026-12-10
│  ├─ 1.1 Клон репо + .env + CLI smoke                  ✅
│  │     · /home/alex/projects/docs-registry; project list OK
│  ├─ 1.2 project create --code femaps                  ✅
│  ├─ 1.3 task 0001 «Система документации и правил»     ✅
│  │     · chatPlan = этот файл; при закрытии → completed
│  └─ 1.4 (опц.) MCP-профиль registry отдельно от maps  ☐ ‖ ⏸
│
├─ 2. Правила и каркас docs в git                     ✅ 2026-12-10
│  ├─ 2.1 docs/project-documentation-rules.md (роли)    ✅ 2026-12-10
│  ├─ 2.2 .cursorrules (старт чата, sync, слои)         ✅ 2026-12-10
│  ├─ 2.3 .cursor/rules/docs-sync.mdc                   ✅ 2026-12-10
│  ├─ 2.4 docs/project/project-docs.json (machines)     ✅ 2026-12-10
│  ├─ 2.5 docs/development/remote-development.md        ✅ 2026-12-10
│  └─ 2.6 ADR-001: registry + markdown lite             ✅ 2026-12-10
│
├─ 3. Выравнивание существующих артефактов            ✅ 2026-12-10
│  ├─ 3.1 Перенос/symlink планов chat/plan → сюда       ✅ 2026-12-10
│  ├─ 3.2 Шапки планов: Задача registry + пути          ✅ 2026-12-10
│  ├─ 3.3 Sweden_26-1210 → archive или examples+метка   ✅ 2026-12-10
│  │     · краткая note → будущий ADR схемы             ✅
│  └─ 3.4 README docs/ — карта ролей                    ✅ 2026-12-10
│
├─ 4. Приёмка дисциплины                              ✅ 2026-12-10
│  ├─ 4.1 Чеклист «система заведена» (§0)               ✅ 2026-12-10
│  └─ 4.2 Задачи 0002+ под org-планы (ссылки)           ✅ 2026-12-10 ‖
│
└─ 5. Хвосты (не блокер закрытия)                     ⏸
   ├─ 5.1 Лёгкий check-docs (пути / task↔plan)          ☐
   └─ 5.2 Snapshot export registry → git                ☐
```

**Ось:** выполнена (`1 → 2 → 3 → 4.1`). Дальше — доменные задачи `0002` / `0003` (не этот план).

**Сейчас ★:** нет (план закрыт). Домен: ★ в [1124](chat-plan-26-1124-org-lifecycle.md) / [1029](chat-plan-26-1029-states-orgs.md).

---

## 3. Артефакты (ожидаемые)

| Путь | Роль |
|------|------|
| этот файл | план работ (закрыт) |
| `/home/alex/projects/docs-registry` | CLI + канон схемы registry |
| `docs/project-documentation-rules.md` | роли документов |
| `docs/project/project-docs.json` | machines / DSN (без паролей в git) |
| `docs/project/decisions/001-docs-registry-lite.md` | ADR |
| `docs/development/remote-development.md` | WG → maps_db / docs_registry |
| `docs/README.md` | карта ролей |
| `.cursorrules` · `.cursor/rules/docs-sync.mdc` | правила агента |

---

## 4. Следующий конкретный шаг

План **закрыт**. Домен: продолжать `0002` (ЖЦ org) / `0003` (`name_form`). Хвосты 5.1/5.2 и опц. 1.4 — отдельные задачи при необходимости.

### Приёмка 4.1 (2026-12-10)

| # | Критерий | Проверка |
|---|----------|----------|
| 1 | project `femaps` + task `0001` + CLI | OK → `0001` completed |
| 2 | rules + `.cursorrules` + docs-sync | файлы на месте |
| 3 | `project-docs.json` machines | nb-win, asus-kubuntu; без паролей |
| 4 | remote-development + ADR-001 | OK |
| 5 | планы перенесены; Sweden в archive | OK |
| 6 | org-работы по новым правилам | tasks `0002`–`0004` + шапки |
| — | WG / maps_db / registry | `vps-vpn` Up; TCP 5434/5432 OK; org tables 28 |

---

## 5. Журнал

| Дата | Событие |
|------|---------|
| 2026-12-10 | План 0.1.0: развёртывание docs-system; ★ → 1.1. |
| 2026-12-10 | Контекст: FEMSQ → FishEye_prod_noM6@10.7.0.3; registry ≠ maps_db; registry уже Up на VPS. |
| 2026-12-10 | ★**1.1–1.3 ✅**: клон docs-registry; project `femaps`; task `0001` in-progress; план **0.1.1**; ★ → 2.1. |
| 2026-12-10 | ★**2.1 ✅**: `docs/project-documentation-rules.md` v0.1.0; план **0.1.2**; ★ → 2.2. |
| 2026-12-10 | ★**2.2 ✅**: корневой `.cursorrules` (окружение WG/maps/registry, слои, sync); план **0.1.3**; ★ → 2.3. |
| 2026-12-10 | ★**2.3 ✅**: `.cursor/rules/docs-sync.mdc`; план **0.1.4**; ★ → 2.4. |
| 2026-12-10 | ★**2.4 ✅**: `docs/project/project-docs.json` v0.1.0 (nb-win, asus-kubuntu; без паролей); план **0.1.5**; ★ → 2.5. |
| 2026-12-10 | ★**2.5 ✅**: `docs/development/remote-development.md` v0.1.0 (WG, maps/registry/FishEye, MCP setup); план **0.1.6**; ★ → 2.6. |
| 2026-12-10 | ★**2.6 ✅**: ADR `docs/project/decisions/001-docs-registry-lite.md`; блок **2** ✅; план **0.1.7**; ★ → 3.1. |
| 2026-12-10 | ★**3.1 ✅**: планы → `chat-plan-26-{0526,1029,1124}-*.md`; stubs в `docs/chat/plan/` (позже удалены 2026-12-10); план **0.1.8**; ★ → 3.2. |
| 2026-12-10 | ★**3.2 ✅** + **4.2 ✅**: шапки + пути `docs/org`; tasks `0002`/`0003`/`0004` в registry; план **0.1.9**; ★ → 3.3. |
| 2026-12-10 | ★**3.3 ✅**: Sweden → `archive/chats/`; note schema-candidates; `examples/Sweden.md` куратор; план **0.1.10**; ★ → 3.4. |
| 2026-12-10 | ★**3.4 ✅**: `docs/README.md` карта ролей; блок **3** ✅; план **0.1.11**; ★ → 4.1. |
| 2026-12-10 | ★**4.1 ✅**: критерии §0.1–6 OK; план **1.0.0** completed; task `0001` → completed. |
