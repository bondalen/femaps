-- 042_org_brandenburg_province_seed.sql
-- План 0007 ★4.6.2.9.2: Бранденбург-Провинция, одно лицо 1815-04-30 … 1952-07-24.
-- Не путать с org.brandenburg (Северная марка → Пруссия, 965–1947).
-- Создание с нуля внутри Пруссии: create_simple. Крайсы — состав, не separ.
-- 1945–1947 смена вывески и хозяина: имена, тот же id. Convert не пишем.
-- Конец: simple 0.0.0. Округа 1952 не заводим → не divis (это 9.3).
-- Вне пакета: part_of, separ_acqu 1815, Берлин 1881/1920, Котбус.
-- Требует: 017, 024–027, 030–031, 037, 038, 040, 041. Идемпотентно.

BEGIN;

INSERT INTO org.org (code, note, kind, frm_method, frm_date, trm_method, trm_date)
VALUES (
    'brandenburg_province',
    'Провинция / Марка / земля Бранденбург. Одно лицо: create_simple 30.04.1815 '
        || '(указ о провинциальных учреждениях, сборка крайсов внутри Пруссии). '
        || '1945–1947 Марка / земля, СЗО / ГДР — имена, не новый id. '
        || 'Текущий brandenburg — линия Пруссии до 1947, не это лицо. '
        || 'Раздел 1952: последний день 24.07 (ADR 005). До 043 конец simple, после 043 — divis. '
        || 'Источник: docs/examples/Sachsen_26-1223.md, поправка 23.12 без разрыва 1945.',
    'real',
    '1.0',
    DATE '1815-04-30',
    NULL,
    NULL
)
ON CONFLICT (code) DO UPDATE
SET note       = EXCLUDED.note,
    kind       = EXCLUDED.kind,
    frm_method = EXCLUDED.frm_method,
    frm_date   = EXCLUDED.frm_date;

INSERT INTO org.org_party (org_id)
SELECT o.id
FROM org.org o
WHERE o.code = 'brandenburg_province'
ON CONFLICT (org_id) DO NOTHING;

INSERT INTO org.org_real (org_id, create_type, end_type)
SELECT o.id, 'simple', NULL
FROM org.org o
WHERE o.code = 'brandenburg_province'
ON CONFLICT (org_id) DO UPDATE
SET create_type = EXCLUDED.create_type;

INSERT INTO org.org_create_simple (org_id, create_type, event_date)
SELECT o.id, 'simple', DATE '1815-04-30'
FROM org.org o
WHERE o.code = 'brandenburg_province'
ON CONFLICT (org_id) DO UPDATE
SET event_date = EXCLUDED.event_date;

INSERT INTO org.org_name_form (org_id, name_form_id, valid_from, note)
SELECT o.id, nf.id, v.valid_from::date, v.note
FROM (VALUES
    ('province', '1815-04-30', 'Provinz Brandenburg, указ 30.04.1815'),
    ('province', '1945-07-09', 'Provinz Mark Brandenburg, приказ СВАГ № 5, тот же аппарат'),
    ('state',    '1947-07-21', 'Land Brandenburg, приказ СВАГ № 180, тот же аппарат')
) AS v(form_code, valid_from, note)
JOIN org.org o ON o.code = 'brandenburg_province'
JOIN org.name_form nf ON nf.code = v.form_code
ON CONFLICT (org_id, valid_from) DO UPDATE
SET name_form_id = EXCLUDED.name_form_id,
    note         = EXCLUDED.note;

INSERT INTO org.org_name (org_name_form_id, language_code, kind_code, valid_from, name)
SELECT f.id, v.lang, v.kind, f.valid_from, v.name
FROM org.org_name_form f
JOIN org.org o ON o.id = f.org_id AND o.code = 'brandenburg_province'
JOIN (VALUES
    ('1815-04-30', 'de', 'full',  'Provinz Brandenburg'),
    ('1815-04-30', 'de', 'short', 'Brandenburg'),
    ('1815-04-30', 'en', 'full',  'Province of Brandenburg'),
    ('1815-04-30', 'en', 'short', 'Brandenburg'),
    ('1815-04-30', 'ru', 'full',  'Провинция Бранденбург'),
    ('1815-04-30', 'ru', 'short', 'Бранденбург'),
    ('1945-07-09', 'de', 'full',  'Provinz Mark Brandenburg'),
    ('1945-07-09', 'de', 'short', 'Mark Brandenburg'),
    ('1945-07-09', 'en', 'full',  'Province of the March of Brandenburg'),
    ('1945-07-09', 'en', 'short', 'Brandenburg'),
    ('1945-07-09', 'ru', 'full',  'Провинция Марка Бранденбург'),
    ('1945-07-09', 'ru', 'short', 'Бранденбург'),
    ('1947-07-21', 'de', 'full',  'Land Brandenburg'),
    ('1947-07-21', 'de', 'short', 'Brandenburg'),
    ('1947-07-21', 'en', 'full',  'State of Brandenburg'),
    ('1947-07-21', 'en', 'short', 'Brandenburg'),
    ('1947-07-21', 'ru', 'full',  'Земля Бранденбург'),
    ('1947-07-21', 'ru', 'short', 'Бранденбург')
) AS v(from_d, lang, kind, name)
  ON f.valid_from = v.from_d::date
ON CONFLICT (org_name_form_id, language_code, kind_code, valid_from) DO UPDATE
SET name = EXCLUDED.name;

UPDATE org.org_real r
SET end_type = 'simple'
FROM org.org o
WHERE r.org_id = o.id
  AND o.code = 'brandenburg_province'
  AND (r.end_type IS NULL OR r.end_type = 'simple')
  AND NOT EXISTS (
      SELECT 1 FROM org.org_end_divis e WHERE e.org_id = o.id
  );

INSERT INTO org.org_end_simple (org_id, end_type, event_date)
SELECT o.id, 'simple', DATE '1952-07-24'
FROM org.org o
WHERE o.code = 'brandenburg_province'
  AND NOT EXISTS (
      SELECT 1 FROM org.org_end_divis e WHERE e.org_id = o.id
  )
ON CONFLICT (org_id) DO UPDATE
SET event_date = EXCLUDED.event_date;

COMMIT;

-- VERIFY:
-- SELECT o.code, r.create_type, r.end_type,
--        o.frm_method, to_char(o.frm_date,'YYYY-MM-DD') frm,
--        o.trm_method, to_char(o.trm_date,'YYYY-MM-DD') trm
-- FROM org.org o
-- JOIN org.org_real r ON r.org_id = o.id
-- WHERE o.code IN ('brandenburg_province','brandenburg','saxony')
-- ORDER BY o.code;
--
-- SELECT to_char(period_from,'YYYY-MM-DD') pf,
--        to_char(period_to_inclusive,'YYYY-MM-DD') pti,
--        language_code, name_form_code, full_name, short_name
-- FROM org.org_name_matrix('brandenburg_province')
-- ORDER BY period_from, language_code;
-- Ожидание: 3 периода × 3 языка. Последний inclusive = 1952-07-24.
--
-- SELECT org_code, name_text
-- FROM org.org_real_name_search
-- WHERE org_code = 'brandenburg_province';
