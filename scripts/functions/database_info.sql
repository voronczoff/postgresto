--liquibase formatted sql
--changeset postgresto:fn-database_info runOnChange:true splitStatements:false logicalFilePath:functions/cumulative_changelog.xml
DO $extension$
BEGIN
  CREATE EXTENSION IF NOT EXISTS pg_stat_statements;
EXCEPTION
  WHEN insufficient_privilege OR undefined_file OR feature_not_supported THEN
    NULL;
END;
$extension$;

DROP FUNCTION IF EXISTS postgresto.database_info_query_stats();
CREATE OR REPLACE FUNCTION postgresto.database_info_query_stats(p_limit integer DEFAULT 100)
RETURNS jsonb
LANGUAGE plpgsql
STABLE
SECURITY DEFINER
SET search_path = public, pg_temp
AS $function$
DECLARE
  result jsonb;
BEGIN
  IF to_regclass('pg_stat_statements') IS NULL THEN
    RETURN '[]'::jsonb;
  END IF;

  EXECUTE $query$
    SELECT coalesce(jsonb_agg(row_to_json(r) ORDER BY r.total_exec_time_sec DESC), '[]'::jsonb)
    FROM (
      SELECT
        pr.rolname,
        pd.datname,
        (pss.total_exec_time / 1000)::numeric AS total_exec_time_sec,
        (pss.mean_exec_time / 1000)::numeric AS mean_exec_time_sec,
        pss.calls,
        pss.rows,
        pss.shared_blks_hit,
        pss.shared_blks_read,
        pss.shared_blks_dirtied,
        pss.shared_blk_read_time AS blk_read_time,
        pss.shared_blk_write_time AS blk_write_time,
        pss.temp_blks_read,
        pss.temp_blks_written,
        CASE
          WHEN char_length(pss.query) > 1000 THEN
            left(pss.query, 1000) || '... ' || (char_length(pss.query) - 1000)::text || ' symbols more'
          ELSE pss.query
        END AS query
      FROM pg_stat_statements pss
      JOIN pg_database pd ON pss.dbid = pd.oid
      JOIN pg_roles pr ON pss.userid = pr.oid
      WHERE pss.query NOT ILIKE '%database_info%'
      ORDER BY total_exec_time_sec DESC
      LIMIT $1
    ) r
  $query$ INTO result USING greatest(coalesce(p_limit, 100), 1);

  RETURN coalesce(result, '[]'::jsonb);
EXCEPTION
  WHEN undefined_table OR undefined_column OR object_not_in_prerequisite_state THEN
    RETURN '[]'::jsonb;
END;
$function$;

REVOKE ALL ON FUNCTION postgresto.database_info_query_stats(integer) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION postgresto.database_info_query_stats(integer) TO authenticated;
GRANT EXECUTE ON FUNCTION postgresto.database_info_query_stats(integer) TO postgres;

DROP FUNCTION IF EXISTS postgresto.database_info_query_reports();
CREATE OR REPLACE FUNCTION postgresto.database_info_query_reports(p_limit integer DEFAULT 100)
RETURNS jsonb
LANGUAGE plpgsql
VOLATILE
SECURITY DEFINER
SET search_path = public, pg_temp
AS $function$
DECLARE
  top_queries jsonb := '[]'::jsonb;
  worst_latency jsonb := '[]'::jsonb;
  heaviest_io jsonb := '[]'::jsonb;
  frequent_queries jsonb := '[]'::jsonb;
  worst_cache_hit jsonb := '[]'::jsonb;
  temp_file_usage jsonb := '[]'::jsonb;
BEGIN
  IF to_regclass('pg_stat_statements') IS NULL THEN
    RETURN jsonb_build_object(
      'top_queries', top_queries,
      'worst_latency', worst_latency,
      'heaviest_io', heaviest_io,
      'frequent_queries', frequent_queries,
      'worst_cache_hit', worst_cache_hit,
      'temp_file_usage', temp_file_usage
    );
  END IF;

  BEGIN
    EXECUTE $query$
      SELECT coalesce(jsonb_agg(row_to_json(r) ORDER BY r.total_ms DESC), '[]'::jsonb)
      FROM (
        SELECT
          queryid,
          calls,
          round(total_exec_time::numeric, 2) AS total_ms,
          round(mean_exec_time::numeric, 2) AS mean_ms,
          round(stddev_exec_time::numeric, 2) AS stddev_ms,
          rows,
          round((100 * total_exec_time / NULLIF(sum(total_exec_time) OVER (), 0))::numeric, 2) AS pct_total,
          round((100.0 * shared_blks_hit / NULLIF(shared_blks_hit + shared_blks_read, 0))::numeric, 2) AS hit_pct,
          CASE
            WHEN char_length(query) > 1000 THEN
              left(query, 1000) || '... ' || (char_length(query) - 1000)::text || ' symbols more'
            ELSE query
          END AS query
        FROM pg_stat_statements
        WHERE dbid = (SELECT oid FROM pg_database WHERE datname = current_database())
          AND query NOT LIKE '%pg_stat_statements%'
        ORDER BY total_exec_time DESC
        LIMIT $1
      ) r
    $query$ INTO top_queries USING greatest(coalesce(p_limit, 100), 1);

    EXECUTE $query$
      SELECT coalesce(jsonb_agg(row_to_json(r) ORDER BY r.mean_ms DESC), '[]'::jsonb)
      FROM (
        SELECT
          queryid,
          calls,
          round(mean_exec_time::numeric, 2) AS mean_ms,
          round(max_exec_time::numeric, 2) AS max_ms,
          round(total_exec_time::numeric, 2) AS total_ms,
          rows / GREATEST(calls, 1) AS rows_per_call,
          CASE
            WHEN char_length(query) > 1000 THEN
              left(query, 1000) || '... ' || (char_length(query) - 1000)::text || ' symbols more'
            ELSE query
          END AS query
        FROM pg_stat_statements
        WHERE calls > 50
          AND query NOT LIKE '%pg_stat_statements%'
        ORDER BY mean_exec_time DESC
        LIMIT $1
      ) r
    $query$ INTO worst_latency USING greatest(coalesce(p_limit, 100), 1);

    EXECUTE $query$
      SELECT coalesce(jsonb_agg(row_to_json(r) ORDER BY r.total_disk DESC), '[]'::jsonb)
      FROM (
        SELECT
          queryid,
          calls,
          ((shared_blks_hit + shared_blks_dirtied) * 8192::bigint) AS total_cache,
          ((shared_blks_read + shared_blks_written + temp_blks_written) * 8192::bigint) AS total_disk,
          (shared_blks_read * 8192::bigint) AS read_from_disk,
          (shared_blks_hit * 8192::bigint) AS read_from_cache,
          (shared_blks_dirtied * 8192::bigint) AS write_to_cache,
          ((shared_blks_written + temp_blks_written) * 8192::bigint) AS write_to_disk,
          (temp_blks_written * 8192::bigint) AS temp_written,
          CASE
            WHEN char_length(query) > 1000 THEN
              left(query, 1000) || '... ' || (char_length(query) - 1000)::text || ' symbols more'
            ELSE query
          END AS query
        FROM pg_stat_statements
        WHERE query NOT LIKE '%pg_stat_statements%'
        ORDER BY shared_blks_read + shared_blks_written + temp_blks_written DESC
        LIMIT $1
      ) r
    $query$ INTO heaviest_io USING greatest(coalesce(p_limit, 100), 1);

    EXECUTE $query$
      SELECT coalesce(jsonb_agg(row_to_json(r) ORDER BY r.calls DESC), '[]'::jsonb)
      FROM (
        SELECT
          queryid,
          calls,
          round(mean_exec_time::numeric, 2) AS mean_ms,
          round(total_exec_time::numeric, 2) AS total_ms,
          CASE
            WHEN char_length(query) > 1000 THEN
              left(query, 1000) || '... ' || (char_length(query) - 1000)::text || ' symbols more'
            ELSE query
          END AS query
        FROM pg_stat_statements
        WHERE query NOT LIKE '%pg_stat_statements%'
        ORDER BY calls DESC
        LIMIT $1
      ) r
    $query$ INTO frequent_queries USING greatest(coalesce(p_limit, 100), 1);

    EXECUTE $query$
      SELECT coalesce(jsonb_agg(row_to_json(r) ORDER BY r.hit_pct ASC), '[]'::jsonb)
      FROM (
        SELECT
          queryid,
          calls,
          round((100.0 * shared_blks_hit / NULLIF(shared_blks_hit + shared_blks_read, 0))::numeric, 2) AS hit_pct,
          (shared_blks_read * 8192::bigint) AS read_from_disk,
          CASE
            WHEN char_length(query) > 1000 THEN
              left(query, 1000) || '... ' || (char_length(query) - 1000)::text || ' symbols more'
            ELSE query
          END AS query
        FROM pg_stat_statements
        WHERE calls > 50
          AND shared_blks_hit + shared_blks_read > 0
          AND query NOT LIKE '%pg_stat_statements%'
        ORDER BY hit_pct ASC
        LIMIT $1
      ) r
    $query$ INTO worst_cache_hit USING greatest(coalesce(p_limit, 100), 1);

    EXECUTE $query$
      SELECT coalesce(jsonb_agg(row_to_json(r) ORDER BY r.temp_blks_written DESC), '[]'::jsonb)
      FROM (
        SELECT
          queryid,
          calls,
          (temp_blks_written * 8192::bigint) AS temp_written,
          (temp_blks_read * 8192::bigint) AS temp_read,
          round(mean_exec_time::numeric, 2) AS mean_ms,
          CASE
            WHEN char_length(query) > 1000 THEN
              left(query, 1000) || '... ' || (char_length(query) - 1000)::text || ' symbols more'
            ELSE query
          END AS query
        FROM pg_stat_statements
        WHERE temp_blks_written > 0
          AND query NOT LIKE '%pg_stat_statements%'
        ORDER BY temp_blks_written DESC
        LIMIT $1
      ) r
    $query$ INTO temp_file_usage USING greatest(coalesce(p_limit, 100), 1);
  EXCEPTION
    WHEN undefined_table OR undefined_column OR object_not_in_prerequisite_state THEN
      NULL;
  END;

  RETURN jsonb_build_object(
    'top_queries', top_queries,
    'worst_latency', worst_latency,
    'heaviest_io', heaviest_io,
    'frequent_queries', frequent_queries,
    'worst_cache_hit', worst_cache_hit,
    'temp_file_usage', temp_file_usage
  );
END;
$function$;

REVOKE ALL ON FUNCTION postgresto.database_info_query_reports(integer) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION postgresto.database_info_query_reports(integer) TO authenticated;
GRANT EXECUTE ON FUNCTION postgresto.database_info_query_reports(integer) TO postgres;

-- Heap compression is configured per column and has no compression level.
-- Measure the values that PostgreSQL actually compressed so this remains
-- useful when a column is configured for compression but some values do not
-- benefit from it.
CREATE OR REPLACE FUNCTION postgresto.database_info_heap_compression(p_relid oid)
RETURNS TABLE (
  compression text,
  compression_level integer,
  efficiency numeric,
  size_decompressed bigint
)
LANGUAGE plpgsql
STABLE
SECURITY DEFINER
SET search_path = pg_catalog, public, pg_temp
AS $function$
DECLARE
  configured_compression text;
  compressed_bytes bigint;
  decompressed_bytes bigint;
  stored_sum text;
  logical_sum text;
  attr record;
BEGIN
  SELECT string_agg(DISTINCT
           CASE a.attcompression
             WHEN 'l' THEN 'lz4'
             WHEN 'p' THEN 'pglz'
           END, ', ' ORDER BY
           CASE a.attcompression
             WHEN 'l' THEN 'lz4'
             WHEN 'p' THEN 'pglz'
           END)
    INTO configured_compression
  FROM pg_attribute a
  WHERE a.attrelid = p_relid
    AND a.attnum > 0
    AND NOT a.attisdropped
    AND a.attcompression IN ('l', 'p');

  IF configured_compression IS NULL THEN
    RETURN;
  END IF;

  stored_sum := '';
  logical_sum := '';
  FOR attr IN
    SELECT a.attname
    FROM pg_attribute a
    WHERE a.attrelid = p_relid
      AND a.attnum > 0
      AND NOT a.attisdropped
      AND a.attcompression IN ('l', 'p')
  LOOP
    stored_sum := stored_sum || CASE WHEN stored_sum = '' THEN '' ELSE ' + ' END ||
      format('coalesce(sum(pg_column_size(%1$I)) FILTER (WHERE pg_column_compression(%1$I) IS NOT NULL), 0)', attr.attname);
    logical_sum := logical_sum || CASE WHEN logical_sum = '' THEN '' ELSE ' + ' END ||
      format('coalesce(sum(octet_length(%1$I::text)) FILTER (WHERE pg_column_compression(%1$I) IS NOT NULL), 0)', attr.attname);
  END LOOP;

  EXECUTE format(
    'SELECT (%s)::bigint, (%s)::bigint FROM %s',
    stored_sum,
    logical_sum,
    p_relid::regclass
  ) INTO compressed_bytes, decompressed_bytes;

  RETURN QUERY SELECT
    configured_compression,
    NULL::integer,
    round(decompressed_bytes::numeric / nullif(compressed_bytes, 0), 2),
    coalesce(decompressed_bytes, 0);
END;
$function$;

REVOKE ALL ON FUNCTION postgresto.database_info_heap_compression(oid) FROM PUBLIC;

DROP FUNCTION IF EXISTS postgresto.database_info_tables();
CREATE OR REPLACE FUNCTION postgresto.database_info_tables(p_limit integer DEFAULT 100)
RETURNS jsonb
LANGUAGE plpgsql
STABLE
SECURITY DEFINER
SET search_path = public, pg_temp
AS $function$
DECLARE
  result jsonb;
  has_columnar boolean := to_regclass('columnar.options') IS NOT NULL
    AND to_regclass('columnar.chunk') IS NOT NULL;
  has_timescale boolean :=
    to_regprocedure('public.hypertable_size(regclass)') IS NOT NULL
    AND to_regprocedure('public.hypertable_compression_stats(regclass)') IS NOT NULL
    AND to_regclass('timescaledb_information.hypertables') IS NOT NULL;
  timescale_join text := $join$
    LEFT JOIN LATERAL (
      SELECT NULL::bigint AS total_size,
             NULL::bigint AS uncompressed_size,
             NULL::bigint AS compressed_size
    ) ts ON true
  $join$;
BEGIN
  IF has_timescale THEN
    timescale_join := $join$
      LEFT JOIN timescaledb_information.hypertables th
        ON th.hypertable_schema = t.schemaname
       AND th.hypertable_name = t.relname
      LEFT JOIN LATERAL (
        SELECT
          public.hypertable_size(t.relid::regclass)::bigint AS total_size,
          (SELECT stats.before_compression_total_bytes::bigint
           FROM public.hypertable_compression_stats(t.relid::regclass) stats) AS uncompressed_size,
          (SELECT stats.after_compression_total_bytes::bigint
           FROM public.hypertable_compression_stats(t.relid::regclass) stats) AS compressed_size
        WHERE th.hypertable_name IS NOT NULL
      ) ts ON true
    $join$;
  END IF;

  IF has_columnar THEN
    EXECUTE format($query$
      WITH columnar_stats AS (
        SELECT
          o.relation AS relid,
          o.compression::text AS compression,
          o.compression_level,
          round(
            sum(ch.value_decompressed_length)::numeric
              / nullif(sum(ch.value_stream_length), 0),
            2
          ) AS efficiency,
          coalesce(sum(ch.value_decompressed_length), 0)::bigint AS size_decompressed
        FROM columnar.options o
        LEFT JOIN columnar.chunk ch ON ch.relation = o.relation
        GROUP BY o.relation, o.compression, o.compression_level
      ), table_sizes AS (
        SELECT
          t.schemaname AS schema_name,
          t.relname AS table_name,
          CASE
            WHEN am.amname = 'columnar' THEN 'columnar'
            WHEN am.amname IS NULL OR am.amname = 'heap' THEN 'heap'
            ELSE am.amname::text
          END AS type,
          coalesce(cs.compression, hs.compression) AS compression,
          cs.compression_level,
          coalesce(cs.efficiency, hs.efficiency) AS efficiency,
          coalesce(cs.size_decompressed, hs.size_decompressed) AS size_decompressed,
          ts.total_size AS timescale_total_size,
          ts.uncompressed_size AS timescale_uncompressed_size,
          ts.compressed_size AS timescale_compressed_size,
          pg_total_relation_size(t.relid) AS size_total,
          c.reltuples::bigint AS row_count,
          coalesce(t.n_dead_tup, 0) AS n_dead_tup,
          pg_relation_size(t.relid) + pg_indexes_size(t.relid) AS size_data_index,
          pg_relation_size(t.relid) AS size_data,
          pg_indexes_size(t.relid) AS size_index,
          CASE
            WHEN c.reltoastrelid <> 0 THEN pg_total_relation_size(c.reltoastrelid)
            ELSE 0
          END AS size_toast,
          pg_total_relation_size(t.relid) - pg_relation_size(t.relid) - pg_indexes_size(t.relid) AS size_remains
        FROM pg_catalog.pg_stat_user_tables t
        LEFT JOIN pg_catalog.pg_class c ON c.oid = t.relid
        LEFT JOIN pg_catalog.pg_am am ON am.oid = c.relam
        LEFT JOIN columnar_stats cs ON cs.relid = t.relid
        LEFT JOIN LATERAL postgresto.database_info_heap_compression(t.relid) hs
          ON am.amname = 'heap'
        %s
      ), result_rows AS (
        SELECT * FROM table_sizes
        UNION ALL
        SELECT
          'TOTAL: ' || count(DISTINCT schema_name)::text,
          'TOTAL: ' || count(*)::text,
          NULL,
          NULL,
          NULL,
          NULL,
          sum(size_decompressed),
          sum(timescale_total_size),
          sum(timescale_uncompressed_size),
          sum(timescale_compressed_size),
          sum(size_total),
          sum(row_count),
          sum(n_dead_tup),
          sum(size_data_index),
          sum(size_data),
          sum(size_index),
          sum(size_toast),
          sum(size_remains)
        FROM table_sizes
        ORDER BY size_total DESC
        LIMIT greatest(coalesce($1, 100), 1)
      )
      SELECT coalesce(jsonb_agg(row_to_json(result_rows) ORDER BY result_rows.size_total DESC), '[]'::jsonb)
      FROM result_rows
    $query$, timescale_join) INTO result USING greatest(coalesce(p_limit, 100), 1);
  ELSE
    EXECUTE format($query$
      WITH table_sizes AS (
        SELECT
          t.schemaname AS schema_name,
          t.relname AS table_name,
          CASE
            WHEN am.amname = 'columnar' THEN 'columnar'
            WHEN am.amname IS NULL OR am.amname = 'heap' THEN 'heap'
            ELSE am.amname::text
          END AS type,
          hs.compression,
          hs.compression_level,
          hs.efficiency,
          hs.size_decompressed,
          ts.total_size AS timescale_total_size,
          ts.uncompressed_size AS timescale_uncompressed_size,
          ts.compressed_size AS timescale_compressed_size,
          pg_total_relation_size(t.relid) AS size_total,
          c.reltuples::bigint AS row_count,
          coalesce(t.n_dead_tup, 0) AS n_dead_tup,
          pg_relation_size(t.relid) + pg_indexes_size(t.relid) AS size_data_index,
          pg_relation_size(t.relid) AS size_data,
          pg_indexes_size(t.relid) AS size_index,
          CASE
            WHEN c.reltoastrelid <> 0 THEN pg_total_relation_size(c.reltoastrelid)
            ELSE 0
          END AS size_toast,
          pg_total_relation_size(t.relid) - pg_relation_size(t.relid) - pg_indexes_size(t.relid) AS size_remains
        FROM pg_catalog.pg_stat_user_tables t
        LEFT JOIN pg_catalog.pg_class c ON c.oid = t.relid
        LEFT JOIN pg_catalog.pg_am am ON am.oid = c.relam
        LEFT JOIN LATERAL postgresto.database_info_heap_compression(t.relid) hs
          ON am.amname = 'heap'
        %s
      ), result_rows AS (
        SELECT * FROM table_sizes
        UNION ALL
        SELECT
          'TOTAL: ' || count(DISTINCT schema_name)::text,
          'TOTAL: ' || count(*)::text,
          NULL,
          NULL,
          NULL,
          NULL,
          sum(size_decompressed),
          sum(timescale_total_size),
          sum(timescale_uncompressed_size),
          sum(timescale_compressed_size),
          sum(size_total),
          sum(row_count),
          sum(n_dead_tup),
          sum(size_data_index),
          sum(size_data),
          sum(size_index),
          sum(size_toast),
          sum(size_remains)
        FROM table_sizes
        ORDER BY size_total DESC
        LIMIT greatest(coalesce($1, 100), 1)
      )
      SELECT coalesce(jsonb_agg(row_to_json(result_rows) ORDER BY result_rows.size_total DESC), '[]'::jsonb)
      FROM result_rows
    $query$, timescale_join) INTO result USING greatest(coalesce(p_limit, 100), 1);
  END IF;

  RETURN coalesce(result, '[]'::jsonb);
EXCEPTION
  WHEN undefined_table OR undefined_column OR undefined_object
    OR object_not_in_prerequisite_state THEN
    RETURN '[]'::jsonb;
END;
$function$;

REVOKE ALL ON FUNCTION postgresto.database_info_tables(integer) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION postgresto.database_info_tables(integer) TO authenticated;
GRANT EXECUTE ON FUNCTION postgresto.database_info_tables(integer) TO postgres;

DROP FUNCTION IF EXISTS postgresto.database_info();
-- Remove the legacy sectional overload so PostgREST resolves p_limit uniquely.
DROP FUNCTION IF EXISTS postgresto.database_info(text);
CREATE OR REPLACE FUNCTION postgresto.database_info(p_limit integer DEFAULT 100)
RETURNS jsonb
LANGUAGE sql
VOLATILE
SECURITY DEFINER
SET search_path = public, pg_temp
AS $function$
WITH reports AS (
  SELECT postgresto.database_info_query_reports(p_limit) AS value
)
SELECT jsonb_build_object(
  'databases', (
    SELECT coalesce(jsonb_agg(row_to_json(rows) ORDER BY rows.size_bytes DESC), '[]'::jsonb)
    FROM (
      SELECT * FROM (
        WITH act AS (
          SELECT
            datid,
            count(*) AS connections,
            count(CASE WHEN state = 'active' THEN 1 END) AS active,
            count(CASE WHEN state = 'idle' THEN 1 END) AS idle,
            count(CASE WHEN state = 'idle in transaction' THEN 1 END) AS idle_in_tx,
            count(CASE WHEN wait_event_type = 'Lock' THEN 1 END) AS waiting_on_lock,
            max(CASE WHEN state = 'active' THEN now() - query_start END) AS longest_query,
            max(now() - xact_start) AS oldest_xact,
            string_agg(DISTINCT usename, ', ' ORDER BY usename) AS users,
            string_agg(DISTINCT nullif(application_name, ''), ', ' ORDER BY nullif(application_name, '')) AS apps
          FROM pg_catalog.pg_stat_activity
          WHERE datid IS NOT NULL
          GROUP BY datid
        ),
        base AS (
          SELECT
            d.datname AS database_name,
            pg_database_size(d.datname) AS size_bytes,
            coalesce(a.connections, 0) AS connections,
            coalesce(a.active, 0) AS active,
            coalesce(a.idle, 0) AS idle,
            coalesce(a.idle_in_tx, 0) AS idle_in_tx,
            coalesce(a.waiting_on_lock, 0) AS waiting_on_lock,
            a.longest_query,
            a.oldest_xact,
            coalesce(s.blks_hit, 0) AS blks_hit,
            coalesce(s.blks_read, 0) AS blks_read,
            coalesce(s.xact_commit, 0) AS xact_commit,
            coalesce(s.xact_rollback, 0) AS xact_rollback,
            coalesce(s.deadlocks, 0) AS deadlocks,
            coalesce(s.temp_files, 0) AS temp_files,
            coalesce(s.temp_bytes, 0) AS temp_bytes,
            coalesce(s.conflicts, 0) AS conflicts,
            age(d.datfrozenxid) AS xid_age,
            d.datconnlimit,
            coalesce(a.users, '') AS users,
            coalesce(a.apps, '') AS apps
          FROM pg_database d
          LEFT JOIN act a ON a.datid = d.oid
          LEFT JOIN pg_stat_database s ON s.datid = d.oid
        )
        SELECT
          database_name,
          size_bytes,
          users,
          connections,
          active,
          idle,
          idle_in_tx,
          deadlocks,
          longest_query,
          waiting_on_lock,
          oldest_xact,
          round(100.0 * blks_hit / nullif(blks_hit + blks_read, 0), 2) AS cache_hit_pct,
          xact_commit,
          xact_rollback,
          temp_files,
          pg_size_pretty(temp_bytes) AS temp_size,
          conflicts,
          xid_age,
          round(100.0 * xid_age / 2147483647, 2) AS wraparound_pct,
          datconnlimit,
          apps
        FROM base
        UNION ALL
        SELECT
          'TOTAL',
          sum(size_bytes),
          (SELECT coalesce(string_agg(DISTINCT usename, ', ' ORDER BY usename), '')
           FROM pg_catalog.pg_stat_activity
           WHERE datid IN (SELECT oid FROM pg_database)),
          sum(connections),
          sum(active),
          sum(idle),
          sum(idle_in_tx),
          sum(deadlocks),
          max(longest_query),
          sum(waiting_on_lock),
          max(oldest_xact),
          round(100.0 * sum(blks_hit) / nullif(sum(blks_hit + blks_read), 0), 2),
          sum(xact_commit),
          sum(xact_rollback),
          sum(temp_files),
          pg_size_pretty(sum(temp_bytes)::bigint),
          sum(conflicts),
          max(xid_age),
          round(100.0 * max(xid_age) / 2147483647, 2),
          NULL,
          (SELECT coalesce(string_agg(DISTINCT application_name, ', ' ORDER BY application_name), '')
           FROM pg_catalog.pg_stat_activity
           WHERE datid IN (SELECT oid FROM pg_database) AND application_name <> '')
        FROM base
      ) source_rows
      ORDER BY size_bytes DESC
      LIMIT greatest(coalesce(p_limit, 100), 1)
    ) rows
  ),
  'tables', postgresto.database_info_tables(p_limit),
  'files', (
    SELECT coalesce(jsonb_agg(row_to_json(rows) ORDER BY rows.file_size_bytes DESC), '[]'::jsonb)
    FROM (
      SELECT * FROM (
        SELECT
          n.nspname AS schema_name,
          c.relname AS relation_name,
          coalesce(
            index_ns.nspname || '.' || index_parent.relname,
            toast_ns.nspname || '.' || toast_parent.relname
          ) AS related_table,
          CASE c.relkind
            WHEN 'r' THEN 'table'
            WHEN 'm' THEN 'materialized view'
            WHEN 'i' THEN 'index'
            WHEN 't' THEN 'TOAST table'
            WHEN 'S' THEN 'sequence'
            ELSE c.relkind::text
          END AS relation_type,
          pg_relation_filepath(c.oid) ||
            CASE fork.file_fork
              WHEN 'main' THEN ''
              ELSE '_' || fork.file_fork
            END AS file_path,
          fork.file_fork,
          pg_relation_size(c.oid, fork.file_fork) AS file_size_bytes,
          ts.spcname AS tablespace
        FROM pg_class c
        JOIN pg_namespace n ON n.oid = c.relnamespace
        CROSS JOIN (VALUES ('main'::text), ('fsm'), ('vm'), ('init')) AS fork(file_fork)
        LEFT JOIN pg_index ix ON ix.indexrelid = c.oid
        LEFT JOIN pg_class index_parent ON index_parent.oid = ix.indrelid
        LEFT JOIN pg_namespace index_ns ON index_ns.oid = index_parent.relnamespace
        LEFT JOIN pg_class toast_parent ON toast_parent.reltoastrelid = c.oid
        LEFT JOIN pg_namespace toast_ns ON toast_ns.oid = toast_parent.relnamespace
        JOIN pg_database db ON db.datname = current_database()
        LEFT JOIN pg_tablespace ts
          ON ts.oid = coalesce(nullif(c.reltablespace, 0), db.dattablespace)
        WHERE c.relkind IN ('r', 'm', 'i', 't', 'S')
          AND n.nspname <> 'pg_catalog'
          AND n.nspname <> 'information_schema'
          AND n.nspname NOT LIKE 'pg_temp_%'
          AND n.nspname NOT LIKE 'pg_toast_temp_%'
      ) source_rows
      WHERE file_size_bytes > 0
      ORDER BY file_size_bytes DESC
      LIMIT greatest(coalesce(p_limit, 100), 1)
    ) rows
  ),
  'version', (SELECT jsonb_build_object('version', version())::jsonb),
  'dead_tuples', (
    SELECT coalesce(jsonb_agg(row_to_json(rows) ORDER BY rows.n_dead_tup DESC), '[]'::jsonb)
    FROM (
      SELECT * FROM (
        SELECT relname, n_live_tup, n_dead_tup
        FROM pg_stat_user_tables
        ORDER BY n_dead_tup DESC
      ) source_rows
      ORDER BY n_dead_tup DESC
      LIMIT greatest(coalesce(p_limit, 100), 1)
    ) rows
  ),
  'autovacuum', (
    SELECT coalesce(jsonb_agg(row_to_json(rows) ORDER BY rows.relname), '[]'::jsonb)
    FROM (
      SELECT * FROM (
        SELECT
          schemaname,
          relname,
          round(n_dead_tup::numeric / NULLIF(n_live_tup, 0) * 100) AS dead_pct,
          n_dead_tup,
          n_live_tup,
          autovacuum_count,
          last_vacuum,
          last_autovacuum,
          last_autoanalyze,
          last_analyze
        FROM pg_stat_all_tables
        WHERE n_live_tup > 0
      ) source_rows
      ORDER BY relname
      LIMIT greatest(coalesce(p_limit, 100), 1)
    ) rows
  ),
  'settings', (
    SELECT coalesce(jsonb_agg(row_to_json(rows) ORDER BY rows.name), '[]'::jsonb)
    FROM (
      SELECT *
      FROM pg_settings
      ORDER BY name
    ) rows
  ),
  'indexes', (
    SELECT coalesce(jsonb_agg(row_to_json(rows) ORDER BY rows.index_size DESC NULLS LAST), '[]'::jsonb)
    FROM (
      SELECT * FROM (
        WITH index_rows AS (
          SELECT
            i.relname AS index_name,
            pg_relation_size(i.oid) AS index_size,
            coalesce(s.idx_scan, 0) AS num_scans,
            n.nspname || '.' || t.relname AS table_name
          FROM pg_class t
          JOIN pg_index ix ON t.oid = ix.indrelid
          JOIN pg_class i ON i.oid = ix.indexrelid
          JOIN pg_namespace n ON n.oid = t.relnamespace
          LEFT JOIN pg_stat_user_indexes s ON s.indexrelid = i.oid
        )
        SELECT * FROM index_rows
        UNION ALL
        SELECT
          'TOTAL: ' || count(*)::text,
          sum(index_size),
          sum(num_scans),
          'TOTAL: ' || count(DISTINCT table_name)::text
        FROM index_rows
      ) source_rows
      ORDER BY index_size DESC NULLS LAST
      LIMIT greatest(coalesce(p_limit, 100), 1)
    ) rows
  ),
  'pg_stat_activity', (
    SELECT coalesce(jsonb_agg(row_to_json(rows) ORDER BY
      CASE
        WHEN rows.state = 'active' THEN 0
        WHEN rows.state = 'idle in transaction' THEN 1
        ELSE 2
      END,
      CASE
        WHEN rows.state = 'active' THEN rows.query_start
        WHEN rows.state = 'idle in transaction' THEN rows.xact_start
        ELSE NULL
      END ASC NULLS LAST,
      rows.query_start DESC NULLS LAST
    ), '[]'::jsonb)
    FROM (
      SELECT * FROM (
        SELECT
          state,
          CASE
            WHEN state = 'active' THEN now() - query_start              -- Time the current query has been running
            WHEN state = 'idle in transaction' THEN now() - xact_start  -- Time the open transaction has been held (possible lock/bloat risk)
            ELSE NULL                                                   -- Idle / other states: no meaningful duration
          END AS duration,  -- Computed: how long the backend has been busy or sitting in an open transaction
          CASE
            WHEN char_length(query) > 1000 THEN
              left(query, 1000) || '... ' || (char_length(query) - 1000)::text || ' symbols more'
            ELSE query
          END AS query,            -- Cap server-info query text at 1000 characters
          datname,                -- Name of the database this backend is connected to
          usename,                -- Name of the user (role) logged into this backend
          application_name,       -- Name set by the client app (e.g. via connection string or SET application_name)
          client_addr,            -- IP address of the connected client; NULL for Unix-socket connections or internal processes
          client_hostname,        -- Client hostname via reverse DNS lookup of client_addr; only populated if log_hostname is on
          client_port,            -- TCP port on the client side; -1 for Unix sockets
          backend_start,          -- When this backend process started (i.e. when the client connected)
          xact_start,             -- When the current transaction started; NULL if no transaction is open
          query_start,            -- When the current query started (or the last query started, if state is not 'active')
          state_change,           -- When the 'state' column last changed
          wait_event_type,        -- Category of what the backend is waiting on (Lock, LWLock, IO, Client, IPC, Timeout, etc.); NULL if not waiting
          wait_event,             -- Specific wait event name within that type (e.g. relation, transactionid, DataFileRead); NULL if not waiting
          query_id,               -- Internal hash identifying the query (PG 14+; requires compute_query_id enabled); joins to pg_stat_statements
          backend_type,           -- Kind of process: client backend, autovacuum worker, walsender, background writer, checkpointer, etc.
          pid,                    -- OS process ID of this backend; use with pg_cancel_backend(pid) / pg_terminate_backend(pid)
          datid,                  -- OID of the database this backend is connected to
          leader_pid,             -- PID of the parallel group leader if this is a parallel worker (PG 13+); NULL otherwise
          usesysid                -- OID of the user (role) logged into this backend
        FROM pg_stat_activity
        ORDER BY
          CASE                                                -- 1st sort key: bucket by state
            WHEN state = 'active' THEN 0                    -- Running queries first
            WHEN state = 'idle in transaction' THEN 1       -- Then open transactions doing nothing
            ELSE 2                                          -- Everything else (idle, etc.) last
          END,
          CASE                                                -- 2nd sort key: oldest first within each bucket
            WHEN state = 'active' THEN query_start          -- Active: longest-running at top
            WHEN state = 'idle in transaction' THEN xact_start  -- Idle in tx: longest-held at top
            ELSE NULL
          END ASC NULLS LAST,
          query_start DESC NULLS LAST                        -- 3rd sort key: most recent query first among the rest
      ) source_rows
      LIMIT greatest(coalesce(p_limit, 100), 1)
    ) rows
  ),
  'blocking_queries', (
    SELECT coalesce(jsonb_agg(row_to_json(rows) ORDER BY rows.started_at), '[]'::jsonb)
    FROM (
      SELECT * FROM (
        WITH blocked_processes AS (
          SELECT
            pid,
            unnest(pg_blocking_pids(pid)) AS blocked_by
          FROM pg_stat_activity
        ),
        blocking_queries AS (
          SELECT
            pid AS blocking_pid,
            CASE
              WHEN char_length(query) > 1000 THEN
                left(query, 1000) || '... ' || (char_length(query) - 1000)::text || ' symbols more'
              ELSE query
            END AS blocking_query,
            application_name AS blocking_application_name
          FROM pg_stat_activity
        )
        SELECT
          a.query_start AS started_at,
          now() - a.query_start AS duration,
          CASE
            WHEN char_length(a.query) > 1000 THEN
              left(a.query, 1000) || '... ' || (char_length(a.query) - 1000)::text || ' symbols more'
            ELSE a.query
          END AS query,
          a.pid,
          a.usename,
          a.datname,
          a.state,
          a.application_name,
          blocking_queries.blocking_query AS blocked_by_query,
          blocking_queries.blocking_application_name AS blocked_by_application_name
        FROM pg_stat_activity a
        LEFT JOIN blocked_processes
          ON a.pid = blocked_processes.pid
        LEFT JOIN blocking_queries
          ON blocked_processes.blocked_by = blocking_queries.blocking_pid
        WHERE a.state = 'active'
        ORDER BY started_at
      ) source_rows
      ORDER BY started_at
      LIMIT greatest(coalesce(p_limit, 100), 1)
    ) rows
  ),
  'query_stats', postgresto.database_info_query_stats(p_limit),
  'top_queries', reports.value->'top_queries',
  'worst_latency', reports.value->'worst_latency',
  'heaviest_io', reports.value->'heaviest_io',
  'frequent_queries', reports.value->'frequent_queries',
  'worst_cache_hit', reports.value->'worst_cache_hit',
  'temp_file_usage', reports.value->'temp_file_usage',
  'replication', (
    SELECT coalesce(jsonb_agg(row_to_json(rows) ORDER BY rows.application_name), '[]'::jsonb)
    FROM (
      SELECT * FROM (
        SELECT
          pid,
          usename,
          application_name,
          client_addr,
          client_hostname,
          state,
          sync_state,
          sync_priority,
          sent_lsn,
          write_lsn,
          flush_lsn,
          replay_lsn,
          write_lag,
          flush_lag,
          replay_lag
        FROM pg_stat_replication
      ) source_rows
      ORDER BY application_name
      LIMIT greatest(coalesce(p_limit, 100), 1)
    ) rows
  )
)
FROM reports
;
$function$;
REVOKE ALL ON FUNCTION postgresto.database_info(integer) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION postgresto.database_info(integer) TO authenticated;
GRANT EXECUTE ON FUNCTION postgresto.database_info(integer) TO postgres;

CREATE OR REPLACE FUNCTION postgresto.database_info_reset_stats()
RETURNS void
LANGUAGE sql
VOLATILE
SECURITY DEFINER
SET search_path = pg_catalog, pg_temp
AS $function$
  SELECT pg_stat_reset();
$function$;

REVOKE ALL ON FUNCTION postgresto.database_info_reset_stats() FROM PUBLIC;
GRANT EXECUTE ON FUNCTION postgresto.database_info_reset_stats() TO authenticated;
GRANT EXECUTE ON FUNCTION postgresto.database_info_reset_stats() TO postgres;

CREATE OR REPLACE FUNCTION postgresto.database_info_reset_query_stats()
RETURNS void
LANGUAGE plpgsql
VOLATILE
SECURITY DEFINER
SET search_path = pg_catalog, pg_temp
AS $function$
BEGIN
  IF to_regclass('public.pg_stat_statements') IS NULL THEN
    RAISE EXCEPTION 'pg_stat_statements is not installed';
  END IF;
  PERFORM public.pg_stat_statements_reset();
END;
$function$;

REVOKE ALL ON FUNCTION postgresto.database_info_reset_query_stats() FROM PUBLIC;
GRANT EXECUTE ON FUNCTION postgresto.database_info_reset_query_stats() TO authenticated;
GRANT EXECUTE ON FUNCTION postgresto.database_info_reset_query_stats() TO postgres;

-- execute grants for PostgREST RPC
