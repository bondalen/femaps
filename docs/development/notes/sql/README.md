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
| 038 | `038_org_close_date_inclusive_names.sql` | Имена: exclusive-конец = `trm_date + 1` (ADR 005) | [ADR 005](../../../project/decisions/005-org-close-date-last-day.md) · `0007` ★4.6.2.8.1 |
| 039 | `039_org_rel_eff_to_inclusive_comment.sql` | Комментарии: derived `eff_to` = последний день | ADR 005 · `0007` ★4.6.2.8.2 |
| 040 | `040_org_close_date_last_day_seed.sql` | Stored `trm` seed = последний день жизни | ADR 005 · `0007` ★4.6.2.8.3 |
| 041 | `041_org_name_form_bezirk.sql` | Корень `admin_unit`; полки `province` и `bezirk` | `0007` ★4.6.2.9.1 |
| 042 | `042_org_brandenburg_province_seed.sql` | Seed `brandenburg_province` 1815–1952 | `0007` ★4.6.2.9.2 |
| 043 | `043_org_1952_divis_bezirke.sql` | Раздел 1952: округа Саксонии + Котбус | `0007` ★4.6.2.9.3 |
| 044 | `044_org_1952_separ_acqu_cottbus.sql` | Пакет `separ_acqu` Саксония → Котбус 1952-07-24 | `0007` ★4.6.2.9.4 |
| 045 | `045_org_1952_cottbus_divis_merg.sql` | Котбус `create_merge`; пакеты `divis_merg` 1952-07-24 | `0007` ★4.6.2.11 |
| 046 | `046_org_1952_brandenburg_bezirke.sql` | Округа Потсдам и Франкфурт ← провинция 1952-07-25 | `0007` ★4.6.2.13 |
| 047 | `047_org_name_form_bezirk_varieties.sql` | Полки `regierungsbezirk` / `direktionsbezirk` ⊂ `bezirk` | `0007` 4.6.2.15 |
| 048 | `048_org_sachsen_bezirke_names_1990.sql` | Имена саксонских округов 1990–2008 | `0007` ★4.6.2.15.2 |
| 049 | `049_org_name_form_landesdirektion.sql` | Полка `landesdirektion` ⊂ `admin_unit` (снята `052`) | `0007` 4.6.2.15.4 |
| 050 | `050_org_2012_landesdirektion_sachsen.sql` | Слияние саксонских округов в Landesdirektion 2012 (снят `051`) | `0007` 4.6.2.15.4 |
| 051 | `051_org_2012_sachsen_bezirke_end_simple.sql` | Простое закрытие саксонских округов 2012-02-29 | `0007` 4.6.2.15.5 |
| 052 | `052_org_name_form_drop_landesdirektion.sql` | Снятие полки `landesdirektion` | `0007` ★4.6.2.15.6 |

Порядок: возрастание номеров; не применять `018+` без `013`/`015` по зависимостям плана.  
`024`–`027` требуют `013`+seed; **не** DROP `org_reor_*` в этих пакетах (P6 позже).  
`028`–`034` — структура / taxonomy / seed composition.  
`035` — доступ API (не канон модели).  
`036` — витрина поиска UI (обёртка над matrix + real без имён; не канон).  
`037` — seed лица (не канон модели); applied `maps_db` 2026-12-23. Пока жив `ct_org_reor_sync`, пакет пишет и зеркало `org_reor_separ`.  
`038` — VIEW имён под ADR 005; applied `maps_db` 2026-12-24. Stored `trm_date` не меняет.  
`039` — комментарии VIEW rel/состав; логику `eff_to` не меняет; applied 2026-12-24.  
`040` — stored даты закрытия seed под ADR 005; applied `maps_db` 2026-12-24.  
`041` — корень `admin_unit`, полки `province` и `bezirk`; applied `maps_db` 2026-12-24 (повтор: снято `state` → `bezirk`). Лица не сеяли.  
`042` — seed `brandenburg_province` 1815–1952; applied `maps_db` 2026-12-24. `part_of` и округа не сеяли.  
`043` — раздел 1952: `saxony` / `brandenburg_province` → `divis` 24.07, округа с 25.07; applied `maps_db` 2026-12-24. Повтор после `045` не возвращает Котбусу `divis`.  
`044` — пакет `saxony_cottbus_1952` `separ_acqu` 24.07; applied `maps_db` 2026-12-24. Районы как org не сеяли. После `045` повтор no-op.  
`045` — Котбус `create_merge` 25.07; пакеты `divis_merg` от Саксонии и провинции 24.07; `separ_acqu` снят; VIEW `org_life` сохраняет `2.8.1`. Applied `maps_db` 2026-12-24. Повтор после `046` оставляет провинции `2.3.0`.  
`046` — округа Потсдам и Франкфурт-на-Одере ← `brandenburg_province` с 25.07; провинция `trm 2.3.0`. Applied `maps_db` 2026-12-24.  
`047` — полки `regierungsbezirk` / `direktionsbezirk` как разновидности `bezirk`; applied `maps_db` 2026-12-24. Лица и периоды 1990–2012 не сеяли.  
`048` — имена и полки Дрезден / Лейпциг / Хемниц 1990–2008; applied `maps_db` 2026-12-24. Повтор `043` после `048` не затирает note. После `051` повтор `048` не затирает note закрытых округов.  
`049` — историческая полка `landesdirektion`; снята `052`. Повтор no-op.  
`050` — историческое слияние округов в Landesdirektion; снят `051`. Повтор no-op.  
`051` — три саксонских округа `end_simple` 2012-02-29; лицо `landesdirektion_sachsen` снято. Applied `maps_db` 2026-12-24.  
`052` — полка `landesdirektion` снята; applied `maps_db` 2026-12-24.

## maps (railways / пилот)

| № | Файл | Назначение |
|---|------|------------|
| 001 | `001_create_railways.sql` | таблица railways |
| 002 | `002_railways_defaults_for_archaeotrace.sql` | defaults |
| 003 | `003_railways_insert_trigger.sql` | trigger |
| 004 | `004_fix_archaeotrace_crs.sql` | CRS fix |

План установки: [0526](../chats/chat-plan/chat-plan-26-0526-install.md) · задача `0004`.
