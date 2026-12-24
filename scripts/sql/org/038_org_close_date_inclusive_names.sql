-- 038_org_close_date_inclusive_names.sql
-- ADR 005: дата закрытия = последний день жизни.
-- Имена: машинный exclusive-конец лица = trm_date + 1 день;
--   period_to_inclusive последнего периода = org.trm_date.
-- Не меняет stored trm_date / event_date (пересмотр seed — следующий шаг).
-- Не меняет org_rel / composition: UI уже читает eff_to как inclusive.
-- Требует: 020, 021, 036. Идемпотентно: DROP + CREATE.

BEGIN;

CREATE OR REPLACE FUNCTION org.life_exclusive_end(p_trm date)
RETURNS date
LANGUAGE sql
IMMUTABLE
AS $$
    SELECT CASE WHEN p_trm IS NULL THEN NULL ELSE p_trm + 1 END;
$$;

COMMENT ON FUNCTION org.life_exclusive_end(date) IS
    'ADR 005: half-open конец жизни. NULL если лицо живо; иначе trm_date + 1.';

DROP VIEW IF EXISTS org.org_real_name_search;
DROP VIEW IF EXISTS org.org_name_matrix_all;
DROP FUNCTION IF EXISTS org.org_name_matrix(text);
DROP VIEW IF EXISTS org.org_num_effective;
DROP VIEW IF EXISTS org.org_name_effective;
DROP VIEW IF EXISTS org.org_name_form_effective;

CREATE VIEW org.org_name_form_effective AS
SELECT
    f.id,
    f.org_id,
    o.code AS org_code,
    f.name_form_id,
    nf.code AS name_form_code,
    f.valid_from,
    COALESCE(
        lead(f.valid_from) OVER (PARTITION BY f.org_id ORDER BY f.valid_from),
        org.life_exclusive_end(o.trm_date)
    ) AS effective_to,
    f.note
FROM org.org_name_form f
JOIN org.org o ON o.id = f.org_id
JOIN org.name_form nf ON nf.id = f.name_form_id;

COMMENT ON VIEW org.org_name_form_effective IS
    'org_name_form + effective_to = next form valid_from or life_exclusive_end(trm) (half-open, ADR 005)';

CREATE VIEW org.org_name_effective AS
SELECT
    n.id,
    n.org_name_form_id,
    fe.org_id,
    fe.org_code,
    fe.name_form_code,
    n.language_code,
    n.kind_code,
    n.valid_from,
    n.valid_to,
    n.name,
    COALESCE(
        LEAST(
            lead(n.valid_from) OVER (
                PARTITION BY n.org_name_form_id, n.language_code, n.kind_code
                ORDER BY n.valid_from
            ),
            n.valid_to
        ),
        fe.effective_to
    ) AS effective_to
FROM org.org_name n
JOIN org.org_name_form_effective fe ON fe.id = n.org_name_form_id;

COMMENT ON VIEW org.org_name_effective IS
    'org_name + effective_to = LEAST(LEAD, valid_to) or parent form effective_to';

CREATE VIEW org.org_num_effective AS
SELECT
    u.id,
    u.org_name_form_id,
    fe.org_id,
    fe.org_code,
    fe.name_form_code,
    u.valid_from,
    u.valid_to,
    u.value,
    COALESCE(
        LEAST(
            lead(u.valid_from) OVER (
                PARTITION BY u.org_name_form_id ORDER BY u.valid_from
            ),
            u.valid_to
        ),
        fe.effective_to
    ) AS effective_to
FROM org.org_num u
JOIN org.org_name_form_effective fe ON fe.id = u.org_name_form_id;

COMMENT ON VIEW org.org_num_effective IS
    'org_num + effective_to = LEAST(LEAD, valid_to) or parent form effective_to';

CREATE FUNCTION org.org_name_matrix(p_org text DEFAULT NULL)
RETURNS TABLE (
    org_id                 bigint,
    org_code               text,
    period_from            date,
    period_to_exclusive    date,
    period_to_inclusive    date,
    org_name_form_id       bigint,
    name_form_code         text,
    name_form_label        text,
    language_code          text,
    num_value              integer,
    full_name              text,
    short_name             text,
    display_line           text
)
LANGUAGE sql
STABLE
AS $fn$
WITH target AS (
    SELECT o.id, o.code
    FROM org.org o
    WHERE p_org IS NULL
       OR o.code = p_org
       OR (p_org ~ '^[0-9]+$' AND o.id = p_org::bigint)
),
bounds AS (
    SELECT t.id AS org_id, f.valid_from AS d
    FROM target t
    JOIN org.org_name_form f ON f.org_id = t.id
    UNION
    SELECT t.id, fe.effective_to
    FROM target t
    JOIN org.org_name_form_effective fe ON fe.org_id = t.id
    WHERE fe.effective_to IS NOT NULL
    UNION
    SELECT t.id, n.valid_from
    FROM target t
    JOIN org.org_name_form f ON f.org_id = t.id
    JOIN org.org_name n ON n.org_name_form_id = f.id
    UNION
    SELECT t.id, n.valid_to
    FROM target t
    JOIN org.org_name_form f ON f.org_id = t.id
    JOIN org.org_name n ON n.org_name_form_id = f.id
    WHERE n.valid_to IS NOT NULL
    UNION
    SELECT t.id, u.valid_from
    FROM target t
    JOIN org.org_name_form f ON f.org_id = t.id
    JOIN org.org_num u ON u.org_name_form_id = f.id
    UNION
    SELECT t.id, u.valid_to
    FROM target t
    JOIN org.org_name_form f ON f.org_id = t.id
    JOIN org.org_num u ON u.org_name_form_id = f.id
    WHERE u.valid_to IS NOT NULL
),
periods AS (
    SELECT
        b.org_id,
        b.d AS period_from,
        lead(b.d) OVER (PARTITION BY b.org_id ORDER BY b.d) AS period_to_exclusive
    FROM (SELECT DISTINCT org_id, d FROM bounds) b
),
langs AS (
    SELECT DISTINCT t.id AS org_id, n.language_code
    FROM target t
    JOIN org.org_name_form f ON f.org_id = t.id
    JOIN org.org_name n ON n.org_name_form_id = f.id
)
SELECT
    t.id,
    t.code,
    p.period_from,
    p.period_to_exclusive,
    CASE
        WHEN p.period_to_exclusive IS NULL THEN NULL
        ELSE (p.period_to_exclusive - 1)
    END AS period_to_inclusive,
    form.id,
    form.name_form_code,
    COALESCE(label.label, form.name_form_code) AS name_form_label,
    l.language_code,
    num.value,
    names.full_name,
    names.short_name,
    CASE
        WHEN num.value IS NOT NULL
             AND COALESCE(names.full_name, names.short_name,
                          label.label, form.name_form_code) IS NOT NULL
            THEN num.value::text || '. '
                 || COALESCE(names.full_name, names.short_name,
                             label.label, form.name_form_code)
        ELSE COALESCE(names.full_name, names.short_name,
                      label.label, form.name_form_code)
    END
FROM periods p
JOIN target t ON t.id = p.org_id
JOIN langs l ON l.org_id = p.org_id
JOIN LATERAL (
    SELECT fe.id, fe.name_form_code, fe.name_form_id
    FROM org.org_name_form_effective fe
    WHERE fe.org_id = p.org_id
      AND fe.valid_from <= p.period_from
      AND (fe.effective_to IS NULL OR fe.effective_to > p.period_from)
    ORDER BY fe.valid_from DESC
    LIMIT 1
) form ON TRUE
LEFT JOIN LATERAL (
    SELECT
        max(ne.name) FILTER (WHERE ne.kind_code = 'full')  AS full_name,
        max(ne.name) FILTER (WHERE ne.kind_code = 'short') AS short_name
    FROM org.org_name_effective ne
    WHERE ne.org_id = p.org_id
      AND ne.language_code = l.language_code
      AND ne.valid_from <= p.period_from
      AND (ne.effective_to IS NULL OR ne.effective_to > p.period_from)
) names ON TRUE
LEFT JOIN LATERAL (
    SELECT ue.value
    FROM org.org_num_effective ue
    WHERE ue.org_id = p.org_id
      AND ue.valid_from <= p.period_from
      AND (ue.effective_to IS NULL OR ue.effective_to > p.period_from)
    ORDER BY ue.valid_from DESC
    LIMIT 1
) num ON TRUE
LEFT JOIN org.name_form_label label
    ON label.name_form_id = form.name_form_id
   AND label.language_code = l.language_code
WHERE p.period_to_exclusive IS NULL
   OR p.period_from < p.period_to_exclusive
ORDER BY t.code, p.period_from, l.language_code;
$fn$;

COMMENT ON FUNCTION org.org_name_matrix(text) IS
    'Canonical name/num periods for read/slice. [from,to_exclusive); to_inclusive=to_excl-1. ADR 005: last inclusive day of ended org = trm_date.';

CREATE VIEW org.org_name_matrix_all AS
SELECT * FROM org.org_name_matrix(NULL);

COMMENT ON VIEW org.org_name_matrix_all IS
    'All-org projection of org.org_name_matrix(NULL); canonical read path for name periods';

CREATE VIEW org.org_real_name_search AS
WITH real_org AS (
    SELECT o.id, o.code
    FROM org.org o
    WHERE o.kind = 'real'
),
display_rows AS (
    SELECT
        ('d:' || m.org_id::text || ':' || m.period_from::text || ':' || m.language_code) AS search_key,
        m.org_id,
        m.org_code,
        'display'::text AS name_role,
        m.language_code,
        m.period_from,
        m.period_to_inclusive,
        m.name_form_code,
        m.display_line AS name_text
    FROM org.org_name_matrix_all m
    JOIN real_org r ON r.id = m.org_id
),
short_rows AS (
    SELECT
        ('s:' || m.org_id::text || ':' || m.period_from::text || ':' || m.language_code) AS search_key,
        m.org_id,
        m.org_code,
        'short'::text AS name_role,
        m.language_code,
        m.period_from,
        m.period_to_inclusive,
        m.name_form_code,
        m.short_name AS name_text
    FROM org.org_name_matrix_all m
    JOIN real_org r ON r.id = m.org_id
    WHERE m.short_name IS NOT NULL
      AND btrim(m.short_name) <> ''
      AND m.short_name IS DISTINCT FROM m.display_line
      AND m.short_name IS DISTINCT FROM m.full_name
),
code_rows AS (
    SELECT
        ('c:' || r.id::text) AS search_key,
        r.id AS org_id,
        r.code AS org_code,
        'code'::text AS name_role,
        NULL::text AS language_code,
        NULL::date AS period_from,
        NULL::date AS period_to_inclusive,
        NULL::text AS name_form_code,
        r.code AS name_text
    FROM real_org r
    WHERE NOT EXISTS (
        SELECT 1
        FROM org.org_name_matrix_all m
        WHERE m.org_id = r.id
    )
)
SELECT * FROM display_rows
UNION ALL
SELECT * FROM short_rows
UNION ALL
SELECT * FROM code_rows;

COMMENT ON VIEW org.org_real_name_search IS
    'UI search index for org_real: matrix display + short + code stubs. Not org canon.';

GRANT SELECT ON org.org_name_form_effective TO maps_ro;
GRANT SELECT ON org.org_name_effective TO maps_ro;
GRANT SELECT ON org.org_num_effective TO maps_ro;
GRANT SELECT ON org.org_name_matrix_all TO maps_ro;
GRANT SELECT ON org.org_real_name_search TO maps_ro;
GRANT EXECUTE ON FUNCTION org.org_name_matrix(text) TO maps_ro;
GRANT EXECUTE ON FUNCTION org.life_exclusive_end(date) TO maps_ro;

COMMIT;
