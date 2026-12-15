-- 030_org_structure_party_rel.sql
-- Хвост ★2.3 ADR 003: org_party, condominium, composition, management + C010.
-- Position-slice уже в 028. As-built org_rel НЕ DROP (параллель до миграции/3.x).
-- Endpoint: суррогатный id (org.id и position.id пересекаются).
-- Идемпотентно.

BEGIN;

-- ---------------------------------------------------------------------------
-- kind: + condominium (C007)
-- ---------------------------------------------------------------------------
ALTER TABLE org.org DROP CONSTRAINT IF EXISTS org_kind_chk;
ALTER TABLE org.org
    ADD CONSTRAINT org_kind_chk
    CHECK (kind IS NULL OR kind IN ('real', 'temp', 'condominium'));

COMMENT ON COLUMN org.org.kind IS
    'CTI: real | temp | condominium. Condo не party и без штата.';

-- ---------------------------------------------------------------------------
-- org_party = real ∪ temp (C007 / Q19)
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS org.org_party (
    org_id  BIGINT PRIMARY KEY REFERENCES org.org (id)
);

COMMENT ON TABLE org.org_party IS
    'Суперкласс party: shared PK с org_real|org_temp. composition.part только отсюда.';

-- sync: INSERT real/temp → party
CREATE OR REPLACE FUNCTION org.trg_org_party_from_subclass()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
    INSERT INTO org.org_party (org_id) VALUES (NEW.org_id)
    ON CONFLICT (org_id) DO NOTHING;
    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS ct_org_real_party ON org.org_real;
CREATE TRIGGER ct_org_real_party
    AFTER INSERT ON org.org_real
    FOR EACH ROW EXECUTE FUNCTION org.trg_org_party_from_subclass();

DROP TRIGGER IF EXISTS ct_org_temp_party ON org.org_temp;
CREATE TRIGGER ct_org_temp_party
    AFTER INSERT ON org.org_temp
    FOR EACH ROW EXECUTE FUNCTION org.trg_org_party_from_subclass();

-- org_real / org_temp → party (после backfill 031; IF NOT EXISTS via DO)
DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM pg_constraint
        WHERE conname = 'org_real_party_fk' AND conrelid = 'org.org_real'::regclass
    ) THEN
        -- FK добавим в 031 после backfill, иначе пустая party ломает
        NULL;
    END IF;
END$$;

-- ---------------------------------------------------------------------------
-- org_condominium ⊂ org, не party (C007/C008)
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS org.org_condominium (
    org_id  BIGINT PRIMARY KEY REFERENCES org.org (id)
);

COMMENT ON TABLE org.org_condominium IS
    'Кондоминиум/равноправный союз ⊂ org. Без штата; не composition.part.';

CREATE OR REPLACE FUNCTION org.trg_org_condo_kind()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
    UPDATE org.org SET kind = 'condominium' WHERE id = NEW.org_id;
    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS ct_org_condo_kind ON org.org_condominium;
CREATE TRIGGER ct_org_condo_kind
    AFTER INSERT ON org.org_condominium
    FOR EACH ROW EXECUTE FUNCTION org.trg_org_condo_kind();

CREATE TABLE IF NOT EXISTS org.org_condominium_org (
    id               BIGSERIAL PRIMARY KEY,
    condominium_id   BIGINT NOT NULL REFERENCES org.org_condominium (org_id),
    member_id        BIGINT NOT NULL REFERENCES org.org_party (org_id),
    valid_from       DATE,
    valid_to         DATE,
    note             TEXT,
    created_at       TIMESTAMPTZ NOT NULL DEFAULT now(),
    CONSTRAINT org_condominium_org_interval_chk CHECK (
        valid_to IS NULL OR valid_from IS NULL OR valid_to > valid_from
    ),
    CONSTRAINT org_condominium_org_uk UNIQUE (condominium_id, member_id, valid_from)
);

COMMENT ON TABLE org.org_condominium_org IS
    'Членство в кондоминиуме (даты). Не composition. ≥2 real на срезе — Q17.';

CREATE INDEX IF NOT EXISTS ix_org_condo_org_condo
    ON org.org_condominium_org (condominium_id);
CREATE INDEX IF NOT EXISTS ix_org_condo_org_member
    ON org.org_condominium_org (member_id);

-- ---------------------------------------------------------------------------
-- org_rel_composition (TREE; part=party, whole=org)
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS org.org_rel_composition (
    id                  BIGSERIAL PRIMARY KEY,
    part_id             BIGINT NOT NULL REFERENCES org.org_party (org_id),
    whole_id            BIGINT NOT NULL REFERENCES org.org (id),
    composition_type    TEXT NOT NULL DEFAULT 'part_of',
    valid_from          DATE,
    valid_to            DATE,
    note                TEXT,
    created_at          TIMESTAMPTZ NOT NULL DEFAULT now(),
    CONSTRAINT org_rel_composition_neq CHECK (part_id <> whole_id),
    CONSTRAINT org_rel_composition_interval_chk CHECK (
        valid_to IS NULL OR valid_from IS NULL OR valid_to > valid_from
    ),
    CONSTRAINT org_rel_composition_uk UNIQUE (part_id, whole_id, composition_type)
);

COMMENT ON TABLE org.org_rel_composition IS
    'Состав (дерево). part→party; whole→org (в т.ч. condominium). Не management, не уния.';
COMMENT ON COLUMN org.org_rel_composition.composition_type IS
    'Lazy taxonomy. v0 seed: part_of (из org_rel).';

CREATE INDEX IF NOT EXISTS ix_org_rel_composition_part
    ON org.org_rel_composition (part_id);
CREATE INDEX IF NOT EXISTS ix_org_rel_composition_whole
    ON org.org_rel_composition (whole_id);

-- condo не бывает part: FK на party уже запрещает condo

CREATE OR REPLACE VIEW org.org_rel_composition_effective AS
SELECT
    r.id,
    r.part_id,
    p.code AS part_code,
    r.whole_id,
    w.code AS whole_code,
    r.composition_type,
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

COMMENT ON VIEW org.org_rel_composition_effective IS
    'composition + eff_from/eff_to (как org_rel_effective)';

-- ---------------------------------------------------------------------------
-- org_mgmt_endpoint = real | position (P-mgmt); суррогатный PK
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS org.org_mgmt_endpoint (
    id              BIGSERIAL PRIMARY KEY,
    endpoint_kind   TEXT NOT NULL CHECK (endpoint_kind IN ('real', 'position')),
    ref_id          BIGINT NOT NULL,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    CONSTRAINT org_mgmt_endpoint_uk UNIQUE (endpoint_kind, ref_id)
);

COMMENT ON TABLE org.org_mgmt_endpoint IS
    'Endpoint management DAG: real|position only (не temp, не condo). '
    'id — суррогат (org.id и position.id пересекаются). ref_id = org_real.org_id | org_position.id.';

CREATE OR REPLACE FUNCTION org.trg_mgmt_endpoint_ref_exists()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
    IF NEW.endpoint_kind = 'real' THEN
        IF NOT EXISTS (SELECT 1 FROM org.org_real WHERE org_id = NEW.ref_id) THEN
            RAISE EXCEPTION 'mgmt endpoint real ref_id=% not in org_real', NEW.ref_id;
        END IF;
    ELSIF NEW.endpoint_kind = 'position' THEN
        IF NOT EXISTS (SELECT 1 FROM org.org_position WHERE id = NEW.ref_id) THEN
            RAISE EXCEPTION 'mgmt endpoint position ref_id=% not in org_position', NEW.ref_id;
        END IF;
    END IF;
    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS ct_mgmt_endpoint_ref ON org.org_mgmt_endpoint;
CREATE TRIGGER ct_mgmt_endpoint_ref
    BEFORE INSERT OR UPDATE OF endpoint_kind, ref_id ON org.org_mgmt_endpoint
    FOR EACH ROW EXECUTE FUNCTION org.trg_mgmt_endpoint_ref_exists();

CREATE OR REPLACE FUNCTION org.trg_mgmt_endpoint_from_real()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
    INSERT INTO org.org_mgmt_endpoint (endpoint_kind, ref_id)
    VALUES ('real', NEW.org_id)
    ON CONFLICT (endpoint_kind, ref_id) DO NOTHING;
    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS ct_org_real_mgmt_ep ON org.org_real;
CREATE TRIGGER ct_org_real_mgmt_ep
    AFTER INSERT ON org.org_real
    FOR EACH ROW EXECUTE FUNCTION org.trg_mgmt_endpoint_from_real();

CREATE OR REPLACE FUNCTION org.trg_mgmt_endpoint_from_position()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
    INSERT INTO org.org_mgmt_endpoint (endpoint_kind, ref_id)
    VALUES ('position', NEW.id)
    ON CONFLICT (endpoint_kind, ref_id) DO NOTHING;
    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS ct_org_position_mgmt_ep ON org.org_position;
CREATE TRIGGER ct_org_position_mgmt_ep
    AFTER INSERT ON org.org_position
    FOR EACH ROW EXECUTE FUNCTION org.trg_mgmt_endpoint_from_position();

-- ---------------------------------------------------------------------------
-- org_rel_management (DAG) + C010 P0/P1t
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS org.org_rel_management (
    id                  BIGSERIAL PRIMARY KEY,
    from_id             BIGINT NOT NULL REFERENCES org.org_mgmt_endpoint (id),
    to_id               BIGINT NOT NULL REFERENCES org.org_mgmt_endpoint (id),
    management_type     TEXT NOT NULL,
    valid_from          DATE,
    valid_to            DATE,
    note                TEXT,
    created_at          TIMESTAMPTZ NOT NULL DEFAULT now(),
    CONSTRAINT org_rel_management_neq CHECK (from_id <> to_id),
    CONSTRAINT org_rel_management_interval_chk CHECK (
        valid_to IS NULL OR valid_from IS NULL OR valid_to > valid_from
    ),
    CONSTRAINT org_rel_management_uk UNIQUE (
        from_id, to_id, management_type, valid_from
    )
);

COMMENT ON TABLE org.org_rel_management IS
    'Управление (DAG). from управляет to. Ацикличность C010 P1t. Не composition.';
COMMENT ON COLUMN org.org_rel_management.management_type IS
    'Lazy taxonomy (от прецедентов).';

CREATE INDEX IF NOT EXISTS ix_org_rel_management_from
    ON org.org_rel_management (from_id);
CREATE INDEX IF NOT EXISTS ix_org_rel_management_to
    ON org.org_rel_management (to_id);

-- half-open overlap: [a_from, a_to) ∩ [b_from, b_to) ≠ ∅; NULL = ±∞
CREATE OR REPLACE FUNCTION org.intervals_overlap(
    a_from DATE, a_to DATE, b_from DATE, b_to DATE
) RETURNS BOOLEAN
LANGUAGE sql
IMMUTABLE
AS $$
    SELECT COALESCE(a_from, DATE '-infinity') < COALESCE(b_to, DATE 'infinity')
       AND COALESCE(b_from, DATE '-infinity') < COALESCE(a_to, DATE 'infinity');
$$;

CREATE OR REPLACE FUNCTION org.trg_org_rel_management_acyclic()
RETURNS trigger
LANGUAGE plpgsql
AS $$
DECLARE
    v_reach BIGINT;
BEGIN
    IF NEW.from_id = NEW.to_id THEN
        RAISE EXCEPTION 'management loop: from_id = to_id (%)', NEW.from_id;
    END IF;

    -- BFS/walk from NEW.to_id along overlapping edges; reject if NEW.from_id reachable
    WITH RECURSIVE walk AS (
        SELECT e.to_id AS node, 1 AS depth
        FROM org.org_rel_management e
        WHERE e.from_id = NEW.to_id
          AND (TG_OP = 'INSERT' OR e.id IS DISTINCT FROM NEW.id)
          AND org.intervals_overlap(
                NEW.valid_from, NEW.valid_to, e.valid_from, e.valid_to
              )
        UNION ALL
        SELECT e.to_id, w.depth + 1
        FROM walk w
        JOIN org.org_rel_management e ON e.from_id = w.node
        WHERE w.depth < 64
          AND (TG_OP = 'INSERT' OR e.id IS DISTINCT FROM NEW.id)
          AND org.intervals_overlap(
                NEW.valid_from, NEW.valid_to, e.valid_from, e.valid_to
              )
    )
    SELECT node INTO v_reach
    FROM walk
    WHERE node = NEW.from_id
    LIMIT 1;

    IF v_reach IS NOT NULL THEN
        RAISE EXCEPTION
            'management cycle (C010): inserting %→% would close a cycle',
            NEW.from_id, NEW.to_id;
    END IF;

    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS ct_org_rel_management_acyclic ON org.org_rel_management;
CREATE TRIGGER ct_org_rel_management_acyclic
    BEFORE INSERT OR UPDATE OF from_id, to_id, valid_from, valid_to
    ON org.org_rel_management
    FOR EACH ROW EXECUTE FUNCTION org.trg_org_rel_management_acyclic();

CREATE OR REPLACE VIEW org.org_rel_management_effective AS
SELECT
    m.id,
    m.from_id,
    fe.endpoint_kind AS from_kind,
    fe.ref_id AS from_ref_id,
    m.to_id,
    te.endpoint_kind AS to_kind,
    te.ref_id AS to_ref_id,
    m.management_type,
    m.valid_from,
    m.valid_to,
    m.note
FROM org.org_rel_management m
JOIN org.org_mgmt_endpoint fe ON fe.id = m.from_id
JOIN org.org_mgmt_endpoint te ON te.id = m.to_id;

COMMENT ON VIEW org.org_rel_management_effective IS
    'management edges + endpoint kind/ref';

COMMIT;

-- VERIFY:
-- SELECT relname FROM pg_class c JOIN pg_namespace n ON n.oid=c.relnamespace
--  WHERE n.nspname='org' AND relname IN
--  ('org_party','org_condominium','org_condominium_org',
--   'org_rel_composition','org_mgmt_endpoint','org_rel_management');
