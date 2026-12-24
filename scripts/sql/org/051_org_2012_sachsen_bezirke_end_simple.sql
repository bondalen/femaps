-- 051_org_2012_sachsen_bezirke_end_simple.sql
-- План 0007: саксонские округа закрываются просто 2012-02-29.
-- Landesdirektion — орган земли / центрального аппарата, не преемник округов.
-- Историческое слияние 050 снимается; лицо landesdirektion_sachsen не сеем.
-- Полка landesdirektion снимается 052.
-- ADR 005: последний день округа 2012-02-29; с 2012-03-01 крайсы под землёй.
-- Земли 1990, Бранденбург, spin-off, part_of — вне пакета.
-- Требует: 024–027, 043, 047, 048. Идемпотентно.
-- Пока жив ct_org_reor_sync: сначала зеркало org_reor_merge, потом trm 0.0.0.

BEGIN;

-- ---------------------------------------------------------------------------
-- 1. Снять слияние 050, если оно ещё в срезе
-- ---------------------------------------------------------------------------
DELETE FROM org.org_reor_merge r
USING org.org s
WHERE r.mergerable_id = s.id
  AND s.code IN ('bezirk_dresden', 'bezirk_leipzig', 'bezirk_chemnitz');

DELETE FROM org.org_create_merge_source src
USING org.org m
WHERE src.merged_org_id = m.id
  AND m.code = 'landesdirektion_sachsen';

DELETE FROM org.org_end_merge e
USING org.org s
WHERE e.org_id = s.id
  AND s.code IN ('bezirk_dresden', 'bezirk_leipzig', 'bezirk_chemnitz');

-- ---------------------------------------------------------------------------
-- 2. Простое закрытие трёх округов
-- ---------------------------------------------------------------------------
UPDATE org.org_real r
SET end_type = 'simple'
FROM org.org o
WHERE r.org_id = o.id
  AND o.code IN ('bezirk_dresden', 'bezirk_leipzig', 'bezirk_chemnitz');

INSERT INTO org.org_end_simple (org_id, end_type, event_date)
SELECT o.id, 'simple', DATE '2012-02-29'
FROM org.org o
WHERE o.code IN ('bezirk_dresden', 'bezirk_leipzig', 'bezirk_chemnitz')
ON CONFLICT (org_id) DO UPDATE
SET event_date = EXCLUDED.event_date;

UPDATE org.org o
SET note = v.note
FROM (VALUES
    ('bezirk_dresden',
     'Округ Дрезден. create_divis из saxony 25.07.1952. С 01.01.1991 Regierungsbezirk, с 01.08.2008 Direktionsbezirk. end_simple 29.02.2012: территориальный округ закрыт, крайсы к земле.'),
    ('bezirk_leipzig',
     'Округ Лейпциг. create_divis из saxony 25.07.1952. С 01.01.1991 Regierungsbezirk, с 01.08.2008 Direktionsbezirk. end_simple 29.02.2012: территориальный округ закрыт, крайсы к земле.'),
    ('bezirk_chemnitz',
     'Округ Хемниц. create_divis из saxony 25.07.1952. 10.05.1953 Karl-Marx-Stadt, 01.06.1990 снова Chemnitz. С 01.01.1991 Regierungsbezirk, с 01.08.2008 Direktionsbezirk. end_simple 29.02.2012: территориальный округ закрыт, крайсы к земле.')
) AS v(code, note)
WHERE o.code = v.code;

-- ---------------------------------------------------------------------------
-- 3. Лицо Landesdirektion снять: это не successor округа
-- ---------------------------------------------------------------------------
DELETE FROM org.org_name_form f
USING org.org o
WHERE f.org_id = o.id
  AND o.code = 'landesdirektion_sachsen';

DELETE FROM org.org_create_merge c
USING org.org o
WHERE c.org_id = o.id
  AND o.code = 'landesdirektion_sachsen';

DELETE FROM org.org_mgmt_endpoint e
USING org.org o
WHERE e.endpoint_kind = 'real'
  AND e.ref_id = o.id
  AND o.code = 'landesdirektion_sachsen';

DELETE FROM org.org_real r
USING org.org o
WHERE r.org_id = o.id
  AND o.code = 'landesdirektion_sachsen';

DELETE FROM org.org_party p
USING org.org o
WHERE p.org_id = o.id
  AND o.code = 'landesdirektion_sachsen';

DELETE FROM org.org o
WHERE o.code = 'landesdirektion_sachsen';

COMMIT;

-- VERIFY:
-- SELECT o.code, r.create_type, r.end_type,
--        o.frm_method, to_char(o.frm_date,'YYYY-MM-DD') frm,
--        o.trm_method, to_char(o.trm_date,'YYYY-MM-DD') trm
-- FROM org.org o
-- JOIN org.org_real r ON r.org_id = o.id
-- WHERE o.code IN (
--     'bezirk_dresden','bezirk_leipzig','bezirk_chemnitz',
--     'bezirk_cottbus','bezirk_potsdam','bezirk_frankfurt_oder',
--     'landesdirektion_sachsen'
-- )
-- ORDER BY o.code;
-- -- округа Саксонии: end_simple 0.0.0 2012-02-29; Landesdirektion нет;
-- -- Котбус / Потсдам / Франкфурт без trm.
--
-- SELECT count(*) FROM org.org_end_merge e
-- JOIN org.org o ON o.id = e.org_id
-- WHERE o.code IN ('bezirk_dresden','bezirk_leipzig','bezirk_chemnitz');
-- -- ожидание: 0
--
-- SELECT org_code, period_from, period_to_inclusive, name_form_code, full_name
-- FROM org.org_name_matrix_all
-- WHERE org_code = 'bezirk_dresden'
--   AND language_code = 'de' AND full_name IS NOT NULL
-- ORDER BY period_from;
-- -- Direktionsbezirk до 2012-02-29
