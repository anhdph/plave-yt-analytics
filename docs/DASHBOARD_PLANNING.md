# PLAVE YouTube Analytics - Pre-dashboard Planning 

## Phase 0 — Goals and scope

### 0.1 Audience

| Audience | What they need | Frequency | Design implication | Decisions / actions supported |
|---|---|---|---|---|
| **Me (the author, as a fan)** | Overall numbers and what changed today / this week / this month, how views are growing, whether the channel uploads regularly | Daily | First page (Overview) shows subscribers and the views of the selected period and categories vs the previous period, has a time filter, readable in 30 seconds | Personal curiosity: how the channel is doing; whether a gap in the posting schedule is real or just a feeling |
| **Recruiters / portfolio viewers** | Whether you can ask questions, model data, handle data limitations, and turn data into conclusions | Once, 1–2 minutes | They never open the dashboard. A dedicated **Insights** page with 3–5 conclusions, each backed by one chart, is shown through README + screenshots + analysis report | Whether the candidate is worth an interview |

The dashboard is a personal tool, not shared publicly in the fandom (decided 2026-12-02, see 0.4).

One-sentence goal:
> *Track how PLAVE's official YouTube videos perform and how consistently the channel posts, using public data from YouTube Data API v3 only.*

The goal has two parts:
- **Part 1, video performance:** how views grow, and which videos and content types drive them. During comeback promotions, Overview shows the comeback videos' views by day (category slicer on Official M/V); how fast they grow hour by hour is answered in the comeback analysis report (C1, C4).
- **Part 2, posting habits:** how often and how consistently the channel posts, by content type (e.g. Shorts every week, but a 3-week gap in long-form videos). Measured from upload dates and categories. This is a question fans really ask ("is the company posting too little?"); the same numbers would also show a content team where the gaps in its schedule are.

**Dashboard vs analysis.** The dashboard covers what is worth checking repeatedly (the two parts above). Deeper questions are answered in the **analysis**, shown on the Insights page and in the REPORT.

### 0.2 Main questions, rewritten to be measurable

Questions go from broad to narrow: how much → where from → which videos.

**Part 1, video performance:**

| # | Original question | Rewritten as a measurable question | Answerable yet? | Answered where |
|---|---|---|---|---|
| Q1a | How do views do? | How many views did the channel gain today / this week, compared with yesterday / last week? | **Yes, now**, at daily level or coarser (older videos are fetched every 12h) | Dashboard |
| Q1b | (split from Q1) | Which content types did those views come from? | **Yes, now**, daily level | Insights |
| Q1c | (split from Q1) | Which 10 videos gained the most views in the selected period, and how much of each one's current views was gained in that period? | **Yes, now** | Dashboard |
| Q1d | (split from Q1) | How many views did each Official M/V gain today / this week, compared with yesterday / last week? | **Yes, now**, at daily level on the dashboard. M/Vs are fetched every run since 2026-11-25 (12-hourly before, profiling d); that hourly data is used by the analysis report (C1, C4) | Dashboard |

**Part 1, future: comparing comeback eras.** The pipeline keeps collecting the data now; once at least two comebacks have happened since go-live, these are answered by querying the data and written up as a separate analysis report.

| # | Original question | Rewritten as a measurable question | Answerable yet? | Answered where |
|---|---|---|---|---|
| C1 | How fast is the new M/V? | How many views does a new title M/V reach after 1h / 24h / 7 days, and is it faster or slower than the previous title M/V? | After the 2nd comeback since go-live (the last one, HYPERDRIVE, whose M/V Star Trace came out on 2026-10-12, predates go-live, so it has no 1h / 24h numbers) | Future report |
| C2 | Do older M/Vs benefit? | During a comeback, do **older** M/Vs gain views too, and by how much? | After the next comeback | Future report |
| C3 | Does the channel grow during comebacks? | During a comeback, how many views / subscribers does the channel gain compared with normal periods? | After the next comeback + a few normal weeks. Subscribers are rounded, so compare per week or per era, not per day | Future report |
| C4 | (new) | During a comeback, which hours of the day do the new M/Vs gain the fewest views? | During the next comeback | Future report |
| C5 | (new) | Does the channel post more, or different content types, during comebacks than in normal periods? | Upload data is ready now; needs the comeback dates, listed at report time | Future report |

**Part 2, posting habits:**

| # | Original question | Rewritten as a measurable question | Answerable yet? | Answered where |
|---|---|---|---|---|
| Q2a | Is the company posting too little? | How many videos does the channel post per month, what is the mix by content type (share of each type), and how has this changed over the years? | **Yes, now**, because `dim_video.published_at` has the full channel history | Dashboard |
| Q2b | (new) | How regularly does the channel post each content type: how many days typically pass between two upload days, and how long has it been since the last upload? | **Yes, now** | Dashboard |
| Q2c | (new) | For each content type, what is the longest gap between two uploads, and when did it happen? | **Yes, now** | Dashboard |

Note on Q2: "too little" is a judgment; the dashboard only provides numbers for people to judge for themselves. The only baseline in the data is **the channel's own history**. Comparing with other groups is out of scope. Also, content on Weverse / other livestream platforms is not included, so the page title must say *on the official YouTube channel*.

### 0.3 Data maturity (what data each question group needs)

0.2 says which questions can be answered and where; this table says what data each group needs, how much exists, and the next milestone.

| Questions | Data needed | Status 2026-12-01 | Next milestone |
|---|---|---|---|
| Overview totals (0.1) | Latest snapshot of every video (views) + `fact_channel` (subscribers) | Ready | — |
| Q1a–c | `fact_video`: views gained = sum of every video's views, measured at each full fetch (~every 12h), so daily level or coarser; `dim_video.category_id` for content types | 12 days, with gaps from cron skipping runs on 11/19–11/22 | A few weeks, so week-vs-last-week comparisons have history |
| Q1d | `fact_video`: Official M/Vs, fetched every run (hourly) | Hourly since 2026-11-25 (12-hourly before) | — |
| Q2a–c | `dim_video.published_at` + category (full channel history) | Ready | — |
| C1 | Hourly snapshots of title M/Vs published after go-live | 0 of 2 comebacks | 2nd comeback since go-live |
| C2, C4 | Hourly M/V snapshots during a comeback | 0 comebacks | Next comeback |
| C3 | Views (as Q1a) + `fact_channel` subscribers, across 1 comeback + a few normal weeks; subscribers are rounded, so several months are needed | 12 days, 0 comebacks | Next comeback + a few normal weeks |
| C5 | `dim_video` (full history) + comeback dates | Upload data ready | Comeback dates listed at report time |

→ Implication: **dashboard v1 = Overview (Q1a, Q1c, Q1d) + Posting habits (Q2a–c)**, since the data is enough now. The C questions need no page: the pipeline keeps collecting, and they are answered in a separate report once the milestones above are reached.

### 0.4 Viewing and sharing decision (decided 2026-12-02, refresh changed 2026-12-07)

**Decision: built in Power BI Desktop, Import mode, published to My workspace in Power BI Service with scheduled refresh** (as in SPEC §1 and §12). The dashboard serves my own curiosity; it is a personal tool, not shared publicly in the fandom. Changed from manual refresh in Desktop on 2026-12-07, so the daily check needs no Refresh click and works on phone / web.

| Aspect | Detail |
|---|---|
| Who can view | Only me: My workspace is private, nothing is shared or published to the web |
| Data freshness | Scheduled refresh **3 times a day: 10:30, 16:30, 21:30 Vietnam time** (decided 2026-12-08, was 08:30 / 16:30 / 00:30; schedule time zone set to UTC+07:00), each just after the :17 pipeline run, inside the hours the PC is on (10:00–22:00). **Refresh goes through the gateway on my PC (Connection row), so it only succeeds while the PC is on:** a missed refresh is harmless, but the Service turns scheduled refresh off after 4 failures in a row, i.e. after a little over a day with the PC off. Failure emails are on; re-enable the schedule after such a break. The licence allows 8; 3 keeps Supabase egress low, since every Import refresh downloads the whole of `fact_video` again. Estimate (2026-12-08, ~120 bytes per row): ~1 GB/month now, growing with the table, so a ~5 GB/month free egress limit (to check) is reached around March 2027. Accepted; only the needed columns are loaded (3.1), and actual egress is measured after the first week. The dashboard lags the pipeline by up to ~6h in the day and ~13h overnight (21:30 → 10:30). **Persistent filters are off** (report settings), so every visit starts from the default slicers instead of yesterday's dragged range. Every "today" and "last N days" is anchored to B4 (data as of), not the clock, so a late or failed refresh never shows empty days (2.1.1) |
| Cost / account | Free; Power BI Service needs a work or school account (a personal Gmail / Outlook cannot sign up), so the school account is used. Check in build step 1 that the school allows Power BI sign-in. If the account is closed later (e.g. after graduation), the report is republished from the `.pbip` in git |
| Connection | PostgreSQL connector → Supabase Session pooler, user `powerbi_reader` (read-only), encrypted. Supabase signs its certificate with its own CA, which Windows and the Power BI Service do not trust ("The remote certificate is invalid…"). **Desktop:** Supabase's CA (`prod-ca-2021.crt`, Project Settings → Database → SSL Configuration) installed in the Windows trusted root store. **Service** (build step 1, 2026-12-08): a direct cloud refresh fails, even with encryption off, and the Service has no way to add a CA ([Supabase KB](https://supabase.com/kb/troubleshooting/powerbi-service-error-the-remote-certificate-is-invalid-according-to-the-validation-procedure-640a98)). Fixed with an **On-premises data gateway, standard mode** (free) on my PC: the CA in `LocalMachine\Root` (the gateway runs as a Windows service), a PostgreSQL connection on the gateway, and the semantic model mapped to it in *Gateway and cloud connections*. Personal mode does not work: the Service treats Supabase as a cloud source and never routes it through a personal gateway. Refresh completed. Gateway recovery key kept outside the repo. If the gateway stops being practical, fall back to Desktop with manual refresh (the B4 anchoring keeps that correct too) |
| Portfolio | **README + screenshots + analysis report.** Recruiters never open the dashboard; the `.pbix` is not published |
| Source in git | Saved as a Power BI Project (`.pbip`): model + report as text (TMDL/JSON), so the DAX is readable and diffable on GitHub. No data (`.pbi/cache.abf` stays git-ignored) and no credentials; check `.gitignore` and grep for secrets before the first commit. May need enabling in Options → Preview features |

### 0.5 Scope boundaries (stated explicitly to prevent scope creep)

**Out of scope (not planned):**
- Owner-only metrics: watch time, CTR, retention, traffic sources, viewer geography/demographics, revenue (YouTube Analytics API requires the channel owner's OAuth).
- Comment text / sentiment analysis (only `comment_count` is collected).
- Any channel or platform other than PLAVE's official YouTube channel: broadcaster music-show channels, fancams, member/sub-channels, Weverse, Spotify/Melon.
- Comparison with other groups/channels.
- View forecasting.
- Sub-hourly tracking: 1h is the finest grain the pipeline gives.
- Backfilling data before 2026-11-19 (the API has no history).
- Explaining *why* something changed: the project reports *what* the data shows.

**Deferred (possible later):**
- Member dimension → v2, after checking title coverage (2.2).
- Comeback questions C1–C5 → separate analysis report once the 0.3 milestones are met.

**Phase 0 output:** one-sentence goal, question tables (Q1a–d, Q2a–c, C1–C5), decision 0.4, scope boundaries.

## Phase 1 — Understand the data

### 1.1 Source and pipeline (summary, details in SPEC §4–§9, §11–§12)
- YouTube Data API v3, public data only, channel `UCPZIPuQPrfrUG9Xe_okEmQA`.
- Trigger: hourly at :17 UTC. Since 2026-11-21 the main trigger is cron-job.org calling `workflow_dispatch`; the GitHub `schedule` is only a backup because GitHub drops many scheduled events (API_ISSUES #4). Hours can still be missed, so snapshots can have gaps.
- Each run: fetch channel stats, scan the full uploads playlist, fetch stats + metadata for videos **≤ 30 days old (from `snapshot_ts`, Premieres included) + new videos + every Official M/V**. A *full run* also fetches all older videos; it happens when the latest **successful** full run is ≥ 12h old (a `partial`/`failed` full run does not count, so the next run is full again).
- Transform: validate, repair API zero glitches, flag `is_view_drop`, classify into 15 categories (`config.py`). `snapshot_ts` = run start floored to the hour; `date_key` is in **Vietnam time (UTC+7)**.
- Load: upsert into Supabase (PostgreSQL), schema `plave`, as **cumulative** snapshots. No deltas are stored. Re-running in the same hour overwrites (idempotent). `dim_video` is overwritten with the latest metadata; deleted/private videos just stop getting rows.
- Every run writes one `run_log` row (`success` / `partial` / `failed`).
- Power BI reads with the read-only `powerbi_reader` user, **Import mode, scheduled refresh in Power BI Service through a gateway on my PC** (0.4): the dashboard is only as fresh as its last refresh.

```mermaid
flowchart LR
    subgraph trigger["Trigger · hourly :17 UTC"]
        CJ["cron-job.org<br/>workflow_dispatch (main)"]
        GS["GitHub schedule<br/>(backup, unreliable)"]
    end

    YT[("YouTube Data API v3<br/>public data")]

    subgraph gha["GitHub Actions · python src/main.py"]
        PLAN["Plan<br/>close stale runs<br/>full or hourly?"]
        EX["Extract<br/>channels.list<br/>playlistItems.list (all pages)<br/>videos.list (50 per call)"]
        TR["Transform<br/>validate · zero-glitch repair<br/>is_view_drop · classify (15)<br/>snapshot_ts, date_key UTC+7"]
        LD["Load<br/>upsert ON CONFLICT<br/>(idempotent per hour)"]
    end

    subgraph db["Supabase PostgreSQL · schema plave"]
        DIM["dim_channel · dim_video<br/>dim_category · dim_date"]
        FACT["fact_channel · fact_video<br/>cumulative snapshots"]
        RL["run_log"]
    end

    PBI["Power BI Service (My workspace)<br/>Import mode · scheduled refresh<br/>via gateway on my PC · user powerbi_reader"]

    CJ --> PLAN
    GS -.-> PLAN
    PLAN --> EX
    YT --> EX
    EX --> TR --> LD
    LD --> DIM
    LD --> FACT
    PLAN -- "running → success / partial / failed" --> RL
    RL -. "last successful full run" .-> PLAN
    DIM -. "known videos, Official M/V list" .-> EX
    FACT -. "previous counts" .-> TR
    DIM --> PBI
    FACT --> PBI
    RL --> PBI
```

Solid arrows: data flow. Dotted arrows: the pipeline reads back from the DB to decide what to fetch and to check counts.

### 1.2 Grain of each table

| Table | One row is | Key | Grain notes |
|---|---|---|---|
| `fact_video` | 1 video at 1 hourly snapshot | `(video_id, snapshot_ts)` | Uneven: videos ≤ 30 days, new videos & M/Vs ≤ 24 rows/day; older videos only on full runs, ≈ 2 rows/day (more after a `partial` full run, since the next run is full again). Old-video snapshot hours drift (not fixed at 00:00/12:00). Deleted/private videos stop getting rows, but their old rows stay |
| `fact_channel` | The channel at 1 hourly snapshot | `(channel_id, snapshot_ts)` | ≤ 24 rows/day: gaps when runs are missed or `failed` |
| `dim_channel` | 1 channel (latest attributes) | `channel_id` | 1 row. Overwritten; `updated_at` = metadata last changed |
| `dim_video` | 1 video (latest attributes) | `video_id` | Overwritten, no history of title / category / `published_at` changes. Keeps deleted/private videos, so its row count ≠ channel `video_count` |
| `dim_category` | 1 of 15 categories | `category_id` | Seeded, matches `config.py` |
| `dim_date` | 1 day (Vietnam time) | `date_key` | 2020–2030. Day grain only: no hour table, intraday charts use `snapshot_ts_local` |
| `run_log` | 1 pipeline run | `run_id` | Not 1 row per hour: cron-job.org + backup `schedule` in the same hour give 2 rows with the same `snapshot_ts`; `running`/`failed` rows may have no data. Used for the pipeline health page |

Dashboard implications:
- **Never SUM view_count across multiple snapshots** (it is cumulative). Take **each video's latest value** as of the end of the period, SUM across videos, then subtract the same at the end of the previous period with data. Never take a single global `MAX(snapshot_ts)`: an hourly snapshot only contains recent videos + M/Vs.
- Old videos' "end of day" values are not exactly 24h apart (drifting full-run hours), so their daily deltas are approximate and can shift into the next day.
- A re-run in the same hour overwrites the fact rows, so `fact_*.run_id` points to the **last** run of that hour; the earlier run keeps its `run_log` row with no facts. `run_id` can be NULL. Group `run_log` by `snapshot_ts` before counting "hours with data".
- `dim_video` is current state only: after `reclassify.py`, past reports by category change too; a Premiere's `published_date_key` may move (unverified, see 1.3).

### 1.3 Data dictionary

Source: `sql/01_ddl.sql` (SPEC §10), API mapping in `src/extract.py`. "Derived" = computed by the pipeline, not read from the API.

**`fact_video`**

| Column | Type | Definition | What NULL means | API source | Example |
|---|---|---|---|---|---|
| `video_id` | TEXT | Video ID (PK part, FK `dim_video`) | — (NOT NULL) | `videos.id` | `gH2eDJzaOSE` |
| `snapshot_ts` | TIMESTAMPTZ | Run start floored to the hour, **UTC** (PK part) | — | Derived | 2026-11-25 15:00+00 |
| `snapshot_ts_local` | TIMESTAMP | `snapshot_ts` in Vietnam time, no time zone | — | Derived | 2026-11-25 22:00 |
| `date_key` | INT | VN date of `snapshot_ts_local`, YYYYMMDD (FK `dim_date`) | — | Derived | 20261125 |
| `fetched_at` | TIMESTAMPTZ | Actual time the API response arrived (UTC), one value per `videos.list` call (shared by its batch of 50) | — | Derived | 2026-11-25 15:17:42+00 |
| `tier` | TEXT | `recent` / `old` by video age at the snapshot, so the same video moves from `recent` to `old`: filtering on `tier` is not a fixed group of videos | — | Derived | `recent` |
| `view_count` | BIGINT | Cumulative views | Unexpected (WARNING logged) | `statistics.viewCount` | |
| `like_count` | BIGINT | Cumulative likes | Likes hidden | `statistics.likeCount` | 32,601 |
| `comment_count` | BIGINT | Cumulative comments | Comments disabled | `statistics.commentCount` | 1,152 |
| `concurrent_viewers` | BIGINT | Viewers at that moment; one sample per hour, not the peak | Not live (not started, or already ended) | `liveStreamingDetails.concurrentViewers` | |
| `is_view_drop` | BOOLEAN | Views lower than the latest earlier non-NULL value. Always `false` on a video's first row and when `view_count` is NULL. Drops are small (median 3, max 480 so far, profiling h): **keep these rows**, slightly negative deltas are expected | — | Derived | `false` |
| `run_id` | BIGINT | Run that last wrote the row (FK `run_log`) | Written outside a logged run (in practice only the local test `python src/load.py`) | Derived | |

**`fact_channel`**

| Column | Type | Definition | What NULL means | API source | Example |
|---|---|---|---|---|---|
| `channel_id` | TEXT | Channel ID (PK part, FK `dim_channel`) | — | `channels.id` | `UCPZIPuQPrfrUG9Xe_okEmQA` |
| `snapshot_ts`, `snapshot_ts_local`, `date_key`, `fetched_at`, `run_id` | | Same as `fact_video` (`fetched_at` is from the `channels.list` call, so it differs from the videos' `fetched_at`) | | | |
| `subscriber_count` | BIGINT | Subscribers, **rounded** by YouTube | Subscribers hidden | `statistics.subscriberCount` | 1,220,000 |
| `view_count` | BIGINT | Channel views, **refreshed only every 2–4 days**. **Not used for growth**: use summed video views | Unexpected | `statistics.viewCount` | 962,809,654 |
| `video_count` | INT | Public videos on the channel | Unexpected | `statistics.videoCount` | 1,843 |

**`dim_video`**

| Column | Type | Definition | What NULL means | API source | Example |
|---|---|---|---|---|---|
| `video_id` | TEXT | Video ID (PK) | — | `videos.id` | `gH2eDJzaOSE` |
| `channel_id` | TEXT | FK `dim_channel` | — | `snippet.channelId` | |
| `title` | TEXT | Latest title | — | `snippet.title` | |
| `published_at` | TIMESTAMPTZ | Publish time, **UTC**. Premieres: may change after the premiere airs — **unverified**, note it before and after the next Premiere | — | `snippet.publishedAt` | |
| `published_date_key` | INT | VN date of `published_at` (FK `dim_date`; planned as an inactive relationship in Power BI, see 3.1) | — (always set; `published_at` is NOT NULL) | Derived | 20261108 |
| `duration_sec` | INT | Length in seconds. Exclude NULL and 0 from average length | Missing / malformed in the API | `contentDetails.duration` | 0 for an upcoming live (`P0D`) |
| `tags` | JSONB | Array of tags; Power BI reads it as text | No tags | `snippet.tags` | |
| `youtube_category_id` | TEXT | YouTube's own category (not ours) | Missing in the API (not seen yet) | `snippet.categoryId` | |
| `live_broadcast_content` | TEXT | `none` / `upcoming` / `live` at last fetch | Missing in the API (not seen yet) | `snippet.liveBroadcastContent` | `none` |
| `actual_start_time` | TIMESTAMPTZ | Stream / Premiere start (UTC) | Not streamed, or not started | `liveStreamingDetails.actualStartTime` | |
| `actual_end_time` | TIMESTAMPTZ | Stream / Premiere end (UTC) | Not ended or not streamed | `liveStreamingDetails.actualEndTime` | |
| `category_id` | SMALLINT | One of 15 categories (FK `dim_category`) | — | Derived (`config.py`) | |
| `first_seen_at` | TIMESTAMPTZ | When the pipeline first stored the video. Backfilled videos all have the go-live time (2026-11-19): never use it as a publish date | — | Derived | |
| `updated_at` | TIMESTAMPTZ | When the row last **changed** (API metadata or `reclassify.py`); equals `first_seen_at` if never changed | — | Derived | |

**`dim_channel`**

| Column | Type | Definition | What NULL means | API source | Example |
|---|---|---|---|---|---|
| `channel_id` | TEXT | Channel ID (PK) | — | `channels.id` | `UCPZIPuQPrfrUG9Xe_okEmQA` |
| `title` | TEXT | Channel name | — | `snippet.title` | |
| `custom_url` | TEXT | Handle | No handle | `snippet.customUrl` | |
| `uploads_playlist_id` | TEXT | Uploads playlist (UC… → UU…) | — | `contentDetails.relatedPlaylists.uploads` | |
| `published_at` | TIMESTAMPTZ | Channel creation time (UTC) | Missing in the API | `snippet.publishedAt` | |
| `first_seen_at`, `updated_at` | TIMESTAMPTZ | Same as `dim_video` (`updated_at`: API metadata only, no reclassify here) | — | Derived | |

**Other tables (short)**

`dim_category`: seeded, mirrors `config.py`. No NULLs.

| Column | Type | Definition | Example |
|---|---|---|---|
| `category_id` | SMALLINT | Category ID (PK) | 1 |
| `category_name` | TEXT | Category name (unique) | `Official M/V` |
| `priority` | SMALLINT | Rule evaluation order, 1 = checked first (unique) | 12 |

`dim_date`: seeded, 1 row per day 2020–2030 (Vietnam calendar date). No NULLs.

| Column | Type | Definition | Example |
|---|---|---|---|
| `date_key` | INT | YYYYMMDD (PK) | 20261125 |
| `full_date` | DATE | Calendar date (unique) | 2026-11-25 |
| `day_of_month` | SMALLINT | 1–31 | 25 |
| `day_of_week` | SMALLINT | ISO, 1 = Monday … 7 = Sunday | 3 |
| `day_name` | TEXT | English day name | `Wednesday` |
| `iso_week`, `iso_year` | SMALLINT | ISO week and its year (differ from `year` around New Year) | 48, 2026 |
| `month`, `month_name` | SMALLINT, TEXT | 1–12, English month name | 11, `November` |
| `quarter`, `year` | SMALLINT | 1–4, calendar year | 4, 2026 |
| `is_weekend` | BOOLEAN | Saturday or Sunday | `false` |

`run_log`: 1 row per pipeline run, for the pipeline health page. Times are UTC.

| Column | Type | Definition | What NULL means |
|---|---|---|---|
| `run_id` | BIGINT | Run ID (PK, identity) | — |
| `snapshot_ts` | TIMESTAMPTZ | Run start floored to the hour (same as the facts it wrote) | — |
| `start_time` | TIMESTAMPTZ | Actual start | — |
| `end_time` | TIMESTAMPTZ | Actual end | Still `running` (or killed before finishing) |
| `status` | TEXT | `running` / `success` / `partial` / `failed` | — |
| `run_type` | TEXT | `hourly` / `full` | — |
| `trigger_source` | TEXT | `schedule` / `workflow_dispatch` / `local` | Nullable in the DDL, not expected |
| `videos_in_playlist` | INT | Video IDs in the uploads playlist | Still `running`, or failed before that step |
| `new_videos` | INT | Playlist videos not yet in `dim_video` | Same |
| `videos_fetched` | INT | Videos returned by `videos.list` | Same |
| `rows_inserted` | INT | Fact rows upserted (channel + video) | — (default 0) |
| `rows_failed` | INT | Rows skipped by validation | — (default 0) |
| `quota_units_used` | INT | API requests sent, retries included | — (default 0) |
| `error_message` | TEXT | On `partial`: failed batches / skipped rows. On `failed`: the error. Run that never finished: `Run did not finish (killed or timed out)` | `success` |

Other notes (see also 1.2):
- **Time zones.** In the DB only `snapshot_ts_local` is Vietnam time; every other timestamp is UTC. Power BI converts every timestamp to Vietnam time at load (3.1), so everything is shown and calculated in Vietnam time. UTC+7 has no daylight saving time, so differences between timestamps stay correct.
- **Time since publish = `fetched_at − published_at`.** `snapshot_ts` is floored to the hour while runs fire at :17 or later, which is a 10–30% error at hours 1–3. Use `snapshot_ts` / `date_key` only for grouping.
- **Counts may be repaired.** A 0 after a value > 0 is stored as the previous value (API_ISSUES #1), and no column marks it. `like_count` can also drop by 1–10 with no flag (API_ISSUES #2).

Besides the column data dictionary, add a **metric dictionary** (phase 2) to define derived metrics.

### 1.4 Data profiling — summary

Queries and full results: [DATA_PROFILING.md](DATA_PROFILING.md). Run on 2026-12-07 unless noted; other sections cite them as "profiling a" … "profiling p".

| | Check | Result |
|---|---|---|
| a | Hours with data, largest gaps | 385 of 420 hours (91.7%). Every gap over 1h is on 2026-11-20–21 (GitHub `schedule` dropping runs before cron-job.org took over); since 2026-11-22 only 1 hour missed |
| b | Hours with more than one run | 41 hours have 2 runs (cron-job.org + backup `schedule`). All 426 runs `success` (35 full, 391 hourly) |
| c | Fetch delay after the hour | Median 17.6 min, p99 57.8 min, so elapsed time must come from `fetched_at` |
| d | Snapshots per video per day | Full-run-only videos: 2.00 a day. Hourly group: 22.5–24 since 2026-11-26. Hourly Official M/V data starts on 2026-11-25 (12-hourly before) |
| e | Hourly coverage of videos published since go-live | 21 videos, every hour covered (± 1) except the 2 published before or during the early gaps: velocity is usable for every video published from 2026-11-21 |
| f | Subscriber steps | One value (1,220,000) for 18 days: subscribers can only be read per month |
| g | NULLs and special values | 1,855 videos: no NULL views, hidden likes, disabled comments, or NULL / 0 durations |
| h | View drops | 1,815 drops on 547 videos; median 3 views, max 480 |
| i | Smoothness of hourly views | Jagged: counts freeze for 1–3h, then catch up, and the time between fetches is not always 1h. Read views/hour over several hours |
| j | `dim_video` vs channel `video_count` | 1,855 = 1,855: no video missing |
| k | Category distribution | First upload 2022-07-28. Series that ended: LASSGO PLAVE (2025-02-25), PL:RADIO (2025-07-28), Shorts - Clip (2025-08-13) |
| l | Monthly posting frequency | Months with no upload exist (2022-08). Three regimes: ~20–30 videos a month until 2024-05, median 56 from 2024-06 to 2025-07, median 27 since 2025-08, comeback months at 82 |
| m | Classification check | 150 videos (10 per category): 0 clear errors; the edge cases are a matter of definition |
| n | Publish time vs stream start | Lives are published ~2.6h after the start (≈ stream end), so ~23% get the next date; Premieres exactly at the start. `published_at` is kept |
| o | Shorts per quarter by Shorts category | The end of Shorts - Clip is real (titles read): the last Shorts cut from lives is on 2025-08-13, and total Shorts had already halved |
| p | Highlights per quarter | The weekly highlight series ends on 2025-08-18, the same week as o |
| — | Channel vs video views (2026-12-01) | No video missing, yet summed video views are a stable ~78.5% of channel views (~21.5% gap), most likely deleted / private videos still counted by the channel. Total views = summed video views; channel views are reference only |

**Phase 1 output:** pipeline diagram, grain table, data dictionary, profiling results (a–p) summarized in 1.4, queries in DATA_PROFILING.md.

## Phase 2 — Metrics, dimensions and questions per page

### 2.1 Metric dictionary

Each derived metric is defined once here; 3.3 maps the IDs to DAX measures. **v1** = on the dashboard. **Analysis** = not on the dashboard: computed by query for the analysis report (C questions: how fast new videos grow, comeback era comparisons) once enough data exists (0.3). There is no comeback page: a comeback is new videos on the same channel, so the same pages are used.

#### 2.1.1 Rules that apply to every metric

**Time: Vietnam time (UTC+7).**
- Day = 00:00–24:00; week = ISO week Mon–Sun (`dim_date.iso_week`); month = calendar month. Every axis, slicer and "today" uses Vietnam time.
- **Today = the Vietnam date of B4 (data as of), never the clock** (`TODAY()` / `NOW()` are not used; decided 2026-12-07). If the last refresh was on the 5th and the report is opened on the 7th, "this week" still ends on the 5th instead of showing the 6th and 7th as days with 0 views gained. The same anchor is used by the complete-period flags, P7, P9 and D4.
- **The current period is shown and compared as it is, with no "in progress" label** (decided 2026-12-07): the latest data so far is compared with the full previous period, so a period that has just started is naturally lower (e.g. on a Monday, this week so far vs the whole of last week). The one exception: the page-2 monthly medians (P1, P5) use complete months only, since a median is not a comparison and one short month would pull it down.
- Elapsed time (velocity, views/hour, gaps) comes from timestamps (`fetched_at`, `published_at`, `actual_start_time`), so the time zone does not matter. Release-day performance is compared by **hours since release**, never by calendar day: PLAVE releases at 18:00 KST = 16:00 Vietnam time, so the release day has only 8 hours in Vietnam time.

**Slicers.**
- **Time slicers** (built as in 3.2.2). **Both pages: a date range bar + a dropdown of shortcuts** (Posting habits decided 2026-12-07, Overview 2026-12-08, so the two pages work the same way). The bar always shows the range in use, from date to date, and can be dragged; the dropdown sets the bar's span. To drag wider than the shortcut, pick the widest option first. There is no *custom* option.
- **Overview time slicer:** today, this week (default), this month, this year, all (from 2026-11-20); calendar periods, decided 2026-12-07 (today added 2026-12-08). Today = the date of B4 so far, this week = Monday (ISO week) to today, this month = the 1st to today, this year = 1 January to today, today included with its data so far. Each is compared with the **whole previous** day / week / month / year: on Monday 7 Dec, this week = 7 Dec vs 30 Nov – 6 Dec. `All` has no comparison. **Dragged bar:** once the range differs from the shortcut's, it is compared with the same number of days just before it (3–9 Dec vs 26 Nov – 2 Dec); the KPI always names the dates it compares with. The bar starts on 2026-11-20. A previous period before 2026-11-20 has no data, so the comparison stays blank (e.g. this month vs November until 2027-01, this year until 2028). The total views KPI, the chart and the video table take their period from it; subscribers ignore it (decided 2026-12-08). Earliest date: 2026-11-20 (go-live day excluded, G1).
- **Posting habits time slicer**, by publish date: last 3 months, last 12 months, full history (default, from the first upload, 2022-07-28). No 7 / 30-day options: page 2 works in months and in gaps of weeks to months, so a short range leaves the KPIs blank. A gap belongs to the range that contains its **end** date (the ongoing gap ends at B4, data as of). The shortcuts start on the 1st of a month: on 7 Dec 2026, last 12 months = 1 Dec 2025 – 7 Dec 2026 (12 complete months + December so far). If the bar is dragged to mid-month, the cut months stay on the chart as they are, but the monthly medians (P1, P5) skip them.
- **Category slicer** (15 categories of `dim_category`) on Overview and Posting habits only; every metric on those pages follows it except subscribers (B3), days since last Official M/V (P9) and the Official M/V month markers (P1), which say so. **Not synced** across pages, so unticking Shorts on one page never silently changes another; each page starts with all categories and its title shows the active filter.
- **No slicers** on Data & pipeline health (`run_log` / `fact_channel` have no category) or on Insights (a slicer could make a chart contradict its fixed headline).

**Shorts views.** Since 2025-03-31 YouTube counts a Shorts view on every play and replay, with no minimum watch time, so Shorts views are inflated. Every metric is still computed the same way for every category, Shorts included.

**As-of value.** A video's views as of time T = `view_count` of its **latest snapshot with `snapshot_ts` ≤ T**, carried forward if it has no snapshot near T. This keeps cumulative metrics safe:
- Old videos (~2 snapshots a day) do not drop out of the total after a missed full run.
- Deleted / private videos keep their last value, so they add 0 instead of a large negative delta.
- Never use one global `MAX(snapshot_ts)`: an hourly snapshot only holds recent videos and M/Vs.

**Which videos count.**
- A video counts from its `published_at`. Videos still `upcoming` (scheduled lives / Premieres) are excluded everywhere.
- Category is **current state** (`dim_video` is overwritten): after `reclassify.py`, past numbers by category change too.
- **Survivorship:** `dim_video` only has videos that were public on 2026-11-19 or published since, so posting history means *videos that still exist*, not *videos ever posted*. The ~21.5% gap between channel views and summed video views (1.4) suggests removed content is not negligible. Check any historical posting finding (e.g. Insights candidate 1) before publishing. The API cannot see removed videos, so the check is external: compare the channel's public video count at a few past dates (archived copies of the channel page on the Wayback Machine, or Social Blade) with the `dim_video` videos published up to each date. If the counts cannot be found or differ a lot, the headline says *videos still public* and does not compare early years.

**Aggregation type** (column *Agg*), which decides how totals and subtotals are computed:
- **S** (semi-additive): a level at a point in time; sums across videos, never across time.
- **A** (additive): sums across videos and across time.
- **N** (non-additive): ratios, medians, shares, max; every total is recalculated from the underlying rows, never summed from subtotals.

**NULLs.** NULL likes (hidden) / comments (disabled) are unknown, not 0: the video is left out of the B2 total, and the number left out is shown next to it.

#### 2.1.2 Base metrics (v1)

| ID | Metric | Agg | Definition | Rules and caveats |
|---|---|---|---|---|
| B1 | Views (latest) | S | Σ over videos of views as of the end of the filter context (default: now) | Not shown on Overview: its total views KPI is G1 (decided 2026-12-08). Used by G8 and D6, and in the Phase 4 number check |
| B2 | Likes (latest), Comments (latest) | S | As B1, on `like_count` / `comment_count` | Not on the dashboard and not in the model (likes / comments are not loaded, 3.1): a SQL query for the Phase 4 number check. NULLs excluded and counted. `like_count` can drop by 1–10 (API_ISSUES #2) |
| B3 | Subscribers (latest) | S | `fact_channel.subscriber_count` as of the end of the filter context | Channel level, so the category slicer never applies (`fact_channel` has no category). YouTube **rounds down to 3 significant figures**: at 1.22M one step = 10,000 |
| B4 | Data as of | — | Latest `fact_video.fetched_at`, Vietnam time. From `fact_video`, not `fact_channel` (decided 2026-12-08): the tables are read one after another during a refresh, so a pipeline run committing in between could put `fact_channel` an hour ahead of the views that B1 and G1 are computed from | On every page except Insights, whose charts carry their own fixed "as of" date (the model refreshes several times a day, 0.4) |

#### 2.1.3 Growth: where views come from (Q1, v1)

| ID | Metric | Answers | Agg | Definition | Rules and caveats |
|---|---|---|---|---|---|
| G1 | **Views gained** | Q1a, Q1c, Q1d | A | Σ over videos of (views as of end of period − views as of end of previous period) | Main growth metric; from `fact_video`, never from channel views. Period = a day on the chart axis, or the Overview slicer period. **Overview KPI "Total views"** = G1 for the selected period and categories (e.g. this week + Promo = the views Promo videos gained this week), with G2 under it (decided 2026-12-08). Under `All` it counts from 2026-11-20, not the lifetime total. A video published inside the period starts from 0. A video published earlier with no snapshot before the period is excluded (only on go-live day 2026-11-19, which no growth chart shows). Small negative deltas (`is_view_drop`) are kept. Old videos' snapshot hours drift ±12h, so daily values are approximate: daily charts add a 7-day rolling average. Days without a successful full run (D2) are listed on page 3, not marked on the chart (decided 2026-12-08). Q1d = G1 with the category slicer on Official M/V, compared per video by G2; hour-by-hour M/V growth is analysis only (V3) |
| G2 | Views gained vs previous period | Q1a, Q1d | N | G1 − G1 of the previous period (2.1.1: the whole previous day / week / month / year; the same number of days just before a dragged range; none under `All`), also as % | Three uses on Overview. **Under the total views KPI** (Q1a): G1 of the slicer period, today's data so far included, vs the previous period, with the dates it compares with, e.g. on Thursday 10 Dec with this week: `3.9M · ▼44% vs 30 Nov – 6 Dec`. Lower early in the day is expected (2.1.1). **Day-bar tooltip:** each day vs the day before and vs **the same weekday last week**, because views follow the weekly live schedule. **Video table column** (Q1d): the KPI's comparison per video, as %; "new" for a video published inside either period, blank when the previous period starts before 2026-11-20 |
| G5 | Views gained by category | Q1b | A | G1 by category | Insights only |
| G7 | Official M/V share of views gained | Q1b | N | G1 of Official M/Vs ÷ G1 of all videos | Insights only. Does the channel live on its ~17 M/Vs or on its whole catalog? |
| G8 | Share of current views gained | Q1c | N | Per video: G1 in the selected period ÷ views at the end of the period (e.g. +500K, now 750K → 67%) | Overview table column. 100% for a video published inside the period |
| G9 | Share of catalog vs share of views gained | Q1b | N | Per category: share of the videos published up to the end of the period (the catalog) vs share of G1 over a complete period (default: last 4 weeks) | Insights. Shows which content types pull more views than their share of the channel (e.g. 30% of the videos, 5% of the views gained). Both sides cover the whole catalog: comparing uploads *in* the period (new videos only) with views gained by *all* videos would mix two bases. Catalog = videos still public, the same videos G1 counts; upcoming excluded. Only from go-live, since G1 needs snapshots. Shorts' share of views is inflated (2.1.1) |

#### 2.1.4 Posting habits (Q2, v1)

All by publish date (`published_date_key`, Vietnam time), within the page-2 slicer, subject to survivorship (2.1.1). A live's `published_at` is roughly when the stream ends (median 2.6h after the start), so ~23% of lives are dated the next day; accepted (profiling n).

| ID | Metric | Answers | Agg | Definition | Rules and caveats |
|---|---|---|---|---|---|
| P1 | Videos published | Q2a | A | Videos per day / week / month | A period with no upload is **0, not blank** (an average would skip a blank month and come out too high), but only from the first upload to the current month; outside that it stays blank, or the axis would run over all of `dim_date` (2020–2030). Page-2 KPI: **median** videos/month over the complete months **lying entirely inside** the range (median, not mean: comeback months spike, and there is no era table to separate them). Chart: stacked columns per month × category group, with a reference line at that median. Over the full history the median mixes three posting regimes (Insights candidate 1), so a page note says it is not today's normal; last 12 months gives that. Months with ≥ 1 Official M/V are marked whatever the category slicer, labelled "Official M/V released", not "comeback", since Official M/V also includes Special, Lyric and Japanese videos |
| P2 | Upload mix | Q2a | N | % of uploads per category group, per year | 100% stacked columns; the current year as it is so far. Next to P1 because a share can rise while the count stays flat (other types falling). Colored by group, so the Shorts - Clip / General comparability limit (SPEC §7) does not apply |
| P5 | Live hours | Q2a | A | Σ (`actual_end_time` − `actual_start_time`) of the Live & Radio group per month (PL:RADIO counts: it is streamed too) | Tooltip of the P1 chart. Page-2 KPI: median live hours per complete month lying entirely inside the range. Lives with no start / end time (re-uploads, upcoming) are excluded, and their number is shown |
| P6 | Longest gap between uploads | Q2c | N | Longest time in days between two consecutive **upload days** (Vietnam dates) in the selected categories, with its start and end dates. **Includes the ongoing gap** (last upload day → date of B4, data as of). Whole days like P7 and P8 (decided 2026-12-08), so the three matrix columns share one unit | Page-2 matrix column, dates in the tooltip. One event decides it and it grows with the range, so it is a fact to report, not a measure of habit (that is P8). Group rows are recomputed on all the group's uploads, never from child rows |
| P7 | Days since last upload | Q2b | S | Today − date of the latest video in the selected categories | Upcoming videos excluded, so never negative. Page-2 matrix *current gap* column |
| P8 | Median gap | Q2b | N | Median days between two consecutive **upload days** (Vietnam dates) in the selected categories; completed gaps only (the ongoing one is P7) | By upload day, not by video: a comeback day with several uploads would add gaps of 0 and pull the median down. A measure, not a calculated column, since the gaps depend on the selected categories. Page-2 matrix column |
| P9 | Days since last Official M/V | Q2b | S | Today − date of the latest Official M/V | KPI on page 2: how fans count the gap between comebacks (공백기). **Ignores the category and time slicers** (like B3), and the card says so. Official M/V includes Special / Lyric / Japanese videos, so it is not exactly "days since the last comeback" |

Page-2 KPIs are P1, P5 and P9 because they still mean something with all categories selected. With all categories, the median gap (P8) is ~1 day and the longest gap (P6) a few days, so both are shown per type in the matrix only.

#### 2.1.5 Data quality (page 3, v1)

| ID | Metric | Agg | Definition | Rules and caveats |
|---|---|---|---|---|
| D1 | Hours with data | N | Distinct `fact_channel.snapshot_ts` ÷ hours since go-live (2026-11-20 00:00 Vietnam time, profiling a) | From `fact_channel`, not `run_log` (2 runs can share an hour). Page 3 has no time slicer, so the period is fixed: a card since go-live next to D5 (last 7 days), plus a table of the largest gaps |
| D2 | Full-run coverage | — | Successful full runs per day; days with 0 are flagged | On a flagged day older videos get no new values, so their views are counted on the next day (G1) |
| D3 | Failed / partial runs, peak quota | — | `run_log` rows with status `failed` or `partial`, in the last 7 days and since go-live; highest daily Σ `quota_units_used` as % of the 10,000-unit daily quota | Two cards, not charts: all runs have succeeded so far and quota use is low and flat, so a chart would show nothing. Runs per day would also mislead (~26 a day, as the backup `schedule` run shares the hour with cron-job.org); a chart added later counts distinct `snapshot_ts`, not runs |
| D4 | Hours since last successful full run | — | B4 − `start_time` of the latest `run_log` row with `run_type = 'full'` and `status = 'success'` | Page-3 KPI. Older videos only update on full runs, so this is how stale their part of G1 is. Normally ≤ 13h (a full run is due 12h after the last one, at the next hourly run); flagged above that |
| D5 | Missed hours, last 7 days *(rolling)* | A | Hours in the 7 days before B4 with no `fact_channel` snapshot | Page-3 KPI. D1 as a count over a recent window, so the gaps of 2026-11-20–21 do not weigh on it forever |
| D6 | Video views ÷ channel views | N | B1 (all categories) ÷ latest `fact_channel.view_count` | Page-3 card (added 2026-12-07). Normally ~78.5% (the ~21.5% gap, profiling); a sudden drop means missing videos, a failed batch or a video just deleted / made private. Also the Phase 4 check |

#### 2.1.6 Velocity: how fast a new video grows (analysis only)

For every video released after go-live, not only M/Vs; feeds C1 / C4 in the analysis report.

| ID | Metric | Answers | Definition | Rules and caveats |
|---|---|---|---|---|
| V1 | Views at release + 1h / 24h / 7d | C1 | Release time T0 = `actual_start_time` for Premieres, else `published_at`. Value at T0 + N = **linear interpolation** between the two snapshots around the mark, by `fetched_at` | The first snapshot after the mark always overstates (by up to 30–50% at 1h). "Approximate" if the two snapshots are more than 2h apart. Only videos released after go-live. Comparable with fandom "24h views" (counted from release time); YouTube's official debut numbers may differ because invalid views are removed later |
| V2 | View curve | C1 | Cumulative views by hours since release (T0 as V1) | Several videos can share the axis (e.g. the new title M/V vs the previous one) |
| V3 | Views/hour | C1, C4 | View delta between 2 consecutive snapshots ÷ hours between their `fetched_at` | Never assume 1h (gaps) |

#### 2.1.7 Comeback era comparisons (analysis only)

These need comeback dates and at least one comeback since go-live (0.3).

| ID | Metric | Answers | Definition | Rules and caveats |
|---|---|---|---|---|
| V4 | Catalog uplift | C2 | Views gained **per day** by Official M/Vs released before the comeback: during the era vs the 14 days before | Per day, because the two periods differ in length |
| V5 | Subscriber change | C3 | B3 change per month, and the date each new value first appears | One step is 10,000 at the current level, so slower growth shows as 0. Never plot daily changes |

### 2.2 Dimensions

| Dimension | Source | Used by | Notes |
|---|---|---|---|
| Date (Vietnam time) | `dim_date` | Almost every metric | Two roles: snapshot date (`date_key`, active) and publish date (`published_date_key`, inactive, `USERELATIONSHIP`). Mark as date table on `full_date`. One hierarchy: Year → Quarter → Month → Day (no ISO week hierarchy: no v1 visual has a week axis). Power BI calculated column: `is_complete_month` (set at refresh against B4), for the monthly medians P1 and P5, the only complete-period rule left (2.1.1). No `week_start` / `is_complete_day` / `is_complete_week` (dropped 2026-12-08): no v1 visual has a week axis, and current periods are shown as they are |
| Day of week | `dim_date.day_of_week`, `day_name` | G2 | Sort `day_name` by `day_of_week` |
| Hour of day (Vietnam time) | `fact_video.snapshot_ts_local` | V3 (analysis only) | `dim_date` has no hour level |
| Category (15) | `dim_category` | Category slicer (pages 1–2), G5, G9, P2, P6–P8, page-2 matrix rows (under their group) | Order and colors come from the category group, not from `priority` (the rule evaluation order, which would put Shorts first) |
| Category group (6) | Power BI calculated column on `dim_category` | Legends and colors (P1, P2, Insights), page-2 matrix rows | Mapping below. For display only: which video is in which category stays in `config.py`. If a category is renamed or added there, update this column |
| Video | `dim_video` | Overview video table (G1, G2, G8) | Title, category, publish date (Vietnam time), duration. Calculated column: thumbnail `https://i.ytimg.com/vi/<video_id>/mqdefault.jpg` (data category *Image URL*; no pipeline change) |
| Hours since release | `fact_video`: (`fetched_at` − T0) in hours, T0 as in V1 | V2, V3 | Analysis only: computed in the report queries, not in Power BI |
| Member | Not available | — | **Deferred to v2.** If done: a rule finding member names in titles (in `config.py`) + a many-to-many video↔member bridge table, since a video can feature several members. First check what % of lives have a member name in the title, in Korean and English (예준 / Yejun, 노아 / Noah, 밤비 / Bamby, 은호 / Eunho, 하민 / Hamin); if low, not worth it |

**Category group mapping**

| Group | Categories |
|---|---|
| Music | Official M/V, Official Audio, Cover, Performance |
| Live & Radio | Live, PL:RADIO |
| Variety | LASSGO PLAVE, PL:SENT, Highlight, Behind |
| Promo | Promo |
| Shorts | Shorts - Clip, Shorts - Promo, Shorts - General |
| Other | Other |

### 2.3 Pages and the main question of each

4 pages, about 6 visuals each at most. A metric that does not answer its page's question is cut rather than given a new page.

| Page | Main question | Answers | Shown (IDs from 2.1) | Audience | Data ready? |
|---|---|---|---|---|---|
| 1. Overview | *What changed on the channel in the selected period (today / this week / this month / this year), and which videos drove the views?* | Q1a, Q1c, Q1d | KPIs: subscribers (B3, ignores both slicers), total views = views gained in the selected period and categories (G1) vs the previous period (G2). Chart: views gained per day of the period (G1) with a 7-day rolling average, today's bar as it is so far; tooltip: vs the day before and the same weekday last week (G2). Table: top 10 videos by views gained: thumbnail, title, views gained (G1), vs previous period (G2), share of current views gained (G8). Slicers: time = date range bar + dropdown, as on page 2 (everything except subscribers), category (everything except subscribers; Official M/V only → Q1d) | Me, daily (30 seconds) | Yes |
| 2. Posting habits on the official YouTube channel | *How much does the channel post, of which content types, and how regularly?* | Q2a–c | KPIs: median videos/month (P1), median live hours/month (P5), days since last Official M/V (P9, ignores slicers). Chart: videos per month × category group (P1), median line, Official M/V months marked, live hours in the tooltip (P5). Chart: upload mix per year, 100% stacked (P2). Matrix, groups expandable to categories: videos (P1), median gap (P8), longest gap with its dates in the tooltip (P6), current gap (P7). Slicers: publish date, category. Page notes: over the full history the median mixes three posting regimes (~25, 56, 27 videos/month), so it matches none of them; set the publish date to one regime (e.g. from 2025-08) for today's normal; only videos still public | Me; recruiters via screenshot | Yes, for the videos that still exist (survivorship, 2.1.1) |
| 3. Data & pipeline health | *How trustworthy is this data?* | — | KPIs: data as of (B4), hours since last successful full run (D4), missed hours in the last 7 days (D5). Hours with data since go-live (D1) and the largest gaps, days without a successful full run (D2), failed / partial runs and peak quota as cards (D3), video views ÷ channel views (D6). Limitations and data quality text, as in the README: the ~21.5% gap between channel and video views, the classification check (profiling m). No slicers | Me, when a number looks odd; recruiters via screenshot | Yes |
| 4. Insights | *What did the data show?* 3–5 conclusions, each with one chart and one sentence | Q1b + highlights of Q1 / Q2 | Views gained by category (G5), share of catalog vs share of views gained (G9), Official M/V share of views gained (G7), findings from the other pages. No slicers: each chart has fixed filters, a fixed period and its "as of" date, so a screenshot can be reproduced | Recruiters via screenshot (they never open the dashboard, 0.4) | Candidates 1 and 3: yes (`dim_video`). Candidate 2 (G9) needs 4 complete ISO weeks (2026-11-23 to 2026-12-20), so from 2026-12-21 |

SPEC §12 summarizes this phase and defers to it.

**Phase 2 output:** metric dictionary, dimension list, page + question table, category group mapping.

## Phase 3 — Data model and dashboard build

### 3.1 Data model

Star schema: fact tables (many rows of measurements) in the middle, dim tables (for filtering and grouping) around them. Filters flow from dim to fact (one-to-many).

```
                 dim_date ─────────────┐ (active: date_key)
                    ┆ (inactive:        │
                    ┆  published_date)  ▼
dim_category ──▶ dim_video ──────▶ fact_video
                                      

dim_channel ───────────────────▶ fact_channel ◀── dim_date (active)

run_log (disconnected, only for the pipeline health page)
```

- **No `dim_channel → dim_video`**: there is one channel, so it filters nothing and only adds a second path into `fact_video`.
- **Two date paths into `fact_video`.** With `USERELATIONSHIP(published_date_key)`, both `dim_date → fact_video` and `dim_date → dim_video → fact_video` are active: ambiguous. Measures that read only `dim_video` (P1, P2, P6–P9) are safe. A measure using the publish date **and** `fact_video` must also turn the snapshot-date path off: `CROSSFILTER(fact_video[date_key], dim_date[date_key], None)`.
- **Everything is Vietnam time** (2026-12-08). The facts load `snapshot_ts_local` (already Vietnam time), not `snapshot_ts`. The other timestamps are UTC and are converted in Power Query (`DateTimeZone.SwitchZone(_, 7)`, then drop the zone): `fetched_at`, `published_at`, `actual_start_time`, `actual_end_time`, and `run_log`'s `snapshot_ts`, `start_time`, `end_time`. All differences (D4, gaps) then use one clock. Where 2.1 says `snapshot_ts`, the model uses `snapshot_ts_local`.
- **Only the columns the pages need are loaded** (2026-12-08), since every refresh downloads all of `fact_video` (0.4). The selection folds into the SQL, so the other columns never leave Supabase.

| Table | Loaded | Not loaded |
|---|---|---|
| `fact_video` | `video_id`, `snapshot_ts_local`, `date_key`, `fetched_at`, `view_count` | `snapshot_ts`, `tier`, `like_count`, `comment_count`, `concurrent_viewers`, `is_view_drop`, `run_id` |
| `fact_channel` | `channel_id`, `snapshot_ts_local`, `date_key`, `subscriber_count`, `view_count` | `snapshot_ts`, `fetched_at` (B4 comes from `fact_video`), `video_count`, `run_id` |
| `dim_video` | All other columns | `tags`, `youtube_category_id`, `first_seen_at`, `updated_at` |
| `dim_channel`, `dim_category`, `dim_date`, `run_log` | All (small) | — |

### 3.2 Additions (Power BI only, no DB change)

| Addition | Where | Notes |
|---|---|---|
| Category group, `group_order`, `category_order` | Columns on `dim_category` | Mapping in 2.2. The order columns sort legends in mapping order (*Sort by column*), not alphabetically or by `priority` |
| `views_delta`, `is_baseline` | Columns on `fact_video` | 3.2.1. Basis of B1, G1, G2, G8, G9, D6 |
| `is_complete_month` | Column on `dim_date` | Against the date of B4, for the P1 / P5 medians |
| Thumbnail URL | Column on `dim_video` | 2.2 |
| Slicer tables | Disconnected tables | 3.2.2 |
| M/V list (Insights candidate 3) | Typed table (*Enter data*): `video_id`, short name | The 10 M/Vs in 3.4. One finding only, so not in `config.py` |
| `_Measures` | Empty table | Holds every measure |
| Member (v2) | `dim_member` + `bridge_video_member` | Deferred |

#### 3.2.1 `views_delta` (2026-12-07)

The as-of rule (2.1.1) in a measure would look up every video's latest snapshot for every day on the axis: too slow on a table growing ~1.7M rows a year. Instead each row stores what it added:

- `views_delta` = `view_count` − the same video's previous non-NULL `view_count`. First row: `view_count` itself. NULL if `view_count` is NULL.
- `is_baseline` = TRUE on the first row of a video published before go-live (2026-11-19). That delta is views from before the pipeline, not views gained.

Then:
- **B1** at T = Σ `views_delta` up to T, baseline included (= each video's latest `view_count`).
- **G1** for a period = Σ `views_delta` in the period, baseline excluded. A plain sum, so it works by day, month and category. New videos start from 0, deleted videos add 0, small drops are kept, a missed full run moves views to the next day (D2).

**How:** DAX `OFFSET(-1, <relation>, ORDERBY(fact_video[snapshot_ts_local]), PARTITIONBY(fact_video[video_id]))`. The relation holds only `video_id`, `snapshot_ts_local`, `view_count`, non-NULL rows only; the whole table would create a circular dependency with `is_baseline`. If it is too slow in build step 3: move it to Power Query and accept a slower refresh (no native SQL, 2026-12-08).

**Checks:** `is_baseline` rows = videos published before go-live; G1 for one day = its SQL query. (Σ `views_delta` = latest `view_count` is true by construction, so it only catches a broken OFFSET.)

#### 3.2.2 Time slicers

The built-in relative date slicer counts from the clock, not from B4 (2.1.1), so it is not used.

**Both pages: drag bar + dropdown, built the same way** (Posting habits 2026-12-07, Overview 2026-12-08). Per page:
- Shortcut table (the dropdown).
- Bar date table, rebuilt at every refresh, ending on the date of B4.
- Bridge table (shortcut, date): shortcut → bridge → bar dates, the last relationship **both directions**, so the dropdown limits the dates on the bar (one slicer cannot move another's handles). Not related to `dim_date`.
- `Period start` / `Period end` = first / last date left on the bar; measures apply them to `dim_date`.
- Test: drag the bar, then pick another shortcut. If the bar keeps the dragged range, add "reset with the eraser" to the page notes.

**Overview.**
- Shortcuts: `Today` / `This week` / `This month` / `This year` / `All` → the date of B4 / Monday / the 1st / 1 January / 2026-11-20, each to the date of B4. Bar dates from 2026-11-20.
- The total views KPI, the chart and the table use the period; subscribers do not.
- G2: if `Period start` / `Period end` equal the shortcut's dates on the bar, the whole previous day / week / month / year; otherwise the same number of days just before. `Previous start` / `Previous end` hold the result, and the KPI shows them.

**Posting habits.**
- Shortcuts: `Last 3 months` / `Last 12 months` / `Full history`. Bar dates from the first upload.
- P9 ignores the period. No comparison.

### 3.3 Measures (outline, no DAX yet)

Definitions are in 2.1; this table only maps IDs to measures. V1–V5 are SQL queries for the report, not measures. Check each measure in a table visual against a reference SQL query before using it in a chart.

| ID | Measure(s) | Notes |
|---|---|---|
| B1 | `Views (latest)` | Σ `views_delta` up to the end of the filter context, baseline included |
| B2 | — | Likes / comments not loaded; SQL check in Phase 4 |
| B3 | `Subscribers (latest)` | |
| B4 | `Data as of` | |
| G1 | `Views gained`, `Views gained 7-day average` | Σ `views_delta` in the period, baseline excluded. G5 = the same measure by category. Average = the 7 days ending each day: the window ignores the time slicer but follows the category slicer; blank outside the period (otherwise the line spans all of `dim_date`); the last point dips (today so far) |
| G2 | `Views gained vs previous`, `… vs previous %`, `… vs day before %`, `… vs same weekday %` | First two: total views KPI and table column ("new" / blank, 2.1.3). Last two: day-bar tooltip |
| G7 | `Official M/V share of views gained` | |
| G8 | `Share of current views gained` | |
| G9 | `Catalog share`, `Views gained share` | |
| P1 | `Videos published`, `Median videos per month`, `Official M/V released` | `USERELATIONSHIP` on `published_date_key`. `Official M/V released` ignores the category slicer |
| P2 | `Upload mix %` | |
| P5 | `Live hours`, `Median live hours per month`, `Lives without times` | The last one counts the lives left out |
| P6 | `Longest gap (days)`, `Longest gap start`, `Longest gap end` | Start / end for the tooltip. **P6–P8:** take the upload days ignoring the bar, pair each with the previous one, keep the gaps whose end is in the range. Filtering first would drop the range's first gap and leave P7 blank |
| P7 | `Days since last upload` | As P6 |
| P8 | `Median gap (days)` | As P6 |
| P9 | `Days since last Official M/V` | |
| D1 | `Hours with data %` + largest-gaps table | The table is a calculated table over distinct `fact_channel.snapshot_ts_local` (gap = next − this) |
| D2 | `Successful full runs`, `Days without a full run` | Per day, 0 flags the day; the card lists the dates in its tooltip |
| D3 | `Failed runs`, `Peak quota %` | |
| D4 | `Hours since last full run` | |
| D5 | `Missed hours (7 days)` | |
| D6 | `Video views ÷ channel views %` | |
| — | `Period start`, `Period end`, `Previous start`, `Previous end` | Slicer helpers (3.2.2); the last two only on Overview |

### 3.4 Page layouts (wireframes)

**1. Overview**
```
Slicers: time = drag bar + dropdown (today / this week / this month / this year / all), as on page 2; category
[Subscribers (no slicer)] [Total views = views gained in the period and categories; under it: ▲% vs <previous dates>]
[Columns: views gained per day of the period, selected categories + 7-day average line]
[Top 10 videos by views gained (both slicers): thumbnail | title | +views | vs previous period | % of current views gained]
```

**2. Posting habits on the official YouTube channel**
```
Slicers: publish date = drag bar + dropdown (3 months / 12 months / full history), category
[KPI: median videos/month] [KPI: median live hours/month] [KPI: days since last Official M/V (ignores slicers)]
[Stacked columns: videos per month × category group + median line + Official M/V months marked; tooltip: live hours]  ← main chart
[100% stacked columns: upload mix per year]   [Matrix group ▸ category: videos | median gap | longest gap (tooltip: dates) | current gap]
Note: full-history median mixes three posting regimes; videos still public only; no Weverse; Shorts - Clip found by show hashtags only
```

**3. Data & pipeline health**
```
No slicers
[KPI: data as of] [KPI: last successful full run, x h ago (flag > 13h)] [KPI: missed hours, last 7 days]
[Text: source, frequency, limitations, data quality (as in the README); classification check: 0 clear errors in 150 videos]
[Card: hours with data since go-live] [Table: largest snapshot gaps] [Card: days without a successful full run, dates in tooltip]
[Card: failed / partial runs (7 days, since go-live)] [Card: peak daily quota, % of 10,000] [Card: video ÷ channel views, normally ~78.5%]
```

**4. Insights**
```
No slicers. Each chart has fixed filters and a period end typed into the measure (not B4), so a screenshot can be reproduced.
One block per finding: headline + one chart + one method / limit line with its "as of" date.
Candidates:
 1. Posting halved in August 2025, when the content cut from lives stopped.
    ~25 videos/month until May 2024, median 56 from June 2024 to July 2025, 27 since August 2025 (comeback months: 82).
    Mid-August 2025 the Shorts cut from lives (last 2025-08-13) and the weekly highlights (last 2025-08-18) stopped;
    LASSGO PLAVE (February) and PL:RADIO (July) had already ended in 2025.
    Chart: videos per month × category group (P1), the three regimes marked (profiling k, l, o, p).
    Before publishing: check the stopped series explain most of the drop, and check survivorship (2.1.1).
 2. Where daily views come from: by content type, Official M/V share, catalog share vs views share (Q1b, G5, G7, G9).
    Data only from 2026-11-20, so the headline names its period and whether it includes a comeback.
    Method line: Shorts views count every replay, so their share is inflated.
 3. Gaps between M/Vs (공백기). Headline: an M/V about every 5 months since debut (median ~160 days, 133–186, first 8 gaps),
    until Flame and Star Trace came 39 days apart in autumn 2026. (All 9 gaps: median 154, 39–186.)
    M/Vs = the 10 videos titled "M/V" below, Japanese and collaborations included; Lyric / Special Videos left out, so not P9's definition.
    Chart: one bar per gap, labelled with its two M/Vs; days between Vietnam publish dates.
    Limit: fans may count 공백기 from the end of promotions, not from the M/V.
```
M/Vs for candidate 3 (Vietnam publish date, days since the previous one):

| Date | M/V | Gap |
|---|---|---|
| 2023-03-12 | 기다릴게 (Wait for you) | — |
| 2023-08-24 | 여섯 번째 여름 (The 6th Summer) | 165 |
| 2024-02-26 | WAY 4 LUV | 186 |
| 2024-08-20 | Pump Up The Volume! | 176 |
| 2025-02-03 | Dash | 167 |
| 2025-06-16 | かくれんぼ (Hide and Seek) | 133 |
| 2025-11-10 | BBUU! | 147 |
| 2026-04-13 | Born Savage | 154 |
| 2026-09-03 | Flame (feat. milet) | 143 |
| 2026-10-12 | Star Trace | 39 |

### 3.5 Build order
1. ~~**Check the Service first**~~ Done 2026-12-08: the school account can use Power BI; refresh from the Service works only through a standard-mode gateway on my PC (0.4, Connection).
2. Connect Desktop as `powerbi_reader`; load the 3.1 columns in Vietnam time; set relationships; check cardinality.
3. Calculated columns (`views_delta` first, with the 3.2.1 checks), slicer tables, `_Measures`. Check measures against SQL: DATA_PROFILING.md has a, j, l (D1, video count, P1); add G1 for one day and one week, P5, P8 for one category, D4.
4. Page 2, then page 1 (page 2 needs only `dim_video` and B4, no `views_delta`, so it is the easier start).
5. Page 3, then page 4 (Insights last, from what the other pages show).
6. Theme: one color per category group, number format (1.2M), Vietnam time on every axis.
7. Publish to My workspace, mapped to the gateway connection; refresh at 10:30 / 16:30 / 21:30 (time zone UTC+07:00; 0.4), persistent filters off, failure emails on. Check Supabase egress after a week.

---

## Phase 4 (added) — QA and publish

- **Number check:** pick 3–5 videos, compare views on YouTube with `Views (latest)` right after a refresh, and likes with a SQL query (B2, not loaded in Power BI); ≤ 1h lag is acceptable.
- **Logic check:** all-time `Videos published` = row count of `dim_video`; deltas never sum cumulative values.
- **Total video views / channel views:** should be around 78–79%. If the ratio drops suddenly, recheck the pipeline (missing videos, failed batch) or whether a video was just deleted/made private.
- **Filter check:** each slicer affects the intended pages/charts.
- **Wording:** each page's title is its main question, with a short limitations note.
- **Portfolio (README + screenshots + analysis report, see 0.4):** screenshot each page, README "Insights" section = the Insights page's screenshot and its headline sentences, nothing else (decided 2026-12-07: the Insights page is the single source of findings, so the README and the report never restate them in other words), README "Data quality" section (channel vs video views gap and its likely cause, classification check, pipeline reliability), analysis report for the deeper questions (C1–C5), linking to the Insights page for the v1 findings.
- Update the README according to what was decided, and SPEC §12 again if the build changes anything (updated 2026-12-07).

---

## Decisions for you to make

1. ~~Viewing/sharing (section 0.4)?~~ Decided 2026-12-02: Power BI Desktop, personal tool. Changed 2026-12-07: published to My workspace in Power BI Service (school account) with scheduled refresh, still personal.
2. ~~List of comebacks (eras) to enter?~~ Decided 2026-12-03: no era table in the dashboard. Comeback dates, and how long an era lasts, are decided when the comeback analysis report is written.
3. ~~How to group the 15 categories?~~ Decided 2026-12-03: 6 groups, calculated column in Power BI (2.2).
4. ~~Include a member dimension in v1?~~ Decided 2026-12-02: no, deferred to v2 after checking title coverage (0.5).
5. ~~Agree to add `dim_era` + category group to the DB?~~ Decided 2026-12-03: no DB change. SPEC §12 (pages, model) updated on 2026-12-07.
6. ~~How to compute views gained fast?~~ Decided 2026-12-07: `views_delta` calculated column on `fact_video` (3.2.1).
7. ~~What is "today"?~~ Decided 2026-12-07: the Vietnam date of B4 (data as of), never the clock (2.1.1).
8. ~~Compare the current, unfinished period?~~ Decided 2026-12-07: yes, as it is so far vs the full previous period, no "in progress" label (2.1.1). Refresh 3 a day (now 10:30, 16:30, 21:30, decision 16), persistent filters off (0.4).
9. ~~Overview time shortcuts?~~ Decided 2026-12-07: calendar periods (this week / this month / this year / all), each vs the whole previous period (2.1.1).
10. ~~Time zone in Power BI?~~ Decided 2026-12-08: every timestamp converted to Vietnam time at load, shown and calculated in Vietnam time (3.1).
11. ~~Supabase egress?~~ Decided 2026-12-08: reaching the free limit around March 2027 is accepted; only the needed columns are loaded (3.1, 0.4).
12. ~~`views_delta` too slow in DAX?~~ Decided 2026-12-08: fall back to Power Query and accept a slower refresh; no native SQL query (3.2.1).
13. ~~Phase 3 review simplifications?~~ Decided 2026-12-08: Overview time slicer is the dropdown only (reversed in 15), Posting habits keeps the bar (3.2.2); P6 in whole days like P7 / P8; B4 from `fact_video`; `week_start`, `is_complete_day` and `is_complete_week` dropped; sort columns for category groups (3.2).
14. ~~Overview KPI and time slicer?~~ Decided 2026-12-08: total views = views gained in the selected period and categories (G1) vs the previous period (G2), not the cumulative total (B1); the rolling 24h change (G3) is dropped; `Today` added to the dropdown; no YouTube link column (title only).
15. ~~Same time slicer on both pages?~~ Decided 2026-12-08: Overview gets the drag bar + dropdown of page 2. A dragged range is compared with the same number of days just before it, and the KPI names the dates compared (2.1.1, 3.2.2).
16. ~~Service cannot trust Supabase's certificate?~~ Decided 2026-12-08: refresh through an On-premises data gateway (standard mode) on my PC, so it works only while the PC is on; refresh at 10:30, 16:30, 21:30, inside the hours the PC is on (0.4).
