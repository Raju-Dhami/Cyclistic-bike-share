-- Cyclistic | Raju Dhami | ANALYZE | December 2025 through November 2026
-- Question 1. How do trip volume and typical trip duration differ by rider group?
-- Each record is a trip. Individual ride frequency cannot be measured without
-- a stable customer identifier. Use the trip counts to compare group volumes.
-- The main comparison includes all retained trips. The second calculation
-- leaves out flagged durations to see whether they change the conclusion.

WITH rider_stats AS (
    SELECT
        member_casual AS rider_type,
        COUNT(*) AS trips,
        AVG(ride_duration_minutes) AS mean_min,
        -- The 50th percentile is the median trip length.
        PERCENTILE_CONT(0.5) WITHIN GROUP (
            ORDER BY ride_duration_minutes::double precision
        ) AS median_min,

        -- FILTER changes only this measure. The main comparison remains intact.
        COUNT(*) FILTER (WHERE ride_interval < INTERVAL '1 minute') AS under_1_min,
        COUNT(*) FILTER (WHERE ride_interval >= INTERVAL '24 hours') AS at_least_24_hr,
        COUNT(*) FILTER (WHERE NOT duration_review) AS unflagged_trips,
        AVG(ride_duration_minutes) FILTER (WHERE NOT duration_review) AS unflagged_mean_min,
        PERCENTILE_CONT(0.5) WITHIN GROUP (
            ORDER BY ride_duration_minutes::double precision
        ) FILTER (WHERE NOT duration_review) AS unflagged_median_min
    FROM clean.trips
    GROUP BY member_casual
)
SELECT
    rider_type,
    trips,
    -- SUM OVER reads both groups to give each row the same denominator.
    ROUND(100.0 * trips / NULLIF(SUM(trips) OVER (), 0), 2) AS trip_share_pct,
    ROUND(mean_min, 2) AS mean_minutes,
    ROUND(median_min::numeric, 2) AS median_minutes,
    under_1_min,
    at_least_24_hr,
    ROUND(100.0 * (under_1_min + at_least_24_hr) / NULLIF(trips, 0), 2) AS flagged_pct,
    unflagged_trips,
    ROUND(unflagged_mean_min, 2) AS unflagged_mean_minutes,
    ROUND(unflagged_median_min::numeric, 2) AS unflagged_median_minutes,
    CASE
        WHEN SUM(trips) OVER () = 6386021
         AND SUM(under_1_min + at_least_24_hr) OVER () = 164075
         AND trips = under_1_min + at_least_24_hr + unflagged_trips
         AND ((rider_type = 'casual' AND trips = 2268004)
           OR (rider_type = 'member' AND trips = 4118017))
        THEN 'PASS' ELSE 'REVIEW'
    END AS count_check
FROM rider_stats
ORDER BY rider_type;
