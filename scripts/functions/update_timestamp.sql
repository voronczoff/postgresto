--liquibase formatted sql
--changeset postgresto:fn-update_timestamp runOnChange:true splitStatements:false logicalFilePath:functions/cumulative_changelog.xml
-- Preserve the instant for timestamptz, and the UTC wall time for legacy timestamps.

CREATE OR REPLACE FUNCTION postgresto.update_timestamp()
RETURNS trigger
LANGUAGE plpgsql
AS $function$
BEGIN
    IF pg_typeof(NEW.updated_at) = 'timestamp with time zone'::regtype THEN
        NEW.updated_at := now();
    ELSE
        NEW.updated_at := now() AT TIME ZONE 'UTC';
    END IF;
    RETURN NEW;
END;
$function$;
