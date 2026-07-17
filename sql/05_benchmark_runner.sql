-- =============================================================================
-- 05_benchmark_runner.sql  –  Timing harness (3 trials per function version)
-- =============================================================================
-- How it works
-- ------------
-- 1. Run each benchmark query (COUNT forces full materialisation of UDF output).
-- 2. Immediately capture elapsed_ms from SNOWFLAKE.ACCOUNT_USAGE.QUERY_HISTORY.
-- 3. INSERT the timing into BENCHMARK_RESULTS.
-- 4. Repeat 3 times per (use_case, version) to average out variance.
-- 5. The final SELECT pivots results into a blog-ready comparison table.
--
-- NOTE: ACCOUNT_USAGE.QUERY_HISTORY has a 45-minute latency SLA.  If the final
-- SELECT returns 0 rows immediately after running, wait a few minutes and retry.
-- For real-time capture use INFORMATION_SCHEMA.QUERY_HISTORY_BY_SESSION with
-- RESULT_LIMIT set high enough to include all benchmark queries.
--
-- Run time: ~5-10 minutes on an XS warehouse (all 24 timed queries).
-- =============================================================================

-- ── Helper: wipe previous results for a clean run (optional) ─────────────────
-- TRUNCATE TABLE BENCHMARK_RESULTS;

-- =============================================================================
-- UC1 – JSON Flattening (10 K documents, ~190 K leaf nodes emitted)
-- =============================================================================

-- ── 3.10 × 3 trials ──────────────────────────────────────────────────────────
SELECT COUNT(*) FROM (
    WITH j AS (SELECT OBJECT_CONSTRUCT('id',(SEQ4())::INT,'user',OBJECT_CONSTRUCT('name','u_'||(SEQ4()%1000)::VARCHAR,'email','u'||(SEQ4()%1000)::VARCHAR||'@co.com','profile',OBJECT_CONSTRUCT('age',25+(SEQ4()%40),'loc',OBJECT_CONSTRUCT('city','C_'||(SEQ4()%100)::VARCHAR,'country','US','zip','1'||LPAD((SEQ4()%9999)::VARCHAR,4,'0')))),'events',ARRAY_CONSTRUCT(OBJECT_CONSTRUCT('type','click','page','/home','ms',(SEQ4()%9999)::INT),OBJECT_CONSTRUCT('type','view','page','/product','ms',(SEQ4()%9999)::INT),OBJECT_CONSTRUCT('type','purchase','page','/checkout','amount',(SEQ4()%500)::INT)),'metadata',OBJECT_CONSTRUCT('source','web','version','2.1','active',TRUE))::VARCHAR AS js FROM TABLE(GENERATOR(ROWCOUNT=>10000)))
    SELECT f.path FROM j, TABLE(FLATTEN_JSON_V310(j.js)) f
); -- trial 1
INSERT INTO BENCHMARK_RESULTS(use_case,runtime_ver,run_num,row_count,elapsed_ms) SELECT 'JSON_Flattening','3.10',1,10000,total_elapsed_time FROM TABLE(INFORMATION_SCHEMA.QUERY_HISTORY_BY_SESSION(RESULT_LIMIT=>5)) WHERE query_type='SELECT' AND query_text ILIKE '%FLATTEN_JSON_V310%' AND execution_status='SUCCESS' ORDER BY start_time DESC LIMIT 1;

SELECT COUNT(*) FROM (
    WITH j AS (SELECT OBJECT_CONSTRUCT('id',(SEQ4())::INT,'user',OBJECT_CONSTRUCT('name','u_'||(SEQ4()%1000)::VARCHAR,'email','u'||(SEQ4()%1000)::VARCHAR||'@co.com','profile',OBJECT_CONSTRUCT('age',25+(SEQ4()%40),'loc',OBJECT_CONSTRUCT('city','C_'||(SEQ4()%100)::VARCHAR,'country','US','zip','1'||LPAD((SEQ4()%9999)::VARCHAR,4,'0')))),'events',ARRAY_CONSTRUCT(OBJECT_CONSTRUCT('type','click','page','/home','ms',(SEQ4()%9999)::INT),OBJECT_CONSTRUCT('type','view','page','/product','ms',(SEQ4()%9999)::INT),OBJECT_CONSTRUCT('type','purchase','page','/checkout','amount',(SEQ4()%500)::INT)),'metadata',OBJECT_CONSTRUCT('source','web','version','2.1','active',TRUE))::VARCHAR AS js FROM TABLE(GENERATOR(ROWCOUNT=>10000)))
    SELECT f.path FROM j, TABLE(FLATTEN_JSON_V310(j.js)) f
); -- trial 2
INSERT INTO BENCHMARK_RESULTS(use_case,runtime_ver,run_num,row_count,elapsed_ms) SELECT 'JSON_Flattening','3.10',2,10000,total_elapsed_time FROM TABLE(INFORMATION_SCHEMA.QUERY_HISTORY_BY_SESSION(RESULT_LIMIT=>5)) WHERE query_type='SELECT' AND query_text ILIKE '%FLATTEN_JSON_V310%' AND execution_status='SUCCESS' ORDER BY start_time DESC LIMIT 1;

SELECT COUNT(*) FROM (
    WITH j AS (SELECT OBJECT_CONSTRUCT('id',(SEQ4())::INT,'user',OBJECT_CONSTRUCT('name','u_'||(SEQ4()%1000)::VARCHAR,'email','u'||(SEQ4()%1000)::VARCHAR||'@co.com','profile',OBJECT_CONSTRUCT('age',25+(SEQ4()%40),'loc',OBJECT_CONSTRUCT('city','C_'||(SEQ4()%100)::VARCHAR,'country','US','zip','1'||LPAD((SEQ4()%9999)::VARCHAR,4,'0')))),'events',ARRAY_CONSTRUCT(OBJECT_CONSTRUCT('type','click','page','/home','ms',(SEQ4()%9999)::INT),OBJECT_CONSTRUCT('type','view','page','/product','ms',(SEQ4()%9999)::INT),OBJECT_CONSTRUCT('type','purchase','page','/checkout','amount',(SEQ4()%500)::INT)),'metadata',OBJECT_CONSTRUCT('source','web','version','2.1','active',TRUE))::VARCHAR AS js FROM TABLE(GENERATOR(ROWCOUNT=>10000)))
    SELECT f.path FROM j, TABLE(FLATTEN_JSON_V310(j.js)) f
); -- trial 3
INSERT INTO BENCHMARK_RESULTS(use_case,runtime_ver,run_num,row_count,elapsed_ms) SELECT 'JSON_Flattening','3.10',3,10000,total_elapsed_time FROM TABLE(INFORMATION_SCHEMA.QUERY_HISTORY_BY_SESSION(RESULT_LIMIT=>5)) WHERE query_type='SELECT' AND query_text ILIKE '%FLATTEN_JSON_V310%' AND execution_status='SUCCESS' ORDER BY start_time DESC LIMIT 1;

-- ── 3.14 × 3 trials ──────────────────────────────────────────────────────────
SELECT COUNT(*) FROM (
    WITH j AS (SELECT OBJECT_CONSTRUCT('id',(SEQ4())::INT,'user',OBJECT_CONSTRUCT('name','u_'||(SEQ4()%1000)::VARCHAR,'email','u'||(SEQ4()%1000)::VARCHAR||'@co.com','profile',OBJECT_CONSTRUCT('age',25+(SEQ4()%40),'loc',OBJECT_CONSTRUCT('city','C_'||(SEQ4()%100)::VARCHAR,'country','US','zip','1'||LPAD((SEQ4()%9999)::VARCHAR,4,'0')))),'events',ARRAY_CONSTRUCT(OBJECT_CONSTRUCT('type','click','page','/home','ms',(SEQ4()%9999)::INT),OBJECT_CONSTRUCT('type','view','page','/product','ms',(SEQ4()%9999)::INT),OBJECT_CONSTRUCT('type','purchase','page','/checkout','amount',(SEQ4()%500)::INT)),'metadata',OBJECT_CONSTRUCT('source','web','version','2.1','active',TRUE))::VARCHAR AS js FROM TABLE(GENERATOR(ROWCOUNT=>10000)))
    SELECT f.path FROM j, TABLE(FLATTEN_JSON_V314(j.js)) f
); -- trial 1
INSERT INTO BENCHMARK_RESULTS(use_case,runtime_ver,run_num,row_count,elapsed_ms) SELECT 'JSON_Flattening','3.14',1,10000,total_elapsed_time FROM TABLE(INFORMATION_SCHEMA.QUERY_HISTORY_BY_SESSION(RESULT_LIMIT=>5)) WHERE query_type='SELECT' AND query_text ILIKE '%FLATTEN_JSON_V314%' AND execution_status='SUCCESS' ORDER BY start_time DESC LIMIT 1;

SELECT COUNT(*) FROM (
    WITH j AS (SELECT OBJECT_CONSTRUCT('id',(SEQ4())::INT,'user',OBJECT_CONSTRUCT('name','u_'||(SEQ4()%1000)::VARCHAR,'email','u'||(SEQ4()%1000)::VARCHAR||'@co.com','profile',OBJECT_CONSTRUCT('age',25+(SEQ4()%40),'loc',OBJECT_CONSTRUCT('city','C_'||(SEQ4()%100)::VARCHAR,'country','US','zip','1'||LPAD((SEQ4()%9999)::VARCHAR,4,'0')))),'events',ARRAY_CONSTRUCT(OBJECT_CONSTRUCT('type','click','page','/home','ms',(SEQ4()%9999)::INT),OBJECT_CONSTRUCT('type','view','page','/product','ms',(SEQ4()%9999)::INT),OBJECT_CONSTRUCT('type','purchase','page','/checkout','amount',(SEQ4()%500)::INT)),'metadata',OBJECT_CONSTRUCT('source','web','version','2.1','active',TRUE))::VARCHAR AS js FROM TABLE(GENERATOR(ROWCOUNT=>10000)))
    SELECT f.path FROM j, TABLE(FLATTEN_JSON_V314(j.js)) f
); -- trial 2
INSERT INTO BENCHMARK_RESULTS(use_case,runtime_ver,run_num,row_count,elapsed_ms) SELECT 'JSON_Flattening','3.14',2,10000,total_elapsed_time FROM TABLE(INFORMATION_SCHEMA.QUERY_HISTORY_BY_SESSION(RESULT_LIMIT=>5)) WHERE query_type='SELECT' AND query_text ILIKE '%FLATTEN_JSON_V314%' AND execution_status='SUCCESS' ORDER BY start_time DESC LIMIT 1;

SELECT COUNT(*) FROM (
    WITH j AS (SELECT OBJECT_CONSTRUCT('id',(SEQ4())::INT,'user',OBJECT_CONSTRUCT('name','u_'||(SEQ4()%1000)::VARCHAR,'email','u'||(SEQ4()%1000)::VARCHAR||'@co.com','profile',OBJECT_CONSTRUCT('age',25+(SEQ4()%40),'loc',OBJECT_CONSTRUCT('city','C_'||(SEQ4()%100)::VARCHAR,'country','US','zip','1'||LPAD((SEQ4()%9999)::VARCHAR,4,'0')))),'events',ARRAY_CONSTRUCT(OBJECT_CONSTRUCT('type','click','page','/home','ms',(SEQ4()%9999)::INT),OBJECT_CONSTRUCT('type','view','page','/product','ms',(SEQ4()%9999)::INT),OBJECT_CONSTRUCT('type','purchase','page','/checkout','amount',(SEQ4()%500)::INT)),'metadata',OBJECT_CONSTRUCT('source','web','version','2.1','active',TRUE))::VARCHAR AS js FROM TABLE(GENERATOR(ROWCOUNT=>10000)))
    SELECT f.path FROM j, TABLE(FLATTEN_JSON_V314(j.js)) f
); -- trial 3
INSERT INTO BENCHMARK_RESULTS(use_case,runtime_ver,run_num,row_count,elapsed_ms) SELECT 'JSON_Flattening','3.14',3,10000,total_elapsed_time FROM TABLE(INFORMATION_SCHEMA.QUERY_HISTORY_BY_SESSION(RESULT_LIMIT=>5)) WHERE query_type='SELECT' AND query_text ILIKE '%FLATTEN_JSON_V314%' AND execution_status='SUCCESS' ORDER BY start_time DESC LIMIT 1;

-- =============================================================================
-- UC2 – Datetime Parser (100 K rows, 8 rotating format types)
-- =============================================================================

-- ── 3.10 × 3 trials ──────────────────────────────────────────────────────────
SELECT COUNT(*) FROM (WITH dt AS (SELECT CASE(SEQ4()%8) WHEN 0 THEN TO_VARCHAR(DATEADD(day,(SEQ4()%1000),'2020-01-01'),'YYYY-MM-DD"T"HH24:MI:SS"Z"') WHEN 1 THEN TO_VARCHAR(DATEADD(day,(SEQ4()%1000),'2020-01-01'),'YYYY-MM-DD HH24:MI:SS') WHEN 2 THEN TO_VARCHAR(DATEADD(day,(SEQ4()%1000),'2020-01-01'),'MM/DD/YYYY') WHEN 3 THEN TO_VARCHAR(DATEADD(day,(SEQ4()%1000),'2020-01-01'),'MM/DD/YYYY HH24:MI:SS') WHEN 4 THEN TO_VARCHAR(DATEADD(day,(SEQ4()%1000),'2020-01-01'),'MMMM DD, YYYY') WHEN 5 THEN TO_VARCHAR(DATEADD(day,(SEQ4()%1000),'2020-01-01'),'DD-MM-YYYY') WHEN 6 THEN (DATEDIFF(second,'1970-01-01',DATEADD(day,(SEQ4()%1000),'2020-01-01')))::VARCHAR ELSE TO_VARCHAR(DATEADD(day,(SEQ4()%1000),'2020-01-01'),'YYYY-MM-DD') END AS raw_dt FROM TABLE(GENERATOR(ROWCOUNT=>100000))) SELECT PARSE_DATETIME_V310(raw_dt) FROM dt); -- trial 1
INSERT INTO BENCHMARK_RESULTS(use_case,runtime_ver,run_num,row_count,elapsed_ms) SELECT 'Datetime_Parser','3.10',1,100000,total_elapsed_time FROM TABLE(INFORMATION_SCHEMA.QUERY_HISTORY_BY_SESSION(RESULT_LIMIT=>5)) WHERE query_type='SELECT' AND query_text ILIKE '%PARSE_DATETIME_V310%' AND execution_status='SUCCESS' ORDER BY start_time DESC LIMIT 1;

SELECT COUNT(*) FROM (WITH dt AS (SELECT CASE(SEQ4()%8) WHEN 0 THEN TO_VARCHAR(DATEADD(day,(SEQ4()%1000),'2020-01-01'),'YYYY-MM-DD"T"HH24:MI:SS"Z"') WHEN 1 THEN TO_VARCHAR(DATEADD(day,(SEQ4()%1000),'2020-01-01'),'YYYY-MM-DD HH24:MI:SS') WHEN 2 THEN TO_VARCHAR(DATEADD(day,(SEQ4()%1000),'2020-01-01'),'MM/DD/YYYY') WHEN 3 THEN TO_VARCHAR(DATEADD(day,(SEQ4()%1000),'2020-01-01'),'MM/DD/YYYY HH24:MI:SS') WHEN 4 THEN TO_VARCHAR(DATEADD(day,(SEQ4()%1000),'2020-01-01'),'MMMM DD, YYYY') WHEN 5 THEN TO_VARCHAR(DATEADD(day,(SEQ4()%1000),'2020-01-01'),'DD-MM-YYYY') WHEN 6 THEN (DATEDIFF(second,'1970-01-01',DATEADD(day,(SEQ4()%1000),'2020-01-01')))::VARCHAR ELSE TO_VARCHAR(DATEADD(day,(SEQ4()%1000),'2020-01-01'),'YYYY-MM-DD') END AS raw_dt FROM TABLE(GENERATOR(ROWCOUNT=>100000))) SELECT PARSE_DATETIME_V310(raw_dt) FROM dt); -- trial 2
INSERT INTO BENCHMARK_RESULTS(use_case,runtime_ver,run_num,row_count,elapsed_ms) SELECT 'Datetime_Parser','3.10',2,100000,total_elapsed_time FROM TABLE(INFORMATION_SCHEMA.QUERY_HISTORY_BY_SESSION(RESULT_LIMIT=>5)) WHERE query_type='SELECT' AND query_text ILIKE '%PARSE_DATETIME_V310%' AND execution_status='SUCCESS' ORDER BY start_time DESC LIMIT 1;

SELECT COUNT(*) FROM (WITH dt AS (SELECT CASE(SEQ4()%8) WHEN 0 THEN TO_VARCHAR(DATEADD(day,(SEQ4()%1000),'2020-01-01'),'YYYY-MM-DD"T"HH24:MI:SS"Z"') WHEN 1 THEN TO_VARCHAR(DATEADD(day,(SEQ4()%1000),'2020-01-01'),'YYYY-MM-DD HH24:MI:SS') WHEN 2 THEN TO_VARCHAR(DATEADD(day,(SEQ4()%1000),'2020-01-01'),'MM/DD/YYYY') WHEN 3 THEN TO_VARCHAR(DATEADD(day,(SEQ4()%1000),'2020-01-01'),'MM/DD/YYYY HH24:MI:SS') WHEN 4 THEN TO_VARCHAR(DATEADD(day,(SEQ4()%1000),'2020-01-01'),'MMMM DD, YYYY') WHEN 5 THEN TO_VARCHAR(DATEADD(day,(SEQ4()%1000),'2020-01-01'),'DD-MM-YYYY') WHEN 6 THEN (DATEDIFF(second,'1970-01-01',DATEADD(day,(SEQ4()%1000),'2020-01-01')))::VARCHAR ELSE TO_VARCHAR(DATEADD(day,(SEQ4()%1000),'2020-01-01'),'YYYY-MM-DD') END AS raw_dt FROM TABLE(GENERATOR(ROWCOUNT=>100000))) SELECT PARSE_DATETIME_V310(raw_dt) FROM dt); -- trial 3
INSERT INTO BENCHMARK_RESULTS(use_case,runtime_ver,run_num,row_count,elapsed_ms) SELECT 'Datetime_Parser','3.10',3,100000,total_elapsed_time FROM TABLE(INFORMATION_SCHEMA.QUERY_HISTORY_BY_SESSION(RESULT_LIMIT=>5)) WHERE query_type='SELECT' AND query_text ILIKE '%PARSE_DATETIME_V310%' AND execution_status='SUCCESS' ORDER BY start_time DESC LIMIT 1;

-- ── 3.14 × 3 trials ──────────────────────────────────────────────────────────
SELECT COUNT(*) FROM (WITH dt AS (SELECT CASE(SEQ4()%8) WHEN 0 THEN TO_VARCHAR(DATEADD(day,(SEQ4()%1000),'2020-01-01'),'YYYY-MM-DD"T"HH24:MI:SS"Z"') WHEN 1 THEN TO_VARCHAR(DATEADD(day,(SEQ4()%1000),'2020-01-01'),'YYYY-MM-DD HH24:MI:SS') WHEN 2 THEN TO_VARCHAR(DATEADD(day,(SEQ4()%1000),'2020-01-01'),'MM/DD/YYYY') WHEN 3 THEN TO_VARCHAR(DATEADD(day,(SEQ4()%1000),'2020-01-01'),'MM/DD/YYYY HH24:MI:SS') WHEN 4 THEN TO_VARCHAR(DATEADD(day,(SEQ4()%1000),'2020-01-01'),'MMMM DD, YYYY') WHEN 5 THEN TO_VARCHAR(DATEADD(day,(SEQ4()%1000),'2020-01-01'),'DD-MM-YYYY') WHEN 6 THEN (DATEDIFF(second,'1970-01-01',DATEADD(day,(SEQ4()%1000),'2020-01-01')))::VARCHAR ELSE TO_VARCHAR(DATEADD(day,(SEQ4()%1000),'2020-01-01'),'YYYY-MM-DD') END AS raw_dt FROM TABLE(GENERATOR(ROWCOUNT=>100000))) SELECT PARSE_DATETIME_V314(raw_dt) FROM dt); -- trial 1
INSERT INTO BENCHMARK_RESULTS(use_case,runtime_ver,run_num,row_count,elapsed_ms) SELECT 'Datetime_Parser','3.14',1,100000,total_elapsed_time FROM TABLE(INFORMATION_SCHEMA.QUERY_HISTORY_BY_SESSION(RESULT_LIMIT=>5)) WHERE query_type='SELECT' AND query_text ILIKE '%PARSE_DATETIME_V314%' AND execution_status='SUCCESS' ORDER BY start_time DESC LIMIT 1;

SELECT COUNT(*) FROM (WITH dt AS (SELECT CASE(SEQ4()%8) WHEN 0 THEN TO_VARCHAR(DATEADD(day,(SEQ4()%1000),'2020-01-01'),'YYYY-MM-DD"T"HH24:MI:SS"Z"') WHEN 1 THEN TO_VARCHAR(DATEADD(day,(SEQ4()%1000),'2020-01-01'),'YYYY-MM-DD HH24:MI:SS') WHEN 2 THEN TO_VARCHAR(DATEADD(day,(SEQ4()%1000),'2020-01-01'),'MM/DD/YYYY') WHEN 3 THEN TO_VARCHAR(DATEADD(day,(SEQ4()%1000),'2020-01-01'),'MM/DD/YYYY HH24:MI:SS') WHEN 4 THEN TO_VARCHAR(DATEADD(day,(SEQ4()%1000),'2020-01-01'),'MMMM DD, YYYY') WHEN 5 THEN TO_VARCHAR(DATEADD(day,(SEQ4()%1000),'2020-01-01'),'DD-MM-YYYY') WHEN 6 THEN (DATEDIFF(second,'1970-01-01',DATEADD(day,(SEQ4()%1000),'2020-01-01')))::VARCHAR ELSE TO_VARCHAR(DATEADD(day,(SEQ4()%1000),'2020-01-01'),'YYYY-MM-DD') END AS raw_dt FROM TABLE(GENERATOR(ROWCOUNT=>100000))) SELECT PARSE_DATETIME_V314(raw_dt) FROM dt); -- trial 2
INSERT INTO BENCHMARK_RESULTS(use_case,runtime_ver,run_num,row_count,elapsed_ms) SELECT 'Datetime_Parser','3.14',2,100000,total_elapsed_time FROM TABLE(INFORMATION_SCHEMA.QUERY_HISTORY_BY_SESSION(RESULT_LIMIT=>5)) WHERE query_type='SELECT' AND query_text ILIKE '%PARSE_DATETIME_V314%' AND execution_status='SUCCESS' ORDER BY start_time DESC LIMIT 1;

SELECT COUNT(*) FROM (WITH dt AS (SELECT CASE(SEQ4()%8) WHEN 0 THEN TO_VARCHAR(DATEADD(day,(SEQ4()%1000),'2020-01-01'),'YYYY-MM-DD"T"HH24:MI:SS"Z"') WHEN 1 THEN TO_VARCHAR(DATEADD(day,(SEQ4()%1000),'2020-01-01'),'YYYY-MM-DD HH24:MI:SS') WHEN 2 THEN TO_VARCHAR(DATEADD(day,(SEQ4()%1000),'2020-01-01'),'MM/DD/YYYY') WHEN 3 THEN TO_VARCHAR(DATEADD(day,(SEQ4()%1000),'2020-01-01'),'MM/DD/YYYY HH24:MI:SS') WHEN 4 THEN TO_VARCHAR(DATEADD(day,(SEQ4()%1000),'2020-01-01'),'MMMM DD, YYYY') WHEN 5 THEN TO_VARCHAR(DATEADD(day,(SEQ4()%1000),'2020-01-01'),'DD-MM-YYYY') WHEN 6 THEN (DATEDIFF(second,'1970-01-01',DATEADD(day,(SEQ4()%1000),'2020-01-01')))::VARCHAR ELSE TO_VARCHAR(DATEADD(day,(SEQ4()%1000),'2020-01-01'),'YYYY-MM-DD') END AS raw_dt FROM TABLE(GENERATOR(ROWCOUNT=>100000))) SELECT PARSE_DATETIME_V314(raw_dt) FROM dt); -- trial 3
INSERT INTO BENCHMARK_RESULTS(use_case,runtime_ver,run_num,row_count,elapsed_ms) SELECT 'Datetime_Parser','3.14',3,100000,total_elapsed_time FROM TABLE(INFORMATION_SCHEMA.QUERY_HISTORY_BY_SESSION(RESULT_LIMIT=>5)) WHERE query_type='SELECT' AND query_text ILIKE '%PARSE_DATETIME_V314%' AND execution_status='SUCCESS' ORDER BY start_time DESC LIMIT 1;

-- =============================================================================
-- UC3 – Entity Deduplication (200 buckets × 50 records = 10 K input, ~245 K pairs)
-- =============================================================================

-- ── 3.10 × 3 trials ──────────────────────────────────────────────────────────
SELECT COUNT(*) FROM (WITH e AS (SELECT SEQ4() AS eid,(SEQ4()%200) AS b,'Company '||(SEQ4()%80)::VARCHAR||CASE(SEQ4()%6) WHEN 0 THEN ' Inc' WHEN 1 THEN ' LLC' WHEN 2 THEN ' Corp' WHEN 3 THEN ' Ltd' WHEN 4 THEN ' International' ELSE ' Group' END||CASE(SEQ4()%3) WHEN 0 THEN ' '||LEFT(MD5((SEQ4())::VARCHAR),3) ELSE '' END AS nm FROM TABLE(GENERATOR(ROWCOUNT=>10000))) SELECT f.id1 FROM e, TABLE(ENTITY_DEDUPE_V310(e.eid,e.nm) OVER (PARTITION BY e.b)) f); -- trial 1
INSERT INTO BENCHMARK_RESULTS(use_case,runtime_ver,run_num,row_count,elapsed_ms) SELECT 'Entity_Deduplication','3.10',1,10000,total_elapsed_time FROM TABLE(INFORMATION_SCHEMA.QUERY_HISTORY_BY_SESSION(RESULT_LIMIT=>5)) WHERE query_type='SELECT' AND query_text ILIKE '%ENTITY_DEDUPE_V310%' AND execution_status='SUCCESS' ORDER BY start_time DESC LIMIT 1;

SELECT COUNT(*) FROM (WITH e AS (SELECT SEQ4() AS eid,(SEQ4()%200) AS b,'Company '||(SEQ4()%80)::VARCHAR||CASE(SEQ4()%6) WHEN 0 THEN ' Inc' WHEN 1 THEN ' LLC' WHEN 2 THEN ' Corp' WHEN 3 THEN ' Ltd' WHEN 4 THEN ' International' ELSE ' Group' END||CASE(SEQ4()%3) WHEN 0 THEN ' '||LEFT(MD5((SEQ4())::VARCHAR),3) ELSE '' END AS nm FROM TABLE(GENERATOR(ROWCOUNT=>10000))) SELECT f.id1 FROM e, TABLE(ENTITY_DEDUPE_V310(e.eid,e.nm) OVER (PARTITION BY e.b)) f); -- trial 2
INSERT INTO BENCHMARK_RESULTS(use_case,runtime_ver,run_num,row_count,elapsed_ms) SELECT 'Entity_Deduplication','3.10',2,10000,total_elapsed_time FROM TABLE(INFORMATION_SCHEMA.QUERY_HISTORY_BY_SESSION(RESULT_LIMIT=>5)) WHERE query_type='SELECT' AND query_text ILIKE '%ENTITY_DEDUPE_V310%' AND execution_status='SUCCESS' ORDER BY start_time DESC LIMIT 1;

SELECT COUNT(*) FROM (WITH e AS (SELECT SEQ4() AS eid,(SEQ4()%200) AS b,'Company '||(SEQ4()%80)::VARCHAR||CASE(SEQ4()%6) WHEN 0 THEN ' Inc' WHEN 1 THEN ' LLC' WHEN 2 THEN ' Corp' WHEN 3 THEN ' Ltd' WHEN 4 THEN ' International' ELSE ' Group' END||CASE(SEQ4()%3) WHEN 0 THEN ' '||LEFT(MD5((SEQ4())::VARCHAR),3) ELSE '' END AS nm FROM TABLE(GENERATOR(ROWCOUNT=>10000))) SELECT f.id1 FROM e, TABLE(ENTITY_DEDUPE_V310(e.eid,e.nm) OVER (PARTITION BY e.b)) f); -- trial 3
INSERT INTO BENCHMARK_RESULTS(use_case,runtime_ver,run_num,row_count,elapsed_ms) SELECT 'Entity_Deduplication','3.10',3,10000,total_elapsed_time FROM TABLE(INFORMATION_SCHEMA.QUERY_HISTORY_BY_SESSION(RESULT_LIMIT=>5)) WHERE query_type='SELECT' AND query_text ILIKE '%ENTITY_DEDUPE_V310%' AND execution_status='SUCCESS' ORDER BY start_time DESC LIMIT 1;

-- ── 3.14 × 3 trials ──────────────────────────────────────────────────────────
SELECT COUNT(*) FROM (WITH e AS (SELECT SEQ4() AS eid,(SEQ4()%200) AS b,'Company '||(SEQ4()%80)::VARCHAR||CASE(SEQ4()%6) WHEN 0 THEN ' Inc' WHEN 1 THEN ' LLC' WHEN 2 THEN ' Corp' WHEN 3 THEN ' Ltd' WHEN 4 THEN ' International' ELSE ' Group' END||CASE(SEQ4()%3) WHEN 0 THEN ' '||LEFT(MD5((SEQ4())::VARCHAR),3) ELSE '' END AS nm FROM TABLE(GENERATOR(ROWCOUNT=>10000))) SELECT f.id1 FROM e, TABLE(ENTITY_DEDUPE_V314(e.eid,e.nm) OVER (PARTITION BY e.b)) f); -- trial 1
INSERT INTO BENCHMARK_RESULTS(use_case,runtime_ver,run_num,row_count,elapsed_ms) SELECT 'Entity_Deduplication','3.14',1,10000,total_elapsed_time FROM TABLE(INFORMATION_SCHEMA.QUERY_HISTORY_BY_SESSION(RESULT_LIMIT=>5)) WHERE query_type='SELECT' AND query_text ILIKE '%ENTITY_DEDUPE_V314%' AND execution_status='SUCCESS' ORDER BY start_time DESC LIMIT 1;

SELECT COUNT(*) FROM (WITH e AS (SELECT SEQ4() AS eid,(SEQ4()%200) AS b,'Company '||(SEQ4()%80)::VARCHAR||CASE(SEQ4()%6) WHEN 0 THEN ' Inc' WHEN 1 THEN ' LLC' WHEN 2 THEN ' Corp' WHEN 3 THEN ' Ltd' WHEN 4 THEN ' International' ELSE ' Group' END||CASE(SEQ4()%3) WHEN 0 THEN ' '||LEFT(MD5((SEQ4())::VARCHAR),3) ELSE '' END AS nm FROM TABLE(GENERATOR(ROWCOUNT=>10000))) SELECT f.id1 FROM e, TABLE(ENTITY_DEDUPE_V314(e.eid,e.nm) OVER (PARTITION BY e.b)) f); -- trial 2
INSERT INTO BENCHMARK_RESULTS(use_case,runtime_ver,run_num,row_count,elapsed_ms) SELECT 'Entity_Deduplication','3.14',2,10000,total_elapsed_time FROM TABLE(INFORMATION_SCHEMA.QUERY_HISTORY_BY_SESSION(RESULT_LIMIT=>5)) WHERE query_type='SELECT' AND query_text ILIKE '%ENTITY_DEDUPE_V314%' AND execution_status='SUCCESS' ORDER BY start_time DESC LIMIT 1;

SELECT COUNT(*) FROM (WITH e AS (SELECT SEQ4() AS eid,(SEQ4()%200) AS b,'Company '||(SEQ4()%80)::VARCHAR||CASE(SEQ4()%6) WHEN 0 THEN ' Inc' WHEN 1 THEN ' LLC' WHEN 2 THEN ' Corp' WHEN 3 THEN ' Ltd' WHEN 4 THEN ' International' ELSE ' Group' END||CASE(SEQ4()%3) WHEN 0 THEN ' '||LEFT(MD5((SEQ4())::VARCHAR),3) ELSE '' END AS nm FROM TABLE(GENERATOR(ROWCOUNT=>10000))) SELECT f.id1 FROM e, TABLE(ENTITY_DEDUPE_V314(e.eid,e.nm) OVER (PARTITION BY e.b)) f); -- trial 3
INSERT INTO BENCHMARK_RESULTS(use_case,runtime_ver,run_num,row_count,elapsed_ms) SELECT 'Entity_Deduplication','3.14',3,10000,total_elapsed_time FROM TABLE(INFORMATION_SCHEMA.QUERY_HISTORY_BY_SESSION(RESULT_LIMIT=>5)) WHERE query_type='SELECT' AND query_text ILIKE '%ENTITY_DEDUPE_V314%' AND execution_status='SUCCESS' ORDER BY start_time DESC LIMIT 1;

-- =============================================================================
-- UC4 – N-gram TF-IDF (100 K docs, 200 category partitions → 2 M feature rows)
-- =============================================================================

-- ── 3.10 × 3 trials ──────────────────────────────────────────────────────────
SELECT COUNT(*) FROM (WITH docs AS (SELECT SEQ4() AS doc_id,(SEQ4()%200) AS cat,'Data pipeline '||(SEQ4()%50)::VARCHAR||' processes records using Python runtime version with custom transformation logic for ETL workflows in Snowflake data cloud platform integration service endpoint connector batch streaming ingestion processing transformation aggregation filtering enrichment metric_'||(SEQ4()%100)::VARCHAR||' stage_'||(SEQ4()%20)::VARCHAR||' warehouse_'||(SEQ4()%10)::VARCHAR AS txt FROM TABLE(GENERATOR(ROWCOUNT=>100000))) SELECT f.ngram FROM docs d, TABLE(NGRAM_TFIDF_V310(d.doc_id,d.txt) OVER (PARTITION BY d.cat)) f); -- trial 1
INSERT INTO BENCHMARK_RESULTS(use_case,runtime_ver,run_num,row_count,elapsed_ms) SELECT 'Ngram_TFIDF','3.10',1,100000,total_elapsed_time FROM TABLE(INFORMATION_SCHEMA.QUERY_HISTORY_BY_SESSION(RESULT_LIMIT=>5)) WHERE query_type='SELECT' AND query_text ILIKE '%NGRAM_TFIDF_V310%' AND execution_status='SUCCESS' ORDER BY start_time DESC LIMIT 1;

SELECT COUNT(*) FROM (WITH docs AS (SELECT SEQ4() AS doc_id,(SEQ4()%200) AS cat,'Data pipeline '||(SEQ4()%50)::VARCHAR||' processes records using Python runtime version with custom transformation logic for ETL workflows in Snowflake data cloud platform integration service endpoint connector batch streaming ingestion processing transformation aggregation filtering enrichment metric_'||(SEQ4()%100)::VARCHAR||' stage_'||(SEQ4()%20)::VARCHAR||' warehouse_'||(SEQ4()%10)::VARCHAR AS txt FROM TABLE(GENERATOR(ROWCOUNT=>100000))) SELECT f.ngram FROM docs d, TABLE(NGRAM_TFIDF_V310(d.doc_id,d.txt) OVER (PARTITION BY d.cat)) f); -- trial 2
INSERT INTO BENCHMARK_RESULTS(use_case,runtime_ver,run_num,row_count,elapsed_ms) SELECT 'Ngram_TFIDF','3.10',2,100000,total_elapsed_time FROM TABLE(INFORMATION_SCHEMA.QUERY_HISTORY_BY_SESSION(RESULT_LIMIT=>5)) WHERE query_type='SELECT' AND query_text ILIKE '%NGRAM_TFIDF_V310%' AND execution_status='SUCCESS' ORDER BY start_time DESC LIMIT 1;

SELECT COUNT(*) FROM (WITH docs AS (SELECT SEQ4() AS doc_id,(SEQ4()%200) AS cat,'Data pipeline '||(SEQ4()%50)::VARCHAR||' processes records using Python runtime version with custom transformation logic for ETL workflows in Snowflake data cloud platform integration service endpoint connector batch streaming ingestion processing transformation aggregation filtering enrichment metric_'||(SEQ4()%100)::VARCHAR||' stage_'||(SEQ4()%20)::VARCHAR||' warehouse_'||(SEQ4()%10)::VARCHAR AS txt FROM TABLE(GENERATOR(ROWCOUNT=>100000))) SELECT f.ngram FROM docs d, TABLE(NGRAM_TFIDF_V310(d.doc_id,d.txt) OVER (PARTITION BY d.cat)) f); -- trial 3
INSERT INTO BENCHMARK_RESULTS(use_case,runtime_ver,run_num,row_count,elapsed_ms) SELECT 'Ngram_TFIDF','3.10',3,100000,total_elapsed_time FROM TABLE(INFORMATION_SCHEMA.QUERY_HISTORY_BY_SESSION(RESULT_LIMIT=>5)) WHERE query_type='SELECT' AND query_text ILIKE '%NGRAM_TFIDF_V310%' AND execution_status='SUCCESS' ORDER BY start_time DESC LIMIT 1;

-- ── 3.14 × 3 trials ──────────────────────────────────────────────────────────
SELECT COUNT(*) FROM (WITH docs AS (SELECT SEQ4() AS doc_id,(SEQ4()%200) AS cat,'Data pipeline '||(SEQ4()%50)::VARCHAR||' processes records using Python runtime version with custom transformation logic for ETL workflows in Snowflake data cloud platform integration service endpoint connector batch streaming ingestion processing transformation aggregation filtering enrichment metric_'||(SEQ4()%100)::VARCHAR||' stage_'||(SEQ4()%20)::VARCHAR||' warehouse_'||(SEQ4()%10)::VARCHAR AS txt FROM TABLE(GENERATOR(ROWCOUNT=>100000))) SELECT f.ngram FROM docs d, TABLE(NGRAM_TFIDF_V314(d.doc_id,d.txt) OVER (PARTITION BY d.cat)) f); -- trial 1
INSERT INTO BENCHMARK_RESULTS(use_case,runtime_ver,run_num,row_count,elapsed_ms) SELECT 'Ngram_TFIDF','3.14',1,100000,total_elapsed_time FROM TABLE(INFORMATION_SCHEMA.QUERY_HISTORY_BY_SESSION(RESULT_LIMIT=>5)) WHERE query_type='SELECT' AND query_text ILIKE '%NGRAM_TFIDF_V314%' AND execution_status='SUCCESS' ORDER BY start_time DESC LIMIT 1;

SELECT COUNT(*) FROM (WITH docs AS (SELECT SEQ4() AS doc_id,(SEQ4()%200) AS cat,'Data pipeline '||(SEQ4()%50)::VARCHAR||' processes records using Python runtime version with custom transformation logic for ETL workflows in Snowflake data cloud platform integration service endpoint connector batch streaming ingestion processing transformation aggregation filtering enrichment metric_'||(SEQ4()%100)::VARCHAR||' stage_'||(SEQ4()%20)::VARCHAR||' warehouse_'||(SEQ4()%10)::VARCHAR AS txt FROM TABLE(GENERATOR(ROWCOUNT=>100000))) SELECT f.ngram FROM docs d, TABLE(NGRAM_TFIDF_V314(d.doc_id,d.txt) OVER (PARTITION BY d.cat)) f); -- trial 2
INSERT INTO BENCHMARK_RESULTS(use_case,runtime_ver,run_num,row_count,elapsed_ms) SELECT 'Ngram_TFIDF','3.14',2,100000,total_elapsed_time FROM TABLE(INFORMATION_SCHEMA.QUERY_HISTORY_BY_SESSION(RESULT_LIMIT=>5)) WHERE query_type='SELECT' AND query_text ILIKE '%NGRAM_TFIDF_V314%' AND execution_status='SUCCESS' ORDER BY start_time DESC LIMIT 1;

SELECT COUNT(*) FROM (WITH docs AS (SELECT SEQ4() AS doc_id,(SEQ4()%200) AS cat,'Data pipeline '||(SEQ4()%50)::VARCHAR||' processes records using Python runtime version with custom transformation logic for ETL workflows in Snowflake data cloud platform integration service endpoint connector batch streaming ingestion processing transformation aggregation filtering enrichment metric_'||(SEQ4()%100)::VARCHAR||' stage_'||(SEQ4()%20)::VARCHAR||' warehouse_'||(SEQ4()%10)::VARCHAR AS txt FROM TABLE(GENERATOR(ROWCOUNT=>100000))) SELECT f.ngram FROM docs d, TABLE(NGRAM_TFIDF_V314(d.doc_id,d.txt) OVER (PARTITION BY d.cat)) f); -- trial 3
INSERT INTO BENCHMARK_RESULTS(use_case,runtime_ver,run_num,row_count,elapsed_ms) SELECT 'Ngram_TFIDF','3.14',3,100000,total_elapsed_time FROM TABLE(INFORMATION_SCHEMA.QUERY_HISTORY_BY_SESSION(RESULT_LIMIT=>5)) WHERE query_type='SELECT' AND query_text ILIKE '%NGRAM_TFIDF_V314%' AND execution_status='SUCCESS' ORDER BY start_time DESC LIMIT 1;

-- =============================================================================
-- Final results pivot  (run after all 24 INSERT statements above)
-- =============================================================================
WITH agg AS (
    SELECT use_case, runtime_ver, row_count,
        ROUND(AVG(elapsed_ms))    AS avg_ms,
        ROUND(MIN(elapsed_ms))    AS best_ms,
        ROUND(STDDEV(elapsed_ms)) AS sd_ms
    FROM BENCHMARK_RESULTS
    GROUP BY use_case, runtime_ver, row_count
),
pivot AS (
    SELECT use_case, row_count,
        MAX(CASE WHEN runtime_ver='3.10' THEN avg_ms  END) AS avg_310,
        MAX(CASE WHEN runtime_ver='3.14' THEN avg_ms  END) AS avg_314,
        MAX(CASE WHEN runtime_ver='3.10' THEN best_ms END) AS best_310,
        MAX(CASE WHEN runtime_ver='3.14' THEN best_ms END) AS best_314
    FROM agg GROUP BY use_case, row_count
)
SELECT
    use_case                                                         AS "Use Case",
    row_count                                                        AS "Rows",
    avg_310                                                          AS "Avg ms · 3.10",
    avg_314                                                          AS "Avg ms · 3.14",
    ROUND((avg_310 - avg_314) / NULLIF(avg_310,0) * 100, 1)         AS "Improvement %",
    ROUND(avg_310 / NULLIF(avg_314,0), 2)                            AS "Speedup (x)"
FROM pivot
ORDER BY "Improvement %" DESC NULLS LAST;
