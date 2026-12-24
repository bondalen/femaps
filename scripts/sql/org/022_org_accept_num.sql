-- 022_org_accept_num.sql
-- ★1.8.7: приёмка матрицы + прецедент «номер снят, имя то же».
-- Требует: 013, 018, 020, 021.
--
-- Fixture accept_num_demo:
--   одна формула state, имена de/en/ru без смены,
--   org_num=5 с 1900-01-01, valid_to=1910-01-01 → после 1910 номера нет.
-- Календарь A. Идемпотентно.

BEGIN;

INSERT INTO org.org (code, note, frm_method, frm_date, trm_method, trm_date)
VALUES (
    'accept_num_demo',
    'Fixture ★1.8.7: отмена номера без смены имени/формулы. '
        || 'Не историческое лицо. num=5 [1900-01-01, 1910-01-01); имена живут до trm 1919-12-31.',
    '1.0',
    DATE '1900-01-01',
    '0.0.0',
    DATE '1919-12-31'
)
ON CONFLICT (code) DO UPDATE
SET note       = EXCLUDED.note,
    frm_method = EXCLUDED.frm_method,
    frm_date   = EXCLUDED.frm_date,
    trm_method = EXCLUDED.trm_method,
    trm_date   = EXCLUDED.trm_date;

INSERT INTO org.org_name_form (org_id, name_form_id, valid_from, note)
SELECT o.id, nf.id, DATE '1900-01-01', 'fixture form; no convert'
FROM org.org o
CROSS JOIN org.name_form nf
WHERE o.code = 'accept_num_demo' AND nf.code = 'state'
ON CONFLICT (org_id, valid_from) DO UPDATE
SET name_form_id = EXCLUDED.name_form_id,
    note         = EXCLUDED.note;

INSERT INTO org.org_name (org_name_form_id, language_code, kind_code, valid_from, name)
SELECT f.id, v.lang, v.kind, DATE '1900-01-01', v.name
FROM org.org_name_form f
JOIN org.org o ON o.id = f.org_id AND o.code = 'accept_num_demo'
CROSS JOIN (VALUES
    ('de', 'full',  'Demoarmee'),
    ('de', 'short', 'Demo'),
    ('en', 'full',  'Demo Army'),
    ('en', 'short', 'Demo'),
    ('ru', 'full',  'Демонстрационная армия'),
    ('ru', 'short', 'Демо')
) AS v(lang, kind, name)
WHERE f.valid_from = DATE '1900-01-01'
ON CONFLICT (org_name_form_id, language_code, kind_code, valid_from) DO UPDATE
SET name = EXCLUDED.name;

-- номер 5, снят 1910 без смены имени
INSERT INTO org.org_num (org_name_form_id, valid_from, valid_to, value)
SELECT f.id, DATE '1900-01-01', DATE '1910-01-01', 5
FROM org.org_name_form f
JOIN org.org o ON o.id = f.org_id AND o.code = 'accept_num_demo'
WHERE f.valid_from = DATE '1900-01-01'
ON CONFLICT (org_name_form_id, valid_from) DO UPDATE
SET valid_to = EXCLUDED.valid_to,
    value    = EXCLUDED.value;

COMMIT;

-- VERIFY brandenburg (ожидание: 15 строк; см. план 1.8.5):
-- SELECT count(*) FROM org.org_name_matrix('brandenburg');  -- 15
--
-- VERIFY num revoke:
-- SELECT to_char(period_from,'YYYY-MM-DD') pf,
--        to_char(period_to,'YYYY-MM-DD') pt,
--        language_code, num_value, full_name, display_line
-- FROM org.org_name_matrix('accept_num_demo')
-- WHERE language_code = 'de'
-- ORDER BY period_from;
-- Ожидание:
--   1900-01-01 .. 1910-01-01 | 5 | Demoarmee | 5. Demoarmee
--   1910-01-01 .. 1920-01-01 |   | Demoarmee | Demoarmee
--   (period_to exclusive; последний день жизни / period_to_inclusive = 1919-12-31)
