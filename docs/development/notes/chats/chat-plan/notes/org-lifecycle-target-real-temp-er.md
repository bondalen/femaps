# ER target: org_real / org_temp + create/end (без org_rel, без org_reor_*)

Полноэкранный preview этой вкладки. Исходник: [`org-lifecycle-target-real-temp.mmd`](org-lifecycle-target-real-temp.mmd) · разбор: [note-26-1210-org-lifecycle-target.md](note-26-1210-org-lifecycle-target.md)

Вариант **A**: typed create/end с FK только на `org_real` / `org_temp`. As-built `org_reor_*` на диаграмме нет (legacy → миграция).

```mermaid
erDiagram
  %% ========== Справочники кодов (as-built, сохранить) ==========
  org_frm_method {
    text code PK
    text name
    text note
  }
  org_trm_method {
    text code PK
    text name
    text note
  }

  %% ========== Суперкласс лица (сводка; без рёбер Reor*) ==========
  org {
    bigint id PK
    text code UK
    text note
    text kind "real_or_temp"
    text frm_method FK
    date frm_date
    text trm_method FK "nullable"
    date trm_date "nullable"
    timestamptz created_at
  }

  org_frm_method ||--o{ org : frm
  org_trm_method ||--o{ org : trm

  %% ========== Подклассы (Sweden CTI) ==========
  org_real {
    bigint org_id PK
    text create_type "simple_separ_divis_merge_convert"
    text end_type "null_or_simple_acqui_divis_merge_convert"
  }
  org_temp {
    bigint org_id PK
    text create_type "separ_acqu_divis_acqu_separ_merg_divis_merg"
    date date_spun "legal_spin_eq_frm_date"
    date date_absorbed "actual_accept_eq_trm_date_nullok"
  }

  org ||--|| org_real : "kind_real"
  org ||--|| org_temp : "kind_temp"

  %% ========== Создание org_real (дискриминатор create_type) ==========
  org_create_simple {
    bigint org_id PK
    text create_type "simple"
    date event_date
  }
  org_create_separ {
    bigint org_id PK
    text create_type "separ"
    bigint spinning_id FK
    date event_date
  }
  org_create_divis {
    bigint org_id PK
    text create_type "divis"
    bigint divided_id FK
    date event_date
  }
  org_create_merge {
    bigint org_id PK
    text create_type "merge"
    date event_date
  }
  org_create_merge_source {
    bigint merged_org_id FK
    bigint source_org_id FK
  }

  org_real ||--o| org_create_simple : "ctype_simple"
  org_real ||--o| org_create_separ : "ctype_separ"
  org_real ||--o| org_create_divis : "ctype_divis"
  org_real ||--o| org_create_merge : "ctype_merge"
  org_create_merge ||--o{ org_create_merge_source : sources
  org_real ||--o{ org_create_separ : spinning
  org_real ||--o{ org_create_divis : divided
  org_real ||--o{ org_create_merge_source : source

  %% ========== Создание org_temp = сочетания ФНС 2.6–2.9 ==========
  org_create_separ_acqu {
    bigint org_id PK
    text create_type "separ_acqu"
    bigint spinning_id FK
    bigint absorbing_id FK
    date date_spun
    date date_absorbed "nullable until closed"
  }
  org_create_divis_acqu {
    bigint org_id PK
    text create_type "divis_acqu"
    bigint divided_id FK
    bigint absorbing_id FK
    date date_spun
    date date_absorbed "nullable"
  }
  org_create_separ_merg {
    bigint org_id PK
    text create_type "separ_merg"
    bigint spinning_id FK
    bigint merged_id FK
    date date_spun
    date date_absorbed "nullable"
  }
  org_create_divis_merg {
    bigint org_id PK
    text create_type "divis_merg"
    bigint divided_id FK
    bigint merged_id FK
    date date_spun
    date date_absorbed "nullable"
  }

  org_temp ||--o| org_create_separ_acqu : "ctype_separ_acqu"
  org_temp ||--o| org_create_divis_acqu : "ctype_divis_acqu"
  org_temp ||--o| org_create_separ_merg : "ctype_separ_merg"
  org_temp ||--o| org_create_divis_merg : "ctype_divis_merg"
  org_real ||--o{ org_create_separ_acqu : spinning
  org_real ||--o{ org_create_separ_acqu : absorbing
  org_real ||--o{ org_create_divis_acqu : divided
  org_real ||--o{ org_create_divis_acqu : absorbing
  org_real ||--o{ org_create_separ_merg : spinning
  org_real ||--o{ org_create_divis_merg : divided
  org_real ||--o{ org_create_separ_merg : merged
  org_real ||--o{ org_create_divis_merg : merged

  %% ========== Ликвидация org_real (дискриминатор end_type, 0..1) ==========
  org_end_simple {
    bigint org_id PK
    text end_type "simple"
    date event_date
  }
  org_end_acqui {
    bigint org_id PK
    text end_type "acqui"
    bigint absorbing_id FK
    date event_date
  }
  org_end_divis {
    bigint org_id PK
    text end_type "divis"
    date event_date
  }
  org_end_merge {
    bigint org_id PK
    text end_type "merge"
    bigint merged_into_id FK
    date event_date
  }

  org_real ||--o| org_end_simple : "etype_simple"
  org_real ||--o| org_end_acqui : "etype_acqui"
  org_real ||--o| org_end_divis : "etype_divis"
  org_real ||--o| org_end_merge : "etype_merge"
  org_real ||--o{ org_end_acqui : absorbing
  org_real ||--o{ org_end_merge : merged_into
```
