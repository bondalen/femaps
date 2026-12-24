-- 043_org_1952_divis_bezirke.sql
-- План 0007 ★4.6.2.9.3: раздел 1952, узкий срез.
-- saxony → bezirk_dresden / bezirk_leipzig / bezirk_chemnitz
-- Котбус в 043 ещё как доля провинции. После 045 он create_merge, повтор 043 его не откатывает.
-- Матери: end_divis 1952-07-24. Дети: create_divis 1952-07-25. ADR 005.
-- Полка детей: bezirk. Convert не пишем: Chemnitz → Karl-Marx-Stadt = имена.
-- Вне пакета: пакеты к Котбусу (044/045), Потсдам/Франкфурт (046),
--   встречные районы в Лейпциг, Шверин/Нойбранденбург, 1990, part_of.
-- Повтор после 046 не возвращает провинции 2.8.1 и не затирает note.
-- Повтор после 048 не затирает note саксонских округов.
-- Повтор после 051 не снимает закрытие 2012: ON CONFLICT не трогает trm.
-- Требует: 024–027, 037, 041, 042. Идемпотентно.
-- Пока жив ct_org_reor_sync: зеркало org_reor_divis после frm=2.3 и trm=2.3.0.

BEGIN;

INSERT INTO org.org (code, note, kind, frm_method, frm_date, trm_method, trm_date)
VALUES
    ('bezirk_dresden',
     'Округ Дрезден ГДР. create_divis из saxony 25.07.1952. 1990 не сеяли.',
     'real', '2.3', DATE '1952-07-25', NULL, NULL),
    ('bezirk_leipzig',
     'Округ Лейпциг ГДР. create_divis из saxony 25.07.1952. 1990 не сеяли.',
     'real', '2.3', DATE '1952-07-25', NULL, NULL),
    ('bezirk_chemnitz',
     'Округ Хемниц ГДР, с 10.05.1953 Карл-Маркс-Штадт. create_divis из saxony 25.07.1952. 1990 не сеяли.',
     'real', '2.3', DATE '1952-07-25', NULL, NULL),
    ('bezirk_cottbus',
     'Округ Котбус ГДР. До 045: create_divis из brandenburg_province 25.07.1952. 1990 не сеяли.',
     'real', '2.3', DATE '1952-07-25', NULL, NULL)
ON CONFLICT (code) DO UPDATE
SET note       = CASE
        WHEN org.frm_method = '2.2' THEN org.note
        WHEN EXISTS (
            SELECT 1
            FROM org.org_name_form f
            WHERE f.org_id = org.id
              AND f.valid_from >= DATE '1990-06-01'
        ) THEN org.note
        ELSE EXCLUDED.note
    END,
    kind       = EXCLUDED.kind,
    frm_method = CASE
        WHEN org.frm_method = '2.2' THEN org.frm_method
        ELSE EXCLUDED.frm_method
    END,
    frm_date   = EXCLUDED.frm_date;

INSERT INTO org.org_party (org_id)
SELECT o.id
FROM org.org o
WHERE o.code IN ('bezirk_dresden','bezirk_leipzig','bezirk_chemnitz','bezirk_cottbus')
ON CONFLICT (org_id) DO NOTHING;

INSERT INTO org.org_real (org_id, create_type, end_type)
SELECT o.id, 'divis', NULL
FROM org.org o
WHERE o.code IN ('bezirk_dresden','bezirk_leipzig','bezirk_chemnitz')
ON CONFLICT (org_id) DO UPDATE
SET create_type = EXCLUDED.create_type;

INSERT INTO org.org_real (org_id, create_type, end_type)
SELECT o.id, 'divis', NULL
FROM org.org o
WHERE o.code = 'bezirk_cottbus'
  AND NOT EXISTS (
      SELECT 1 FROM org.org_real r
      WHERE r.org_id = o.id AND r.create_type = 'merge'
  )
ON CONFLICT (org_id) DO UPDATE
SET create_type = EXCLUDED.create_type
WHERE org.org_real.create_type IS DISTINCT FROM 'merge';

INSERT INTO org.org_create_divis (org_id, create_type, divided_id, event_date)
SELECT c.id, 'divis', m.id, DATE '1952-07-25'
FROM (VALUES
    ('bezirk_dresden',  'saxony'),
    ('bezirk_leipzig',  'saxony'),
    ('bezirk_chemnitz', 'saxony')
) AS v(child_code, mother_code)
JOIN org.org c ON c.code = v.child_code
JOIN org.org m ON m.code = v.mother_code
ON CONFLICT (org_id) DO UPDATE
SET divided_id = EXCLUDED.divided_id,
    event_date = EXCLUDED.event_date;

INSERT INTO org.org_create_divis (org_id, create_type, divided_id, event_date)
SELECT c.id, 'divis', m.id, DATE '1952-07-25'
FROM org.org c
JOIN org.org m ON m.code = 'brandenburg_province'
JOIN org.org_real r ON r.org_id = c.id AND r.create_type = 'divis'
WHERE c.code = 'bezirk_cottbus'
ON CONFLICT (org_id) DO UPDATE
SET divided_id = EXCLUDED.divided_id,
    event_date = EXCLUDED.event_date;

INSERT INTO org.org_name_form (org_id, name_form_id, valid_from, note)
SELECT o.id, nf.id, v.valid_from::date, v.note
FROM (VALUES
    ('bezirk_dresden',  'bezirk', '1952-07-25', 'Bezirk Dresden'),
    ('bezirk_leipzig',  'bezirk', '1952-07-25', 'Bezirk Leipzig'),
    ('bezirk_chemnitz', 'bezirk', '1952-07-25', 'Bezirk Chemnitz'),
    ('bezirk_chemnitz', 'bezirk', '1953-05-10', 'Bezirk Karl-Marx-Stadt, тот же аппарат'),
    ('bezirk_cottbus',  'bezirk', '1952-07-25', 'Bezirk Cottbus')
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
    ('bezirk_dresden',  '1952-07-25', 'de', 'full',  'Bezirk Dresden'),
    ('bezirk_dresden',  '1952-07-25', 'de', 'short', 'Dresden'),
    ('bezirk_dresden',  '1952-07-25', 'en', 'full',  'District of Dresden'),
    ('bezirk_dresden',  '1952-07-25', 'en', 'short', 'Dresden'),
    ('bezirk_dresden',  '1952-07-25', 'ru', 'full',  'Округ Дрезден'),
    ('bezirk_dresden',  '1952-07-25', 'ru', 'short', 'Дрезден'),
    ('bezirk_leipzig',  '1952-07-25', 'de', 'full',  'Bezirk Leipzig'),
    ('bezirk_leipzig',  '1952-07-25', 'de', 'short', 'Leipzig'),
    ('bezirk_leipzig',  '1952-07-25', 'en', 'full',  'District of Leipzig'),
    ('bezirk_leipzig',  '1952-07-25', 'en', 'short', 'Leipzig'),
    ('bezirk_leipzig',  '1952-07-25', 'ru', 'full',  'Округ Лейпциг'),
    ('bezirk_leipzig',  '1952-07-25', 'ru', 'short', 'Лейпциг'),
    ('bezirk_chemnitz', '1952-07-25', 'de', 'full',  'Bezirk Chemnitz'),
    ('bezirk_chemnitz', '1952-07-25', 'de', 'short', 'Chemnitz'),
    ('bezirk_chemnitz', '1952-07-25', 'en', 'full',  'District of Chemnitz'),
    ('bezirk_chemnitz', '1952-07-25', 'en', 'short', 'Chemnitz'),
    ('bezirk_chemnitz', '1952-07-25', 'ru', 'full',  'Округ Хемниц'),
    ('bezirk_chemnitz', '1952-07-25', 'ru', 'short', 'Хемниц'),
    ('bezirk_chemnitz', '1953-05-10', 'de', 'full',  'Bezirk Karl-Marx-Stadt'),
    ('bezirk_chemnitz', '1953-05-10', 'de', 'short', 'Karl-Marx-Stadt'),
    ('bezirk_chemnitz', '1953-05-10', 'en', 'full',  'District of Karl-Marx-Stadt'),
    ('bezirk_chemnitz', '1953-05-10', 'en', 'short', 'Karl-Marx-Stadt'),
    ('bezirk_chemnitz', '1953-05-10', 'ru', 'full',  'Округ Карл-Маркс-Штадт'),
    ('bezirk_chemnitz', '1953-05-10', 'ru', 'short', 'Карл-Маркс-Штадт'),
    ('bezirk_cottbus',  '1952-07-25', 'de', 'full',  'Bezirk Cottbus'),
    ('bezirk_cottbus',  '1952-07-25', 'de', 'short', 'Cottbus'),
    ('bezirk_cottbus',  '1952-07-25', 'en', 'full',  'District of Cottbus'),
    ('bezirk_cottbus',  '1952-07-25', 'en', 'short', 'Cottbus'),
    ('bezirk_cottbus',  '1952-07-25', 'ru', 'full',  'Округ Котбус'),
    ('bezirk_cottbus',  '1952-07-25', 'ru', 'short', 'Котбус')
) AS v(org_code, from_d, lang, kind, name)
  ON o.code = v.org_code AND f.valid_from = v.from_d::date
ON CONFLICT (org_name_form_id, language_code, kind_code, valid_from) DO UPDATE
SET name = EXCLUDED.name;

-- матери: simple → divis, дата та же 1952-07-24
DELETE FROM org.org_end_simple e
USING org.org o
WHERE e.org_id = o.id
  AND o.code IN ('saxony', 'brandenburg_province');

UPDATE org.org_real r
SET end_type = 'divis'
FROM org.org o
WHERE r.org_id = o.id
  AND o.code IN ('saxony', 'brandenburg_province');

INSERT INTO org.org_end_divis (org_id, end_type, event_date)
SELECT o.id, 'divis', DATE '1952-07-24'
FROM org.org o
WHERE o.code IN ('saxony', 'brandenburg_province')
ON CONFLICT (org_id) DO UPDATE
SET event_date = EXCLUDED.event_date;

INSERT INTO org.org_reor_divis (divisible_id, divisible_trm, divided_id, divided_frm)
SELECT m.id, '2.3.0', c.id, '2.3'
FROM (VALUES
    ('bezirk_dresden',  'saxony'),
    ('bezirk_leipzig',  'saxony'),
    ('bezirk_chemnitz', 'saxony')
) AS v(child_code, mother_code)
JOIN org.org c ON c.code = v.child_code
JOIN org.org m ON m.code = v.mother_code
WHERE NOT EXISTS (
    SELECT 1 FROM org.org_reor_divis r
    WHERE r.divisible_id = m.id AND r.divided_id = c.id
);

INSERT INTO org.org_reor_divis (divisible_id, divisible_trm, divided_id, divided_frm)
SELECT m.id, '2.3.0', c.id, '2.3'
FROM org.org c
JOIN org.org m ON m.code = 'brandenburg_province'
JOIN org.org_real r ON r.org_id = c.id AND r.create_type = 'divis'
WHERE c.code = 'bezirk_cottbus'
  AND m.trm_method = '2.3.0'
  AND NOT EXISTS (
      SELECT 1 FROM org.org_reor_divis d
      WHERE d.divisible_id = m.id AND d.divided_id = c.id
  );

UPDATE org.org o
SET trm_method = '2.8.1'
WHERE o.code = 'brandenburg_province'
  AND EXISTS (
      SELECT 1 FROM org.org_real r
      JOIN org.org c ON c.id = r.org_id
      WHERE c.code = 'bezirk_cottbus' AND r.create_type = 'merge'
  )
  AND NOT EXISTS (
      SELECT 1 FROM org.org_create_divis d
      JOIN org.org m ON m.id = d.divided_id
      WHERE m.code = 'brandenburg_province'
  );

UPDATE org.org o
SET trm_method = '2.3.0'
WHERE o.code = 'brandenburg_province'
  AND EXISTS (
      SELECT 1 FROM org.org_create_divis d
      JOIN org.org m ON m.id = d.divided_id
      WHERE m.code = 'brandenburg_province'
  );

UPDATE org.org o
SET note = 'Мейсенская марка → курфюршество / герцогство / королевство / Freistaat / земля Саксония. '
    || 'Одно лицо: frm=2.4 Separ из saxon_east 20.05.0965 (аппарат Мейсена, мать жива). '
    || '1423/1485/1547/1806/1918/1934 — смена вывески и имён, не convert. '
    || '1815 спин-офф земель в Пруссию — ядро в Дрездене живо, пакет separ_acqu вне этого seed. '
    || 'Закон ГДР 23.07.1952, дата закрытия 24.07.1952 (последний день земли, ADR 005). '
    || 'Конец divis 2.3.0: округа Дрезден / Лейпциг / Хемниц с 25.07.1952. '
    || 'Пакет Хойерсверда/Вайсвассер к Котбусу — отдельно. '
    || 'Источник: docs/examples/Sachsen_26-1223.md'
WHERE o.code = 'saxony';

UPDATE org.org o
SET note = 'Провинция / Марка / земля Бранденбург. Одно лицо: create_simple 30.04.1815 '
    || '(указ о провинциальных учреждениях, сборка крайсов внутри Пруссии). '
    || '1945–1947 Марка / земля, СЗО / ГДР — имена, не новый id. '
    || 'Текущий brandenburg — линия Пруссии до 1947, не это лицо. '
    || 'Раздел 1952: последний день 24.07 (ADR 005), конец divis 2.3.0. '
    || 'Котбус с 25.07.1952. Потсдам / Франкфурт и северные доли вне узкого среза. '
    || 'Источник: docs/examples/Sachsen_26-1223.md, поправка 23.12 без разрыва 1945.'
WHERE o.code = 'brandenburg_province'
  AND NOT EXISTS (
      SELECT 1 FROM org.org c WHERE c.code = 'bezirk_potsdam'
  );

COMMIT;

-- VERIFY:
-- SELECT o.code, r.create_type, r.end_type,
--        o.frm_method, to_char(o.frm_date,'YYYY-MM-DD') frm,
--        o.trm_method, to_char(o.trm_date,'YYYY-MM-DD') trm
-- FROM org.org o
-- JOIN org.org_real r ON r.org_id = o.id
-- WHERE o.code IN (
--     'saxony','brandenburg_province',
--     'bezirk_dresden','bezirk_leipzig','bezirk_chemnitz','bezirk_cottbus'
-- )
-- ORDER BY o.code;
--
-- SELECT m.code AS mother, c.code AS child, to_char(d.event_date,'YYYY-MM-DD')
-- FROM org.org_create_divis d
-- JOIN org.org c ON c.id = d.org_id
-- JOIN org.org m ON m.id = d.divided_id
-- WHERE m.code IN ('saxony','brandenburg_province')
-- ORDER BY m.code, c.code;
--
-- SELECT to_char(period_from,'YYYY-MM-DD') pf,
--        to_char(period_to_inclusive,'YYYY-MM-DD') pti,
--        language_code, name_form_code, full_name
-- FROM org.org_name_matrix('bezirk_chemnitz')
-- ORDER BY period_from, language_code;
