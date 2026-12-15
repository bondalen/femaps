-- 028_org_position_tables.sql
-- Каркас должностей (ADR 003 · P-2.1b): position / head / additional / names.
-- Без party/condo/composition/management (хвост 2.3).
-- Инвариант: UNIQUE (org_real_id) на org_position_head — одна head на real.
-- Титул король↔император = имена (C004), не вторая head.
-- Канон/план: ADR 003 · note-26-1214 · chat-plan-26-1210 ★2.1b/2.3
-- Идемпотентно: IF NOT EXISTS / DO $$ constraints.

BEGIN;

-- ---------------------------------------------------------------------------
-- Полка name_form для титула главы (не политоним kingdom)
-- ---------------------------------------------------------------------------
INSERT INTO org.name_form (code, assignable, note)
VALUES (
    'king',
    TRUE,
    'Титул / полка должности монарха (ЕИО). Не путать с kingdom (политоним юрлица).'
)
ON CONFLICT (code) DO UPDATE
SET assignable = EXCLUDED.assignable,
    note       = EXCLUDED.note;

INSERT INTO org.name_form_label (name_form_id, language_code, label)
SELECT nf.id, v.lang, v.label
FROM org.name_form nf
CROSS JOIN (VALUES
    ('en', 'king'),
    ('sv', 'konung'),
    ('de', 'König'),
    ('ru', 'король')
) AS v(lang, label)
WHERE nf.code = 'king'
ON CONFLICT (name_form_id, language_code) DO UPDATE
SET label = EXCLUDED.label;

-- ---------------------------------------------------------------------------
-- org_position — штат под org_real (H05/H09 · C001)
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS org.org_position (
    id            BIGSERIAL PRIMARY KEY,
    org_real_id   BIGINT NOT NULL REFERENCES org.org_real (org_id),
    ord           INT NOT NULL,
    valid_from    DATE,
    valid_to      DATE,
    note          TEXT,
    created_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
    CONSTRAINT org_position_ord_uk UNIQUE (org_real_id, ord),
    CONSTRAINT org_position_id_real_uk UNIQUE (id, org_real_id),
    CONSTRAINT org_position_interval_chk CHECK (
        valid_to IS NULL
        OR valid_from IS NULL
        OR valid_to > valid_from
    )
);

COMMENT ON TABLE org.org_position IS
    'Должность в штате org_real. Не у temp/condo. ЖЦ слота — valid_from/to.';
COMMENT ON COLUMN org.org_position.ord IS
    'Порядок в штате; UNIQUE (org_real_id, ord). Head обычно ord=1.';
COMMENT ON COLUMN org.org_position.valid_from IS
    'Начало существования должности (half-open). Календарь A.';
COMMENT ON COLUMN org.org_position.valid_to IS
    'Конец слота; NULL = открыт. Half-open.';

CREATE INDEX IF NOT EXISTS ix_org_position_real
    ON org.org_position (org_real_id);

-- ---------------------------------------------------------------------------
-- org_position_head — ЕИО / sole head (H13 V1 · P-2.1b)
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS org.org_position_head (
    position_id   BIGINT PRIMARY KEY,
    org_real_id   BIGINT NOT NULL,
    CONSTRAINT org_position_head_pos_real_fk
        FOREIGN KEY (position_id, org_real_id)
        REFERENCES org.org_position (id, org_real_id),
    CONSTRAINT org_position_head_real_uk UNIQUE (org_real_id)
);

COMMENT ON TABLE org.org_position_head IS
    'Подкласс sole head / ЕИО. UNIQUE(org_real_id): одна head-должность на real (P-2.1b). '
    'Смена титула = org_position_name*, не вторая строка head. '
    'Management-ребро org↔head в v1 не требуется (H13 V1).';

-- ---------------------------------------------------------------------------
-- org_position_additional — уния и пр. (C006 · Q15 v1 = personal_union)
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS org.org_position_additional (
    id                       BIGSERIAL PRIMARY KEY,
    primary_position_id      BIGINT NOT NULL REFERENCES org.org_position (id),
    additional_position_id   BIGINT NOT NULL REFERENCES org.org_position (id),
    additional_type          TEXT NOT NULL,
    valid_from               DATE NOT NULL,
    valid_to                 DATE,
    note                     TEXT,
    created_at               TIMESTAMPTZ NOT NULL DEFAULT now(),
    CONSTRAINT org_position_additional_neq CHECK (
        primary_position_id <> additional_position_id
    ),
    CONSTRAINT org_position_additional_interval_chk CHECK (
        valid_to IS NULL OR valid_to > valid_from
    ),
    CONSTRAINT org_position_additional_uk UNIQUE (
        primary_position_id, additional_position_id, additional_type, valid_from
    )
);

COMMENT ON TABLE org.org_position_additional IS
    'Связь должностей: личная уния и т.п. Не part_of аппаратов (C006). '
    'v1: additional_type=personal_union; концы = две head.';
COMMENT ON COLUMN org.org_position_additional.additional_type IS
    'Lazy taxonomy. v1 seed: personal_union.';

CREATE INDEX IF NOT EXISTS ix_org_position_additional_pri
    ON org.org_position_additional (primary_position_id);
CREATE INDEX IF NOT EXISTS ix_org_position_additional_add
    ON org.org_position_additional (additional_position_id);

-- ---------------------------------------------------------------------------
-- org_position_name_form / org_position_name (H06 B · C002/C004)
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS org.org_position_name_form (
    id            BIGSERIAL PRIMARY KEY,
    position_id   BIGINT NOT NULL REFERENCES org.org_position (id),
    name_form_id  BIGINT NOT NULL REFERENCES org.name_form (id),
    valid_from    DATE NOT NULL,
    note          TEXT,
    created_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
    CONSTRAINT org_position_name_form_uk UNIQUE (position_id, valid_from)
);

COMMENT ON TABLE org.org_position_name_form IS
    'Период формулы титула должности (паттерн org_name_form).';

CREATE INDEX IF NOT EXISTS ix_org_position_name_form_pos
    ON org.org_position_name_form (position_id);

CREATE OR REPLACE FUNCTION org.trg_org_position_name_form_assignable()
RETURNS trigger
LANGUAGE plpgsql
AS $$
DECLARE
    v_ok BOOLEAN;
BEGIN
    SELECT assignable INTO v_ok FROM org.name_form WHERE id = NEW.name_form_id;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'name_form id=% not found', NEW.name_form_id;
    END IF;
    IF NOT v_ok THEN
        RAISE EXCEPTION 'name_form id=% is not assignable', NEW.name_form_id;
    END IF;
    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS ct_org_position_name_form_assignable
    ON org.org_position_name_form;
CREATE TRIGGER ct_org_position_name_form_assignable
    BEFORE INSERT OR UPDATE OF name_form_id ON org.org_position_name_form
    FOR EACH ROW EXECUTE FUNCTION org.trg_org_position_name_form_assignable();

CREATE TABLE IF NOT EXISTS org.org_position_name (
    id                         BIGSERIAL PRIMARY KEY,
    position_name_form_id      BIGINT NOT NULL
        REFERENCES org.org_position_name_form (id) ON DELETE CASCADE,
    language_code              TEXT NOT NULL REFERENCES org.language (code),
    kind_code                  TEXT NOT NULL REFERENCES org.org_name_kind (code),
    valid_from                 DATE NOT NULL,
    valid_to                   DATE,
    name                       TEXT NOT NULL,
    created_at                 TIMESTAMPTZ NOT NULL DEFAULT now(),
    CONSTRAINT org_position_name_uk UNIQUE (
        position_name_form_id, language_code, kind_code, valid_from
    ),
    CONSTRAINT org_position_name_interval_chk CHECK (
        valid_to IS NULL OR valid_to > valid_from
    )
);

COMMENT ON TABLE org.org_position_name IS
    'Строка титула должности на языке L. Смена король↔император — здесь (C004).';

CREATE INDEX IF NOT EXISTS ix_org_position_name_form_id
    ON org.org_position_name (position_name_form_id);

-- ---------------------------------------------------------------------------
-- VIEW effective (минимум для seed / отчётов)
-- ---------------------------------------------------------------------------
CREATE OR REPLACE VIEW org.org_position_name_form_effective AS
SELECT
    f.id,
    f.position_id,
    p.org_real_id,
    f.name_form_id,
    nf.code AS name_form_code,
    f.valid_from,
    COALESCE(
        lead(f.valid_from) OVER (
            PARTITION BY f.position_id ORDER BY f.valid_from
        ),
        p.valid_to
    ) AS effective_to,
    f.note
FROM org.org_position_name_form f
JOIN org.org_position p ON p.id = f.position_id
JOIN org.name_form nf ON nf.id = f.name_form_id;

COMMENT ON VIEW org.org_position_name_form_effective IS
    'position_name_form + effective_to = next form или position.valid_to';

CREATE OR REPLACE VIEW org.org_position_name_effective AS
SELECT
    n.id,
    n.position_name_form_id,
    fe.position_id,
    fe.org_real_id,
    fe.name_form_code,
    n.language_code,
    n.kind_code,
    n.valid_from,
    n.valid_to,
    n.name,
    COALESCE(
        LEAST(
            lead(n.valid_from) OVER (
                PARTITION BY n.position_name_form_id, n.language_code, n.kind_code
                ORDER BY n.valid_from
            ),
            n.valid_to,
            fe.effective_to
        ),
        fe.effective_to
    ) AS effective_to
FROM org.org_position_name n
JOIN org.org_position_name_form_effective fe
    ON fe.id = n.position_name_form_id;

COMMENT ON VIEW org.org_position_name_effective IS
    'position_name + effective_to (LEAD / valid_to / потолок формы)';

COMMIT;

-- VERIFY (после apply):
-- SELECT c.relname FROM pg_class c JOIN pg_namespace n ON n.oid=c.relnamespace
--   WHERE n.nspname='org' AND c.relname LIKE 'org_position%';
-- SELECT conname FROM pg_constraint WHERE conname='org_position_head_real_uk';
