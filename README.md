# PLAVE YouTube Analytics

Automated pipeline that snapshots public statistics of the PLAVE YouTube channel every hour (YouTube Data API v3 ->
GitHub Actions -> PostgreSQL on Supabase) for a Power BI dashboard. Full specification: [SPEC.md](SPEC.md).

> README in progress (SPEC step 11): architecture, how to run and dashboard screenshots will be added.

## Storage (Supabase free tier, 500 MB)

Storage is the main long-term limit of the free setup. Measured on 2026-12-01, 12 days after go-live:

| | Value |
|---|---|
| `fact_video` rows per day | ~4,650 (old tier ~1,800 videos x 2 full runs; recent tier and Official M/V every hour) |
| Size per row (incl. indexes) | ~190 bytes |
| Growth | ~0.9 MB/day, **~320 MB/year** (other tables < 2 MB/year) |
| Database size | 22 MB (schema `plave` 12 MB + ~11 MB Supabase system objects) |
| 500 MB reached | around **Q2 2028** at this rate; sooner during comebacks and as the channel grows |

Check monthly and act before ~400 MB:

```sql
SELECT pg_size_pretty(pg_database_size(current_database()));
```

Options when needed (not implemented yet): keep one snapshot per day for snapshots older than 90 days, export old snapshots
to CSV/Parquet and delete them, run the old-tier full refresh once a day instead of twice, or upgrade the Supabase plan.

## Known data issues

See [docs/API_ISSUES.md](docs/API_ISSUES.md) (zero counts returned by the API, small count decreases, rounded subscriber
count, skipped GitHub cron runs).
