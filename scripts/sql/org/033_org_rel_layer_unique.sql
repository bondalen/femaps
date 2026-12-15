-- 033_org_rel_layer_unique.sql
-- ★3.2: слои de_jure/de_facto + ослабление UNIQUE для непересекающихся периодов.
-- Exclusion (GiST): запрет пересечения интервалов на той же паре+type+layer.
-- Legacy org_rel не трогаем. Требует: 030–032. Идемпотентно.

BEGIN;

CREATE EXTENSION IF NOT EXISTS btree_gist;

-- ---------------------------------------------------------------------------
-- layer on composition
-- ---------------------------------------------------------------------------
ALTER TABLE org.org_rel_composition
    ADD COLUMN IF NOT EXISTS layer TEXT;

UPDATE org.org_rel_composition
SET layer = 'de_jure'
WHERE layer IS NULL;

ALTER TABLE org.org_rel_composition
    ALTER COLUMN layer SET DEFAULT 'de_jure',
    ALTER COLUMN layer SET NOT NULL;

DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM pg_constraint
        WHERE conname = 'org_rel_composition_layer_chk'
          AND conrelid = 'org.org_rel_composition'::regclass
    ) THEN
        ALTER TABLE org.org_rel_composition
            ADD CONSTRAINT org_rel_composition_layer_chk
            CHECK (layer IN ('de_jure', 'de_facto'));
    END IF;
END$$;

COMMENT ON COLUMN org.org_rel_composition.layer IS
    'Слой факта: de_jure | de_facto. ★3.2. Одна пара может иметь оба слоя.';

ALTER TABLE org.org_rel_composition
    DROP CONSTRAINT IF EXISTS org_rel_composition_uk;

-- Точная копия строки (NULL valid_from = один слот)
DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM pg_constraint
        WHERE conname = 'org_rel_composition_uk'
          AND conrelid = 'org.org_rel_composition'::regclass
    ) THEN
        ALTER TABLE org.org_rel_composition
            ADD CONSTRAINT org_rel_composition_uk
            UNIQUE NULLS NOT DISTINCT (
                part_id, whole_id, composition_type, layer, valid_from
            );
    END IF;
END$$;

-- Непересекающиеся периоды (half-open [from, to))
ALTER TABLE org.org_rel_composition
    DROP CONSTRAINT IF EXISTS org_rel_composition_no_overlap;

ALTER TABLE org.org_rel_composition
    ADD CONSTRAINT org_rel_composition_no_overlap
    EXCLUDE USING gist (
        part_id WITH =,
        whole_id WITH =,
        composition_type WITH =,
        layer WITH =,
        daterange(
            COALESCE(valid_from, DATE '-infinity'),
            COALESCE(valid_to, DATE 'infinity'),
            '[)'
        ) WITH &&
    );

-- ---------------------------------------------------------------------------
-- layer on management
-- ---------------------------------------------------------------------------
ALTER TABLE org.org_rel_management
    ADD COLUMN IF NOT EXISTS layer TEXT;

UPDATE org.org_rel_management
SET layer = 'de_jure'
WHERE layer IS NULL;

ALTER TABLE org.org_rel_management
    ALTER COLUMN layer SET DEFAULT 'de_jure',
    ALTER COLUMN layer SET NOT NULL;

DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM pg_constraint
        WHERE conname = 'org_rel_management_layer_chk'
          AND conrelid = 'org.org_rel_management'::regclass
    ) THEN
        ALTER TABLE org.org_rel_management
            ADD CONSTRAINT org_rel_management_layer_chk
            CHECK (layer IN ('de_jure', 'de_facto'));
    END IF;
END$$;

COMMENT ON COLUMN org.org_rel_management.layer IS
    'Слой: de_jure | de_facto. ★3.2.';

ALTER TABLE org.org_rel_management
    DROP CONSTRAINT IF EXISTS org_rel_management_uk;

DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM pg_constraint
        WHERE conname = 'org_rel_management_uk'
          AND conrelid = 'org.org_rel_management'::regclass
    ) THEN
        ALTER TABLE org.org_rel_management
            ADD CONSTRAINT org_rel_management_uk
            UNIQUE NULLS NOT DISTINCT (
                from_id, to_id, management_type, layer, valid_from
            );
    END IF;
END$$;

ALTER TABLE org.org_rel_management
    DROP CONSTRAINT IF EXISTS org_rel_management_no_overlap;

ALTER TABLE org.org_rel_management
    ADD CONSTRAINT org_rel_management_no_overlap
    EXCLUDE USING gist (
        from_id WITH =,
        to_id WITH =,
        management_type WITH =,
        layer WITH =,
        daterange(
            COALESCE(valid_from, DATE '-infinity'),
            COALESCE(valid_to, DATE 'infinity'),
            '[)'
        ) WITH &&
    );

-- ---------------------------------------------------------------------------
-- VIEW: expose layer (DROP — нельзя вставить колонку в середину OR REPLACE)
-- ---------------------------------------------------------------------------
DROP VIEW IF EXISTS org.org_rel_composition_effective;
CREATE VIEW org.org_rel_composition_effective AS
SELECT
    r.id,
    r.part_id,
    p.code AS part_code,
    r.whole_id,
    w.code AS whole_code,
    r.composition_type,
    r.layer,
    r.valid_from,
    r.valid_to,
    CASE
        WHEN r.valid_from IS NOT NULL THEN r.valid_from
        ELSE GREATEST(p.frm_date, w.frm_date)
    END AS eff_from,
    CASE
        WHEN r.valid_to IS NOT NULL THEN r.valid_to
        WHEN p.trm_date IS NULL AND w.trm_date IS NULL THEN NULL
        WHEN p.trm_date IS NULL THEN w.trm_date
        WHEN w.trm_date IS NULL THEN p.trm_date
        ELSE LEAST(p.trm_date, w.trm_date)
    END AS eff_to,
    r.note
FROM org.org_rel_composition r
JOIN org.org p ON p.id = r.part_id
JOIN org.org w ON w.id = r.whole_id;

DROP VIEW IF EXISTS org.org_rel_management_effective;
CREATE VIEW org.org_rel_management_effective AS
SELECT
    m.id,
    m.from_id,
    fe.endpoint_kind AS from_kind,
    fe.ref_id AS from_ref_id,
    m.to_id,
    te.endpoint_kind AS to_kind,
    te.ref_id AS to_ref_id,
    m.management_type,
    m.layer,
    m.valid_from,
    m.valid_to,
    m.note
FROM org.org_rel_management m
JOIN org.org_mgmt_endpoint fe ON fe.id = m.from_id
JOIN org.org_mgmt_endpoint te ON te.id = m.to_id;

COMMIT;

-- VERIFY:
-- SELECT conname, pg_get_constraintdef(oid) FROM pg_constraint
--  WHERE conname LIKE 'org_rel_composition%';
-- -- sequential periods OK; overlap REJECT; de_jure+de_facto same dates OK
