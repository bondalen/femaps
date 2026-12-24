-- 052_org_name_form_drop_landesdirektion.sql
-- План 0007: снять полку landesdirektion.
-- Landesdirektion — орган земли, не территориальная админединица этого среза.
-- Лицо снято 051; полка 049 больше не нужна.
-- Требует: 010–012, 041. Идемпотентно.
-- org_name_form / sovereign_name_form / position не должны ссылаться на полку.

BEGIN;

DELETE FROM org.name_form nf
WHERE nf.code = 'landesdirektion'
  AND NOT EXISTS (
      SELECT 1 FROM org.org_name_form f WHERE f.name_form_id = nf.id
  )
  AND NOT EXISTS (
      SELECT 1 FROM org.sovereign_name_form s WHERE s.name_form_id = nf.id
  )
  AND NOT EXISTS (
      SELECT 1 FROM org.org_position_name_form p WHERE p.name_form_id = nf.id
  );

COMMIT;

-- VERIFY:
-- SELECT code FROM org.name_form WHERE code = 'landesdirektion';
-- -- ожидание: 0 строк
--
-- SELECT p.code, c.code
-- FROM org.name_form_edge e
-- JOIN org.name_form p ON p.id = e.parent_id
-- JOIN org.name_form c ON c.id = e.child_id
-- WHERE p.code = 'landesdirektion' OR c.code = 'landesdirektion';
-- -- ожидание: 0 строк
