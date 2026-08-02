# TRY_TO_TIMESTAMP Format Support Analysis

**Date:** August 2, 2026  
**Tested on:** Snowflake (SNOWHOUSE2 connection)

## Executive Summary

**The blog post claim is PARTIALLY TRUE** - `TRY_TO_TIMESTAMP` handles some formats gracefully but fails on others **without explicit format specifications**.

---

## Test Results

### ✅ Formats that Work with AUTO Detection

| Format | Example | Result | Status |
|--------|---------|--------|--------|
| ISO 8601 | `2024-07-17T14:35:00Z` | ✅ Success | Parsed correctly |
| US format (MM/DD/YYYY) | `07/17/2024` | ✅ Success | Parsed correctly |
| Unix epoch (seconds) | `1721231700` | ✅ Success | Parsed correctly |
| Unambiguous US dates | `07/13/2024` | ✅ Success | Day > 12, so must be MM/DD |

### ❌ Formats that FAIL with AUTO Detection

| Format | Example | Result | Status |
|--------|---------|--------|--------|
| European DD-MM-YYYY (dashes) | `17-07-2024` | ❌ NULL | **Requires explicit format** |
| European DD/MM/YYYY (slashes) | `17/07/2024` | ❌ NULL | **Requires explicit format** |
| Verbose month name | `July 17, 2024` | ❌ NULL | **Requires explicit format** |
| Unambiguous European (slashes) | `13/07/2024` | ❌ NULL | Even unambiguous European dates fail |

---

## SQL Test Results

```sql
-- Test AUTO format detection
SELECT 
    TRY_TO_TIMESTAMP('2024-07-17T14:35:00Z') AS iso_8601,         -- ✅ Works
    TRY_TO_TIMESTAMP('07/17/2024') AS us_format,                  -- ✅ Works
    TRY_TO_TIMESTAMP('17-07-2024') AS european_dashes,            -- ❌ NULL
    TRY_TO_TIMESTAMP('July 17, 2024') AS verbose_format,          -- ❌ NULL
    TRY_TO_TIMESTAMP('1721231700') AS unix_epoch;                 -- ✅ Works
```

**Results:**
```
ISO_8601: 2024-07-17 14:35:00.000
US_FORMAT: 2024-07-17 00:00:00.000
EUROPEAN_DASHES: NULL
VERBOSE_FORMAT: NULL
UNIX_EPOCH: 2024-07-17 15:55:00.000
```

---

## With Explicit Format Specifications

```sql
-- Formats work when explicitly specified
SELECT 
    TRY_TO_TIMESTAMP('17-07-2024', 'DD-MM-YYYY') AS european_with_format,    -- ✅ Works
    TRY_TO_TIMESTAMP('July 17, 2024', 'MMMM DD, YYYY') AS verbose_with_format; -- ✅ Works
```

**Results:**
```
EUROPEAN_WITH_FORMAT: 2024-07-17 00:00:00.000
VERBOSE_WITH_FORMAT: 2024-07-17 00:00:00.000
```

---

## Key Findings

### 1. AUTO Format Detection is US-Centric

The `AUTO` format parameter (default for `TIMESTAMP_INPUT_FORMAT`) appears to prioritize:
- ISO 8601 formats
- US date conventions (MM/DD/YYYY)
- Unix epoch timestamps

It does **NOT** auto-detect:
- European date formats (DD-MM-YYYY or DD/MM/YYYY)
- Verbose month names (July 17, 2024)
- Alternative date separators with European ordering

### 2. Ambiguous Dates

For ambiguous dates like `17/07/2024`:
- ❌ `TRY_TO_TIMESTAMP('17/07/2024')` returns NULL (even though day > 12 makes it unambiguous)
- ✅ `TRY_TO_TIMESTAMP('17/07/2024', 'DD/MM/YYYY')` works with explicit format

### 3. The Real Problem

The issue isn't that Snowflake **can't** parse these formats - it can when you specify the format explicitly. The problem is:

1. **Multi-source ingestion** often doesn't know the format in advance
2. **Format detection** is not robust enough to handle European/verbose formats
3. **Explicit formats** require you to know the format beforehand (defeats the purpose of auto-detection)

---

## Why a Python UDF Makes Sense

### Scenario: Real-World Data Pipeline

You're ingesting data from:
- **Source A:** ISO 8601 timestamps
- **Source B:** European Excel exports (DD/MM/YYYY)
- **Source C:** Log files with verbose dates (Month DD, YYYY)
- **Source D:** Unix epoch timestamps from APIs

### Problem

You need **one query** that handles all sources without:
1. Knowing the format in advance
2. Writing complex CASE statements for each source
3. Maintaining separate ingestion logic per source

### Solution: Python UDF

```python
def parse_datetime(raw):
    # Try 12 different format patterns
    for pattern, fmt, tz in FORMATS:
        if pattern.match(raw):
            try:
                dt = datetime.strptime(raw, fmt).replace(tzinfo=timezone.utc)
                return dt.strftime('%Y-%m-%dT%H:%M:%S+00:00')
            except:
                continue
    return f"UNPARSEABLE:{raw[:30]}"
```

This **gracefully** handles all formats with **intelligent fallback**.

---

## Recommendation for Blog Post

### Updated Claim (More Accurate)

> **Original:** "Snowflake's `TRY_TO_TIMESTAMP` doesn't handle all of these gracefully."

> **Updated:** "Snowflake's `TRY_TO_TIMESTAMP` can parse these formats when you specify the format explicitly, but its AUTO format detection fails on European date formats (DD-MM-YYYY, DD/MM/YYYY) and verbose month names (July 17, 2024). For multi-source ingestion pipelines where the format isn't known in advance, you need format auto-detection with intelligent fallback - which SQL doesn't provide gracefully."

### Accurate Explanation

```markdown
**Why Python?** 

Snowflake's `TRY_TO_TIMESTAMP` requires explicit format specifications for non-US date formats:

- `TRY_TO_TIMESTAMP('17-07-2024')` → NULL ❌
- `TRY_TO_TIMESTAMP('17-07-2024', 'DD-MM-YYYY')` → Success ✅

But real-world ingestion pipelines often receive mixed formats from multiple sources 
without knowing the format in advance. A Python UDF provides robust format auto-detection 
with graceful fallback - handling all common formats in a single pass.
```

---

## Conclusion

**The blog post claim is ACCURATE in spirit** but should be refined:

✅ **Accurate:** `TRY_TO_TIMESTAMP` doesn't gracefully handle European/verbose formats **with AUTO detection**

✅ **Accurate:** Multi-source pipelines need format auto-detection, which Snowflake SQL doesn't provide elegantly

⚠️ **Nuance:** Snowflake CAN parse these formats when you specify the format explicitly - the limitation is AUTO detection, not parsing capability

---

## Recommended Blog Post Edit

**Before:**
> Snowflake's `TRY_TO_TIMESTAMP` doesn't handle all of these gracefully.

**After:**
> Snowflake's `TRY_TO_TIMESTAMP` with AUTO format detection fails on European date formats and verbose month names, returning NULL. While you can parse these by specifying formats explicitly (`TRY_TO_TIMESTAMP('17-07-2024', 'DD-MM-YYYY')`), multi-source ingestion pipelines often don't know the format in advance.

This is more accurate and technically defensible.

