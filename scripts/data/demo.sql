--liquibase formatted sql
--changeset framework:sample_data runOnChange:true runInTransaction:true splitStatements:false logicalFilePath:data/cumulative_changelog.xml
-- Sample / demo tables for local UI exploration.
-- Typed payload lives only in jsonb: text, number, bool, date, datetime, array.

-- Remove the previous sample location (the first configured application schema)
-- before creating the canonical postgresto demo table.
DROP TABLE IF EXISTS ${appschema}.demo;
DROP TABLE IF EXISTS ${appschema}.demo_history;

CREATE TABLE postgresto.demo (
  id text NOT NULL,
  id2 integer NOT NULL,
  id3 boolean NOT NULL,
  parent text,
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
  updated_by text,
  PRIMARY KEY (id, id2, id3)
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

-- ---------------------------------------------------------------------------
-- Session-local value generators (pg_temp, dropped automatically).
-- Every generator is deterministic per seed and covers the whole scale of its
-- type: random sign x random order of magnitude (uniform over digit counts, so
-- tiny / medium / huge values are equally likely) + pinned edge cases
-- (~1% each: min, max, zero, ±smallest step).
-- ---------------------------------------------------------------------------

-- 63-bit non-negative hash of a seed.
CREATE OR REPLACE FUNCTION pg_temp.demo_h64(seed text) RETURNS bigint
LANGUAGE sql IMMUTABLE AS $f$
  SELECT ('x' || substr(md5(seed), 1, 16))::bit(64)::bigint & 9223372036854775807::bigint
$f$;

CREATE OR REPLACE FUNCTION pg_temp.demo_neg(seed text) RETURNS boolean
LANGUAGE sql IMMUTABLE AS $f$
  SELECT pg_temp.demo_h64(seed || ':s') % 2 = 0
$f$;

-- Random magnitude with 10^lo .. 10^hi order, strictly below cap.
CREATE OR REPLACE FUNCTION pg_temp.demo_mag(seed text, lo int, hi int, cap numeric) RETURNS bigint
LANGUAGE sql IMMUTABLE AS $f$
  SELECT (
    pg_temp.demo_h64(seed || ':m')::numeric
    % least(power(10::numeric, lo + (pg_temp.demo_h64(seed || ':e') % (hi - lo + 1))::int), cap)
  )::bigint
$f$;

CREATE OR REPLACE FUNCTION pg_temp.demo_bigint(seed text) RETURNS bigint
LANGUAGE sql IMMUTABLE AS $f$
  SELECT (CASE pg_temp.demo_h64(seed || ':k') % 100
    WHEN 0 THEN '-9223372036854775808'::bigint
    WHEN 1 THEN '9223372036854775807'::bigint
    WHEN 2 THEN 0::bigint
    WHEN 3 THEN -1::bigint
    WHEN 4 THEN 1::bigint
    ELSE (CASE WHEN pg_temp.demo_neg(seed) THEN -1 ELSE 1 END)
         * pg_temp.demo_mag(seed, 1, 19, 9223372036854775808)
  END)::bigint
$f$;

CREATE OR REPLACE FUNCTION pg_temp.demo_integer(seed text) RETURNS integer
LANGUAGE sql IMMUTABLE AS $f$
  SELECT (CASE pg_temp.demo_h64(seed || ':k') % 100
    WHEN 0 THEN '-2147483648'::bigint
    WHEN 1 THEN 2147483647::bigint
    WHEN 2 THEN 0::bigint
    WHEN 3 THEN -1::bigint
    WHEN 4 THEN 1::bigint
    ELSE (CASE WHEN pg_temp.demo_neg(seed) THEN -1 ELSE 1 END)
         * pg_temp.demo_mag(seed, 1, 10, 2147483648)
  END)::integer
$f$;

CREATE OR REPLACE FUNCTION pg_temp.demo_smallint(seed text) RETURNS smallint
LANGUAGE sql IMMUTABLE AS $f$
  SELECT (CASE pg_temp.demo_h64(seed || ':k') % 100
    WHEN 0 THEN -32768::bigint
    WHEN 1 THEN 32767::bigint
    WHEN 2 THEN 0::bigint
    WHEN 3 THEN -1::bigint
    WHEN 4 THEN 1::bigint
    ELSE (CASE WHEN pg_temp.demo_neg(seed) THEN -1 ELSE 1 END)
         * pg_temp.demo_mag(seed, 1, 5, 32768)
  END)::smallint
$f$;

-- numeric(18,4): 0.0001 .. 99999999999999.9999, both signs.
CREATE OR REPLACE FUNCTION pg_temp.demo_numeric(seed text) RETURNS numeric
LANGUAGE sql IMMUTABLE AS $f$
  SELECT (CASE pg_temp.demo_h64(seed || ':k') % 100
    WHEN 0 THEN '-99999999999999.9999'::numeric
    WHEN 1 THEN '99999999999999.9999'::numeric
    WHEN 2 THEN 0::numeric
    WHEN 3 THEN '-0.0001'::numeric
    WHEN 4 THEN '0.0001'::numeric
    ELSE (CASE WHEN pg_temp.demo_neg(seed) THEN -1 ELSE 1 END)
         * pg_temp.demo_mag(seed, 1, 18, 1000000000000000000) / 10000.0
  END)::numeric
$f$;

-- money (int64 cents): ±0.01 .. ±92233720368547758.08
CREATE OR REPLACE FUNCTION pg_temp.demo_money(seed text) RETURNS money
LANGUAGE sql IMMUTABLE AS $f$
  SELECT (CASE pg_temp.demo_h64(seed || ':k') % 100
    WHEN 0 THEN '-92233720368547758.08'::numeric::money
    WHEN 1 THEN '92233720368547758.07'::numeric::money
    WHEN 2 THEN 0::numeric::money
    WHEN 3 THEN '-0.01'::numeric::money
    WHEN 4 THEN '0.01'::numeric::money
    ELSE (
      (CASE WHEN pg_temp.demo_neg(seed) THEN -1 ELSE 1 END)
      * pg_temp.demo_mag(seed, 1, 19, 9223372036854775808) / 100.0
    )::money
  END)::money
$f$;

-- real: mantissa 1.000..9.999 x 10^-37..10^37, both signs.
CREATE OR REPLACE FUNCTION pg_temp.demo_real(seed text) RETURNS real
LANGUAGE sql IMMUTABLE AS $f$
  SELECT (CASE pg_temp.demo_h64(seed || ':k') % 100
    WHEN 0 THEN '-3.4028235e38'::real
    WHEN 1 THEN '3.4028235e38'::real
    WHEN 2 THEN 0::real
    WHEN 3 THEN '1.17549435e-38'::real
    WHEN 4 THEN '-1.17549435e-38'::real
    ELSE (
      (CASE WHEN pg_temp.demo_neg(seed) THEN '-' ELSE '' END)
      || (1 + pg_temp.demo_h64(seed || ':f') % 9000 / 1000.0)::text
      || 'e' || (pg_temp.demo_h64(seed || ':x') % 75 - 37)::text
    )::real
  END)::real
$f$;

-- double precision: mantissa 1.000..9.999 x 10^-307..10^307, both signs.
CREATE OR REPLACE FUNCTION pg_temp.demo_double(seed text) RETURNS double precision
LANGUAGE sql IMMUTABLE AS $f$
  SELECT (CASE pg_temp.demo_h64(seed || ':k') % 100
    WHEN 0 THEN '-1.7976931348623157e308'::double precision
    WHEN 1 THEN '1.7976931348623157e308'::double precision
    WHEN 2 THEN 0::double precision
    WHEN 3 THEN '2.2250738585072014e-308'::double precision
    WHEN 4 THEN '-2.2250738585072014e-308'::double precision
    ELSE (
      (CASE WHEN pg_temp.demo_neg(seed) THEN '-' ELSE '' END)
      || (1 + pg_temp.demo_h64(seed || ':f') % 9000 / 1000.0)::text
      || 'e' || (pg_temp.demo_h64(seed || ':x') % 615 - 307)::text
    )::double precision
  END)::double precision
$f$;

-- interval: ±1 µs .. ±~31 years (+ optional months), plus ±178000000 years edges.
CREATE OR REPLACE FUNCTION pg_temp.demo_interval(seed text) RETURNS interval
LANGUAGE sql IMMUTABLE AS $f$
  SELECT (CASE pg_temp.demo_h64(seed || ':k') % 100
    WHEN 0 THEN interval '-178000000 years'
    WHEN 1 THEN interval '178000000 years'
    WHEN 2 THEN interval '0'
    WHEN 3 THEN interval '-1 microsecond'
    WHEN 4 THEN interval '1 microsecond'
    ELSE (CASE WHEN pg_temp.demo_neg(seed) THEN -1 ELSE 1 END) * (
      pg_temp.demo_mag(seed || ':sec', 1, 9, 1000000000) * interval '1 second'
      + (pg_temp.demo_h64(seed || ':us') % 1000000) * interval '1 microsecond'
      + (CASE WHEN pg_temp.demo_h64(seed || ':mo') % 3 = 0
              THEN pg_temp.demo_h64(seed || ':mm') % 1200 ELSE 0 END) * interval '1 month'
    )
  END)::interval
$f$;

-- date: 2000-01-01 ± up to ~2700 years (BC dates included) + range edges.
CREATE OR REPLACE FUNCTION pg_temp.demo_date(seed text) RETURNS date
LANGUAGE sql IMMUTABLE AS $f$
  SELECT (CASE pg_temp.demo_h64(seed || ':k') % 100
    WHEN 0 THEN '4714-11-24 BC'::date
    WHEN 1 THEN '5874897-12-31'::date
    WHEN 2 THEN date '1970-01-01'
    WHEN 3 THEN date '2000-01-01'
    WHEN 4 THEN date '2099-12-31'
    ELSE date '2000-01-01'
         + ((CASE WHEN pg_temp.demo_neg(seed) THEN -1 ELSE 1 END)
            * pg_temp.demo_mag(seed, 1, 6, 1000000))::int
  END)::date
$f$;

-- time: 1 s .. 24 h, with microseconds.
CREATE OR REPLACE FUNCTION pg_temp.demo_time(seed text) RETURNS time
LANGUAGE sql IMMUTABLE AS $f$
  SELECT (CASE pg_temp.demo_h64(seed || ':k') % 100
    WHEN 0 THEN time '00:00:00'
    WHEN 1 THEN time '23:59:59.999999'
    WHEN 2 THEN time '24:00:00'
    ELSE time '00:00:00'
         + pg_temp.demo_mag(seed, 1, 5, 86400) * interval '1 second'
         + (pg_temp.demo_h64(seed || ':us') % 1000000) * interval '1 microsecond'
  END)::time
$f$;

-- timestamp: 2000-01-01 ± seconds of 10^1..10^11 (≈ ±3000 years) + range edges.
CREATE OR REPLACE FUNCTION pg_temp.demo_timestamp(seed text) RETURNS timestamp
LANGUAGE sql IMMUTABLE AS $f$
  SELECT (CASE pg_temp.demo_h64(seed || ':k') % 100
    WHEN 0 THEN '4714-11-24 00:00:00 BC'::timestamp
    WHEN 1 THEN '294276-12-31 23:59:59.999999'::timestamp
    WHEN 2 THEN timestamp '1970-01-01 00:00:00'
    WHEN 3 THEN timestamp '2000-01-01 00:00:00'
    ELSE timestamp '2000-01-01 00:00:00'
         + ((CASE WHEN pg_temp.demo_neg(seed) THEN -1 ELSE 1 END)
            * pg_temp.demo_mag(seed, 1, 11, 100000000000)) * interval '1 second'
         + (pg_temp.demo_h64(seed || ':us') % 1000000) * interval '1 microsecond'
  END)::timestamp
$f$;

CREATE OR REPLACE FUNCTION pg_temp.demo_timestamptz(seed text) RETURNS timestamptz
LANGUAGE sql IMMUTABLE AS $f$
  SELECT (CASE pg_temp.demo_h64(seed || ':k') % 100
    WHEN 0 THEN '4714-11-25 00:00:00+00 BC'::timestamptz
    WHEN 1 THEN '294276-12-30 23:59:59.999999+00'::timestamptz
    WHEN 2 THEN timestamptz '1970-01-01 00:00:00+00'
    WHEN 3 THEN timestamptz '2000-01-01 00:00:00+00'
    ELSE timestamptz '2000-01-01 00:00:00+00'
         + ((CASE WHEN pg_temp.demo_neg(seed) THEN -1 ELSE 1 END)
            * pg_temp.demo_mag(seed, 1, 11, 100000000000)) * interval '1 second'
         + (pg_temp.demo_h64(seed || ':us') % 1000000) * interval '1 microsecond'
  END)::timestamptz
$f$;

-- JSON-safe number (exact in JS doubles): ±0.01 .. ±99999999999.99
CREATE OR REPLACE FUNCTION pg_temp.demo_jnum(seed text) RETURNS numeric
LANGUAGE sql IMMUTABLE AS $f$
  SELECT (CASE pg_temp.demo_h64(seed || ':k') % 100
    WHEN 0 THEN 0::numeric
    WHEN 1 THEN '99999999999.99'::numeric
    WHEN 2 THEN '-99999999999.99'::numeric
    ELSE (CASE WHEN pg_temp.demo_neg(seed) THEN -1 ELSE 1 END)
         * pg_temp.demo_mag(seed, 1, 13, 10000000000000) / 100.0
  END)::numeric
$f$;

-- 1000 demo rows in a natural 5-level org tree (all depths present).
-- Fan-out is uneven (squared hash → busier early siblings). Roots 4–5 have
-- no children (leaf orgs). Useful for recursive tree, search, sort, filter,
-- timezone, and jsonb typed-field scenarios.
--
--   L1  orgs        1–5      (rows 4–5 are childless roots)
--   L2  divisions   6–50     (parents only among fertile roots 1–3)
--   L3  regions     51–200
--   L4  teams       201–500
--   L5  tasks       501–1000
-- IDs repeat in groups of 20; id2 cycles from 1–10 and id3 alternates in pairs.
-- Every (id, id2) pair appears once with each id3 value.
INSERT INTO postgresto.demo (
  id, id2, id3, parent,
  bigint, boolean, bytea, char, date, double_precision, integer, interval,
  money, numeric, real, smallint, text, time, timestamp, timestamptz,
  uuid, varchar, jsonb,
  created_at, created_by, updated_at, updated_by
)
SELECT
  'DEMO-' || lpad(((i - 1) / 20 + 1)::text, 4, '0'),
  ((i - 1) % 10 + 1)::integer,
  ((i - 1) / 10 % 2 = 1),
  CASE
    WHEN parent_key.parent_i IS NULL THEN NULL
    ELSE 'DEMO-' || lpad(((parent_key.parent_i - 1) / 20 + 1)::text, 4, '0')
      || '|' || ((parent_key.parent_i - 1) % 10 + 1)::text
      || '|' || ((parent_key.parent_i - 1) / 10 % 2 = 1)::text
  END,
  pg_temp.demo_bigint(i::text || ':bigint') AS bigint,
  (h.h1 % 2 = 0) AS boolean,
  decode(substr(md5(i::text || ':bytea'), 1, 12), 'hex') AS bytea,
  chr(65 + (h.h1 % 26))::char AS char,
  pg_temp.demo_date(i::text || ':date') AS date,
  pg_temp.demo_double(i::text || ':double') AS double_precision,
  pg_temp.demo_integer(i::text || ':integer') AS integer,
  pg_temp.demo_interval(i::text || ':interval') AS interval,
  pg_temp.demo_money(i::text || ':money') AS money,
  pg_temp.demo_numeric(i::text || ':numeric') AS numeric,
  pg_temp.demo_real(i::text || ':real') AS real,
  pg_temp.demo_smallint(i::text || ':smallint') AS smallint,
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
  pg_temp.demo_time(i::text || ':time') AS time,
  pg_temp.demo_timestamp(i::text || ':timestamp') AS timestamp,
  pg_temp.demo_timestamptz(i::text || ':timestamptz') AS timestamptz,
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
  SELECT CASE
    WHEN depth.lvl = 1 THEN NULL::integer
    ELSE depth.plo + least(
      depth.pspan - 1,
      floor(power((h.h1 % 10000)::numeric / 10000.0, 2) * depth.pspan)::int
    )
  END AS parent_i
) AS parent_key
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
    timestamptz '2019-01-01 00:00:00+00'
      + (h.h1 % 2190) * interval '1 day'
      + (h.h2 % 86400) * interval '1 second'
      + (h.h3 % 1000000) * interval '1 microsecond' AS created_at,
    timestamptz '2019-01-01 00:00:00+00'
      + (h.h1 % 2190) * interval '1 day'
      + (h.h2 % 86400) * interval '1 second'
      + (h.h3 % 1000000) * interval '1 microsecond'
      + (h.h3 % 365) * interval '1 day' AS updated_at
) AS audit
CROSS JOIN LATERAL (
  SELECT
    jsonb_build_object(
      'text', w.city || ' / ' || COALESCE(w.organization, 'Demo'),
      'number', pg_temp.demo_jnum(i::text || ':n1'),
      'boolean', (h.h1 % 2 = 0),
      'date', date '2026-11-10' + ((h.h2 % 30) || ' days')::interval,
      'datetime', (
        to_char(
          timestamp '2026-11-10 05:13:00'
            + ((h.h3 % 48) * interval '1 hour')
            + ((h.h2 % 60) * interval '1 minute')
            + ((h.h1 % 1000000) * interval '1 microsecond'),
          'YYYY-MM-DD"T"HH24:MI:SS.US"Z"'
        )::timestamp
      )::timestamptz,
      'object', jsonb_build_object(
        'text', w.person || ' — ' || w.project,
        'number', pg_temp.demo_jnum(i::text || ':n2'),
        'boolean', (h.h2 % 2 = 0),
        'date', date '2026-01-01' + ((h.h1 % 45) || ' days')::interval,
        'datetime', (
          to_char(
            timestamp '2026-01-01 12:00:00'
              + ((h.h1 % 24) * interval '1 hour')
              + ((h.h3 % 60) * interval '1 minute')
              + ((h.h2 % 1000000) * interval '1 microsecond'),
            'YYYY-MM-DD"T"HH24:MI:SS.US"Z"'
          )::timestamp
        )::timestamptz,
        'object', jsonb_build_object(
          'text', 'Nested ' || COALESCE(w.task, 'update'),
          'number', pg_temp.demo_jnum(i::text || ':n3'),
          'boolean', (h.h3 % 2 = 0),
          'date', date '2025-12-31' + ((h.h2 % 10) || ' days')::interval,
          'datetime', (
            to_char(
              timestamp '2025-12-31 23:59:59'
                + ((h.h1 % 12) * interval '1 hour')
                + ((h.h3 % 1000000) * interval '1 microsecond'),
              'YYYY-MM-DD"T"HH24:MI:SS.US"Z"'
            )::timestamp
          )::timestamptz,
          'object', jsonb_build_object('text', 'Deepest ' || w.city),
          'array', jsonb_build_array(
            w.city || ' notes',
            pg_temp.demo_jnum(i::text || ':n4'),
            (h.h2 % 2 = 0),
            date '2026-02-02' + ((h.h3 % 20) || ' days')::interval,
            (
              to_char(
                timestamp '2026-02-02 08:30:00'
                  + ((h.h2 % 6) * interval '1 hour')
                  + ((h.h1 % 1000000) * interval '1 microsecond'),
                'YYYY-MM-DD"T"HH24:MI:SS.US"Z"'
              )::timestamp
            )::timestamptz,
            jsonb_build_object('text', 'Object near ' || w.city),
            jsonb_build_array(w.region_name || ' archive')
          )
        ),
        'array', jsonb_build_array(
          w.city || ' update',
          pg_temp.demo_jnum(i::text || ':n5'),
          (h.h1 % 2 = 0),
          date '2026-03-03' + ((h.h3 % 15) || ' days')::interval,
          (
            to_char(
              timestamp '2026-03-03 09:00:00'
                + ((h.h1 % 8) * interval '1 hour')
                + ((h.h2 % 1000000) * interval '1 microsecond'),
              'YYYY-MM-DD"T"HH24:MI:SS.US"Z"'
            )::timestamp
          )::timestamptz,
          jsonb_build_object('text', 'Array item for ' || w.person),
          jsonb_build_array(w.organization || ' trail')
        )
      ),
      'array', jsonb_build_array(
        w.task,
        pg_temp.demo_jnum(i::text || ':n6'),
        (h.h3 % 2 = 0),
        date '2026-04-04' + ((h.h1 % 18) || ' days')::interval,
        (
          to_char(
            timestamp '2026-04-04 10:00:00'
              + ((h.h2 % 10) * interval '1 hour')
              + ((h.h3 % 1000000) * interval '1 microsecond'),
            'YYYY-MM-DD"T"HH24:MI:SS.US"Z"'
          )::timestamp
        )::timestamptz,
        jsonb_build_object(
          'text', w.person || ' / ' || w.project,
          'number', pg_temp.demo_jnum(i::text || ':n7'),
          'boolean', (h.h1 % 2 = 0),
          'date', date '2026-05-05' + ((h.h2 % 30) || ' days')::interval,
          'datetime', (
            to_char(
              timestamp '2026-05-05 11:00:00'
                + ((h.h3 % 12) * interval '1 hour')
                + ((h.h1 % 1000000) * interval '1 microsecond'),
              'YYYY-MM-DD"T"HH24:MI:SS.US"Z"'
            )::timestamp
          )::timestamptz,
          'object', jsonb_build_object('text', 'Nested object in ' || w.city),
          'array', jsonb_build_array(w.region_name || ' lookup')
        ),
        jsonb_build_array(w.city || ' nested', pg_temp.demo_jnum(i::text || ':n8'), (h.h2 % 2 = 0), jsonb_build_object('text', w.organization || ' inline'))
      )
    ) AS sample_json
) AS payload;

-- History churn: 3–7 UPDATEs per row, each changing random PostgreSQL and JSONB fields.
-- DEMO-0001 gets 50 UPDATEs.
DO $history_seed$
DECLARE
  rec record;
  snap postgresto.demo%ROWTYPE;
  step int;
  steps int;
  h1 int;
  h2 int;
  h3 int;
  sd text;
  author text;
  sample_text text;
  sample_date date;
  sample_datetime timestamptz;
  row_key text;
  field_name text;
  field_path text[];
  field_kind text;
  field_value jsonb;
  pg_change_count int;
  json_change_count int;
  selected_pg_fields text[];
  selected_json_fields text[];
  event_ts timestamptz;
  event_ts_text text;
  history_id_suffix text;
  generated_history_id text;
  randomized_history_id text;
  seen_history_ids text[];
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
    SELECT id, id2, id3
    FROM postgresto.demo
    ORDER BY id, id2, id3
  LOOP
    row_key := rec.id || '|' || rec.id2::text || '|' || rec.id3::text;

    SELECT COALESCE(array_agg(id), ARRAY[]::text[])
    INTO seen_history_ids
    FROM postgresto.demo_history
    WHERE id LIKE row_key || '|%';

    -- Randomize the CREATE snapshot too; INSERT history was initially logged
    -- with the real clock by the shared history trigger.
    SELECT id INTO generated_history_id
    FROM postgresto.demo_history
    WHERE id LIKE row_key || '|%'
      AND jsondata->>'$operationType' = 'CREATE'
    LIMIT 1;

    IF generated_history_id IS NOT NULL THEN
      event_ts := timestamptz '2020-01-01 00:00:00+00'
        + ((('x' || substr(md5(row_key || ':create:a'), 1, 8))::bit(32)::bigint % 365)) * interval '1 day'
        + ((('x' || substr(md5(row_key || ':create:b'), 1, 8))::bit(32)::bigint % 86400)) * interval '1 second'
        + ((('x' || substr(md5(row_key || ':create:c'), 1, 8))::bit(32)::bigint % 1000000)) * interval '1 microsecond';
      event_ts_text := to_char(
        event_ts AT TIME ZONE 'UTC',
        'YYYY-MM-DD"T"HH24:MI:SS.US"Z"'
      );
      history_id_suffix := to_char(
        event_ts AT TIME ZONE 'UTC',
        'YYYYMMDDHH24MISSUS'
      );
      randomized_history_id := row_key || '|' || history_id_suffix;

      UPDATE postgresto.demo_history
      SET id = randomized_history_id,
          jsondata = jsondata || jsonb_build_object('$transactionDate', event_ts_text)
      WHERE id = generated_history_id;

      seen_history_ids := array_append(seen_history_ids, randomized_history_id);
    END IF;

    SELECT d.* INTO snap
    FROM postgresto.demo d
    WHERE d.id = rec.id AND d.id2 = rec.id2 AND d.id3 = rec.id3;

    steps := CASE
      WHEN rec.id = 'DEMO-0001' AND rec.id2 = 1 AND rec.id3 = false THEN 50
      ELSE 3 + (('x' || substr(md5(row_key || ':versions'), 1, 8))::bit(32)::bigint % 5)::int
    END;

    FOR step IN 1..steps LOOP
      h1 := (('x' || substr(md5(row_key || ':u:' || step::text || ':a'), 1, 8))::bit(32)::bigint % 2147483647)::int;
      h2 := (('x' || substr(md5(row_key || ':u:' || step::text || ':b'), 1, 8))::bit(32)::bigint % 2147483647)::int;
      h3 := (('x' || substr(md5(row_key || ':u:' || step::text || ':c'), 1, 8))::bit(32)::bigint % 2147483647)::int;
      sd := row_key || ':u:' || step::text;
      author := authors[1 + (h1 % array_length(authors, 1))];
      sample_text := tasks[1 + (h3 % array_length(tasks, 1))] || ' #' || step;
      -- ISO-friendly values for jsonb date/datetime fields (typed columns use pg_temp.demo_* instead).
      sample_date := date '2000-01-01' + ((h2 % 18000) || ' days')::interval;
      sample_datetime := (
        to_char(
          timestamp '2000-01-01 09:30:00'
            + ((h2 % 18000) * interval '1 day')
            + ((h1 % 24) * interval '1 hour')
            + ((h3 % 1000000) * interval '1 microsecond'),
          'YYYY-MM-DD HH24:MI:SS.US'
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
        ORDER BY md5(row_key || ':' || step::text || ':pg:' || candidate)
        LIMIT pg_change_count
      ) AS chosen;

      FOREACH field_name IN ARRAY selected_pg_fields LOOP
        -- NULLIF/COALESCE: if the generated value equals the current one, take the :alt draw so the UPDATE really changes the field.
        CASE field_name
          WHEN 'bigint' THEN snap.bigint := COALESCE(
            NULLIF(pg_temp.demo_bigint(sd || ':bigint'), snap.bigint),
            pg_temp.demo_bigint(sd || ':bigint:alt'));
          WHEN 'boolean' THEN snap.boolean := NOT snap.boolean;
          WHEN 'bytea' THEN snap.bytea := decode(md5(row_key || ':' || step::text || ':bytea'), 'hex');
          WHEN 'char' THEN snap.char := chr(65 + ((ascii(snap.char)::int - 65 + 1 + (h1 % 25)) % 26))::char(1);
          WHEN 'date' THEN snap.date := COALESCE(
            NULLIF(pg_temp.demo_date(sd || ':date'), snap.date),
            pg_temp.demo_date(sd || ':date:alt'));
          WHEN 'double_precision' THEN snap.double_precision := COALESCE(
            NULLIF(pg_temp.demo_double(sd || ':double'), snap.double_precision),
            pg_temp.demo_double(sd || ':double:alt'));
          WHEN 'integer' THEN snap.integer := COALESCE(
            NULLIF(pg_temp.demo_integer(sd || ':integer'), snap.integer),
            pg_temp.demo_integer(sd || ':integer:alt'));
          WHEN 'interval' THEN snap.interval := COALESCE(
            NULLIF(pg_temp.demo_interval(sd || ':interval'), snap.interval),
            pg_temp.demo_interval(sd || ':interval:alt'));
          WHEN 'money' THEN snap.money := COALESCE(
            NULLIF(pg_temp.demo_money(sd || ':money'), snap.money),
            pg_temp.demo_money(sd || ':money:alt'));
          WHEN 'numeric' THEN snap.numeric := COALESCE(
            NULLIF(pg_temp.demo_numeric(sd || ':numeric'), snap.numeric),
            pg_temp.demo_numeric(sd || ':numeric:alt'));
          WHEN 'real' THEN snap.real := COALESCE(
            NULLIF(pg_temp.demo_real(sd || ':real'), snap.real),
            pg_temp.demo_real(sd || ':real:alt'));
          WHEN 'smallint' THEN snap.smallint := COALESCE(
            NULLIF(pg_temp.demo_smallint(sd || ':smallint'), snap.smallint),
            pg_temp.demo_smallint(sd || ':smallint:alt'));
          WHEN 'text' THEN snap.text := sample_text;
          WHEN 'time' THEN snap.time := COALESCE(
            NULLIF(pg_temp.demo_time(sd || ':time'), snap.time),
            pg_temp.demo_time(sd || ':time:alt'));
          WHEN 'timestamp' THEN snap.timestamp := COALESCE(
            NULLIF(pg_temp.demo_timestamp(sd || ':timestamp'), snap.timestamp),
            pg_temp.demo_timestamp(sd || ':timestamp:alt'));
          WHEN 'timestamptz' THEN snap.timestamptz := COALESCE(
            NULLIF(pg_temp.demo_timestamptz(sd || ':timestamptz'), snap.timestamptz),
            pg_temp.demo_timestamptz(sd || ':timestamptz:alt'));
          WHEN 'uuid' THEN snap.uuid := (
            substr(md5(row_key || ':' || step::text || ':uuid'), 1, 8) || '-' ||
            substr(md5(row_key || ':' || step::text || ':uuid'), 9, 4) || '-' ||
            substr(md5(row_key || ':' || step::text || ':uuid'), 13, 4) || '-' ||
            substr(md5(row_key || ':' || step::text || ':uuid'), 17, 4) || '-' ||
            substr(md5(row_key || ':' || step::text || ':uuid'), 21, 12)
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
        ORDER BY md5(row_key || ':' || step::text || ':json:' || candidate)
        LIMIT json_change_count
      ) AS chosen;

      FOREACH field_name IN ARRAY selected_json_fields LOOP
        field_path := string_to_array(field_name, '.');
        field_kind := field_path[array_length(field_path, 1)];
        IF field_kind = 'text' OR field_kind = '0' THEN
          field_value := to_jsonb(COALESCE(snap.jsonb #>> field_path, sample_text) || ' #' || step || ' ' || author);
        ELSIF field_kind = 'number' OR field_kind = '1' THEN
          field_value := to_jsonb(pg_temp.demo_jnum(sd || ':jn:' || field_name));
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
      WHERE id = rec.id AND id2 = rec.id2 AND id3 = rec.id3;

      -- Spread events across time while preserving the order of the actual
      -- updates. Independently randomized timestamps can make an older
      -- snapshot appear to be the current value when history is sorted.
      SELECT id INTO generated_history_id
      FROM postgresto.demo_history
      WHERE id LIKE row_key || '|%'
        AND NOT (id = ANY(seen_history_ids))
      ORDER BY id DESC
      LIMIT 1;

      IF generated_history_id IS NOT NULL THEN
        event_ts := event_ts
          + (1 + h1 % 30) * interval '1 day'
          + (h2 % 86400) * interval '1 second'
          + ((h3 % 1000000) + step) * interval '1 microsecond';
        event_ts_text := to_char(
          event_ts AT TIME ZONE 'UTC',
          'YYYY-MM-DD"T"HH24:MI:SS.US"Z"'
        );
        history_id_suffix := to_char(
          event_ts AT TIME ZONE 'UTC',
          'YYYYMMDDHH24MISSUS'
        );
        randomized_history_id := row_key || '|' || history_id_suffix;

        UPDATE postgresto.demo_history
        SET id = randomized_history_id,
            jsondata = jsondata || jsonb_build_object('$transactionDate', event_ts_text)
        WHERE id = generated_history_id;

        seen_history_ids := array_append(seen_history_ids, randomized_history_id);
      END IF;
    END LOOP;
  END LOOP;
END
$history_seed$;

-- Fill global search (search) for the freshly seeded demo rows.
SELECT * FROM postgresto.search_refresh('postgresto', 'demo');

NOTIFY pgrst, 'reload schema';
