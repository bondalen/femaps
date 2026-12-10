# Note: as-built ER — лицо + создание/ликвидация (maps_db)

**Дата:** 2026-12-10  
**Задача:** `0006` · план [org-structure](../chat-plan-26-1210-org-structure.md) · блок **1**  
**Снято с:** `maps_db` / schema `org` @ `10.7.0.3:5434` (DBHub)  
**Объём:** только лицо + frm/trm + `org_reor_*` — **без** имён, `org_rel`, должностей  
**Не на сервере:** `org_real`, `org_temp`, `org_type`, `org_reor_trans`

Сверка с каноном: [26-1124_org_lifecycle_er.md](../../../../../org/26-1124_org_lifecycle_er.md).  
Эскиз из сырья (шире): [Sweden_26-1210_er.jpeg](../../../../../archive/chats/Sweden_26-1210_er.jpeg).

## Наполнение (count)

| Таблица | rows |
|--------|-----:|
| `org` | 13 |
| `org_frm_method` | 9 |
| `org_trm_method` | 11 |
| `org_reor_acqui` | 4 |
| `org_reor_separ` | 3 |
| `org_reor_divis_acqu` | 1 |
| `org_reor_merge` / `divis` / `separ_acqu` / `*_merg` | 0 (каркас) |

## Схема (полная вкладка)

- Preview Markdown: [`org-lifecycle-asbuilt-er.md`](org-lifecycle-asbuilt-er.md)  
- Исходник Mermaid: [`org-lifecycle-asbuilt.mmd`](org-lifecycle-asbuilt.mmd)

## Вывод для блока 1 плана `0006`

На сервере уже **один** узел лица `org` + справочники frm/trm + полный каркас Reor* (без пары real/temp).  
Следующий шаг блока 1: зафиксировать решение «status quo vs org_real/org_temp» относительно этого as-built (★ 1.1–1.2).
