# Python 3.14 vs 3.10 — Snowflake UDF/UDTF Benchmark

Companion code for the blog post *"Python 3.14 is now GA in Snowflake — here's
what it means for your UDFs"*.

Snowflake added **Python 3.14** as a generally-available runtime for UDFs and
UDTFs.  Python 3.14 rewrites CPython's bytecode evaluation loop with a
**tail-call dispatch model**, eliminating branch mispredictions on every opcode
boundary and delivering measurable throughput improvements on pure-Python
workloads — with **zero code changes** required.

This repo contains four real-world Data Engineering use cases implemented as
Snowflake Python UDFs/UDTFs, each in both `RUNTIME_VERSION = '3.10'` and
`'3.14'`, plus a timing harness that runs 3 trials per version and produces a
comparison table.

---

## Results (TL;DR)

| Use Case | Python 3.10 | Python 3.14 | Improvement |
|---|---|---|---|
| JSON Flattening (UDTF) | 3 721 ms | 3 454 ms | +7 % |
| Multi-Format Datetime Parser (UDF) | 188 ms | 158 ms | **+16 %** |
| Entity Deduplication – Levenshtein (UDTF) | 7 075 ms | 4 935 ms | **+30 %** |
| N-gram TF-IDF Extraction (UDTF) | 5 406 ms | 3 876 ms | **+28 %** |

Full raw trial data: [`results/benchmark_summary.md`](results/benchmark_summary.md)

---

## Repository structure

```
py314-snowflake-benchmark/
├── sql/
│   ├── 00_setup.sql                 # prereqs: BENCHMARK_RESULTS table
│   ├── 01_uc1_json_flattening.sql   # UC1: recursive JSON flatten UDTF
│   ├── 02_uc2_datetime_parser.sql   # UC2: multi-format datetime UDF
│   ├── 03_uc3_entity_deduplication.sql  # UC3: all-pairs Levenshtein UDTF
│   ├── 04_uc4_ngram_tfidf.sql       # UC4: n-gram TF-IDF UDTF
│   └── 05_benchmark_runner.sql      # timing harness + results pivot
└── results/
    └── benchmark_summary.md         # published benchmark numbers
```

---

## Prerequisites

| Requirement | Notes |
|---|---|
| Snowflake account | Any edition |
| Role | Must have `CREATE FUNCTION` on the target schema |
| Warehouse | Any size; XS is sufficient (benchmark was run on XS) |
| `SNOWFLAKE.ACCOUNT_USAGE` access | Needed only for the results pivot in `05_benchmark_runner.sql` |

No local Python installation, no Snowpark CLI, and no external packages are
required — all handler code is inline SQL.

---

## Quick start

### Option A — Snowsight (recommended for first run)

1. Open Snowsight → **Worksheets** → **+** (new worksheet).
2. Run each file in order:

   ```
   00_setup.sql   →  01  →  02  →  03  →  04  →  05
   ```

3. Before running `00_setup.sql`, edit the three `SET` variables at the top of
   the file to match your environment:

   ```sql
   SET benchmark_db        = 'MY_DATABASE';
   SET benchmark_schema    = 'MY_SCHEMA';
   SET benchmark_warehouse = 'MY_WAREHOUSE';
   ```

4. After running `05_benchmark_runner.sql` the final `SELECT` at the bottom
   displays the comparison table.

### Option B — SnowSQL CLI

```bash
# Install SnowSQL if needed: https://docs.snowflake.com/en/user-guide/snowsql-install-config
snowsql -a <account> -u <user> -d <database> -s <schema> -w <warehouse> \
  -f sql/00_setup.sql \
  -f sql/01_uc1_json_flattening.sql \
  -f sql/02_uc2_datetime_parser.sql \
  -f sql/03_uc3_entity_deduplication.sql \
  -f sql/04_uc4_ngram_tfidf.sql \
  -f sql/05_benchmark_runner.sql
```

### Option C — Cortex Code (this session)

If you are running inside Cortex Code with an active Snowflake connection:

```
Run each sql/ file in order via the sql_execute tool or paste into Snowsight.
```

---

## Use case descriptions

### UC1 — JSON Flattening (`FLATTEN_JSON_V310` / `V314`)

**Type:** UDTF (scalar `process` method, no partitioning)  
**Input:** 10 K JSON blobs (5-level deep nested objects + arrays)  
**Output:** `(path, value, depth, value_type)` — one row per leaf node  
**Why Python?** `SQL:FLATTEN` handles one level at a time. This UDTF recurses
to arbitrary depth using an iterative stack, suitable for audit logs, IoT
payloads, and API responses.  
**3.14 gain:** +7 % — `json.loads()` is a C extension (limits total gain), but
the Python stack-walk loop benefits from tail-call dispatch.

---

### UC2 — Multi-Format Datetime Parser (`PARSE_DATETIME_V310` / `V314`)

**Type:** Scalar UDF  
**Input:** 100 K timestamp strings across 8 formats  
  (ISO 8601, `MM/DD/YYYY`, `DD-MM-YYYY`, `MMMM DD, YYYY`, Unix epoch, etc.)  
**Output:** Normalised UTC ISO-8601 string  
**Why Python?** `TRY_TO_TIMESTAMP` and `TO_DATE` support only a few canonical
formats. Multi-source ingestion pipelines need format auto-detection with
graceful fallback.  
**3.14 gain:** +16 % — 12 compiled-regex checks + conditional branching per row
are exactly where the tail-call interpreter reduces per-opcode overhead.

---

### UC3 — Entity Deduplication (`ENTITY_DEDUPE_V310` / `V314`)

**Type:** UDTF (partitioned `end_partition`)  
**Input:** 10 K entity records across 200 blocking buckets (~50 per bucket)  
**Output:** Candidate duplicate pairs with `edit_distance` and `similarity`  
**Why Python?** MDM pipelines block on a normalised key and compare all pairs
within each block. Levenshtein edit distance has no Snowflake SQL equivalent.  
**Algorithm:** Space-optimised O(k)-memory DP table — a tight nested loop with
only integer arithmetic and list indexing; zero C-extension calls.  
**3.14 gain:** +30 % — the densest pure-Python workload in the suite; every
inner-loop iteration directly exercises the rewritten bytecode dispatcher.

---

### UC4 — N-gram TF-IDF Extraction (`NGRAM_TFIDF_V310` / `V314`)

**Type:** UDTF (partitioned `end_partition`)  
**Input:** 100 K documents across 200 category partitions  
**Output:** Top-20 unigram/bigram features per document with TF-IDF score  
**Why Python?** Building search indexes and content-similarity pipelines
requires per-corpus IDF weighting, which SQL window functions cannot express
across an arbitrary partition boundary.  
**3.14 gain:** +28 % — tokenisation (`str.split`), stopword filtering (set
membership), bigram extraction (list slicing), TF dict updates, `math.log`, and
a sort with a lambda all benefit simultaneously from 3.14's faster opcodes.

---

## Benchmark methodology

- **Trials:** 3 per (use case, runtime version) — averages are reported.
- **Timing:** `total_elapsed_time` from
  `INFORMATION_SCHEMA.QUERY_HISTORY_BY_SESSION`, captured immediately after
  each `SELECT COUNT(*)` that forces full UDF materialisation.
- **Warmup:** Both runtimes are warmed up with a single small call before the
  timed runs to exclude Python sandbox spin-up from results.
- **Data:** Generated inline with `TABLE(GENERATOR(ROWCOUNT => N))` and
  Snowflake built-in functions — no external data loading required.
- **Correctness:** Each pair of functions is verified to produce identical output
  via `EXCEPT` / value-equality checks before benchmarking.

---

## When to expect the biggest gains

| Workload characteristic | 3.14 gain |
|---|---|
| Tight pure-Python nested loops (DP, BFS, recursion) | High (20–35 %) |
| Many dict/set/list operations per row | High (20–30 %) |
| Mixed regex + branching per row | Medium (10–20 %) |
| Dominated by `json.loads` / `re` engine (C extensions) | Low (5–10 %) |
| numpy / scipy doing the heavy math | Minimal (<5 %) |

---

## License

MIT
