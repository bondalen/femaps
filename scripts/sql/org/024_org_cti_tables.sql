-- 024_org_cti_tables.sql
-- CTI org_real/org_temp + typed create/end (ADR 002 / вариант A).
-- Аддитивно: без DROP org_reor_* и без удаления frm/trm на org.
-- Канон: docs/project/decisions/002-org-cti-real-temp.md
-- План переноса: docs/development/notes/chats/chat-plan/notes/note-26-1210-org-cti-migration.md §10A–D
-- Даты temp — только в org_create_* (не дублируем на org_temp).
-- Повторный запуск: IF NOT EXISTS / ADD COLUMN IF NOT EXISTS.

BEGIN;

-- ---------------------------------------------------------------------------
-- Суперкласс: kind
-- ---------------------------------------------------------------------------
ALTER TABLE org.org
    ADD COLUMN IF NOT EXISTS kind TEXT;

COMMENT ON COLUMN org.org.kind IS
    'CTI: real | temp. Заполняется 025; NOT NULL после backfill.';

DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM pg_constraint
        WHERE conname = 'org_kind_chk' AND conrelid = 'org.org'::regclass
    ) THEN
        ALTER TABLE org.org
            ADD CONSTRAINT org_kind_chk
            CHECK (kind IS NULL OR kind IN ('real', 'temp'));
    END IF;
END$$;

-- ---------------------------------------------------------------------------
-- Подклассы
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS org.org_real (
    org_id       BIGINT PRIMARY KEY REFERENCES org.org (id),
    create_type  TEXT NOT NULL,
    end_type     TEXT,
    CONSTRAINT org_real_create_type_chk CHECK (
        create_type IN ('simple', 'separ', 'divis', 'merge', 'convert')
    ),
    CONSTRAINT org_real_end_type_chk CHECK (
        end_type IS NULL
        OR end_type IN ('simple', 'acqui', 'divis', 'merge', 'convert')
    )
);

CREATE UNIQUE INDEX IF NOT EXISTS ux_org_real_id_ctype
    ON org.org_real (org_id, create_type);
-- Полный unique (не partial): нужен как цель FK org_end_*(org_id, end_type).
CREATE UNIQUE INDEX IF NOT EXISTS ux_org_real_id_etype
    ON org.org_real (org_id, end_type);

COMMENT ON TABLE org.org_real IS
    'CTI: реальное лицо. create_type/end_type — дискриминаторы typed create/end.';

CREATE TABLE IF NOT EXISTS org.org_temp (
    org_id       BIGINT PRIMARY KEY REFERENCES org.org (id),
    create_type  TEXT NOT NULL,
    CONSTRAINT org_temp_create_type_chk CHECK (
        create_type IN (
            'separ_acqu', 'divis_acqu', 'separ_merg', 'divis_merg'
        )
    )
);

CREATE UNIQUE INDEX IF NOT EXISTS ux_org_temp_id_ctype
    ON org.org_temp (org_id, create_type);

COMMENT ON TABLE org.org_temp IS
    'CTI: транзитный пакет (2.6–2.9). Даты жизни — в org_create_*.';

-- ---------------------------------------------------------------------------
-- Создание org_real
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS org.org_create_simple (
    org_id       BIGINT PRIMARY KEY,
    create_type  TEXT NOT NULL DEFAULT 'simple' CHECK (create_type = 'simple'),
    event_date   DATE NOT NULL,
    CONSTRAINT org_create_simple_real_fk
        FOREIGN KEY (org_id, create_type)
        REFERENCES org.org_real (org_id, create_type)
);

CREATE TABLE IF NOT EXISTS org.org_create_separ (
    org_id       BIGINT PRIMARY KEY,
    create_type  TEXT NOT NULL DEFAULT 'separ' CHECK (create_type = 'separ'),
    spinning_id  BIGINT NOT NULL REFERENCES org.org_real (org_id),
    event_date   DATE NOT NULL,
    CONSTRAINT org_create_separ_real_fk
        FOREIGN KEY (org_id, create_type)
        REFERENCES org.org_real (org_id, create_type),
    CONSTRAINT org_create_separ_neq CHECK (org_id <> spinning_id)
);

CREATE TABLE IF NOT EXISTS org.org_create_divis (
    org_id       BIGINT PRIMARY KEY,
    create_type  TEXT NOT NULL DEFAULT 'divis' CHECK (create_type = 'divis'),
    divided_id   BIGINT NOT NULL REFERENCES org.org_real (org_id),
    event_date   DATE NOT NULL,
    CONSTRAINT org_create_divis_real_fk
        FOREIGN KEY (org_id, create_type)
        REFERENCES org.org_real (org_id, create_type),
    CONSTRAINT org_create_divis_neq CHECK (org_id <> divided_id)
);

CREATE TABLE IF NOT EXISTS org.org_create_merge (
    org_id       BIGINT PRIMARY KEY,
    create_type  TEXT NOT NULL DEFAULT 'merge' CHECK (create_type = 'merge'),
    event_date   DATE NOT NULL,
    CONSTRAINT org_create_merge_real_fk
        FOREIGN KEY (org_id, create_type)
        REFERENCES org.org_real (org_id, create_type)
);

CREATE TABLE IF NOT EXISTS org.org_create_merge_source (
    merged_org_id  BIGINT NOT NULL REFERENCES org.org_create_merge (org_id),
    source_org_id  BIGINT NOT NULL REFERENCES org.org_real (org_id),
    PRIMARY KEY (merged_org_id, source_org_id),
    CONSTRAINT org_create_merge_source_neq CHECK (merged_org_id <> source_org_id)
);

CREATE TABLE IF NOT EXISTS org.org_create_convert (
    org_id       BIGINT PRIMARY KEY,
    create_type  TEXT NOT NULL DEFAULT 'convert' CHECK (create_type = 'convert'),
    event_date   DATE NOT NULL,
    CONSTRAINT org_create_convert_real_fk
        FOREIGN KEY (org_id, create_type)
        REFERENCES org.org_real (org_id, create_type)
);

-- ---------------------------------------------------------------------------
-- Создание org_temp
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS org.org_create_separ_acqu (
    org_id         BIGINT PRIMARY KEY,
    create_type    TEXT NOT NULL DEFAULT 'separ_acqu' CHECK (create_type = 'separ_acqu'),
    spinning_id    BIGINT NOT NULL REFERENCES org.org_real (org_id),
    absorbing_id   BIGINT NOT NULL REFERENCES org.org_real (org_id),
    date_spun      DATE NOT NULL,
    date_absorbed  DATE,
    CONSTRAINT org_create_separ_acqu_temp_fk
        FOREIGN KEY (org_id, create_type)
        REFERENCES org.org_temp (org_id, create_type),
    CONSTRAINT org_create_separ_acqu_spin_abs_neq CHECK (spinning_id <> absorbing_id)
);

CREATE TABLE IF NOT EXISTS org.org_create_divis_acqu (
    org_id         BIGINT PRIMARY KEY,
    create_type    TEXT NOT NULL DEFAULT 'divis_acqu' CHECK (create_type = 'divis_acqu'),
    divided_id     BIGINT NOT NULL REFERENCES org.org_real (org_id),
    absorbing_id   BIGINT NOT NULL REFERENCES org.org_real (org_id),
    date_spun      DATE NOT NULL,
    date_absorbed  DATE,
    CONSTRAINT org_create_divis_acqu_temp_fk
        FOREIGN KEY (org_id, create_type)
        REFERENCES org.org_temp (org_id, create_type),
    CONSTRAINT org_create_divis_acqu_div_abs_neq CHECK (divided_id <> absorbing_id)
);

CREATE TABLE IF NOT EXISTS org.org_create_separ_merg (
    org_id         BIGINT PRIMARY KEY,
    create_type    TEXT NOT NULL DEFAULT 'separ_merg' CHECK (create_type = 'separ_merg'),
    spinning_id    BIGINT NOT NULL REFERENCES org.org_real (org_id),
    merged_id      BIGINT NOT NULL REFERENCES org.org_real (org_id),
    date_spun      DATE NOT NULL,
    date_absorbed  DATE,
    CONSTRAINT org_create_separ_merg_temp_fk
        FOREIGN KEY (org_id, create_type)
        REFERENCES org.org_temp (org_id, create_type),
    CONSTRAINT org_create_separ_merg_neq CHECK (spinning_id <> merged_id)
);

CREATE TABLE IF NOT EXISTS org.org_create_divis_merg (
    org_id         BIGINT PRIMARY KEY,
    create_type    TEXT NOT NULL DEFAULT 'divis_merg' CHECK (create_type = 'divis_merg'),
    divided_id     BIGINT NOT NULL REFERENCES org.org_real (org_id),
    merged_id      BIGINT NOT NULL REFERENCES org.org_real (org_id),
    date_spun      DATE NOT NULL,
    date_absorbed  DATE,
    CONSTRAINT org_create_divis_merg_temp_fk
        FOREIGN KEY (org_id, create_type)
        REFERENCES org.org_temp (org_id, create_type),
    CONSTRAINT org_create_divis_merg_neq CHECK (divided_id <> merged_id)
);

-- ---------------------------------------------------------------------------
-- Ликвидация org_real
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS org.org_end_simple (
    org_id     BIGINT PRIMARY KEY,
    end_type   TEXT NOT NULL DEFAULT 'simple' CHECK (end_type = 'simple'),
    event_date DATE NOT NULL,
    CONSTRAINT org_end_simple_real_fk
        FOREIGN KEY (org_id, end_type)
        REFERENCES org.org_real (org_id, end_type)
);

CREATE TABLE IF NOT EXISTS org.org_end_acqui (
    org_id        BIGINT PRIMARY KEY,
    end_type      TEXT NOT NULL DEFAULT 'acqui' CHECK (end_type = 'acqui'),
    absorbing_id  BIGINT NOT NULL REFERENCES org.org_real (org_id),
    event_date    DATE NOT NULL,
    CONSTRAINT org_end_acqui_real_fk
        FOREIGN KEY (org_id, end_type)
        REFERENCES org.org_real (org_id, end_type),
    CONSTRAINT org_end_acqui_neq CHECK (org_id <> absorbing_id)
);

CREATE TABLE IF NOT EXISTS org.org_end_divis (
    org_id     BIGINT PRIMARY KEY,
    end_type   TEXT NOT NULL DEFAULT 'divis' CHECK (end_type = 'divis'),
    event_date DATE NOT NULL,
    CONSTRAINT org_end_divis_real_fk
        FOREIGN KEY (org_id, end_type)
        REFERENCES org.org_real (org_id, end_type)
);

CREATE TABLE IF NOT EXISTS org.org_end_merge (
    org_id          BIGINT PRIMARY KEY,
    end_type        TEXT NOT NULL DEFAULT 'merge' CHECK (end_type = 'merge'),
    merged_into_id  BIGINT NOT NULL REFERENCES org.org_real (org_id),
    event_date      DATE NOT NULL,
    CONSTRAINT org_end_merge_real_fk
        FOREIGN KEY (org_id, end_type)
        REFERENCES org.org_real (org_id, end_type),
    CONSTRAINT org_end_merge_neq CHECK (org_id <> merged_into_id)
);

CREATE TABLE IF NOT EXISTS org.org_end_convert (
    org_id     BIGINT PRIMARY KEY,
    end_type   TEXT NOT NULL DEFAULT 'convert' CHECK (end_type = 'convert'),
    event_date DATE NOT NULL,
    CONSTRAINT org_end_convert_real_fk
        FOREIGN KEY (org_id, end_type)
        REFERENCES org.org_real (org_id, end_type)
);

COMMENT ON TABLE org.org IS
    'Организация учёта. ЖЦ (целевой канон): CTI + typed create/end; frm/trm на переходе; org_reor_* legacy.';

COMMIT;

-- VERIFY:
-- SELECT column_name FROM information_schema.columns
--  WHERE table_schema='org' AND table_name='org' AND column_name='kind';
-- SELECT tablename FROM pg_tables WHERE schemaname='org' AND tablename LIKE 'org_create_%';
