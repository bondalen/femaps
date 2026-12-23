# SQL-пакеты (индекс)

Скрипты apply: [`scripts/sql/org/`](../../../../scripts/sql/org/) · [`scripts/sql/maps/`](../../../../scripts/sql/maps/).  
Канон модели: [`docs/org/`](../../../org/README.md).  
Подробные README пакетов (стенд / дата / VERIFY) — по мере надобности в подкаталогах `notes/sql/<slug>/`.

## org (`maps_db`, schema `org`)

| № | Файл | Назначение | Канон / план |
|---|------|------------|--------------|
| 010 | `010_org_name_forms.sql` | DDL name_form | [1029](../chats/chat-plan/chat-plan-26-1029-states-orgs.md) |
| 011 | `011_org_name_form_edge_label.sql` | edge + label | |
| 012 | `012_org_name_forms_seed_v0.sql` | seed v0 | [1102](../../../org/26-1102_presentation_sketch.md) |
| 013 | `013_org_lifecycle.sql` | ЖЦ + Reor* + AT/DE/JP | [1124](../chats/chat-plan/chat-plan-26-1124-org-lifecycle.md) |
| 014 | `014_org_precedents_kievan_line.sql` | kiev→moscow | |
| 015 | `015_org_rel.sql` | org_rel part_of | [1126](../../../org/26-1126_org_rel.md) |
| 016 | `016_org_ussr_moscow_rel.sql` | ussr/moscow rel | |
| 017 | `017_org_brandenburg_line.sql` | brandenburg line | |
| 018 | `018_org_name.sql` | org_name* | [1127](../../../org/26-1127_org_name.md) |
| 019 | `019_name_form_titles_brandenburg.sql` | DAG титулов | |
| 020 | `020_org_names_valid_to.sql` | valid_to | [1203](../../../org/26-1203_org_names.md) |
| 021 | `021_org_name_matrix.sql` | matrix | |
| 022 | `022_org_accept_num.sql` | accept_num demo | |
| 023 | `023_org_sweden_names.sql` | sweden names | [Sweden](../../../examples/Sweden.md) |
| 024 | `024_org_cti_tables.sql` | CTI real/temp + create/end DDL | [ADR 002](../../../project/decisions/002-org-cti-real-temp.md) · [migration](../chats/chat-plan/notes/note-26-1210-org-cti-migration.md) |
| 025 | `025_org_cti_backfill.sql` | backfill из frm/trm + Reor* | |
| 026 | `026_org_cti_integrity.sql` | sync create/end → org.frm/trm | |
| 027 | `027_org_life_view.sql` | VIEW `org_life` | |
| 028 | `028_org_position_tables.sql` | position / head / additional / names + VIEW | [ADR 003](../../../project/decisions/003-org-structure-party-position.md) · P-2.1b |
| 029 | `029_org_sweden_norway_position_seed.sql` | SE/NO head + 1973 + personal_union | [Sweden](../../../examples/Sweden.md) · ★2.4 |
| 030 | `030_org_structure_party_rel.sql` | party / condo / composition / mgmt + C010 | ADR 003 · ★2.3 |
| 031 | `031_org_structure_party_rel_backfill.sql` | backfill party/endpoints; org_rel→composition | ★2.3 |
| 032 | `032_org_rel_type_taxonomy.sql` | composition/management type trees + labels; part_of→unit | ★3.1 · P-3.1 |
| 033 | `033_org_rel_layer_unique.sql` | layer de_jure/de_facto; UNIQUE периодов; EXCLUDE overlap | ★3.2 |
| 034 | `034_org_brandenburg_germany_composition.sql` | brandenburg⊂germany unit | ★3.4 |
| 035 | `035_maps_ro_role.sql` | RO-роль `maps_ro` для PostgREST | `0007` ★3.3.1 |
| 036 | `036_org_real_name_search.sql` | VIEW поиска имён `org_real` для UI | `0007` ★4.6 / 3.3.2 |
| 037 | `037_org_saxony_seed.sql` | Seed `saxony`: separ ← `saxon_east`, имена, конец 1952 | [Sachsen](../../../examples/Sachsen_26-1223.md) |

Порядок: возрастание номеров; не применять `018+` без `013`/`015` по зависимостям плана.  
`024`–`027` требуют `013`+seed; **не** DROP `org_reor_*` в этих пакетах (P6 позже).  
`028`–`034` — структура / taxonomy / seed composition.  
`035` — доступ API (не канон модели).  
`036` — витрина поиска UI (обёртка над matrix + real без имён; не канон).  
`037` — seed лица (не канон модели); applied `maps_db` 2026-12-23. Пока жив `ct_org_reor_sync`, пакет пишет и зеркало `org_reor_separ`.

## maps (railways / пилот)

| № | Файл | Назначение |
|---|------|------------|
| 001 | `001_create_railways.sql` | таблица railways |
| 002 | `002_railways_defaults_for_archaeotrace.sql` | defaults |
| 003 | `003_railways_insert_trigger.sql` | trigger |
| 004 | `004_fix_archaeotrace_crs.sql` | CRS fix |

План установки: [0526](../chats/chat-plan/chat-plan-26-0526-install.md) · задача `0004`.
