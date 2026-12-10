-- 023_org_sweden_names.sql
-- Seed: sweden — только org + имена (без org_rel / Reor).
-- Канон: docs/examples/Sweden.md — сквозной политоним «Королевство Швеция»;
--   титул главы (rex Sweorum… / … until 1973-09-15) НЕ в org_name.full (note).
-- Требует: 013 (org.*), 018 (org_name*). Идемпотентно.
--
-- frm = 1164-08-05 (булла / первое rex Sweorum et Gothorum в папских актах).
-- name_form = kingdom на всём сроке; full/short × sv/en/de/ru с frm.

BEGIN;

-- ---------------------------------------------------------------------------
-- language sv (+ ярлык полки kingdom)
-- ---------------------------------------------------------------------------
INSERT INTO org.language (code, name_en, name_native) VALUES
    ('sv', 'Swedish', 'Svenska')
ON CONFLICT (code) DO UPDATE
SET name_en     = EXCLUDED.name_en,
    name_native = EXCLUDED.name_native;

INSERT INTO org.name_form_label (name_form_id, language_code, label)
SELECT nf.id, 'sv', 'kungarike'
FROM org.name_form nf
WHERE nf.code = 'kingdom'
ON CONFLICT (name_form_id, language_code) DO UPDATE
SET label = EXCLUDED.label;

-- ---------------------------------------------------------------------------
-- org.sweden
-- ---------------------------------------------------------------------------
INSERT INTO org.org (code, note, frm_method, frm_date, trm_method, trm_date)
VALUES (
    'sweden',
    'Королевство Швеция — непрерывное юрлицо (docs/examples/Sweden.md). '
        || 'frm=1.0 05.08.1164 (булла Александра III / Уппсальское архиепископство; '
        || 'в папских актах rex Sweorum et Gothorum). Якорь канцелярии ~1250 — в note, не второй id. '
        || 'Политоним сквозной: Konungariket Sverige (в местном праве ~1350 Landslag; '
        || 'лат. Regnum Sueciae ранее). Титул главы «свеи/гёты/венды» до 15.09.1973 '
        || '— не rename юрлица (не в org_name.full). Унии / ЕС / Финляндия Separ — вне этого seed.',
    '1.0',
    DATE '1164-08-05',
    NULL,
    NULL
)
ON CONFLICT (code) DO UPDATE
SET note       = EXCLUDED.note,
    frm_method = EXCLUDED.frm_method,
    frm_date   = EXCLUDED.frm_date,
    trm_method = EXCLUDED.trm_method,
    trm_date   = EXCLUDED.trm_date;

-- ---------------------------------------------------------------------------
-- formula: kingdom @ frm
-- ---------------------------------------------------------------------------
INSERT INTO org.org_name_form (org_id, name_form_id, valid_from, note)
SELECT o.id, nf.id, DATE '1164-08-05',
       'Сквозная полка kingdom; политоним Konungariket Sverige (карта/БД). '
           || 'Ранний контекст rex Sweorum et Gothorum / ~1350 Swerikis rike — в note org.'
FROM org.org o
CROSS JOIN org.name_form nf
WHERE o.code = 'sweden' AND nf.code = 'kingdom'
ON CONFLICT (org_id, valid_from) DO UPDATE
SET name_form_id = EXCLUDED.name_form_id,
    note         = EXCLUDED.note;

-- ---------------------------------------------------------------------------
-- names: сквозные full + short
-- ---------------------------------------------------------------------------
INSERT INTO org.org_name (org_name_form_id, language_code, kind_code, valid_from, name)
SELECT f.id, v.lang, v.kind, DATE '1164-08-05', v.name
FROM org.org_name_form f
JOIN org.org o ON o.id = f.org_id AND o.code = 'sweden'
CROSS JOIN (VALUES
    ('sv', 'full',  'Konungariket Sverige'),
    ('sv', 'short', 'Sverige'),
    ('en', 'full',  'Kingdom of Sweden'),
    ('en', 'short', 'Sweden'),
    ('de', 'full',  'Königreich Schweden'),
    ('de', 'short', 'Schweden'),
    ('ru', 'full',  'Королевство Швеция'),
    ('ru', 'short', 'Швеция')
) AS v(lang, kind, name)
WHERE f.valid_from = DATE '1164-08-05'
ON CONFLICT (org_name_form_id, language_code, kind_code, valid_from) DO UPDATE
SET name = EXCLUDED.name;

COMMIT;

-- VERIFY:
-- SELECT code, frm_method, to_char(frm_date,'YYYY-MM-DD') frm, trm_method
-- FROM org.org WHERE code = 'sweden';
--
-- SELECT to_char(period_from,'YYYY-MM-DD') pf,
--        to_char(period_to_inclusive,'YYYY-MM-DD') pti,
--        language_code, name_form_code, name_form_label,
--        full_name, short_name, display_line
-- FROM org.org_name_matrix('sweden')
-- ORDER BY period_from, language_code;
-- Ожидание: 4 языка × 1 период; name_form_label sv=kungarike, de=Königreich, …
