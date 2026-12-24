-- 048_org_sachsen_bezirke_names_1990.sql
-- План 0007 ★4.6.2.15.2: узкий seed имён и полок саксонских округов.
-- Те же org_real: bezirk_dresden / bezirk_leipzig / bezirk_chemnitz.
-- 1990-06-01 Хемниц: Karl-Marx-Stadt → Chemnitz, полка ещё bezirk.
-- 1990-10-03 … 1990-12-31: серая зона, полка bezirk (без нового периода).
-- 1991-01-01 regierungsbezirk; 2008-08-01 direktionsbezirk.
-- Лица не закрываем: закрытие 2012 — пакет 051. Земли, Бранденбург,
--   spin-off, part_of — вне пакета.
-- Требует: 018, 038, 043, 047. Идемпотентно.

BEGIN;

INSERT INTO org.org_name_form (org_id, name_form_id, valid_from, note)
SELECT o.id, nf.id, v.valid_from::date, v.note
FROM (VALUES
    ('bezirk_chemnitz', 'bezirk',            '1990-06-01', 'Bezirk Chemnitz, возврат имени 01.06.1990, тот же аппарат'),
    ('bezirk_dresden',  'regierungsbezirk',  '1991-01-01', 'Regierungsbezirk Dresden, тот же округ'),
    ('bezirk_leipzig',  'regierungsbezirk',  '1991-01-01', 'Regierungsbezirk Leipzig, тот же округ'),
    ('bezirk_chemnitz', 'regierungsbezirk',  '1991-01-01', 'Regierungsbezirk Chemnitz, тот же округ'),
    ('bezirk_dresden',  'direktionsbezirk',  '2008-08-01', 'Direktionsbezirk Dresden, тот же округ'),
    ('bezirk_leipzig',  'direktionsbezirk',  '2008-08-01', 'Direktionsbezirk Leipzig, тот же округ'),
    ('bezirk_chemnitz', 'direktionsbezirk',  '2008-08-01', 'Direktionsbezirk Chemnitz, тот же округ')
) AS v(org_code, form_code, valid_from, note)
JOIN org.org o ON o.code = v.org_code
JOIN org.name_form nf ON nf.code = v.form_code
ON CONFLICT (org_id, valid_from) DO UPDATE
SET name_form_id = EXCLUDED.name_form_id,
    note         = EXCLUDED.note;

INSERT INTO org.org_name (org_name_form_id, language_code, kind_code, valid_from, name)
SELECT f.id, v.lang, v.kind, f.valid_from, v.name
FROM org.org_name_form f
JOIN org.org o ON o.id = f.org_id
JOIN (VALUES
    ('bezirk_chemnitz', '1990-06-01', 'de', 'full',  'Bezirk Chemnitz'),
    ('bezirk_chemnitz', '1990-06-01', 'de', 'short', 'Chemnitz'),
    ('bezirk_chemnitz', '1990-06-01', 'en', 'full',  'District of Chemnitz'),
    ('bezirk_chemnitz', '1990-06-01', 'en', 'short', 'Chemnitz'),
    ('bezirk_chemnitz', '1990-06-01', 'ru', 'full',  'Округ Хемниц'),
    ('bezirk_chemnitz', '1990-06-01', 'ru', 'short', 'Хемниц'),
    ('bezirk_dresden',  '1991-01-01', 'de', 'full',  'Regierungsbezirk Dresden'),
    ('bezirk_dresden',  '1991-01-01', 'de', 'short', 'Dresden'),
    ('bezirk_dresden',  '1991-01-01', 'en', 'full',  'Government District of Dresden'),
    ('bezirk_dresden',  '1991-01-01', 'en', 'short', 'Dresden'),
    ('bezirk_dresden',  '1991-01-01', 'ru', 'full',  'Правительственный округ Дрезден'),
    ('bezirk_dresden',  '1991-01-01', 'ru', 'short', 'Дрезден'),
    ('bezirk_leipzig',  '1991-01-01', 'de', 'full',  'Regierungsbezirk Leipzig'),
    ('bezirk_leipzig',  '1991-01-01', 'de', 'short', 'Leipzig'),
    ('bezirk_leipzig',  '1991-01-01', 'en', 'full',  'Government District of Leipzig'),
    ('bezirk_leipzig',  '1991-01-01', 'en', 'short', 'Leipzig'),
    ('bezirk_leipzig',  '1991-01-01', 'ru', 'full',  'Правительственный округ Лейпциг'),
    ('bezirk_leipzig',  '1991-01-01', 'ru', 'short', 'Лейпциг'),
    ('bezirk_chemnitz', '1991-01-01', 'de', 'full',  'Regierungsbezirk Chemnitz'),
    ('bezirk_chemnitz', '1991-01-01', 'de', 'short', 'Chemnitz'),
    ('bezirk_chemnitz', '1991-01-01', 'en', 'full',  'Government District of Chemnitz'),
    ('bezirk_chemnitz', '1991-01-01', 'en', 'short', 'Chemnitz'),
    ('bezirk_chemnitz', '1991-01-01', 'ru', 'full',  'Правительственный округ Хемниц'),
    ('bezirk_chemnitz', '1991-01-01', 'ru', 'short', 'Хемниц'),
    ('bezirk_dresden',  '2008-08-01', 'de', 'full',  'Direktionsbezirk Dresden'),
    ('bezirk_dresden',  '2008-08-01', 'de', 'short', 'Dresden'),
    ('bezirk_dresden',  '2008-08-01', 'en', 'full',  'Directorate District of Dresden'),
    ('bezirk_dresden',  '2008-08-01', 'en', 'short', 'Dresden'),
    ('bezirk_dresden',  '2008-08-01', 'ru', 'full',  'Дирекционный округ Дрезден'),
    ('bezirk_dresden',  '2008-08-01', 'ru', 'short', 'Дрезден'),
    ('bezirk_leipzig',  '2008-08-01', 'de', 'full',  'Direktionsbezirk Leipzig'),
    ('bezirk_leipzig',  '2008-08-01', 'de', 'short', 'Leipzig'),
    ('bezirk_leipzig',  '2008-08-01', 'en', 'full',  'Directorate District of Leipzig'),
    ('bezirk_leipzig',  '2008-08-01', 'en', 'short', 'Leipzig'),
    ('bezirk_leipzig',  '2008-08-01', 'ru', 'full',  'Дирекционный округ Лейпциг'),
    ('bezirk_leipzig',  '2008-08-01', 'ru', 'short', 'Лейпциг'),
    ('bezirk_chemnitz', '2008-08-01', 'de', 'full',  'Direktionsbezirk Chemnitz'),
    ('bezirk_chemnitz', '2008-08-01', 'de', 'short', 'Chemnitz'),
    ('bezirk_chemnitz', '2008-08-01', 'en', 'full',  'Directorate District of Chemnitz'),
    ('bezirk_chemnitz', '2008-08-01', 'en', 'short', 'Chemnitz'),
    ('bezirk_chemnitz', '2008-08-01', 'ru', 'full',  'Дирекционный округ Хемниц'),
    ('bezirk_chemnitz', '2008-08-01', 'ru', 'short', 'Хемниц')
) AS v(org_code, from_d, lang, kind, name)
  ON o.code = v.org_code AND f.valid_from = v.from_d::date
ON CONFLICT (org_name_form_id, language_code, kind_code, valid_from) DO UPDATE
SET name = EXCLUDED.name;

UPDATE org.org o
SET note = v.note
FROM (VALUES
    ('bezirk_dresden',
     'Округ Дрезден. create_divis из saxony 25.07.1952. С 01.01.1991 Regierungsbezirk, с 01.08.2008 Direktionsbezirk. Закрытие 2012 не сеяли.'),
    ('bezirk_leipzig',
     'Округ Лейпциг. create_divis из saxony 25.07.1952. С 01.01.1991 Regierungsbezirk, с 01.08.2008 Direktionsbezirk. Закрытие 2012 не сеяли.'),
    ('bezirk_chemnitz',
     'Округ Хемниц. create_divis из saxony 25.07.1952. 10.05.1953 Karl-Marx-Stadt, 01.06.1990 снова Chemnitz. С 01.01.1991 Regierungsbezirk, с 01.08.2008 Direktionsbezirk. Закрытие 2012 не сеяли.')
) AS v(code, note)
WHERE o.code = v.code
  AND o.trm_date IS NULL;

COMMIT;

-- VERIFY:
-- SELECT o.code, nf.code, f.valid_from
-- FROM org.org o
-- JOIN org.org_name_form f ON f.org_id = o.id
-- JOIN org.name_form nf ON nf.id = f.name_form_id
-- WHERE o.code IN ('bezirk_dresden','bezirk_leipzig','bezirk_chemnitz')
-- ORDER BY o.code, f.valid_from;
-- -- Dresden/Leipzig: 1952 bezirk, 1991 regierungsbezirk, 2008 direktionsbezirk
-- -- Chemnitz: + 1953 bezirk, + 1990-06-01 bezirk
--
-- SELECT org_code, period_from, period_to_inclusive, name_form_code, full_name
-- FROM org.org_name_matrix_all
-- WHERE org_code IN ('bezirk_dresden','bezirk_leipzig','bezirk_chemnitz')
--   AND language_code = 'de' AND full_name IS NOT NULL
-- ORDER BY org_code, period_from;
--
-- SELECT code, trm_date FROM org.org
-- WHERE code IN ('bezirk_dresden','bezirk_leipzig','bezirk_chemnitz',
--                'bezirk_cottbus','bezirk_potsdam','bezirk_frankfurt_oder');
-- -- после 051: саксонские округа 2012-02-29; бранденбургские trm_date NULL
