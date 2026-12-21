-- 036_org_real_name_search.sql
-- Витрина поиска org_real для UI (план 0007 ★4.6 / 3.3.2).
-- Не канон модели: обёртка над org.org_name_matrix_all + real без имён.
-- Требует: 021 (matrix), 024 (org.kind), 035 (maps_ro).
-- Идемпотентно: DROP VIEW IF EXISTS.

BEGIN;

DROP VIEW IF EXISTS org.org_real_name_search;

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

GRANT SELECT ON org.org_real_name_search TO maps_ro;

COMMIT;
