--liquibase formatted sql
--changeset framework:sample_data runOnChange:true runInTransaction:true splitStatements:false logicalFilePath:data/cumulative_changelog.xml
-- Sample / demo tables for local UI exploration.
-- Typed payload lives only in jsonb: text, number, bool, date, datetime, array.

-- Remove the previous sample location (the first configured application schema)
-- before creating the canonical postgresto demo table.
DROP TABLE IF EXISTS ${appschema}.demo;
DROP TABLE IF EXISTS ${appschema}.demo_history;

CREATE TABLE postgresto.demo (
  id text PRIMARY KEY,
  parent text REFERENCES postgresto.demo (id),
  bigint bigint,
  boolean boolean,
  bytea bytea,
  char char(1),
  date date,
  double_precision double precision,
  integer integer,
  interval interval,
  money money,
  numeric numeric(18, 4),
  real real,
  smallint smallint,
  text text,
  time time,
  timestamp timestamp,
  timestamptz timestamptz,
  uuid uuid,
  varchar varchar(255),
  jsonb jsonb NOT NULL DEFAULT '{}'::jsonb,
  created_at timestamptz NOT NULL DEFAULT now(),
  created_by text,
  updated_at timestamptz NOT NULL DEFAULT now(),
  updated_by text
);

-- History snapshots for postgresto.demo (written by postgresto.history_log_changes).
CREATE TABLE postgresto.demo_history (
  id text PRIMARY KEY,
  jsondata jsonb NOT NULL DEFAULT '{}'::jsonb
);

-- Attach history logging before seed INSERT so CREATE snapshots are recorded.
DROP TRIGGER IF EXISTS demo_trg_log_history ON postgresto.demo;
CREATE TRIGGER demo_trg_log_history
  AFTER INSERT OR UPDATE OR DELETE ON postgresto.demo
  FOR EACH ROW
  EXECUTE FUNCTION postgresto.history_log_changes();



-- 1000 demo rows in a natural 5-level org tree (all depths present).
-- Fan-out is uneven (squared hash → busier early siblings). Roots 4–5 have
-- no children (leaf orgs). Useful for recursive tree, search, sort, filter,
-- timezone, and jsonb typed-field scenarios.
--
--   L1  orgs        1–5      (DEMO-0004 / DEMO-0005 are childless roots)
--   L2  divisions   6–50     (parents only among fertile roots 1–3)
--   L3  regions     51–200
--   L4  teams       201–500
--   L5  tasks       501–1000
INSERT INTO postgresto.demo (
  id, parent,
  bigint, boolean, bytea, char, date, double_precision, integer, interval,
  money, numeric, real, smallint, text, time, timestamp, timestamptz,
  uuid, varchar, jsonb,
  created_at, created_by, updated_at, updated_by
)
SELECT
  'DEMO-' || lpad(i::text, 4, '0'),
  CASE
    WHEN depth.lvl = 1 THEN NULL
    ELSE 'DEMO-' || lpad(
      (
        depth.plo
        + least(
            depth.pspan - 1,
            floor(power((h.h1 % 10000)::numeric / 10000.0, 2) * depth.pspan)::int
          )
      )::text,
      4,
      '0'
    )
  END,
  ((h.h1::bigint * 1000000 + h.h2::bigint) % 9223372036854775807)::bigint AS bigint,
  (h.h1 % 2 = 0) AS boolean,
  decode(substr(md5(i::text || ':bytea'), 1, 12), 'hex') AS bytea,
  chr(65 + (h.h1 % 26))::char AS char,
  CASE
    WHEN i % 53 = 0 THEN date '1970-01-01'
    WHEN i % 59 = 0 THEN date '2099-12-31'
    ELSE date '2018-01-01' + ((h.h2 % 2800) || ' days')::interval
  END AS date,
  (((h.h3 % 1000000) - 200000) + ((h.h1 % 10000)::numeric / 10000.0))::double precision AS double_precision,
  (h.h1 % 2147483647)::integer AS integer,
  (((h.h2 % 180) * interval '1 day') + ((h.h1 % 86399) * interval '1 second')) AS interval,
  (((h.h3 % 1000000) - 200000) + ((h.h1 % 10000)::numeric / 10000.0))::numeric(14, 4)::money AS money,
  (((h.h3 % 1000000) - 200000) + ((h.h1 % 10000)::numeric / 10000.0))::numeric(14, 4) AS numeric,
  (((h.h1 % 10000)::real) / 100.0) AS real,
  ((h.h1 % 32768) - 16384)::smallint AS smallint,
  CASE
    WHEN i % 40 = 0 THEN 'Shared catalog sample'
    WHEN i % 73 = 0 THEN 'Café résumé — Zürich / São Paulo'
    WHEN i % 91 = 0 THEN 'Line with "quotes", commas, & ampersands'
    WHEN i IN (4, 5) THEN w.organization || ' (standalone)'
    ELSE
      CASE depth.lvl
        WHEN 1 THEN w.organization
        WHEN 2 THEN w.division
        WHEN 3 THEN w.region_name || ' (' || w.city || ')'
        WHEN 4 THEN w.person || ' — ' || w.project
        ELSE w.task
      END
  END AS text,
  (time '00:00:00' + ((h.h2 % 86400) * interval '1 second')) AS time,
  (timestamp '2020-01-01 00:00:00' + ((h.h2 % 2000) * interval '1 day') + ((h.h1 % 24) * interval '1 hour')) AS timestamp,
  t.col_timestamptz AS timestamptz,
  ('3464e8d7-cbc3-41b5-940d-' || lpad((i % 1000000000000)::text, 12, '0'))::uuid AS uuid,
  w.city || '-' || lpad((h.h3 % 10000)::text, 4, '0') AS varchar,
  payload.sample_json,
  audit.created_at,
  w.person,
  audit.updated_at,
  w.person
FROM generate_series(1, 1000) AS i
CROSS JOIN LATERAL (
  -- plo/phi: allowed parent id range (NULL for roots; L2 skips childless roots 4–5)
  SELECT
    b.lvl,
    b.lo,
    b.hi,
    b.role,
    b.plo,
    b.phi,
    CASE WHEN b.plo IS NULL THEN NULL ELSE b.phi - b.plo + 1 END AS pspan
  FROM (VALUES
    (1,   1,    5, 'org',      NULL::int, NULL::int),
    (2,   6,   50, 'division', 1,         3),
    (3,  51,  200, 'region',   6,        50),
    (4, 201,  500, 'team',    51,       200),
    (5, 501, 1000, 'task',   201,       500)
  ) AS b(lvl, lo, hi, role, plo, phi)
  WHERE i BETWEEN b.lo AND b.hi
) AS depth
CROSS JOIN LATERAL (
  -- md5 hex → non-negative int (via bigint so high bit never overflows int4 cast)
  SELECT
    (('x' || substr(md5(i::text || ':a'), 1, 8))::bit(32)::bigint % 2147483647)::int AS h1,
    (('x' || substr(md5(i::text || ':b'), 1, 8))::bit(32)::bigint % 2147483647)::int AS h2,
    (('x' || substr(md5(i::text || ':c'), 1, 8))::bit(32)::bigint % 2147483647)::int AS h3
) AS h
CROSS JOIN LATERAL (
  SELECT
    (ARRAY[
      'Amber', 'Bright', 'Cedar', 'Copper', 'Crimson', 'Dusk', 'Ember', 'Fern',
      'Golden', 'Harbor', 'Ivory', 'Jade', 'Keen', 'Lunar', 'Maple', 'North',
      'Olive', 'Pearl', 'Quiet', 'River', 'Silver', 'Soft', 'Timber', 'Velvet',
      'Willow', 'Azure', 'Coral', 'Misty', 'Noble', 'Prime', 'Rapid', 'Steady'
    ])[1 + (h.h1 % 32)] AS adj,
    (ARRAY[
      'Anchor', 'Beacon', 'Canvas', 'Cascade', 'Compass', 'Drift', 'Forge', 'Garden',
      'Ledger', 'Market', 'Meadow', 'Mirror', 'Orbit', 'Parcel', 'Quarry', 'Relay',
      'Ridge', 'Signal', 'Summit', 'Transit', 'Valley', 'Vessel', 'Waypoint', 'Workshop',
      'Archive', 'Brief', 'Cluster', 'Dispatch', 'Envelope', 'Fixture', 'Gateway', 'Horizon'
    ])[1 + (h.h2 % 32)] AS noun,
    (ARRAY[
      'Lisbon', 'Oslo', 'Kyoto', 'Denver', 'Cairo', 'Seoul', 'Austin', 'Helsinki',
      'Bogotá', 'Munich', 'Nairobi', 'Quebec', 'Riga', 'Taipei', 'Uppsala', 'Valencia',
      'Warsaw', 'Xiamen', 'Yerevan', 'Zagreb', 'Athens', 'Belfast', 'Cusco', 'Doha',
      'Edinburgh', 'Florence', 'Geneva', 'Havana', 'Istanbul', 'Jakarta', 'Kraków', 'Lyon'
    ])[1 + (h.h3 % 32)] AS city,
    (ARRAY[
      'Northstar Labs', 'Blue Peak Foods', 'Cedar Grove Health', 'Harborlight Systems',
      'Juniper Works', 'Meridian Supply', 'Redwood Analytics', 'Silverline Energy',
      'Summit Field Services', 'Willow Creek Logistics', 'Brightpath Learning',
      'Copperleaf Manufacturing', 'Evergreen Market', 'Fieldstone Design',
      'Lighthouse Media', 'Maple Street Research', 'Openwater Technologies',
      'Pinecone Partners', 'Riverbend Studio', 'Westward Instruments'
    ])[1 + (h.h1 % 20)] AS organization,
    (ARRAY[
      'Customer Operations', 'Product Development', 'Finance and Planning',
      'People and Culture', 'Quality Assurance', 'Regional Sales', 'Supply Chain',
      'Research and Insights', 'Platform Engineering', 'Partner Services',
      'Marketing and Communications', 'Risk and Compliance', 'Field Support',
      'Business Systems', 'Workplace Services', 'Strategic Programs'
    ])[1 + (h.h2 % 16)] AS division,
    (ARRAY[
      'Northern Europe', 'Pacific Northwest', 'Central America', 'East Asia',
      'Southern Africa', 'Western Canada', 'Southeast Asia', 'Central Europe',
      'South Atlantic', 'Eastern Mediterranean', 'Great Lakes', 'Lower Andes'
    ])[1 + (h.h1 % 12)] AS region_name,
    (ARRAY[
      'Atlas inventory refresh', 'Orchard launch plan', 'Partner onboarding',
      'Autumn pricing review', 'Warehouse handoff', 'Customer portal update',
      'Quality improvement cycle', 'Regional expansion', 'Billing migration',
      'Supplier scorecard', 'Support workflow cleanup', 'Data retention review',
      'Mobile ordering pilot', 'Service catalog update', 'Forecast reconciliation',
      'Returns process redesign'
    ])[1 + (h.h2 % 16)] AS project,
    (ARRAY[
      'Review the supplier agreement', 'Confirm next week''s delivery schedule',
      'Reconcile the monthly forecast', 'Prepare the launch checklist',
      'Validate the latest inventory feed', 'Follow up on the open service request',
      'Update the regional contact list', 'Check the revised price sheet',
      'Document the customer handoff', 'Resolve duplicate catalog entries',
      'Collect feedback from the field team', 'Verify the quarterly access review',
      'Schedule the product readiness meeting', 'Refresh the warehouse instructions',
      'Confirm the compliance evidence', 'Review the outstanding invoice'
    ])[1 + (h.h3 % 16)] AS task,
    (ARRAY[
      'Ava Nguyen', 'Ben Ortiz', 'Chloe Park', 'Diego Ruiz', 'Elena Berg', 'Farah Ali',
      'Gus Meier', 'Hana Sato', 'Ivan Petrov', 'Jules Moreau', 'Kai Andersen', 'Lina Costa',
      'Marco Rossi', 'Nina Volkov', 'Omar Haddad', 'Priya Shah', 'Quinn Blake', 'Rosa Lima',
      'Sam Okonkwo', 'Tara Singh', 'Uri Cohen', 'Vera Novak', 'Wes Huang', 'Xena Brooks',
      'Yuri Sokolov', 'Zara Khan', 'Amélie Dupont', 'Björn Lind', 'Camille Roux', 'Darius Cole',
      'Eva Nowak', 'Felix Braun'
    ])[1 + ((h.h1 # h.h2) % 32)] AS person
) AS w
CROSS JOIN LATERAL (
  SELECT
    (ARRAY[0, 7, 123, 456, 999])[1 + (h.h3 % 5)] AS ms
) AS ms
CROSS JOIN LATERAL (
  SELECT
    (
      to_char(
        timestamp '2020-03-15 09:30:00'
          + ((h.h2 % 2000) * interval '1 day')
          + ((h.h1 % 24) * interval '1 hour')
          + ((h.h3 % 60) * interval '1 minute')
          + (ms.ms || ' milliseconds')::interval,
        'YYYY-MM-DD HH24:MI:SS.MS'
      )
      || CASE (h.h1 % 8)
           WHEN 0 THEN '+00:00'
           WHEN 1 THEN '+03:00'
           WHEN 2 THEN '-05:00'
           WHEN 3 THEN '+09:00'
           WHEN 4 THEN '+05:30'
           WHEN 5 THEN '-08:00'
           WHEN 6 THEN '+01:00'
           ELSE '-03:30'
         END
    )::timestamptz AS col_timestamptz
) AS t
CROSS JOIN LATERAL (
  SELECT
    timestamptz '2019-01-01 00:00:00+00'
      + (h.h1 % 2190) * interval '1 day'
      + (h.h2 % 86400) * interval '1 second' AS created_at,
    timestamptz '2019-01-01 00:00:00+00'
      + (h.h1 % 2190) * interval '1 day'
      + (h.h2 % 86400) * interval '1 second'
      + (h.h3 % 365) * interval '1 day' AS updated_at
) AS audit
CROSS JOIN LATERAL (
  SELECT
    CASE
      WHEN i % 40 = 0 THEN 'Shared catalog sample'
      WHEN i % 73 = 0 THEN 'Café résumé — Zürich / São Paulo'
      WHEN i % 91 = 0 THEN 'Line with "quotes", commas, & ampersands'
      WHEN i IN (4, 5) THEN w.organization || ' (standalone)'
      ELSE
        CASE depth.lvl
          WHEN 1 THEN w.organization
          WHEN 2 THEN w.division
          WHEN 3 THEN w.region_name || ' (' || w.city || ')'
          WHEN 4 THEN w.person || ' — ' || w.project
          ELSE w.task
        END
    END AS text_value,
    CASE
      WHEN i % 17 = 0 THEN NULL
      ELSE (h.h1 % 2 = 0)
    END AS bool_value,
    (((h.h3 % 1000000) - 200000) + ((h.h1 % 10000)::numeric / 10000.0))::numeric(14, 4) AS number_value,
    CASE
      WHEN i % 53 = 0 THEN date '1970-01-01'
      WHEN i % 59 = 0 THEN date '2099-12-31'
      ELSE date '2018-01-01' + ((h.h2 % 2800) || ' days')::interval
    END AS date_value,
    t.col_timestamptz AS datetime_value,
    CASE
      WHEN i = 1 THEN jsonb_build_array(
        jsonb_build_array(w.task, (((h.h3 % 1000000) - 200000) / 100.0)),
        jsonb_build_array((h.h1 % 2 = 0), date '2018-01-01' + ((h.h2 % 2800) || ' days')::interval, t.col_timestamptz),
        jsonb_build_array(w.city, w.person)
      )
      ELSE jsonb_build_array(
        w.task,
        (h.h1 % 2 = 0),
        (((h.h3 % 1000000) - 200000) / 100.0),
        date '2018-01-01' + ((h.h2 % 2800) || ' days')::interval,
        t.col_timestamptz
      )
    END AS array_value
) AS typed
CROSS JOIN LATERAL (
  SELECT
    jsonb_build_object(
      'text', w.city || ' / ' || COALESCE(w.organization, 'Demo'),
      'number', (h.h1 % 100) + 1,
      'boolean', (h.h1 % 2 = 0),
      'date', date '2026-11-10' + ((h.h2 % 30) || ' days')::interval,
      'datetime', (
        to_char(
          timestamp '2026-11-10 05:13:00'
            + ((h.h3 % 48) * interval '1 hour')
            + ((h.h2 % 60) * interval '1 minute'),
          'YYYY-MM-DD"T"HH24:MI:SS"Z"'
        )::timestamp
      )::timestamptz,
      'object', jsonb_build_object(
        'text', w.person || ' — ' || w.project,
        'number', ((((h.h3 % 1000) + 1)::numeric) / 10.0),
        'boolean', (h.h2 % 2 = 0),
        'date', date '2026-01-01' + ((h.h1 % 45) || ' days')::interval,
        'datetime', (
          to_char(
            timestamp '2026-01-01 12:00:00'
              + ((h.h1 % 24) * interval '1 hour')
              + ((h.h3 % 60) * interval '1 minute'),
            'YYYY-MM-DD"T"HH24:MI:SS"Z"'
          )::timestamp
        )::timestamptz,
        'object', jsonb_build_object(
          'text', 'Nested ' || COALESCE(w.task, 'update'),
          'number', ((h.h1 % 50) + 1)::numeric,
          'boolean', (h.h3 % 2 = 0),
          'date', date '2025-12-31' + ((h.h2 % 10) || ' days')::interval,
          'datetime', (
            to_char(
              timestamp '2025-12-31 23:59:59'
                + ((h.h1 % 12) * interval '1 hour'),
              'YYYY-MM-DD"T"HH24:MI:SS"Z"'
            )::timestamp
          )::timestamptz,
          'object', jsonb_build_object('text', 'Deepest ' || w.city),
          'array', jsonb_build_array(
            w.city || ' notes',
            (h.h1 % 7) + 1,
            (h.h2 % 2 = 0),
            date '2026-02-02' + ((h.h3 % 20) || ' days')::interval,
            (
              to_char(
                timestamp '2026-02-02 08:30:00'
                  + ((h.h2 % 6) * interval '1 hour'),
                'YYYY-MM-DD"T"HH24:MI:SS"Z"'
              )::timestamp
            )::timestamptz,
            jsonb_build_object('text', 'Object near ' || w.city),
            jsonb_build_array(w.region_name || ' archive')
          )
        ),
        'array', jsonb_build_array(
          w.city || ' update',
          (h.h2 % 120) + 1,
          (h.h1 % 2 = 0),
          date '2026-03-03' + ((h.h3 % 15) || ' days')::interval,
          (
            to_char(
              timestamp '2026-03-03 09:00:00'
                + ((h.h1 % 8) * interval '1 hour'),
              'YYYY-MM-DD"T"HH24:MI:SS"Z"'
            )::timestamp
          )::timestamptz,
          jsonb_build_object('text', 'Array item for ' || w.person),
          jsonb_build_array(w.organization || ' trail')
        )
      ),
      'array', jsonb_build_array(
        w.task,
        (h.h2 % 3000) + 1,
        (h.h3 % 2 = 0),
        date '2026-04-04' + ((h.h1 % 18) || ' days')::interval,
        (
          to_char(
            timestamp '2026-04-04 10:00:00'
              + ((h.h2 % 10) * interval '1 hour'),
            'YYYY-MM-DD"T"HH24:MI:SS"Z"'
          )::timestamp
        )::timestamptz,
        jsonb_build_object(
          'text', w.person || ' / ' || w.project,
          'number', ((h.h3 % 25) + 1)::numeric,
          'boolean', (h.h1 % 2 = 0),
          'date', date '2026-05-05' + ((h.h2 % 30) || ' days')::interval,
          'datetime', (
            to_char(
              timestamp '2026-05-05 11:00:00'
                + ((h.h3 % 12) * interval '1 hour'),
              'YYYY-MM-DD"T"HH24:MI:SS"Z"'
            )::timestamp
          )::timestamptz,
          'object', jsonb_build_object('text', 'Nested object in ' || w.city),
          'array', jsonb_build_array(w.region_name || ' lookup')
        ),
        jsonb_build_array(w.city || ' nested', (h.h1 % 50) + 1, (h.h2 % 2 = 0), jsonb_build_object('text', w.organization || ' inline'))
      )
    ) AS sample_json
) AS payload;

-- History churn: 3–7 UPDATEs per row, each changing random PostgreSQL and JSONB fields.
-- DEMO-0001 gets 50 UPDATEs.
-- Wait until the clock millisecond advances: history $transactionDate is
-- millisecond-precision, so same-ms events sort ambiguously.
DO $history_seed$
DECLARE
  rec record;
  snap postgresto.demo%ROWTYPE;
  step int;
  steps int;
  h1 int;
  h2 int;
  h3 int;
  author text;
  sample_text text;
  sample_bigint bigint;
  sample_integer integer;
  sample_smallint smallint;
  sample_number numeric;
  sample_bool boolean;
  sample_date date;
  sample_datetime timestamptz;
  sample_interval interval;
  sample_time time;
  sample_timestamp timestamp;
  field_name text;
  field_path text[];
  field_kind text;
  field_value jsonb;
  pg_change_count int;
  json_change_count int;
  selected_pg_fields text[];
  selected_json_fields text[];
  prev_ms text;
  pg_fields text[] := ARRAY[
    'bigint', 'boolean', 'bytea', 'char', 'date', 'double_precision',
    'integer', 'interval', 'money', 'numeric', 'real', 'smallint', 'text',
    'time', 'timestamp', 'timestamptz', 'uuid', 'varchar'
  ];
  json_fields text[] := ARRAY[
    'text', 'number', 'boolean', 'date', 'datetime',
    'object.text', 'object.number', 'object.boolean', 'object.date', 'object.datetime',
    'object.object.text', 'object.object.number', 'object.object.boolean',
    'object.object.date', 'object.object.datetime', 'object.object.object.text',
    'object.array.0', 'object.array.1', 'object.array.2', 'object.array.3', 'object.array.4',
    'object.array.5.text', 'object.array.6.0',
    'object.object.array.0', 'object.object.array.1', 'object.object.array.2',
    'object.object.array.3', 'object.object.array.4', 'object.object.array.5.text',
    'object.object.array.6.0',
    'array.0', 'array.1', 'array.2', 'array.3', 'array.4',
    'array.5.text', 'array.6.0'
  ];
  authors text[] := ARRAY[
    'Ava Nguyen', 'Ben Ortiz', 'Chloe Park', 'Diego Ruiz', 'Elena Berg',
    'Farah Ali', 'Gus Meier', 'Hana Sato', 'Jules Moreau', 'Kai Andersen',
    'Lina Costa', 'Priya Shah', 'Quinn Blake', 'Rosa Lima', 'Sam Okonkwo'
  ];
  tasks text[] := ARRAY[
    'Review the supplier agreement', 'Confirm next week''s delivery schedule',
    'Reconcile the monthly forecast', 'Prepare the launch checklist',
    'Validate the latest inventory feed', 'Follow up on the open service request',
    'Update the regional contact list', 'Check the revised price sheet',
    'Document the customer handoff', 'Resolve duplicate catalog entries',
    'Collect feedback from the field team', 'Verify the quarterly access review',
    'Schedule the product readiness meeting', 'Refresh the warehouse instructions',
    'Confirm the compliance evidence', 'Review the outstanding invoice'
  ];
BEGIN
  FOR rec IN
    SELECT id
    FROM postgresto.demo
    ORDER BY id
  LOOP
    SELECT d.* INTO snap
    FROM postgresto.demo d
    WHERE d.id = rec.id;

    steps := CASE
      WHEN rec.id = 'DEMO-0001' THEN 50
      ELSE 3 + (('x' || substr(md5(rec.id || ':versions'), 1, 8))::bit(32)::bigint % 5)::int
    END;

    FOR step IN 1..steps LOOP
      h1 := (('x' || substr(md5(rec.id || ':u:' || step::text || ':a'), 1, 8))::bit(32)::bigint % 2147483647)::int;
      h2 := (('x' || substr(md5(rec.id || ':u:' || step::text || ':b'), 1, 8))::bit(32)::bigint % 2147483647)::int;
      h3 := (('x' || substr(md5(rec.id || ':u:' || step::text || ':c'), 1, 8))::bit(32)::bigint % 2147483647)::int;
      author := authors[1 + (h1 % array_length(authors, 1))];
      sample_text := tasks[1 + (h3 % array_length(tasks, 1))] || ' #' || step;
      sample_bigint := ((h1::bigint * 1000000 + h2::bigint) % 9223372036854775807)::bigint;
      sample_integer := h1 % 2147483647;
      sample_smallint := ((h2 % 32768) - 16384)::smallint;
      sample_number := (((h3 % 1000000) - 500000) + ((h1 % 10000)::numeric / 10000.0))::numeric(14, 4);
      sample_bool := h1 % 2 = 0;
      sample_date := date '2000-01-01' + ((h2 % 18000) || ' days')::interval;
      sample_interval := make_interval(days => h1 % 3650, secs => h2 % 86400);
      sample_time := time '00:00:00' + (h1 % 86400) * interval '1 second';
      sample_timestamp := timestamp '2000-01-01 00:00:00'
        + (h2 % 20000) * interval '1 day'
        + (h3 % 86400) * interval '1 second';
      sample_datetime := (
        to_char(
          timestamp '2000-01-01 09:30:00'
            + ((h2 % 18000) * interval '1 day')
            + ((h1 % 24) * interval '1 hour'),
          'YYYY-MM-DD HH24:MI:SS.MS'
        )
        || CASE (h3 % 4)
             WHEN 0 THEN '+00:00'
             WHEN 1 THEN '+03:00'
             WHEN 2 THEN '-05:00'
             ELSE '+09:00'
           END
      )::timestamptz;

      pg_change_count := 1 + (h1 % 4);
      SELECT array_agg(chosen.field_name)
      INTO selected_pg_fields
      FROM (
        SELECT candidate AS field_name
        FROM unnest(pg_fields) AS fields(candidate)
        ORDER BY md5(rec.id || ':' || step::text || ':pg:' || candidate)
        LIMIT pg_change_count
      ) AS chosen;

      FOREACH field_name IN ARRAY selected_pg_fields LOOP
        CASE field_name
          WHEN 'bigint' THEN
            snap.bigint := CASE WHEN sample_bigint = snap.bigint THEN sample_bigint + 1 ELSE sample_bigint END;
          WHEN 'boolean' THEN snap.boolean := NOT snap.boolean;
          WHEN 'bytea' THEN snap.bytea := decode(md5(rec.id || ':' || step::text || ':bytea'), 'hex');
          WHEN 'char' THEN snap.char := chr(65 + ((ascii(snap.char)::int - 65 + 1 + (h1 % 25)) % 26))::char(1);
          WHEN 'date' THEN snap.date := CASE WHEN sample_date = snap.date THEN sample_date + 1 ELSE sample_date END;
          WHEN 'double_precision' THEN snap.double_precision := CASE
            WHEN sample_number::double precision = snap.double_precision THEN sample_number::double precision + 1
            ELSE sample_number::double precision
          END;
          WHEN 'integer' THEN snap.integer := CASE
            WHEN sample_integer = snap.integer THEN ((sample_integer::bigint + 1) % 2147483647)::integer
            ELSE sample_integer
          END;
          WHEN 'interval' THEN snap.interval := CASE
            WHEN sample_interval = snap.interval THEN sample_interval + interval '1 second'
            ELSE sample_interval
          END;
          WHEN 'money' THEN snap.money := CASE
            WHEN sample_number::money = snap.money THEN sample_number::money + 1::money
            ELSE sample_number::money
          END;
          WHEN 'numeric' THEN snap.numeric := CASE
            WHEN sample_number = snap.numeric THEN sample_number + 1
            ELSE sample_number
          END;
          WHEN 'real' THEN snap.real := CASE
            WHEN sample_number::real = snap.real THEN sample_number::real + 0.1::real
            ELSE sample_number::real
          END;
          WHEN 'smallint' THEN snap.smallint := CASE
            WHEN sample_smallint = snap.smallint THEN ((sample_smallint::int + 1 + 32768) % 65536 - 32768)::smallint
            ELSE sample_smallint
          END;
          WHEN 'text' THEN snap.text := sample_text;
          WHEN 'time' THEN snap.time := CASE WHEN sample_time = snap.time THEN sample_time + interval '1 second' ELSE sample_time END;
          WHEN 'timestamp' THEN snap.timestamp := CASE
            WHEN sample_timestamp = snap.timestamp THEN sample_timestamp + interval '1 second'
            ELSE sample_timestamp
          END;
          WHEN 'timestamptz' THEN snap.timestamptz := CASE
            WHEN sample_datetime = snap.timestamptz THEN sample_datetime + interval '1 second'
            ELSE sample_datetime
          END;
          WHEN 'uuid' THEN snap.uuid := (
            substr(md5(rec.id || ':' || step::text || ':uuid'), 1, 8) || '-' ||
            substr(md5(rec.id || ':' || step::text || ':uuid'), 9, 4) || '-' ||
            substr(md5(rec.id || ':' || step::text || ':uuid'), 13, 4) || '-' ||
            substr(md5(rec.id || ':' || step::text || ':uuid'), 17, 4) || '-' ||
            substr(md5(rec.id || ':' || step::text || ':uuid'), 21, 12)
          )::uuid;
          WHEN 'varchar' THEN snap.varchar := left(snap.varchar || '-' || step, 255);
        END CASE;
      END LOOP;

      json_change_count := 1 + (h2 % 5);
      SELECT array_agg(chosen.field_name)
      INTO selected_json_fields
      FROM (
        SELECT candidate AS field_name
        FROM unnest(json_fields) AS fields(candidate)
        ORDER BY md5(rec.id || ':' || step::text || ':json:' || candidate)
        LIMIT json_change_count
      ) AS chosen;

      FOREACH field_name IN ARRAY selected_json_fields LOOP
        field_path := string_to_array(field_name, '.');
        field_kind := field_path[array_length(field_path, 1)];
        IF field_kind = 'text' OR field_kind = '0' THEN
          field_value := to_jsonb(COALESCE(snap.jsonb #>> field_path, sample_text) || ' #' || step || ' ' || author);
        ELSIF field_kind = 'number' OR field_kind = '1' THEN
          field_value := to_jsonb(CASE
            WHEN (snap.jsonb #>> field_path)::numeric = sample_number THEN sample_number + 1
            ELSE sample_number
          END);
        ELSIF field_kind = 'boolean' OR field_kind = '2' THEN
          field_value := to_jsonb(NOT (snap.jsonb #>> field_path)::boolean);
        ELSIF field_kind = 'date' OR field_kind = '3' THEN
          field_value := to_jsonb(CASE
            WHEN (snap.jsonb #>> field_path)::date = sample_date THEN sample_date + 1
            ELSE sample_date
          END);
        ELSE
          field_value := to_jsonb(CASE
            WHEN (snap.jsonb #>> field_path)::timestamptz = sample_datetime THEN sample_datetime + interval '1 second'
            ELSE sample_datetime
          END);
        END IF;
        snap.jsonb := jsonb_set(snap.jsonb, field_path, field_value, false);
      END LOOP;

      snap.updated_by := author;
      snap.updated_at := snap.updated_at + make_interval(secs => 1 + (h3 % 86400));

      UPDATE postgresto.demo SET
        (parent, bigint, boolean, bytea, char, date, double_precision, integer,
         interval, money, numeric, real, smallint, text, time, timestamp,
         timestamptz, uuid, varchar, jsonb, created_at, created_by, updated_at, updated_by) =
        (snap.parent, snap.bigint, snap.boolean, snap.bytea, snap.char, snap.date,
         snap.double_precision, snap.integer, snap.interval, snap.money, snap.numeric,
         snap.real, snap.smallint, snap.text, snap.time, snap.timestamp,
         snap.timestamptz, snap.uuid, snap.varchar, snap.jsonb, snap.created_at,
         snap.created_by, snap.updated_at, snap.updated_by)
      WHERE id = rec.id;

      prev_ms := to_char(clock_timestamp(), 'YYYYMMDDHH24MISSMS');
      LOOP
        EXIT WHEN to_char(clock_timestamp(), 'YYYYMMDDHH24MISSMS') <> prev_ms;
      END LOOP;
    END LOOP;
  END LOOP;
END
$history_seed$;

-- Fill global search (search) for the freshly seeded demo rows.
SELECT * FROM postgresto.search_refresh('postgresto', 'demo');

NOTIFY pgrst, 'reload schema';
