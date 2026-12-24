-- 046_org_1952_brandenburg_bezirke.sql
-- План 0007 ★4.6.2.13: округа провинции Бранденбург, кроме Котбуса.
-- bezirk_potsdam и bezirk_frankfurt_oder: create_divis ← brandenburg_province 1952-07-25.
-- Котбус остаётся create_merge (045). Провинция — смешанная мать: живые доли + пакет,
-- поэтому trm_method = 2.3.0 (зеркало org_reor_divis держит 2.3.0).
-- Северные крайсы в Шверин / Нойбранденбург и мекленбургская доля Франкфурта не сеяли:
-- нет лиц Мекленбурга. 1990 и part_of вне пакета. ADR 005.
-- Требует: 024–027, 041–043, 045. Идемпотентно.
-- Пока жив ct_org_reor_sync: зеркало org_reor_divis после frm=2.3 и trm=2.3.0.

BEGIN;

INSERT INTO org.org (code, note, kind, frm_method, frm_date, trm_method, trm_date)
VALUES
    ('bezirk_potsdam',
     'Округ Потсдам ГДР. create_divis из brandenburg_province 25.07.1952. 1990 не сеяли.',
     'real', '2.3', DATE '1952-07-25', NULL, NULL),
    ('bezirk_frankfurt_oder',
     'Округ Франкфурт-на-Одере ГДР. create_divis из brandenburg_province 25.07.1952. '
         || 'Два мекленбургских крайса не сеяли: нет лица Мекленбурга. 1990 не сеяли.',
     'real', '2.3', DATE '1952-07-25', NULL, NULL)
ON CONFLICT (code) DO UPDATE
SET note       = EXCLUDED.note,
    kind       = EXCLUDED.kind,
    frm_method = EXCLUDED.frm_method,
    frm_date   = EXCLUDED.frm_date;

INSERT INTO org.org_party (org_id)
SELECT o.id
FROM org.org o
WHERE o.code IN ('bezirk_potsdam', 'bezirk_frankfurt_oder')
ON CONFLICT (org_id) DO NOTHING;

INSERT INTO org.org_real (org_id, create_type, end_type)
SELECT o.id, 'divis', NULL
FROM org.org o
WHERE o.code IN ('bezirk_potsdam', 'bezirk_frankfurt_oder')
ON CONFLICT (org_id) DO UPDATE
SET create_type = EXCLUDED.create_type;

INSERT INTO org.org_create_divis (org_id, create_type, divided_id, event_date)
SELECT c.id, 'divis', m.id, DATE '1952-07-25'
FROM (VALUES
    ('bezirk_potsdam', 'brandenburg_province'),
    ('bezirk_frankfurt_oder', 'brandenburg_province')
) AS v(child_code, mother_code)
JOIN org.org c ON c.code = v.child_code
JOIN org.org m ON m.code = v.mother_code
ON CONFLICT (org_id) DO UPDATE
SET divided_id = EXCLUDED.divided_id,
    event_date = EXCLUDED.event_date;

INSERT INTO org.org_name_form (org_id, name_form_id, valid_from, note)
SELECT o.id, nf.id, DATE '1952-07-25', v.note
FROM (VALUES
    ('bezirk_potsdam', 'Bezirk Potsdam'),
    ('bezirk_frankfurt_oder', 'Bezirk Frankfurt (Oder)')
) AS v(org_code, note)
JOIN org.org o ON o.code = v.org_code
JOIN org.name_form nf ON nf.code = 'bezirk'
ON CONFLICT (org_id, valid_from) DO UPDATE
SET name_form_id = EXCLUDED.name_form_id,
    note         = EXCLUDED.note;

INSERT INTO org.org_name (org_name_form_id, language_code, kind_code, valid_from, name)
SELECT f.id, v.lang, v.kind, f.valid_from, v.name
FROM org.org_name_form f
JOIN org.org o ON o.id = f.org_id
JOIN (VALUES
    ('bezirk_potsdam', 'de', 'full',  'Bezirk Potsdam'),
    ('bezirk_potsdam', 'de', 'short', 'Potsdam'),
    ('bezirk_potsdam', 'en', 'full',  'District of Potsdam'),
    ('bezirk_potsdam', 'en', 'short', 'Potsdam'),
    ('bezirk_potsdam', 'ru', 'full',  'Округ Потсдам'),
    ('bezirk_potsdam', 'ru', 'short', 'Потсдам'),
    ('bezirk_frankfurt_oder', 'de', 'full',  'Bezirk Frankfurt (Oder)'),
    ('bezirk_frankfurt_oder', 'de', 'short', 'Frankfurt (Oder)'),
    ('bezirk_frankfurt_oder', 'en', 'full',  'District of Frankfurt (Oder)'),
    ('bezirk_frankfurt_oder', 'en', 'short', 'Frankfurt (Oder)'),
    ('bezirk_frankfurt_oder', 'ru', 'full',  'Округ Франкфурт-на-Одере'),
    ('bezirk_frankfurt_oder', 'ru', 'short', 'Франкфурт-на-Одере')
) AS v(org_code, lang, kind, name)
  ON o.code = v.org_code AND f.valid_from = DATE '1952-07-25'
ON CONFLICT (org_name_form_id, language_code, kind_code, valid_from) DO UPDATE
SET name = EXCLUDED.name;

-- FK зеркала не DEFERRABLE: сначала снять ребро пакета, затем сменить trm матери.
DELETE FROM org.org_reor_divis_merg r
USING org.org m
WHERE r.divisible_id = m.id
  AND m.code = 'brandenburg_province';

UPDATE org.org o
SET trm_method = '2.3.0'
WHERE o.code = 'brandenburg_province';

INSERT INTO org.org_reor_divis (divisible_id, divisible_trm, divided_id, divided_frm)
SELECT m.id, '2.3.0', c.id, '2.3'
FROM (VALUES
    ('bezirk_potsdam', 'brandenburg_province'),
    ('bezirk_frankfurt_oder', 'brandenburg_province')
) AS v(child_code, mother_code)
JOIN org.org c ON c.code = v.child_code
JOIN org.org m ON m.code = v.mother_code
WHERE NOT EXISTS (
    SELECT 1 FROM org.org_reor_divis r
    WHERE r.divisible_id = m.id AND r.divided_id = c.id
);

INSERT INTO org.org_reor_divis_merg (
    divisible_id, divisible_trm, divided_merg_id, divided_merg_frm, divided_merg_trm, merged_id, merged_frm
)
SELECT m.id, m.trm_method, p.id, '2.8', '2.8.2', c.id, '2.2'
FROM org.org p
JOIN org.org m ON m.code = 'brandenburg_province'
JOIN org.org c ON c.code = 'bezirk_cottbus'
WHERE p.code = 'brandenburg_cottbus_1952'
ON CONFLICT (divisible_id, divided_merg_id) DO UPDATE
SET divisible_trm    = EXCLUDED.divisible_trm,
    divided_merg_frm = EXCLUDED.divided_merg_frm,
    divided_merg_trm = EXCLUDED.divided_merg_trm,
    merged_id        = EXCLUDED.merged_id,
    merged_frm       = EXCLUDED.merged_frm;

UPDATE org.org o
SET note = 'Провинция / Марка / земля Бранденбург. Одно лицо: create_simple 30.04.1815 '
    || '(указ о провинциальных учреждениях, сборка крайсов внутри Пруссии). '
    || '1945–1947 Марка / земля, СЗО / ГДР — имена, не новый id. '
    || 'Текущий brandenburg — линия Пруссии до 1947, не это лицо. '
    || 'Раздел 1952: последний день 24.07 (ADR 005), конец divis 2.3.0. '
    || 'Округа Потсдам и Франкфурт-на-Одере с 25.07.1952. '
    || 'Доля в Котбус — пакет divis_merg, Котбус с 25.07.1952 как merge. '
    || 'Северные крайсы в Шверин / Нойбранденбург вне среза: нет лиц Мекленбурга. '
    || 'Источник: docs/examples/Sachsen_26-1223.md, поправка 23.12 без разрыва 1945.'
WHERE o.code = 'brandenburg_province';

COMMIT;

-- VERIFY:
-- SELECT o.code, r.create_type, r.end_type,
--        o.frm_method, to_char(o.frm_date,'YYYY-MM-DD') frm,
--        o.trm_method, to_char(o.trm_date,'YYYY-MM-DD') trm
-- FROM org.org o
-- JOIN org.org_real r ON r.org_id = o.id
-- WHERE o.code IN (
--     'brandenburg_province','bezirk_potsdam','bezirk_frankfurt_oder','bezirk_cottbus'
-- )
-- ORDER BY o.code;
--
-- SELECT m.code AS mother, c.code AS child, to_char(d.event_date,'YYYY-MM-DD')
-- FROM org.org_create_divis d
-- JOIN org.org c ON c.id = d.org_id
-- JOIN org.org m ON m.id = d.divided_id
-- WHERE m.code = 'brandenburg_province'
-- ORDER BY c.code;
