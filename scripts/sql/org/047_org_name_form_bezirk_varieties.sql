-- 047_org_name_form_bezirk_varieties.sql
-- План 0007: Regierungsbezirk и Direktionsbezirk — разновидности округа.
-- Полки bezirk → regierungsbezirk / direktionsbezirk.
-- Лица, периоды имён 1990–2012 и закрытие округов не сеяли.
-- Канон: docs/org/26-1127_name_form_title_tree.md
-- Требует: 010–012, 019, 041. Идемпотентно.

BEGIN;

UPDATE org.name_form
SET note = 'Округ среднего звена (Bezirk); не земля и не state. Разновидности: Regierungsbezirk, Direktionsbezirk'
WHERE code = 'bezirk';

INSERT INTO org.name_form (code, assignable, note) VALUES
    ('regierungsbezirk', TRUE, 'Правительственный округ / Regierungsbezirk; разновидность bezirk'),
    ('direktionsbezirk', TRUE, 'Дирекционный округ / Direktionsbezirk; разновидность bezirk')
ON CONFLICT (code) DO UPDATE
SET assignable = EXCLUDED.assignable,
    note       = EXCLUDED.note;

INSERT INTO org.name_form_label (name_form_id, language_code, label)
SELECT nf.id, v.lang, v.label
FROM org.name_form nf
JOIN (VALUES
    ('regierungsbezirk', 'de', 'Regierungsbezirk'),
    ('regierungsbezirk', 'en', 'government district'),
    ('regierungsbezirk', 'ru', 'правительственный округ'),
    ('direktionsbezirk', 'de', 'Direktionsbezirk'),
    ('direktionsbezirk', 'en', 'directorate district'),
    ('direktionsbezirk', 'ru', 'дирекционный округ')
) AS v(code, lang, label) ON nf.code = v.code
ON CONFLICT (name_form_id, language_code) DO UPDATE
SET label = EXCLUDED.label;

INSERT INTO org.name_form_edge (parent_id, child_id, sort_order)
SELECT p.id, c.id, v.sort_order
FROM (VALUES
    ('bezirk', 'regierungsbezirk', 10),
    ('bezirk', 'direktionsbezirk', 20)
) AS v(parent_code, child_code, sort_order)
JOIN org.name_form p ON p.code = v.parent_code
JOIN org.name_form c ON c.code = v.child_code
ON CONFLICT (parent_id, child_id) DO UPDATE
SET sort_order = EXCLUDED.sort_order;

INSERT INTO org.name_form_edge_label (edge_id, language_code)
SELECT e.id, v.lang
FROM (VALUES
    ('bezirk', 'regierungsbezirk', 'de'),
    ('bezirk', 'regierungsbezirk', 'en'),
    ('bezirk', 'regierungsbezirk', 'ru'),
    ('bezirk', 'direktionsbezirk', 'de'),
    ('bezirk', 'direktionsbezirk', 'en'),
    ('bezirk', 'direktionsbezirk', 'ru')
) AS v(parent_code, child_code, lang)
JOIN org.name_form p ON p.code = v.parent_code
JOIN org.name_form c ON c.code = v.child_code
JOIN org.name_form_edge e ON e.parent_id = p.id AND e.child_id = c.id
ON CONFLICT (edge_id, language_code) DO NOTHING;

COMMIT;

-- VERIFY:
-- SELECT nf.code, nf.assignable, l.language_code, l.label
-- FROM org.name_form nf
-- JOIN org.name_form_label l ON l.name_form_id = nf.id
-- WHERE nf.code IN ('bezirk','regierungsbezirk','direktionsbezirk')
-- ORDER BY nf.code, l.language_code;
--
-- SELECT p.code parent, c.code child,
--        string_agg(el.language_code, ',' ORDER BY el.language_code) langs
-- FROM org.name_form_edge e
-- JOIN org.name_form p ON p.id=e.parent_id JOIN org.name_form c ON c.id=e.child_id
-- LEFT JOIN org.name_form_edge_label el ON el.edge_id=e.id
-- WHERE p.code = 'bezirk'
-- GROUP BY 1,2;
-- -- ожидание: bezirk→regierungsbezirk, bezirk→direktionsbezirk
--
-- SELECT count(*) FROM org.org_name_form f
-- JOIN org.name_form nf ON nf.id=f.name_form_id
-- WHERE nf.code IN ('regierungsbezirk','direktionsbezirk');
-- -- ожидание: 0 (периоды лиц ещё не seed)
