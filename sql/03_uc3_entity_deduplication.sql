-- =============================================================================
-- 03_uc3_entity_deduplication.sql  –  Use Case 3: Entity Deduplication (UDTF)
-- =============================================================================
-- Real-world scenario
-- -------------------
-- MDM and data-quality pipelines need to identify duplicate or near-duplicate
-- records (companies, customers, products) that differ by typos, abbreviations
-- or name variants.  Records are bucketed by a blocking key (e.g. first 3 chars
-- of a normalised name), then all pairs within each bucket are compared with
-- Levenshtein edit distance to surface likely duplicates.
--
-- Python 3.14 gain
-- ----------------
-- The edit-distance DP table is a nested Python loop with tight integer
-- arithmetic and list indexing – the densest possible CPython workload with
-- zero C-extension calls.  The 3.14 tail-call interpreter yields the largest
-- benchmark gain: +30 % (avg 7 075 ms → 4 935 ms) on 200 partitions of 50
-- records each (~245 K pairs total).
-- =============================================================================

-- ── Python 3.10 version ───────────────────────────────────────────────────────
CREATE OR REPLACE FUNCTION ENTITY_DEDUPE_V310(entity_id INT, name VARCHAR)
  RETURNS TABLE (id1 INT, id2 INT, name1 VARCHAR, name2 VARCHAR,
                 edit_dist INT, similarity FLOAT)
  LANGUAGE PYTHON
  RUNTIME_VERSION = '3.10'
  HANDLER = 'EntityDedupe'
AS $$
class EntityDedupe:
    def __init__(self):
        self._rows = []

    def process(self, entity_id, name):
        if name:
            self._rows.append((entity_id, name.lower()))

    def end_partition(self):
        rows = self._rows
        n = len(rows)
        if n < 2:
            return
        for i in range(n):
            id1, s1 = rows[i]
            m = len(s1)
            for j in range(i + 1, n):
                id2, s2 = rows[j]
                k = len(s2)
                if m == 0 and k == 0:
                    yield (id1, id2, s1, s2, 0, 1.0)
                    continue
                # space-optimised Levenshtein DP (O(k) memory)
                prev = list(range(k + 1))
                curr = [0] * (k + 1)
                for r in range(1, m + 1):
                    curr[0] = r
                    for c in range(1, k + 1):
                        if s1[r - 1] == s2[c - 1]:
                            curr[c] = prev[c - 1]
                        else:
                            curr[c] = 1 + min(prev[c - 1], prev[c], curr[c - 1])
                    prev, curr = curr, prev
                dist = prev[k]
                sim  = round(1.0 - dist / max(m, k), 6)
                if sim >= 0.4:
                    yield (id1, id2, s1, s2, dist, sim)
$$;

-- ── Python 3.14 version (identical logic) ────────────────────────────────────
CREATE OR REPLACE FUNCTION ENTITY_DEDUPE_V314(entity_id INT, name VARCHAR)
  RETURNS TABLE (id1 INT, id2 INT, name1 VARCHAR, name2 VARCHAR,
                 edit_dist INT, similarity FLOAT)
  LANGUAGE PYTHON
  RUNTIME_VERSION = '3.14'
  HANDLER = 'EntityDedupe'
AS $$
class EntityDedupe:
    def __init__(self):
        self._rows = []

    def process(self, entity_id, name):
        if name:
            self._rows.append((entity_id, name.lower()))

    def end_partition(self):
        rows = self._rows
        n = len(rows)
        if n < 2:
            return
        for i in range(n):
            id1, s1 = rows[i]
            m = len(s1)
            for j in range(i + 1, n):
                id2, s2 = rows[j]
                k = len(s2)
                if m == 0 and k == 0:
                    yield (id1, id2, s1, s2, 0, 1.0)
                    continue
                prev = list(range(k + 1))
                curr = [0] * (k + 1)
                for r in range(1, m + 1):
                    curr[0] = r
                    for c in range(1, k + 1):
                        if s1[r - 1] == s2[c - 1]:
                            curr[c] = prev[c - 1]
                        else:
                            curr[c] = 1 + min(prev[c - 1], prev[c], curr[c - 1])
                    prev, curr = curr, prev
                dist = prev[k]
                sim  = round(1.0 - dist / max(m, k), 6)
                if sim >= 0.4:
                    yield (id1, id2, s1, s2, dist, sim)
$$;

-- ── Quick smoke test ──────────────────────────────────────────────────────────
-- Should surface (Acme Corp / Acme Corporation) as a high-similarity pair.
WITH sample AS (
    SELECT v[0]::INT AS eid, v[1]::VARCHAR AS nm, 1 AS bucket
    FROM (VALUES
        ([1, 'Acme Corp']),
        ([2, 'Acme Corporation']),
        ([3, 'Global Widgets Inc']),
        ([4, 'Global Widget Inc']),
        ([5, 'Totally Different Ltd'])
    ) t(v)
)
SELECT f.id1, f.id2, f.name1, f.name2, f.edit_dist, f.similarity, '3.10' AS ver
FROM sample, TABLE(ENTITY_DEDUPE_V310(sample.eid, sample.nm) OVER (PARTITION BY sample.bucket)) f
UNION ALL
SELECT f.id1, f.id2, f.name1, f.name2, f.edit_dist, f.similarity, '3.14'
FROM sample, TABLE(ENTITY_DEDUPE_V314(sample.eid, sample.nm) OVER (PARTITION BY sample.bucket)) f
ORDER BY f.similarity DESC, ver;
