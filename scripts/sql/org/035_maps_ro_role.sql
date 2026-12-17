-- 035_maps_ro_role.sql
-- RO-роль для PostgREST (план 0007 ★3.3.1).
-- Пароль совпадает с шаблоном docker (как maps_user/maps_pass) — не для публичного WAN;
-- доступ только через WG + Basic Auth на краю.
-- Идемпотентно.

BEGIN;

DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'maps_ro') THEN
    CREATE ROLE maps_ro LOGIN PASSWORD 'maps_ro_pass'
      NOSUPERUSER NOCREATEDB NOCREATEROLE;
  ELSE
    ALTER ROLE maps_ro WITH LOGIN PASSWORD 'maps_ro_pass'
      NOSUPERUSER NOCREATEDB NOCREATEROLE;
  END IF;
END
$$;

GRANT USAGE ON SCHEMA org TO maps_ro;
GRANT SELECT ON ALL TABLES IN SCHEMA org TO maps_ro;
GRANT SELECT ON ALL SEQUENCES IN SCHEMA org TO maps_ro;
GRANT EXECUTE ON ALL FUNCTIONS IN SCHEMA org TO maps_ro;

ALTER DEFAULT PRIVILEGES IN SCHEMA org
  GRANT SELECT ON TABLES TO maps_ro;
ALTER DEFAULT PRIVILEGES IN SCHEMA org
  GRANT SELECT ON SEQUENCES TO maps_ro;

-- PostgREST: anon = maps_ro (только SELECT в schema org)
COMMENT ON ROLE maps_ro IS 'Read-only for PostgREST / edge API (femaps 0007)';

COMMIT;
