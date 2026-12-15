-- 031_org_structure_party_rel_backfill.sql
-- Backfill org_party / mgmt endpoints; copy org_rel → composition; FK real/temp→party.
-- Требует: 024–027, 028, 030. As-built org_rel сохраняем.
-- Идемпотентно.

BEGIN;

-- ---------------------------------------------------------------------------
-- party: все real + temp
-- ---------------------------------------------------------------------------
INSERT INTO org.org_party (org_id)
SELECT org_id FROM org.org_real
ON CONFLICT (org_id) DO NOTHING;

INSERT INTO org.org_party (org_id)
SELECT org_id FROM org.org_temp
ON CONFLICT (org_id) DO NOTHING;

-- FK subclass → party (после наполнения)
DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM pg_constraint
        WHERE conname = 'org_real_party_fk'
          AND conrelid = 'org.org_real'::regclass
    ) THEN
        ALTER TABLE org.org_real
            ADD CONSTRAINT org_real_party_fk
            FOREIGN KEY (org_id) REFERENCES org.org_party (org_id);
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM pg_constraint
        WHERE conname = 'org_temp_party_fk'
          AND conrelid = 'org.org_temp'::regclass
    ) THEN
        ALTER TABLE org.org_temp
            ADD CONSTRAINT org_temp_party_fk
            FOREIGN KEY (org_id) REFERENCES org.org_party (org_id);
    END IF;
END$$;

-- ---------------------------------------------------------------------------
-- mgmt endpoints: все real + все position
-- ---------------------------------------------------------------------------
INSERT INTO org.org_mgmt_endpoint (endpoint_kind, ref_id)
SELECT 'real', org_id FROM org.org_real
ON CONFLICT (endpoint_kind, ref_id) DO NOTHING;

INSERT INTO org.org_mgmt_endpoint (endpoint_kind, ref_id)
SELECT 'position', id FROM org.org_position
ON CONFLICT (endpoint_kind, ref_id) DO NOTHING;

-- ---------------------------------------------------------------------------
-- composition ← org_rel (part_of и прочие; part должен быть party)
-- ---------------------------------------------------------------------------
INSERT INTO org.org_rel_composition (
    part_id, whole_id, composition_type, valid_from, valid_to, note
)
SELECT
    r.part_id,
    r.whole_id,
    r.rel_type,
    r.valid_from,
    r.valid_to,
    CASE
        WHEN r.note IS NULL OR r.note = '' THEN
            'migrated from org_rel id=' || r.id::text
        ELSE
            r.note || ' [migrated from org_rel id=' || r.id::text || ']'
    END
FROM org.org_rel r
WHERE EXISTS (SELECT 1 FROM org.org_party p WHERE p.org_id = r.part_id)
ON CONFLICT (part_id, whole_id, composition_type) DO NOTHING;

COMMIT;

-- VERIFY:
-- SELECT COUNT(*) FROM org.org_party;           -- = n_real + n_temp
-- SELECT COUNT(*) FROM org.org_mgmt_endpoint;   -- = n_real + n_position
-- SELECT part_code, whole_code, composition_type
--   FROM org.org_rel_composition_effective ORDER BY 1,2;
-- -- C010 smoke (should fail):
-- -- INSERT edge A→B then B→A overlapping → exception
