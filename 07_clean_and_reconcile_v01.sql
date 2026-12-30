-- Cyclistic | Raju Dhami | Phase 3 | 07_clean_and_reconcile_v01.sql

BEGIN;
SET LOCAL search_path = pg_catalog, pg_temp;
SET LOCAL lock_timeout = '10s';
SET LOCAL ROLE cyclistic_owner;

DO $guard$
BEGIN
    IF current_database() <> 'cyclistic' OR current_user <> 'cyclistic_owner' THEN
        RAISE EXCEPTION 'Check database and owner role';
    END IF;
    IF to_regclass('staging.trips') IS NOT NULL OR to_regclass('clean.trips') IS NOT NULL
       OR EXISTS (SELECT 1 FROM audit.quality_results WHERE run_id = 'process_v01')
       OR EXISTS (SELECT 1 FROM audit.reconciliation_log WHERE run_id = 'process_v01') THEN
        RAISE EXCEPTION 'Output already exists. Inspect it without rerunning the build';
    END IF;
END;
$guard$;
LOCK TABLE audit.import_log, raw.trips IN SHARE MODE;

-- Keep a fixed reference for all 12 file checks. Check for files that are missing,
-- loaded twice or recorded with an unexpected count in the import log.
CREATE TEMP TABLE baseline (source_file text PRIMARY KEY, expected bigint) ON COMMIT DROP;
INSERT INTO baseline VALUES
    ('202512-divvy-tripdata.csv', 140534),
    ('202601-divvy-tripdata.csv', 137787),
    ('202602-divvy-tripdata.csv', 201450),
    ('202603-divvy-tripdata.csv', 317037),
    ('202604-divvy-tripdata.csv', 448252),
    ('202605-divvy-tripdata.csv', 653704),
    ('202606-divvy-tripdata.csv', 762550),
    ('202607-divvy-tripdata.csv', 869051),
    ('202608-divvy-tripdata.csv', 868191),
    ('202609-divvy-tripdata.csv', 770562),
    ('202610-divvy-tripdata.csv', 768705),
    ('202611-divvy-tripdata.csv', 448494);

DO $files$
BEGIN
    IF EXISTS (
        WITH actual AS (
            SELECT import_id, source_file, count(*) AS n
            FROM raw.trips GROUP BY import_id, source_file
        ), loaded AS (
            SELECT import_id, source_file, expected_rows, loaded_rows
            FROM audit.import_log WHERE load_status = 'loaded'
        )
        SELECT 1 FROM baseline AS b
        FULL JOIN (SELECT import_id, source_file, n, expected_rows, loaded_rows
                   FROM actual FULL JOIN loaded USING (import_id, source_file)) AS a
          ON b.source_file = a.source_file
        GROUP BY b.source_file, b.expected
        HAVING count(*) <> 1 OR b.expected IS NULL
            OR max(a.n) IS DISTINCT FROM b.expected
            OR max(a.expected_rows) IS DISTINCT FROM b.expected
            OR max(a.loaded_rows) IS DISTINCT FROM b.expected
    ) OR EXISTS (SELECT 1 FROM audit.import_log WHERE load_status = 'started') THEN
        RAISE EXCEPTION 'Review the raw file counts and import log before cleaning';
    END IF;
    RAISE NOTICE '07 | All 12 months verified. Preparing typed staging rows.';
END;
$files$;

-- 07. Mirror script 06 for blanks and timestamp parsing. No time zone is added.
-- Raw field values and the original file position stay in raw.trips.
CREATE TABLE staging.trips AS
WITH normalized AS (
    SELECT source_row_id, import_id, source_row_number,
        NULLIF(btrim(start_station_name, E' \t\n\r\f\013'), '') AS start_station_name,
        NULLIF(btrim(end_station_name, E' \t\n\r\f\013'), '') AS end_station_name,
        NULLIF(btrim(ride_id, E' \t\n\r\f\013'), '') AS ride_id,
        NULLIF(btrim(rideable_type, E' \t\n\r\f\013'), '') AS rideable_type,
        NULLIF(btrim(started_at, E' \t\n\r\f\013'), '') AS started_at,
        NULLIF(btrim(ended_at, E' \t\n\r\f\013'), '') AS ended_at,
        NULLIF(btrim(member_casual, E' \t\n\r\f\013'), '') AS member_casual,
        NULLIF(btrim(start_station_id, E' \t\n\r\f\013'), '') AS start_station_id,
        NULLIF(btrim(end_station_id, E' \t\n\r\f\013'), '') AS end_station_id,
        NULLIF(btrim(start_lat, E' \t\n\r\f\013'), '') AS start_lat,
        NULLIF(btrim(start_lng, E' \t\n\r\f\013'), '') AS start_lng,
        NULLIF(btrim(end_lat, E' \t\n\r\f\013'), '') AS end_lat,
        NULLIF(btrim(end_lng, E' \t\n\r\f\013'), '') AS end_lng,
        NULLIF(btrim(source_file, E' \t\n\r\f\013'), '') AS source_file
    FROM raw.trips
    OFFSET 0
),
-- 2. Validate the input before casting. For example, an impossible calendar
-- date produces NULL here and is counted below without aborting the query.
-- Treat timestamps as local clock readings. No time zone conversion.
parsed AS (
    SELECT source_row_id, import_id, source_row_number, start_station_name, end_station_name,
           ride_id COLLATE "C" AS ride_id, rideable_type, lower(member_casual) AS member_casual, start_station_id,
           end_station_id, source_file,
           CASE WHEN started_at ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2} ([01][0-9]|2[0-3]):[0-5][0-9]:[0-5][0-9]([.][0-9]+)?$'
                     AND pg_input_is_valid(started_at, 'timestamp')
                THEN started_at::timestamp END AS started_at,
           CASE WHEN ended_at ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2} ([01][0-9]|2[0-3]):[0-5][0-9]:[0-5][0-9]([.][0-9]+)?$'
                     AND pg_input_is_valid(ended_at, 'timestamp')
                THEN ended_at::timestamp END AS ended_at,
           start_lat::double precision AS start_lat, start_lng::double precision AS start_lng,
           end_lat::double precision AS end_lat, end_lng::double precision AS end_lng
    FROM normalized
)
SELECT p.*, ended_at - started_at AS ride_interval,
       left(source_file, 6) <> to_char(started_at, 'YYYYMM') AS month_mismatch,
       (started_at < timestamp '2025-12-01' OR started_at >= timestamp '2026-12-01') AS outside_period
FROM parsed AS p;
ALTER TABLE staging.trips ADD PRIMARY KEY (source_row_id);
ANALYZE staging.trips;

-- This snapshot has zero failures for the following checks. Stop on any drift
-- rather than silently introducing a new cleaning policy.
DO $profile$
BEGIN
    IF EXISTS (
        SELECT 1 FROM staging.trips
        WHERE ride_id IS NULL OR started_at IS NULL OR ended_at IS NULL
           OR member_casual IS NULL OR member_casual NOT IN ('casual','member')
           OR rideable_type IS NULL OR rideable_type NOT IN ('classic_bike','electric_bike')
           OR start_lat NOT BETWEEN -90 AND 90 OR end_lat NOT BETWEEN -90 AND 90
           OR start_lng NOT BETWEEN -180 AND 180 OR end_lng NOT BETWEEN -180 AND 180
           OR source_file IS NULL
    ) THEN
        RAISE EXCEPTION 'Profile changed. Review R001, R003, R004, R006, R007, R010, R011 or R012';
    END IF;
    IF (SELECT count(*) FROM staging.trips) <> 6386317
       OR (SELECT count(*) FROM staging.trips WHERE rideable_type = 'classic_bike') <> 1753387 THEN
        RAISE EXCEPTION 'Stage or bike counts differ from the CSV';
    END IF;
    RAISE NOTICE '08 | Checking repeated IDs and recording row-level flags.';
END;
$profile$;

-- 08. Compare all 13 unmodified source values, including NULLs and case.
-- The metadata fields are deliberately absent from the comparison.
CREATE TEMP TABLE pair_ids ON COMMIT DROP AS
SELECT ride_id, count(*) AS copies FROM staging.trips
GROUP BY ride_id HAVING count(*) > 1;
DO $pairs$
BEGIN
    IF (SELECT count(*) FROM pair_ids) <> 35 OR EXISTS (SELECT 1 FROM pair_ids WHERE copies <> 2) THEN
        RAISE EXCEPTION 'Expected exactly 35 repeated ride IDs with two rows each';
    END IF;
END;
$pairs$;
ANALYZE pair_ids;

CREATE TEMP TABLE pair_decision ON COMMIT DROP AS
WITH members AS MATERIALIZED (
    SELECT s.ride_id, s.source_row_id, s.source_file, s.source_row_number, s.month_mismatch
    FROM staging.trips AS s JOIN pair_ids USING (ride_id)
), payloads AS MATERIALIZED (
    SELECT m.*, jsonb_build_array(
        r.ride_id, r.rideable_type, r.started_at, r.ended_at,
        r.start_station_name, r.start_station_id, r.end_station_name, r.end_station_id,
        r.start_lat, r.start_lng, r.end_lat, r.end_lng,
        r.member_casual
    ) AS original_values
    FROM members AS m JOIN raw.trips AS r USING (source_row_id)
), ranked AS (
    SELECT p.*, row_number() OVER (
        PARTITION BY ride_id ORDER BY month_mismatch, source_file, source_row_number, source_row_id
    ) AS position_in_pair
    FROM payloads AS p
)
SELECT a.source_row_id,
       CASE WHEN a.original_values <> b.original_values THEN 'conflict'
            WHEN a.position_in_pair = 1 THEN 'preferred'
            ELSE 'surplus' END AS pair_status
FROM ranked AS a JOIN ranked AS b ON a.ride_id = b.ride_id AND a.source_row_id <> b.source_row_id;
ALTER TABLE pair_decision ADD PRIMARY KEY (source_row_id);
ANALYZE pair_decision;

-- One row can have multiple flags. Only nonzero profile rules need entries.
-- R010 and R011 here indicate missing coordinates. Out-of-range values stop above.
INSERT INTO audit.quality_results (run_id, source_row_id, rule_id, rule_version, failure_detail)
SELECT 'process_v01', s.source_row_id, v.rule_id, 'v01', v.detail
FROM staging.trips AS s LEFT JOIN pair_decision AS d USING (source_row_id)
CROSS JOIN LATERAL (VALUES
    ('R002', d.pair_status),
    ('R005', CASE WHEN s.ride_interval <= interval '0' THEN 'End at or before start' END),
    ('R008', CASE WHEN s.start_station_id IS NULL THEN 'Missing start station ID' END),
    ('R009', CASE WHEN s.end_station_id IS NULL THEN 'Missing end station ID' END),
    ('R010', CASE WHEN s.start_lat IS NULL OR s.end_lat IS NULL THEN 'Missing latitude' END),
    ('R011', CASE WHEN s.start_lng IS NULL OR s.end_lng IS NULL THEN 'Missing longitude' END),
    ('R013', CASE WHEN s.outside_period THEN 'Start outside study window' END),
    ('R014', CASE WHEN s.ride_interval > interval '0' AND s.ride_interval < interval '1 minute'
                  THEN 'Under one minute' WHEN s.ride_interval >= interval '24 hours' THEN 'At least 24 hours' END),
    ('R015', CASE WHEN s.month_mismatch THEN 'Start month differs from file' END)
) AS v(rule_id, detail)
WHERE v.detail IS NOT NULL;

DO $flags$
BEGIN
    IF EXISTS (
        WITH expected(rule_id, n) AS (VALUES ('R002',70),('R005',249),('R008',1305595),
            ('R009',1371680),('R010',5175),('R011',5175),('R013',12),('R014',164085),('R015',535)),
        observed AS (
            SELECT rule_id, count(*) AS actual FROM audit.quality_results
            WHERE run_id = 'process_v01' GROUP BY rule_id
        )
        SELECT 1 FROM expected FULL JOIN observed USING (rule_id) WHERE actual IS DISTINCT FROM n
    ) OR EXISTS (SELECT 1 FROM staging.trips WHERE ended_at = started_at)
      OR (SELECT count(*) FROM audit.quality_results WHERE run_id = 'process_v01'
          AND rule_id = 'R014' AND failure_detail = 'Under one minute') <> 159032 THEN
        RAISE EXCEPTION 'Recorded row-level flags differ from the supplied data profile';
    END IF;
    RAISE NOTICE '09 | Assigning one primary reason to each excluded source row.';
END;
$flags$;

-- 09. Prioritize R002, then R013, then R005. A preferred copy still has to
-- meet the period and duration rules. Both members of a conflict stay in raw.
INSERT INTO audit.excluded_records (run_id, source_row_id, primary_rule_id, decision_reason)
SELECT DISTINCT ON (source_row_id) run_id, source_row_id, rule_id,
       CASE WHEN rule_id = 'R002' AND failure_detail = 'conflict' THEN 'Conflicting pair held for review'
            WHEN rule_id = 'R002' THEN 'Surplus identical copy'
            ELSE failure_detail END
FROM audit.quality_results
WHERE run_id = 'process_v01' AND (rule_id IN ('R013','R005')
       OR (rule_id = 'R002' AND failure_detail IN ('surplus','conflict')))
ORDER BY source_row_id, CASE rule_id WHEN 'R002' THEN 1 WHEN 'R013' THEN 2 ELSE 3 END;
ANALYZE audit.excluded_records;

-- 10. Retain station gaps and duration tails. Measure station coverage for
-- each rider category before ranking stations. Keep duration in decimal minutes.
CREATE TABLE clean.trips AS
SELECT s.*, extract(epoch FROM s.ride_interval) / 60.0 AS ride_duration_minutes,
       s.started_at::date AS ride_date, date_trunc('month',s.started_at)::date AS ride_month,
       extract(hour FROM s.started_at)::smallint AS start_hour,
       extract(isodow FROM s.started_at)::smallint AS iso_weekday,
       extract(isodow FROM s.started_at) >= 6 AS is_weekend,
       CASE WHEN extract(month FROM s.started_at) IN (12,1,2) THEN 'Winter'
            WHEN extract(month FROM s.started_at) BETWEEN 3 AND 5 THEN 'Spring'
            WHEN extract(month FROM s.started_at) BETWEEN 6 AND 8 THEN 'Summer'
            ELSE 'Autumn' END AS season,
       s.ride_interval < interval '1 minute' OR s.ride_interval >= interval '24 hours' AS duration_review,
       s.start_station_id IS NOT NULL AND s.end_station_id IS NOT NULL AS has_station_pair,
       s.start_lat IS NOT NULL AND s.start_lng IS NOT NULL AND s.end_lat IS NOT NULL
           AND s.end_lng IS NOT NULL AS has_coordinate_pair
FROM staging.trips AS s
WHERE NOT EXISTS (
    SELECT 1 FROM audit.excluded_records AS e
    WHERE e.run_id = 'process_v01' AND e.source_row_id = s.source_row_id
);
ALTER TABLE clean.trips ADD PRIMARY KEY (source_row_id),
    ADD UNIQUE (ride_id), ALTER COLUMN ride_id SET NOT NULL,
    ADD CHECK (ended_at > started_at AND NOT outside_period);
ANALYZE clean.trips;

-- 11. Match by row identity. A missing row and an extra row must never cancel.
DO $identity$
BEGIN
    RAISE NOTICE '11 | Checking row identities and reconciling each source file.';
    IF EXISTS (
        SELECT 1
        FROM raw.trips AS r
        FULL JOIN clean.trips AS c USING (source_row_id)
        FULL JOIN (SELECT source_row_id FROM audit.excluded_records
                   WHERE run_id = 'process_v01') AS e USING (source_row_id)
        WHERE r.source_row_id IS NULL
           OR (c.source_row_id IS NULL) = (e.source_row_id IS NULL)
           OR (c.source_row_id IS NOT NULL AND c.import_id <> r.import_id)
    ) THEN
        RAISE EXCEPTION 'A raw row is missing, double counted or assigned to the wrong import';
    END IF;
END;
$identity$;

WITH by_file AS (
    SELECT import_id, count(*) AS raw_n FROM raw.trips GROUP BY import_id
), kept AS (
    SELECT import_id, count(*) AS kept_n FROM clean.trips GROUP BY import_id
), removed AS (
    SELECT r.import_id, count(*) AS excluded_n
    FROM audit.excluded_records AS e JOIN raw.trips AS r USING (source_row_id)
    WHERE e.run_id = 'process_v01' GROUP BY r.import_id
)
INSERT INTO audit.reconciliation_log
    (run_id, stage, import_id, raw_rows, retained_rows, excluded_rows)
SELECT 'process_v01', 'cleaning', import_id, sum(raw_n)::bigint,
       sum(coalesce(kept_n,0))::bigint, sum(coalesce(excluded_n,0))::bigint
FROM by_file LEFT JOIN kept USING (import_id) LEFT JOIN removed USING (import_id)
GROUP BY GROUPING SETS ((import_id), ());

DO $balance$
BEGIN
    IF (SELECT count(*) FROM audit.reconciliation_log
        WHERE run_id = 'process_v01' AND stage = 'cleaning' AND row_difference = 0) <> 13
       OR NOT EXISTS (
           SELECT 1 FROM audit.reconciliation_log
           WHERE run_id = 'process_v01' AND stage = 'cleaning' AND import_id IS NULL
             AND raw_rows = 6386317 AND retained_rows + excluded_rows = raw_rows
       ) THEN
        RAISE EXCEPTION 'File or annual reconciliation failed';
    END IF;
END;
$balance$;
COMMIT;

-- Repeatable report. Expect 13 rows. Save the Data Output grid as
-- 07_cleaning_summary_v01.csv. ALL is the total, not another month.
-- Exclusion columns are mutually exclusive. The conflict count is in rows.
WITH reasons AS (
    SELECT r.import_id,
           count(*) FILTER (WHERE e.decision_reason = 'Surplus identical copy') AS identical_surplus,
           count(*) FILTER (WHERE e.decision_reason = 'Conflicting pair held for review') AS conflict_rows,
           count(*) FILTER (WHERE e.primary_rule_id = 'R013') AS outside_period,
           count(*) FILTER (WHERE e.primary_rule_id = 'R005') AS invalid_duration
    FROM audit.excluded_records AS e JOIN raw.trips AS r USING (source_row_id)
    WHERE e.run_id = 'process_v01'
    GROUP BY GROUPING SETS ((r.import_id), ())
), coverage AS (
    SELECT import_id, count(*) FILTER (WHERE duration_review) AS duration_flags_kept,
           count(*) FILTER (WHERE month_mismatch) AS month_flags_kept,
           count(*) FILTER (WHERE member_casual = 'casual') AS casual_trips,
           count(*) FILTER (WHERE member_casual = 'member') AS member_trips,
           count(*) FILTER (WHERE member_casual = 'casual' AND has_station_pair) AS casual_with_pair,
           count(*) FILTER (WHERE member_casual = 'member' AND has_station_pair) AS member_with_pair,
           count(*) FILTER (WHERE has_coordinate_pair) AS complete_coordinates
    FROM clean.trips
    GROUP BY GROUPING SETS ((import_id), ())
)
SELECT coalesce(i.source_file,'ALL') AS source_file,
       b.raw_rows, b.retained_rows, b.excluded_rows, b.row_difference,
       coalesce(x.identical_surplus,0) AS identical_surplus,
       coalesce(x.conflict_rows,0) AS conflict_rows,
       coalesce(x.outside_period,0) AS outside_period,
       coalesce(x.invalid_duration,0) AS invalid_duration,
       c.duration_flags_kept, c.month_flags_kept,
       c.casual_trips, c.member_trips, c.casual_with_pair, c.member_with_pair, c.complete_coordinates
FROM audit.reconciliation_log AS b
LEFT JOIN audit.import_log AS i ON b.import_id = i.import_id
LEFT JOIN reasons AS x ON x.import_id IS NOT DISTINCT FROM b.import_id
LEFT JOIN coverage AS c ON c.import_id IS NOT DISTINCT FROM b.import_id
WHERE b.run_id = 'process_v01' AND b.stage = 'cleaning'
ORDER BY i.source_file NULLS FIRST;
