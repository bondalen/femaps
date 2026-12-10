-- 025_org_cti_backfill.sql
-- Backfill kind + org_real/org_temp + create/end из frm/trm + org_reor_*.
-- note-26-1210-org-cti-migration.md §4. Идемпотентно (NOT EXISTS).
-- Требует: 024_org_cti_tables.sql

BEGIN;

-- ---------------------------------------------------------------------------
-- kind
-- ---------------------------------------------------------------------------
UPDATE org.org o
SET kind = CASE
    WHEN o.frm_method IN ('2.6', '2.7', '2.8', '2.9') THEN 'temp'
    ELSE 'real'
END
WHERE o.kind IS NULL;

-- ---------------------------------------------------------------------------
-- org_real / org_temp (create_type + end_type заранее для FK)
-- ---------------------------------------------------------------------------
INSERT INTO org.org_real (org_id, create_type, end_type)
SELECT
    o.id,
    CASE o.frm_method
        WHEN '1.0' THEN 'simple'
        WHEN '2.1' THEN 'convert'
        WHEN '2.2' THEN 'merge'
        WHEN '2.3' THEN 'divis'
        WHEN '2.4' THEN 'separ'
        ELSE NULL
    END,
    CASE o.trm_method
        WHEN '0.0.0' THEN 'simple'
        WHEN '2.1.0' THEN 'convert'
        WHEN '2.2.0' THEN 'merge'
        WHEN '2.3.0' THEN 'divis'
        WHEN '2.5.0' THEN 'acqui'
        WHEN '2.6.1' THEN 'divis'
        ELSE NULL
    END
FROM org.org o
WHERE o.kind = 'real'
  AND NOT EXISTS (SELECT 1 FROM org.org_real r WHERE r.org_id = o.id);

INSERT INTO org.org_temp (org_id, create_type)
SELECT
    o.id,
    CASE o.frm_method
        WHEN '2.6' THEN 'divis_acqu'
        WHEN '2.7' THEN 'separ_acqu'
        WHEN '2.8' THEN 'divis_merg'
        WHEN '2.9' THEN 'separ_merg'
        ELSE NULL
    END
FROM org.org o
WHERE o.kind = 'temp'
  AND NOT EXISTS (SELECT 1 FROM org.org_temp t WHERE t.org_id = o.id);

-- ---------------------------------------------------------------------------
-- create: simple
-- ---------------------------------------------------------------------------
INSERT INTO org.org_create_simple (org_id, create_type, event_date)
SELECT o.id, 'simple', o.frm_date
FROM org.org o
JOIN org.org_real r ON r.org_id = o.id AND r.create_type = 'simple'
WHERE NOT EXISTS (
    SELECT 1 FROM org.org_create_simple c WHERE c.org_id = o.id
);

-- ---------------------------------------------------------------------------
-- create: separ
-- ---------------------------------------------------------------------------
INSERT INTO org.org_create_separ (org_id, create_type, spinning_id, event_date)
SELECT o.id, 'separ', s.separable_id, o.frm_date
FROM org.org o
JOIN org.org_real r ON r.org_id = o.id AND r.create_type = 'separ'
JOIN org.org_reor_separ s ON s.separated_id = o.id
WHERE NOT EXISTS (
    SELECT 1 FROM org.org_create_separ c WHERE c.org_id = o.id
);

-- ---------------------------------------------------------------------------
-- create: divis_acqu (temp)
-- ---------------------------------------------------------------------------
INSERT INTO org.org_create_divis_acqu (
    org_id, create_type, divided_id, absorbing_id, date_spun, date_absorbed
)
SELECT o.id, 'divis_acqu', d.divisible_id, d.acquiring_id, o.frm_date, o.trm_date
FROM org.org o
JOIN org.org_temp t ON t.org_id = o.id AND t.create_type = 'divis_acqu'
JOIN org.org_reor_divis_acqu d ON d.divided_acqu_id = o.id
WHERE NOT EXISTS (
    SELECT 1 FROM org.org_create_divis_acqu c WHERE c.org_id = o.id
);

-- ---------------------------------------------------------------------------
-- end: simple
-- ---------------------------------------------------------------------------
INSERT INTO org.org_end_simple (org_id, end_type, event_date)
SELECT o.id, 'simple', o.trm_date
FROM org.org o
JOIN org.org_real r ON r.org_id = o.id AND r.end_type = 'simple'
WHERE o.trm_date IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM org.org_end_simple e WHERE e.org_id = o.id
);

-- ---------------------------------------------------------------------------
-- end: acqui
-- ---------------------------------------------------------------------------
INSERT INTO org.org_end_acqui (org_id, end_type, absorbing_id, event_date)
SELECT o.id, 'acqui', a.acquiring_id, o.trm_date
FROM org.org o
JOIN org.org_real r ON r.org_id = o.id AND r.end_type = 'acqui'
JOIN org.org_reor_acqui a ON a.acquired_id = o.id
WHERE NOT EXISTS (
    SELECT 1 FROM org.org_end_acqui e WHERE e.org_id = o.id
);

-- ---------------------------------------------------------------------------
-- end: divis (в т.ч. trm 2.6.1 у prussia_duchy)
-- ---------------------------------------------------------------------------
INSERT INTO org.org_end_divis (org_id, end_type, event_date)
SELECT o.id, 'divis', o.trm_date
FROM org.org o
JOIN org.org_real r ON r.org_id = o.id AND r.end_type = 'divis'
WHERE o.trm_date IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM org.org_end_divis e WHERE e.org_id = o.id
);

-- ---------------------------------------------------------------------------
-- kind NOT NULL после заполнения
-- ---------------------------------------------------------------------------
DO $$
BEGIN
    IF EXISTS (SELECT 1 FROM org.org WHERE kind IS NULL) THEN
        RAISE EXCEPTION '025: org.kind still NULL for some rows';
    END IF;
END$$;

ALTER TABLE org.org
    ALTER COLUMN kind SET NOT NULL;

COMMIT;

-- VERIFY (после apply): см. note migration §8
