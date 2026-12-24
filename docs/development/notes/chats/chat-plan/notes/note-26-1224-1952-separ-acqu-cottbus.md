# Note: пакет 1952 Саксония → Котбус

**Дата:** 2026-12-24  
**План:** [chat-plan-26-1216-web-ui.md](../chat-plan-26-1216-web-ui.md) · узел **4.6.2.9.4** · задача **`0007`**  
**SQL:** [`044_org_1952_separ_acqu_cottbus.sql`](../../../../../scripts/sql/org/044_org_1952_separ_acqu_cottbus.sql) · applied `maps_db` 2026-12-24  
**Канон ЖЦ:** [26-1210_org_lifecycle_cti.md](../../../../../org/26-1210_org_lifecycle_cti.md) — не менялся  
**Даты:** [ADR 005](../../../../../project/decisions/005-org-close-date-last-day.md)

## Что внесено

Первый seed вида `separ_acqu`. Temp `saxony_cottbus_1952`.

| Поле | Значение |
|------|----------|
| spinning | `saxony` (24.07 ещё жива) |
| absorbing | `bezirk_cottbus` (открыт 25.07) |
| `date_spun` | 1952-07-24 |
| `date_absorbed` | 1952-07-24 |

Районы Хойерсверда и Вайсвассер — безаппаратная доля, своих `org` нет.

Срез: 24.07 Саксония и пакет есть, Котбуса нет. 25.07 пакета нет, Котбус есть. Конец Саксонии остаётся `divis`.

## Что сознательно не внесено

- Потсдам / Франкфурт, встречные районы в Лейпциг
- `part_of`, 1990

## Apply

Канон записи — CTI: `org_temp` + `org_create_separ_acqu`. `org_party` до `org_temp`. Пока жив `ct_org_reor_sync`, пакет пишет зеркало `org_reor_separ_acqu`.

## После `045`

Модель `separ_acqu` снята: матери 24.07 уже закрыты разделом. Действующий seed — [note-26-1224-1952-cottbus-divis-merg.md](note-26-1224-1952-cottbus-divis-merg.md). Повтор `044` после `045` ничего не пишет.

