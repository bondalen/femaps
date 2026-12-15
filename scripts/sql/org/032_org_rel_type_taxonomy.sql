-- 032_org_rel_type_taxonomy.sql
-- ★3.1 / P-3.1: деревья composition_type / management_type (не НАГ; без туннелей).
-- Labels по языкам опционально. Seed part_of → unit на org_rel_composition.
-- Канон: docs/org/26-1215_org_structure.md · note P-3.1
-- Требует: 030–031. Идемпотентно.

BEGIN;

-- ---------------------------------------------------------------------------
-- org_composition_type (дерево)
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS org.org_composition_type (
    code          TEXT PRIMARY KEY,
    parent_code   TEXT REFERENCES org.org_composition_type (code),
    assignable    BOOLEAN NOT NULL DEFAULT TRUE,
    name          TEXT NOT NULL,
    note          TEXT,
    created_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
    CONSTRAINT org_composition_type_parent_ne CHECK (
        parent_code IS NULL OR parent_code <> code
    )
);

COMMENT ON TABLE org.org_composition_type IS
    'Таксономия типов состава (TREE). На рёбрах — только assignable. P-3.1.';
COMMENT ON COLUMN org.org_composition_type.assignable IS
    'TRUE — допустим в org_rel_composition.composition_type.';

CREATE TABLE IF NOT EXISTS org.org_composition_type_label (
    type_code       TEXT NOT NULL REFERENCES org.org_composition_type (code) ON DELETE CASCADE,
    language_code   TEXT NOT NULL REFERENCES org.language (code),
    label           TEXT NOT NULL,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    PRIMARY KEY (type_code, language_code)
);

COMMENT ON TABLE org.org_composition_type_label IS
    'UI-ярлык типа состава на языке L. Не туннели/matrix.';

-- ---------------------------------------------------------------------------
-- org_management_type (дерево)
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS org.org_management_type (
    code          TEXT PRIMARY KEY,
    parent_code   TEXT REFERENCES org.org_management_type (code),
    assignable    BOOLEAN NOT NULL DEFAULT TRUE,
    name          TEXT NOT NULL,
    note          TEXT,
    created_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
    CONSTRAINT org_management_type_parent_ne CHECK (
        parent_code IS NULL OR parent_code <> code
    )
);

COMMENT ON TABLE org.org_management_type IS
    'Таксономия типов управления (TREE). На рёбрах — только assignable. P-3.1.';

CREATE TABLE IF NOT EXISTS org.org_management_type_label (
    type_code       TEXT NOT NULL REFERENCES org.org_management_type (code) ON DELETE CASCADE,
    language_code   TEXT NOT NULL REFERENCES org.language (code),
    label           TEXT NOT NULL,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    PRIMARY KEY (type_code, language_code)
);

COMMENT ON TABLE org.org_management_type_label IS
    'UI-ярлык типа управления на языке L.';

-- ---------------------------------------------------------------------------
-- Seed composition tree
-- ---------------------------------------------------------------------------
INSERT INTO org.org_composition_type (code, parent_code, assignable, name, note) VALUES
    ('internal',     NULL,       FALSE, 'Internal',
     'Внутри хозяйского дерева аппаратов (гос. адм. и ВС — один лист unit).'),
    ('external',     NULL,       FALSE, 'External',
     'Внешняя связь состава без слияния «своего» аппарата.'),
    ('transit',      NULL,       FALSE, 'Transit',
     'Упаковка сделки (Sax_Peus): real|temp ⊂ temp.'),
    ('unit',         'internal', TRUE,  'Unit part',
     'Входит в: провинция⊂гос, дивизия⊂корпус, …. Бывший part_of.'),
    ('fief',         'external', TRUE,  'Fief',
     'Лён / вассальная зависимость.'),
    ('transit_pack', 'transit',  TRUE,  'Transit pack',
     'Вложение в транзитный пакет.'),
    ('transit_part', 'transit',  TRUE,  'Transit part',
     'Доля/часть в пакете (уточнять на seed).')
ON CONFLICT (code) DO UPDATE
SET parent_code = EXCLUDED.parent_code,
    assignable  = EXCLUDED.assignable,
    name        = EXCLUDED.name,
    note        = EXCLUDED.note;

INSERT INTO org.org_composition_type_label (type_code, language_code, label) VALUES
    ('internal',     'en', 'internal'),
    ('internal',     'ru', 'внутренний'),
    ('internal',     'de', 'intern'),
    ('external',     'en', 'external'),
    ('external',     'ru', 'внешний'),
    ('external',     'de', 'extern'),
    ('transit',      'en', 'transit'),
    ('transit',      'ru', 'транзит'),
    ('transit',      'de', 'Transit'),
    ('unit',         'en', 'unit'),
    ('unit',         'ru', 'единица состава'),
    ('unit',         'de', 'Glied'),
    ('fief',         'en', 'fief'),
    ('fief',         'ru', 'лён'),
    ('fief',         'de', 'Lehen'),
    ('transit_pack', 'en', 'transit pack'),
    ('transit_pack', 'ru', 'в пакете'),
    ('transit_pack', 'de', 'Transitpaket'),
    ('transit_part', 'en', 'transit part'),
    ('transit_part', 'ru', 'часть пакета'),
    ('transit_part', 'de', 'Transitanteil')
ON CONFLICT (type_code, language_code) DO UPDATE
SET label = EXCLUDED.label;

-- ---------------------------------------------------------------------------
-- Seed management tree (плоские assignable корни v0)
-- ---------------------------------------------------------------------------
INSERT INTO org.org_management_type (code, parent_code, assignable, name, note) VALUES
    ('command',    NULL, TRUE, 'Command',
     'Оперативное подчинение (театр / OKW и т.п.).'),
    ('staff_func', NULL, TRUE, 'Staff function',
     'Штабная функция поперёк состава (C009 нач. связи → …).')
ON CONFLICT (code) DO UPDATE
SET parent_code = EXCLUDED.parent_code,
    assignable  = EXCLUDED.assignable,
    name        = EXCLUDED.name,
    note        = EXCLUDED.note;

INSERT INTO org.org_management_type_label (type_code, language_code, label) VALUES
    ('command',    'en', 'command'),
    ('command',    'ru', 'командование'),
    ('command',    'de', 'Führung'),
    ('staff_func', 'en', 'staff function'),
    ('staff_func', 'ru', 'штабная функция'),
    ('staff_func', 'de', 'Stabsfunktion')
ON CONFLICT (type_code, language_code) DO UPDATE
SET label = EXCLUDED.label;

-- ---------------------------------------------------------------------------
-- Migrate composition seed: part_of → unit
-- ---------------------------------------------------------------------------
UPDATE org.org_rel_composition
SET composition_type = 'unit',
    note = CASE
        WHEN note IS NULL OR note = '' THEN 'type migrated part_of→unit (032)'
        WHEN note LIKE '%part_of→unit%' THEN note
        ELSE note || ' [type migrated part_of→unit (032)]'
    END
WHERE composition_type = 'part_of';

-- ---------------------------------------------------------------------------
-- FK + assignable triggers on edges
-- ---------------------------------------------------------------------------
DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM pg_constraint
        WHERE conname = 'org_rel_composition_type_fk'
          AND conrelid = 'org.org_rel_composition'::regclass
    ) THEN
        ALTER TABLE org.org_rel_composition
            ADD CONSTRAINT org_rel_composition_type_fk
            FOREIGN KEY (composition_type)
            REFERENCES org.org_composition_type (code);
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM pg_constraint
        WHERE conname = 'org_rel_management_type_fk'
          AND conrelid = 'org.org_rel_management'::regclass
    ) THEN
        ALTER TABLE org.org_rel_management
            ADD CONSTRAINT org_rel_management_type_fk
            FOREIGN KEY (management_type)
            REFERENCES org.org_management_type (code);
    END IF;
END$$;

CREATE OR REPLACE FUNCTION org.trg_composition_type_assignable()
RETURNS trigger
LANGUAGE plpgsql
AS $$
DECLARE
    v_ok BOOLEAN;
BEGIN
    SELECT assignable INTO v_ok
    FROM org.org_composition_type WHERE code = NEW.composition_type;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'composition_type % not found', NEW.composition_type;
    END IF;
    IF NOT v_ok THEN
        RAISE EXCEPTION 'composition_type % is not assignable', NEW.composition_type;
    END IF;
    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS ct_composition_type_assignable ON org.org_rel_composition;
CREATE TRIGGER ct_composition_type_assignable
    BEFORE INSERT OR UPDATE OF composition_type ON org.org_rel_composition
    FOR EACH ROW EXECUTE FUNCTION org.trg_composition_type_assignable();

CREATE OR REPLACE FUNCTION org.trg_management_type_assignable()
RETURNS trigger
LANGUAGE plpgsql
AS $$
DECLARE
    v_ok BOOLEAN;
BEGIN
    SELECT assignable INTO v_ok
    FROM org.org_management_type WHERE code = NEW.management_type;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'management_type % not found', NEW.management_type;
    END IF;
    IF NOT v_ok THEN
        RAISE EXCEPTION 'management_type % is not assignable', NEW.management_type;
    END IF;
    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS ct_management_type_assignable ON org.org_rel_management;
CREATE TRIGGER ct_management_type_assignable
    BEFORE INSERT OR UPDATE OF management_type ON org.org_rel_management
    FOR EACH ROW EXECUTE FUNCTION org.trg_management_type_assignable();

COMMIT;

-- VERIFY:
-- SELECT code, parent_code, assignable FROM org.org_composition_type ORDER BY 1;
-- SELECT composition_type, COUNT(*) FROM org.org_rel_composition GROUP BY 1;
-- -- reject non-assignable:
-- -- INSERT … composition_type='internal' → exception
