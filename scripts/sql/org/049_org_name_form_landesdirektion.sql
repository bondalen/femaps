-- 049_org_name_form_landesdirektion.sql
-- Исторический пакет: полка admin_unit → landesdirektion.
-- Снят пакетом 052: Landesdirektion — орган земли, не полка этого среза.
-- Повтор 049 ничего не пишет.
-- Требует: 010–012, 041. Идемпотентно.

BEGIN;

-- no-op: полка снята 052.

COMMIT;

-- VERIFY:
-- SELECT code FROM org.name_form WHERE code = 'landesdirektion';
-- -- после 052: 0 строк
