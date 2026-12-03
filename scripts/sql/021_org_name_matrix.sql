-- 021_org_name_matrix.sql
-- ★1.8.6: канон чтения периодов имён/номеров (см. docs/org/26-1203_org_names.md §7).
-- Требует: 018, 020 (*_effective с valid_to).
--
-- org.org_name_matrix(p_org):
--   p_org = code | numeric id::text | NULL (= все org с именами)
-- Периоды = half-open [period_from, period_to_exclusive) внутри;
--   period_to_inclusive = exclusive - 1 day (для отчётов; стык дат не совпадает).
-- name_form_label = COALESCE(ярлык L, name_form_code).
-- display_line v0: num||'. '||name; иначе full / short / name_form_label.
--
-- ПРАВИЛО ПРОЕКТА: периоды/срезы имён — только через эту функцию (или обёртку над ней).
-- org_name* / *_effective — ввод фактов и отладка, не витрина.

BEGIN;

DROP VIEW IF EXISTS org.org_name_matrix_all;
DROP FUNCTION IF EXISTS org.org_name_matrix(text);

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
-- Open-ended last period (no trm / no next bound): period_to_exclusive IS NULL — keep.
WHERE p.period_to_exclusive IS NULL
   OR p.period_from < p.period_to_exclusive
ORDER BY t.code, p.period_from, l.language_code;
$fn$;

COMMENT ON FUNCTION org.org_name_matrix(text) IS
    'Canonical name/num periods for read/slice. [from,to_exclusive); to_inclusive=to_excl-1. Not raw tables.';

CREATE VIEW org.org_name_matrix_all AS
SELECT * FROM org.org_name_matrix(NULL);

COMMENT ON VIEW org.org_name_matrix_all IS
    'All-org projection of org.org_name_matrix(NULL); canonical read path for name periods';

COMMIT;

-- VERIFY (DBeaver / отчёты — from + to_inclusive):
-- SELECT to_char(period_from,'YYYY-MM-DD') pf,
--        to_char(period_to_inclusive,'YYYY-MM-DD') pti,
--        to_char(period_to_exclusive,'YYYY-MM-DD') pte,
--        language_code, name_form_label, full_name
-- FROM org.org_name_matrix('brandenburg')
-- ORDER BY period_from, language_code;
--
-- Срез D (эквивалентны):
--   period_from <= D AND period_to_exclusive > D
--   period_from <= D AND period_to_inclusive >= D
-- SELECT name_form_code, name_form_label, full_name
-- FROM org.org_name_matrix('brandenburg')
-- WHERE period_from <= DATE '1701-01-18'
--   AND period_to_inclusive >= DATE '1701-01-18'
--   AND language_code = 'de';
-- Ожидание: kingdom / Königreich / Königreich Preußen
-- Курфюршество: period_to_inclusive = 1701-01-17
