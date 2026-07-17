-- =============================================================================
-- 00_setup.sql  –  Prerequisites & shared infrastructure
-- =============================================================================
-- Edit the three variables below to match your environment, then run this file
-- before any other script in the suite.
-- =============================================================================

-- ── Configuration ─────────────────────────────────────────────────────────────
SET benchmark_db        = 'TEMP';          -- database that owns the objects
SET benchmark_schema    = 'MROJAS';        -- schema that owns the objects
SET benchmark_warehouse = 'TESTHOUSE';     -- warehouse used for all benchmark runs

-- ── Context ───────────────────────────────────────────────────────────────────
USE DATABASE    IDENTIFIER($benchmark_db);
USE SCHEMA      IDENTIFIER($benchmark_schema);
USE WAREHOUSE   IDENTIFIER($benchmark_warehouse);

-- ── Results table (idempotent) ────────────────────────────────────────────────
-- Stores raw timing data for every trial so the runner can average across runs.
CREATE TABLE IF NOT EXISTS BENCHMARK_RESULTS (
    use_case       VARCHAR        NOT NULL,   -- e.g. 'JSON_Flattening'
    runtime_ver    VARCHAR(8)     NOT NULL,   -- '3.10' or '3.14'
    run_num        INT            NOT NULL,   -- trial index (1-based)
    row_count      INT            NOT NULL,   -- input rows processed
    elapsed_ms     NUMBER         NOT NULL,   -- total query elapsed time (ms)
    recorded_at    TIMESTAMP_NTZ  DEFAULT CURRENT_TIMESTAMP()
);

-- Optional: wipe previous results before a fresh benchmark run
-- TRUNCATE TABLE BENCHMARK_RESULTS;
