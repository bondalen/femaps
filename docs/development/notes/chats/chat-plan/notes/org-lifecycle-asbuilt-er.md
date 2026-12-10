# ER as-built: `org` + создание/ликвидация

Полноэкранный просмотр: **Open Preview** (Markdown) на этой вкладке.  
Источник: [`org-lifecycle-asbuilt.mmd`](org-lifecycle-asbuilt.mmd) · контекст: [note](note-26-1210-org-lifecycle-asbuilt.md)

```mermaid
erDiagram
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
  org {
    bigint id PK
    text code UK
    text note
    text frm_method FK
    date frm_date
    text trm_method FK "nullable"
    date trm_date "nullable"
    timestamptz created_at
  }

  org_reor_acqui {
    bigint acquired_id PK
    text acquired_trm "DEF 2.5.0"
    bigint acquiring_id FK
  }
  org_reor_merge {
    bigint mergerable_id PK
    text mergerable_trm "DEF 2.2.0"
    bigint merged_id FK
  }
  org_reor_divis {
    bigint divisible_id PK
    text divisible_trm "DEF 2.3.0"
    bigint divided_id PK
    text divided_frm "DEF 2.3"
  }
  org_reor_separ {
    bigint separable_id PK
    bigint separated_id PK
    text separated_frm "DEF 2.4"
  }

  org_reor_divis_acqu {
    bigint divisible_id PK
    text divisible_trm "DEF 2.6.1"
    bigint divided_acqu_id PK
    text divided_acqu_frm "DEF 2.6"
    text divided_acqu_trm "DEF 2.6.2"
    bigint acquiring_id FK
  }
  org_reor_separ_acqu {
    bigint separable_id PK
    bigint separated_acqu_id PK
    text separated_acqu_frm "DEF 2.7"
    text separated_acqu_trm "DEF 2.7.0"
    bigint acquiring_id FK
  }
  org_reor_divis_merg {
    bigint divisible_id PK
    text divisible_trm "DEF 2.8.1"
    bigint divided_merg_id PK
    text divided_merg_frm "DEF 2.8"
    text divided_merg_trm "DEF 2.8.2"
    bigint merged_id FK
    text merged_frm "DEF 2.2"
  }
  org_reor_separ_merg {
    bigint separable_id PK
    bigint separated_merg_id PK
    text separated_merg_frm "DEF 2.9"
    text separated_merg_trm "DEF 2.9.0"
    bigint merged_id FK
    text merged_frm "DEF 2.2"
  }

  org_frm_method ||--o{ org : frm
  org_trm_method ||--o{ org : trm

  org ||--o| org_reor_acqui : acquired
  org ||--o{ org_reor_acqui : acquiring

  org ||--o| org_reor_merge : mergerable
  org ||--o{ org_reor_merge : merged

  org ||--o{ org_reor_divis : divisible
  org ||--o{ org_reor_divis : divided

  org ||--o{ org_reor_separ : separable
  org ||--o{ org_reor_separ : separated

  org ||--o{ org_reor_divis_acqu : divisible
  org ||--o{ org_reor_divis_acqu : divided_acqu
  org ||--o{ org_reor_divis_acqu : acquiring

  org ||--o{ org_reor_separ_acqu : separable
  org ||--o{ org_reor_separ_acqu : separated_acqu
  org ||--o{ org_reor_separ_acqu : acquiring

  org ||--o{ org_reor_divis_merg : divisible
  org ||--o{ org_reor_divis_merg : divided_merg
  org ||--o{ org_reor_divis_merg : merged

  org ||--o{ org_reor_separ_merg : separable
  org ||--o{ org_reor_separ_merg : separated_merg
  org ||--o{ org_reor_separ_merg : merged
```
