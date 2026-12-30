-- Run with trace_report.py. Use logcat markers for guests without android_logs.
-- Limit all results to this game's isolated benchmark package. No raw logs.
WITH lab AS (
    SELECT upid FROM process WHERE name = 'com.kivrimkargo.lab.benchmark' AND pid = __PID__
), states AS (
    SELECT s.ts, s.ts + s.dur AS stop_ns, s.state, t.utid,
           CASE WHEN t.is_main_thread THEN 'main'
                WHEN t.name GLOB 'GLThread*' THEN 'GLThread'
                WHEN t.name = 'AudioTrack' THEN 'AudioTrack' END AS role
    FROM thread_state s JOIN thread t USING(utid) JOIN lab USING(upid)
    WHERE s.dur > 0
), external(label, epoch_ns, ns) AS (
    VALUES __VALUES__
), clocks AS (
    SELECT label, ns, epoch_ns + (ts-clock_value) AS stop_ns,
           row_number() OVER (PARTITION BY label ORDER BY abs(epoch_ns-clock_value)) AS rn
    FROM external CROSS JOIN clock_snapshot WHERE clock_name = 'REALTIME'
), markers AS (
    SELECT * FROM clocks WHERE rn=1 AND stop_ns <= trace_end()
), spans AS (
    SELECT 'trace' AS label, trace_start() AS begin_ns, trace_end() AS end_ns
    UNION ALL
    SELECT label, stop_ns - ns, stop_ns FROM markers
    WHERE stop_ns - ns >= trace_start()
), overlap AS (
    SELECT p.label, s.role, s.utid, s.state,
           min(s.stop_ns, p.end_ns) - max(s.ts, p.begin_ns) AS ns
    FROM states s JOIN spans p ON s.ts < p.end_ns AND s.stop_ns > p.begin_ns
    WHERE role IS NOT NULL
), metrics AS (
    SELECT label, role, utid,
           sum(CASE WHEN state = 'Running' THEN ns ELSE 0 END) AS running,
           sum(CASE WHEN state IN ('R','R+') THEN ns ELSE 0 END) AS ready,
           max(CASE WHEN state IN ('R','R+') THEN ns ELSE 0 END) AS longest
    FROM overlap GROUP BY label, role, utid
), ranked AS (
    SELECT *, row_number() OVER (PARTITION BY label, role ORDER BY running DESC) AS rn FROM metrics
)
SELECT label, role, round(running / 1e6, 3) AS cpu_ms,
       round(ready / 1e6, 3) AS ready_ms, round(longest / 1e6, 3) AS longest_ready_ms
FROM ranked
WHERE rn = 1 ORDER BY role, label;
