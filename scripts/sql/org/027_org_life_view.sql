-- 027_org_life_view.sql
-- P4: витрина жизни лица из CTI create/end (параллельно колонкам org.frm/trm).
-- Потребители имён/rel пока читают физические колонки (P7 позже).
-- Конец divis: stored 2.6.1 / 2.8.1 (мать пакета) сохраняются, иначе 2.3.0.

BEGIN;

CREATE OR REPLACE VIEW org.org_life AS
SELECT
    o.id,
    o.code,
    o.kind,
    o.note,
    COALESCE(
        cs.event_date,
        csep.event_date,
        cd.event_date,
        cm.event_date,
        ccv.event_date,
        cda.date_spun,
        csa.date_spun,
        cdm.date_spun,
        csm.date_spun,
        o.frm_date
    ) AS frm_date,
    CASE
        WHEN cs.org_id IS NOT NULL THEN '1.0'
        WHEN ccv.org_id IS NOT NULL THEN '2.1'
        WHEN cm.org_id IS NOT NULL THEN '2.2'
        WHEN cd.org_id IS NOT NULL THEN '2.3'
        WHEN csep.org_id IS NOT NULL THEN '2.4'
        WHEN cda.org_id IS NOT NULL THEN '2.6'
        WHEN csa.org_id IS NOT NULL THEN '2.7'
        WHEN cdm.org_id IS NOT NULL THEN '2.8'
        WHEN csm.org_id IS NOT NULL THEN '2.9'
        ELSE o.frm_method
    END AS frm_method,
    COALESCE(
        es.event_date,
        ea.event_date,
        ed.event_date,
        em.event_date,
        ec.event_date,
        cda.date_absorbed,
        csa.date_absorbed,
        cdm.date_absorbed,
        csm.date_absorbed,
        o.trm_date
    ) AS trm_date,
    CASE
        WHEN es.org_id IS NOT NULL THEN '0.0.0'
        WHEN ec.org_id IS NOT NULL THEN '2.1.0'
        WHEN em.org_id IS NOT NULL THEN '2.2.0'
        WHEN ed.org_id IS NOT NULL THEN
            CASE WHEN o.trm_method IN ('2.6.1', '2.8.1') THEN o.trm_method ELSE '2.3.0' END
        WHEN ea.org_id IS NOT NULL THEN '2.5.0'
        WHEN cda.org_id IS NOT NULL AND cda.date_absorbed IS NOT NULL THEN '2.6.2'
        WHEN csa.org_id IS NOT NULL AND csa.date_absorbed IS NOT NULL THEN '2.7.0'
        WHEN cdm.org_id IS NOT NULL AND cdm.date_absorbed IS NOT NULL THEN '2.8.2'
        WHEN csm.org_id IS NOT NULL AND csm.date_absorbed IS NOT NULL THEN '2.9.0'
        ELSE o.trm_method
    END AS trm_method,
    r.create_type AS real_create_type,
    r.end_type AS real_end_type,
    t.create_type AS temp_create_type
FROM org.org o
LEFT JOIN org.org_real r ON r.org_id = o.id
LEFT JOIN org.org_temp t ON t.org_id = o.id
LEFT JOIN org.org_create_simple cs ON cs.org_id = o.id
LEFT JOIN org.org_create_separ csep ON csep.org_id = o.id
LEFT JOIN org.org_create_divis cd ON cd.org_id = o.id
LEFT JOIN org.org_create_merge cm ON cm.org_id = o.id
LEFT JOIN org.org_create_convert ccv ON ccv.org_id = o.id
LEFT JOIN org.org_create_divis_acqu cda ON cda.org_id = o.id
LEFT JOIN org.org_create_separ_acqu csa ON csa.org_id = o.id
LEFT JOIN org.org_create_divis_merg cdm ON cdm.org_id = o.id
LEFT JOIN org.org_create_separ_merg csm ON csm.org_id = o.id
LEFT JOIN org.org_end_simple es ON es.org_id = o.id
LEFT JOIN org.org_end_acqui ea ON ea.org_id = o.id
LEFT JOIN org.org_end_divis ed ON ed.org_id = o.id
LEFT JOIN org.org_end_merge em ON em.org_id = o.id
LEFT JOIN org.org_end_convert ec ON ec.org_id = o.id;

COMMENT ON VIEW org.org_life IS
    'Витрина жизни org из CTI create/end (P4). Параллельно org.frm_*/trm_* до P7.';

COMMIT;

-- VERIFY:
-- SELECT code, frm_method, frm_date::text, trm_method, trm_date::text FROM org.org_life ORDER BY id;
-- SELECT code FROM org.org o
--  WHERE (o.frm_date, o.frm_method, o.trm_date, o.trm_method)
--     IS DISTINCT FROM (
--       SELECT l.frm_date, l.frm_method, l.trm_date, l.trm_method
--       FROM org.org_life l WHERE l.id = o.id
--     );
