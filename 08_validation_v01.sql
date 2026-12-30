-- Cyclistic
-- Read only. Each section answers a different question.
-- Summer 2026: 92 days. Windows use local start hours and exclude the end hour.
WITH dates AS (
 SELECT CASE WHEN EXTRACT(ISODOW FROM DATE '2026-06-01'+i)>=6
             THEN 'Weekend' ELSE 'Weekday' END AS day_type,
        COUNT(*) AS days
 FROM generate_series(0,91) AS g(i) GROUP BY 1
), sites(site) AS (
 VALUES ('All'),('CHI01747'),('CHI00374'),('CHI00533'),('CHI01742'),('CHI01749')
), hourly AS (
 SELECT CASE WHEN EXTRACT(ISODOW FROM ride_date)>=6 THEN 'Weekend' ELSE 'Weekday' END AS day_type,
        start_hour, BTRIM(start_station_id::text) AS id,
        COUNT(*) FILTER (WHERE member_casual='casual') AS c,
        COUNT(*) FILTER (WHERE member_casual='member') AS m
 FROM clean.trips
 WHERE ride_date >= DATE '2026-06-01' AND ride_date < DATE '2026-09-01'
 GROUP BY 1,2,3
), buckets AS (
 -- Include unknown origins in All. The five individual sites are subsets.
 SELECT s.site,h.day_type,h.start_hour,SUM(h.c) AS c,SUM(h.m) AS m
 FROM hourly h JOIN sites s ON s.site='All' OR s.site=h.id
 GROUP BY 1,2,3
), windows AS (
 SELECT s.site,d.day_type,d.days,g.hr,
        COALESCE(SUM(b.c),0) AS c,COALESCE(SUM(b.m),0) AS m
 FROM sites s CROSS JOIN dates d CROSS JOIN generate_series(0,21) AS g(hr)
 LEFT JOIN buckets b ON b.site=s.site AND b.day_type=d.day_type
      AND b.start_hour BETWEEN g.hr AND g.hr+2
 GROUP BY 1,2,3,4
), ranked AS (
 SELECT *,DENSE_RANK() OVER (PARTITION BY site,day_type ORDER BY c DESC) AS pos
 FROM windows
), summer AS (
 SELECT SUM(c) AS c,SUM(m) AS m FROM buckets WHERE site='All' AND start_hour BETWEEN 0 AND 23
), flags AS (
 SELECT rideable_type::text AS bike,member_casual::text AS rider,COUNT(*) AS n,
        COUNT(*) FILTER (WHERE ride_interval < INTERVAL '1 minute') AS short_n,
        COUNT(*) FILTER (WHERE ride_interval >= INTERVAL '24 hours') AS long_n,
        COUNT(*) FILTER (WHERE duration_review) AS flagged,
        COUNT(*) FILTER (WHERE duration_review IS DISTINCT FROM
           (ride_interval < INTERVAL '1 minute' OR ride_interval >= INTERVAL '24 hours')) AS mismatch,
        ROUND(AVG(ride_duration_minutes) FILTER (WHERE NOT duration_review)::numeric,2) AS clean_avg
 FROM clean.trips GROUP BY 1,2
), labels AS (
 SELECT e.id,e.direction,e.label,COUNT(*) AS n
 FROM clean.trips t CROSS JOIN LATERAL (VALUES
 ('start',BTRIM(t.start_station_id::text),BTRIM(t.start_station_name::text)),
 ('end',BTRIM(t.end_station_id::text),BTRIM(t.end_station_name::text))
 ) AS e(direction,id,label)
 WHERE e.id IN ('CHI00299','CHI02366','CHI00517','CHI00511','CHI00551')
 GROUP BY 1,2,3
)
SELECT 'summer_window' AS section,site AS item,day_type AS segment,
       hr AS start_hour,hr+3 AS end_exclusive,days AS calendar_days,
       c AS casual_trips,m AS member_trips,ROUND(c/days,2) AS casual_per_day,
       pos AS casual_rank,NULL::bigint AS records,NULL::bigint AS under_1_min,
       NULL::bigint AS at_least_24_hr,NULL::bigint AS flagged_trips,
       NULL::numeric AS unflagged_mean_min,NULL::text AS station_label,
       CASE WHEN (SELECT c=1013243 AND m=1486522 FROM summer)
            THEN 'PASS' ELSE 'REVIEW' END AS check_result
FROM ranked WHERE pos<=3 OR hr IN (13,16)
UNION ALL
SELECT 'duration',bike,rider,NULL,NULL,NULL,NULL,NULL,NULL,NULL,n,short_n,long_n,flagged,clean_avg,NULL,
       CASE WHEN mismatch=0 AND SUM(n) OVER ()=6386021 AND SUM(flagged) OVER ()=164075
            THEN 'PASS' ELSE 'REVIEW' END
FROM flags
UNION ALL
SELECT 'station_label',id,direction,NULL,NULL,NULL,NULL,NULL,NULL,NULL,n,NULL,NULL,NULL,NULL,label,'INFO'
FROM labels
ORDER BY section,item,segment,casual_rank,start_hour,records DESC;
-- INFO rows show label frequencies for manual comparison. Overlapping windows share trips.

