-- 041_org_name_form_bezirk.sql
-- План 0007 ★4.6.2.9.1: второй корень админединиц.
-- admin_unit → province и bezirk (соседи, округ не потомок провинции).
-- Снимает ошибочное ребро state → bezirk первой редакции 041.
-- Лица провинции/округов — seed 1952, не этот пакет.
-- Канон: docs/org/26-1127_name_form_title_tree.md
-- Требует: 010–012, 019. Идемпотентно.

BEGIN;

INSERT INTO org.name_form (code, assignable, note) VALUES
    ('admin_unit', FALSE, 'Корень административных единиц, не государство и не state'),
    ('province',   TRUE,  'Провинция / Provinz, сосед bezirk, не родитель округа'),
    ('bezirk',     TRUE,  'Округ среднего звена (Bezirk); не земля и не state. Разновидности: Regierungsbezirk, Direktionsbezirk')
ON CONFLICT (code) DO UPDATE
SET assignable = EXCLUDED.assignable,
    note       = EXCLUDED.note;

INSERT INTO org.name_form_label (name_form_id, language_code, label)
SELECT nf.id, v.lang, v.label
FROM org.name_form nf
JOIN (VALUES
    ('admin_unit', 'de', 'Verwaltungseinheit'),
    ('admin_unit', 'en', 'administrative unit'),
    ('admin_unit', 'ru', 'административная единица'),
    ('province',   'de', 'Provinz'),
    ('province',   'en', 'province'),
    ('province',   'ru', 'провинция'),
    ('bezirk',     'de', 'Bezirk'),
    ('bezirk',     'en', 'district'),
    ('bezirk',     'ru', 'округ')
) AS v(code, lang, label) ON nf.code = v.code
ON CONFLICT (name_form_id, language_code) DO UPDATE
SET label = EXCLUDED.label;

-- ошибочная первая редакция: bezirk под государством
DELETE FROM org.name_form_edge e
USING org.name_form p, org.name_form c
WHERE e.parent_id = p.id
  AND e.child_id = c.id
  AND p.code = 'state'
  AND c.code = 'bezirk';

INSERT INTO org.name_form_edge (parent_id, child_id, sort_order)
SELECT p.id, c.id, v.sort_order
FROM (VALUES
    ('admin_unit', 'province', 170),
    ('admin_unit', 'bezirk',   180)
) AS v(parent_code, child_code, sort_order)
JOIN org.name_form p ON p.code = v.parent_code
JOIN org.name_form c ON c.code = v.child_code
ON CONFLICT (parent_id, child_id) DO UPDATE
SET sort_order = EXCLUDED.sort_order;

INSERT INTO org.name_form_edge_label (edge_id, language_code)
SELECT e.id, v.lang
FROM (VALUES
    ('admin_unit', 'province', 'de'),
    ('admin_unit', 'province', 'en'),
    ('admin_unit', 'province', 'ru'),
    ('admin_unit', 'bezirk',   'de'),
    ('admin_unit', 'bezirk',   'en'),
    ('admin_unit', 'bezirk',   'ru')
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
-- WHERE nf.code IN ('admin_unit','province','bezirk')
-- ORDER BY nf.code, l.language_code;
--
-- SELECT p.code parent, c.code child,
--        string_agg(el.language_code, ',' ORDER BY el.language_code) langs
-- FROM org.name_form_edge e
-- JOIN org.name_form p ON p.id=e.parent_id JOIN org.name_form c ON c.id=e.child_id
-- LEFT JOIN org.name_form_edge_label el ON el.edge_id=e.id
-- WHERE c.code IN ('province','bezirk') OR p.code = 'admin_unit'
-- GROUP BY 1,2;
-- -- ожидание: admin_unit→province, admin_unit→bezirk. Нет state→bezirk
--
-- SELECT nf.code FROM org.name_form nf
-- WHERE NOT EXISTS (SELECT 1 FROM org.name_form_edge e WHERE e.child_id = nf.id)
-- ORDER BY 1;
-- -- ожидание: admin_unit, king, state
--
-- SELECT count(*) FROM org.org_name_form f
-- JOIN org.name_form nf ON nf.id=f.name_form_id
-- WHERE nf.code IN ('province','bezirk');
-- -- ожидание: 0 (лица ещё не seed)
