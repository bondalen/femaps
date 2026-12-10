# Глоссарий проекта femaps

Проектный указатель терминов. **Домен schema `org`** — в [`docs/org/glossary.md`](../org/glossary.md) (имена + ЖЦ/CTI).  
Правила документации: [`project-documentation-rules.md`](../project-documentation-rules.md).

По образцу FEMSQ здесь нужен **корневой** glossary проекта; детальные словари живут рядом с каноном предметной области.

---

## Слои (не смешивать)

| Термин | Смысл |
|--------|--------|
| **docs-registry** | БД задач/журнала @ `10.7.0.1:5432`, project `femaps` — канон **работ**, не факты org |
| **Нарратив** | Markdown в git: `docs/org`, планы, ADR, examples, archive |
| **maps_db** | Доменные данные PostGIS; schema **`org`** — организации/ЖЦ/имена |
| **FEMSQ / FishEye** | Соседний контур (MSSQL); сверка rgTax — не путать с `maps_db` |

ADR: [001-docs-registry-lite](decisions/001-docs-registry-lite.md).

---

## Документация и работы

| Термин | Смысл |
|--------|--------|
| **План чата** | `docs/development/notes/chats/chat-plan/chat-plan-YY-MMDD-*.md`; в шапке **Задача:** `NNNN` |
| **ADR** | Решение в `docs/project/decisions/` |
| **Канон `docs/org`** | Действующая модель; сырьё `archive/` / `examples/` само по себе канон не меняет |
| **Note** | Детали узла плана без раздувания дерева (`…/notes/`) |

---

## Указатель в домен `org`

| Тема | Где |
|------|-----|
| Суверен / основы имён / UI-дерево | [org/glossary.md](../org/glossary.md) §§A–F |
| CTI real/temp, create/end, temp-пакет, Reor vs rel | [org/glossary.md](../org/glossary.md) §G |
| Канон ЖЦ CTI | [26-1210_org_lifecycle_cti.md](../org/26-1210_org_lifecycle_cti.md) |
| Решение CTI A | [ADR 002](decisions/002-org-cti-real-temp.md) |

---

## Журнал

| Дата | Изменение |
|------|-----------|
| 2026-12-10 | Создан корневой glossary (слои + указатель); домен ЖЦ — §G в `org/glossary.md`. |
