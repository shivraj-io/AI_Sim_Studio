# Implementation Plan

## Overview

Optimize end-to-end render speed of the AI Sim Studio pipeline (script → voiceover → media → scene → Remotion render) across the Python pipeline, backend job worker, and Remotion composition, reducing total time-to-MP4 per episode.

## Context

The project is a monorepo at `c:\Users\Asus\Documents\AI_Sim_Studio` with three moving parts:

- **Studio_Backend** (`Studio_Backend/app/main.py`): FastAPI + SQLite. Single `worker()` thread dequeues jobs one at a time and runs `run_pipeline.py` as a blocking subprocess per job. `sync_episodes()` rescans `Episodes/` on every `/api/episodes` call.
- **Simulation_Engine** (`Simulation_Engine/scripts/*.py` + `src/`): Python pipeline (`generate_script.py`, `generate_voiceover.py`, `prepare_episode_media.py`, `generate_scene_plan.py`) orchestrated by `run_pipeline.py`, which finally invokes Remotion to render MP4. All pipeline steps run strictly sequentially even where independent.
- **Studio_UI** (`Studio_UI/src/main.tsx`): Single-file Vite/React dashboard; not on the critical render path but its `run()` call triggers jobs.

## Scope

In scope:
- Pipeline step parallelization and skip-if-exists logic (`run_pipeline.py`)
- Voiceover Stage 1 director + Stage 2 TTS + ffmpeg mastering pass reduction (`generate_voiceover.py`)
- Whisper + Gemini alignment caching and single-pass audio mix (`prepare_episode_media.py`)
- Scene plan deterministic fast-path and Gemini storyboard optional/parallel (`generate_scene_plan.py`)
- Remotion composition render optimization (`src/Root.tsx`, `src/episodes/Auto/EpisodeAuto.tsx`)
- Backend worker concurrency and `sync_episodes()` caching (`Studio_Backend/app/main.py`)

Out of scope:
- UI feature additions or visual redesign
- New publishing platforms

## Database Migration: SQLite → PostgreSQL

In scope (added per requirement): Replace `sqlite3` with PostgreSQL via `asyncpg` so concurrent pipeline workers and API writes don't block on SQLite's single-writer lock.

- **Database:** PostgreSQL 15+ (Docker image `postgres:15-alpine`)
- **Driver:** `asyncpg` (async, FastAPI-native)
- **Connection:** `DATABASE_URL` env var (e.g. `postgresql+asyncpg://studio:studio@localhost:5432/studio`)
- **Migration path:** One-time script reads existing `Studio_Backend/data/studio.db` (SQLite) and copies rows into PostgreSQL tables with identical schema.
- **Fallback:** Keep `sqlite3` import removable; no dual-write during migration.

## Types

No public API contract changes. Internal additions:

```python
# Pipeline config (new module: Simulation_Engine/scripts/pipeline_config.py)
class PipelineConfig:
    skip_if_exists: bool = True          # skip steps whose output already exists
    max_voiceover_workers: int = 2       # parallel TTS/director attempts
    ffmpeg_master_passes: int = 1        # collapse loudnorm gain loop to single pass
    whisper_cache_ttl_hours: int = 24    # reuse whisper_raw.json within window
    scene_gemini_optional: bool = True   # deterministic fallback without Gemini call
```

```typescript
// Remotion render metadata tuning (simulation_engine/src/Root.tsx)
interface EpisodeAutoProps {
  durationSec: number
  scenes: Scene[]
  // existing fields unchanged
}
```

No changes to FastAPI Pydantic models, SQLite schema, or frontend API surface.

## Files

### New files

| Path | Purpose |
|------|---------|
| `Studio_Backend/scripts/migrate_db.py` | One-time SQLite → PostgreSQL migration script (reads `studio.db`, copies all rows) |
| `Simulation_Engine/scripts/pipeline_config.py` | Central render-performance knobs (skip-if-exists, worker counts, ffmpeg passes, whisper cache TTL) |
| `Simulation_Engine/scripts/cache_layer.py` | Small JSON cache helpers for whisper_raw.json, captions.json, render_props.json with TTL validation |

### Existing files to modify

| Path | Specific changes |
|------|------------------|
| `Simulation_Engine/scripts/run_pipeline.py` | Add `--skip` flag; guard each step with output-existence check; run voiceover/media/scene steps concurrently when independent of script output; stream Remotion render with `--threads` hint |
| `Simulation_Engine/scripts/generate_voiceover.py` | Reduce ffmpeg mastering to a single loudnorm pass when LRA ≥ 3.6; parallelize Stage-1 director across key pool; cache `.beats.json` reuse |
| `Simulation_Engine/scripts/prepare_episode_media.py` | Reuse existing `whisper_raw.json` unless stale; skip Gemini audio alignment when bursts already align; single ffmpeg invocation for mix (combine amix + loudnorm in one filter graph) |
| `Simulation_Engine/scripts/generate_scene_plan.py` | Deterministic `build()` fast-path by default; make `build_with_gemini()` opt-in behind `--use-gemini`; skip storyboard Gemini call for non-shopping/captcha modes |
| `Studio_Backend/app/main.py` | Replace single `worker()` thread with a bounded `ThreadPoolExecutor` (max 2 concurrent pipeline subprocesses); cache `sync_episodes()` result with mtime invalidation; lazy import `psutil` only in `/api/system/health` |
| `Simulation_Engine/src/Root.tsx` | Reduce `EpisodeAuto` `calculateMetadata` frame math overhead; pass `durationInFrames` directly from pipeline props instead of recomputing |
| `Simulation_Engine/src/episodes/Auto/EpisodeAuto.tsx` | Not yet inspected — review for per-frame expensive computations; memoize static scene components |

### Files to delete / move

None.

### Configuration updates

- `.env`: add optional `PIPELINE_SKIP_IF_EXISTS=1`, `PIPELINE_MAX_WORKERS=2` (documented in `STUDIO_SETUP.md`)
- `docker-compose.yml`: add `postgres` service (`postgres:15-alpine`, env `POSTGRES_DB`, `POSTGRES_USER`, `POSTGRES_PASSWORD`, volume `postgres_data`); `studio` service depends on it and waits for DB readiness

## Functions

### New functions

| Name | File | Signature | Purpose |
|------|------|-----------|---------|
| `load_pipeline_config` | `pipeline_config.py` | `() -> PipelineConfig` | Read env + defaults into config object |
| `step_output_exists` | `run_pipeline.py` | `(episode: str, step: str) -> bool` | Check if a step's canonical output file already exists |
| `cached_whisper_transcribe` | `cache_layer.py` | `(audio_path, script_text, ttl_hours) -> dict` | Return cached whisper_raw.json if fresh, else transcribe |
| `single_pass_master` | `generate_voiceover.py` | `(in_wav, out_wav) -> dict` | One ffmpeg loudnorm pass replacing the 5-iteration gain loop |
| `render_scene_deterministic` | `generate_scene_plan.py` | `(episode) -> dict` | Fast deterministic scene build without Gemini |
| `sync_episodes_cached` | `Studio_Backend/app/main.py` | `() -> None` | mtime-invalidated cache wrapper around `sync_episodes()` |
| `run_pipeline_concurrent` | `Studio_Backend/app/main.py` | `(job_params) -> None` | Submit pipeline to `ThreadPoolExecutor` instead of inline `worker()` loop |
| `get_db_pool` | `Studio_Backend/app/main.py` | `() -> asyncpg.Pool` | Create async PostgreSQL connection pool from `DATABASE_URL` |
| `migrate_sqlite_to_postgres` | `Studio_Backend/scripts/migrate_db.py` | `(sqlite_path, database_url) -> None` | One-time copy of all rows from `studio.db` to PostgreSQL |
| `init_db_async` | `Studio_Backend/app/main.py` | `() -> None` | Async table creation replacing sync `init_db()` |


### Modified functions

| Name | File | Required changes |
|------|------|------------------|
| `main()` | `run_pipeline.py` | Accept `--skip`; wrap each step in `step_output_exists` check; launch voiceover/media/scene in a `ThreadPoolExecutor` when they don't depend on each other's outputs |
| `generate_tts()` | `generate_voiceover.py` | Replace multi-pass `master_audio()` gain loop with `single_pass_master()`; parallelize director retries across active keys |
| `transcribe_whisper()` / `main()` | `prepare_episode_media.py` | Short-circuit when `whisper_raw.json` exists and is younger than TTL; combine mix filter graph into single ffmpeg call |
| `build_with_gemini()` / `main()` | `generate_scene_plan.py` | Make Gemini path opt-in; default to `build()` (deterministic) |
| `worker()` | `Studio_Backend/app/main.py` | Replace `while True` single-thread loop with `ThreadPoolExecutor(max_workers=2)` submitting `subprocess.Popen` per job |
| `connection()` | `Studio_Backend/app/main.py` | Replaced by async `get_db_pool()` + `asyncpg.Pool.acquire()`; all SQL queries become `await conn.fetch/execute` |
| `init_db()` | `Studio_Backend/app/main.py` | Replaced by async `init_db_async()` using `asyncpg` |
| `startup()` | `Studio_Backend/app/main.py` | Awaits `init_db_async()` and creates DB pool before starting worker/scheduler |

| `sync_episodes()` | `Studio_Backend/app/main.py` | Add `cached_sync_episodes()` wrapper keyed on `Episodes/` directory mtime |
| `startup()` | `Studio_Backend/app/main.py` | Initialize `ThreadPoolExecutor` instead of single worker thread |

### Removed functions

None (all existing behavior preserved behind flags).

## Classes

### New classes

| Name | File | Key methods | Inheritance |
|------|------|-------------|-------------|
| `PipelineConfig` | `pipeline_config.py` | `from_env()`, `skip_if_exists(...)`, `max_concurrent_steps()` | None |
| `RenderCache` | `cache_layer.py` | `get(key)`, `set(key, value, ttl)`, `is_fresh(key)` | None |

### Modified classes

None.

### Removed classes

None.

## Dependencies

### New packages

| Package | Version | Purpose |
|---------|---------|---------|
| `asyncpg` | `>=0.29,<1` | Async PostgreSQL driver for FastAPI backend |
| `psycopg2-binary` | `>=2.9,<3` | Fallback sync driver for one-time SQLite→Postgres migration script |

### Existing packages (unchanged)
- Python: `ffmpeg` (via `subprocess`), `concurrent.futures` (stdlib), `numpy`, `faster_whisper`, `google-genai`, `pydantic`, `python-dotenv`, `fastapi`, `uvicorn`, `apscheduler`, `cryptography`, `bcrypt`, `argon2-cffi`, `google-api-python-client`, `google-auth-oauthlib`, `requests`, `psutil`, `pytest`, `httpx`
- Node: `remotion`, `esbuild` (already bundled)

### Configuration updates

- `requirements.txt`: add `asyncpg>=0.29,<1`, `psycopg2-binary>=2.9,<3`
- `.env`: add `DATABASE_URL=postgresql+asyncpg://studio:studio@localhost:5432/studio` (local) or prod Oracle DB URL
- `docker-compose.yml`: add `postgres` service (`postgres:15-alpine`, env `POSTGRES_DB`, `POSTGRES_USER`, `POSTGRES_PASSWORD`, volume `postgres_data`), `studio` service depends on it and waits for DB readiness

## Testing

### Existing tests to preserve
- `Studio_Backend/tests/test_studio.py` — all 7 tests must continue passing (auth, keys, range/signed expiry, scene fallback, key rotation, frontend served, auto-publish skip)

### New validation
- Time the full `run_pipeline.py --episode Day_NN --skip` on a warmed cache vs. cold cache; assert ≥ 30% wall-time reduction on repeat runs
- Assert `worker()` can process 2 queued jobs concurrently (check both `Popen` processes alive simultaneously)
- Assert `sync_episodes_cached()` returns without rescanning when `Episodes/` mtime unchanged
- Unit-test `single_pass_master()` output LUFS within ±0.5 of target
- Run `pytest Studio_Backend/tests/` and `npm run tsc` in `Simulation_Engine` and `Studio_UI`
- Validate SQLite → PostgreSQL migration: row counts match across all tables (jobs, episodes, api_keys, oauth_accounts, weekly_plans, plan_scripts, scene_components, script_versions, app_settings)

### Validation strategy
Baseline: time a fresh Day_08 render end-to-end before changes. After changes, render same episode with `--skip` on warm cache and compare. No production data loss: skip logic only avoids regenerating identical outputs.

## Implementation Order

0. **Database migration (Prerequisite)** — Add `asyncpg`/`psycopg2-binary` to `requirements.txt`; add `postgres` service to `docker-compose.yml`; set `DATABASE_URL` in `.env`; create `Studio_Backend/scripts/migrate_db.py`; run one-time SQLite → PostgreSQL copy; verify row counts match.
1. **Create `pipeline_config.py` and `cache_layer.py`** — shared config + cache primitives used by all pipeline scripts. Zero behavior change elsewhere.
2. **`Studio_Backend/app/main.py`** — Replace `sqlite3` with `asyncpg` pool (`get_db_pool`, `init_db_async`); update `startup()` to await DB init; switch `worker()` to `ThreadPoolExecutor(max_workers=2)`; add `sync_episodes_cached()` mtime wrapper.
3. **`prepare_episode_media.py`** — add whisper_raw.json TTL cache + single ffmpeg mix pass. Lowest risk, biggest win on repeated runs.
4. **`generate_voiceover.py`** — collapse `master_audio()` to `single_pass_master()`; parallelize director retries. Validated by LUFS output test.
5. **`generate_scene_plan.py`** — default to deterministic `build()`; Gemini storyboard opt-in. Saves one Gemini call per episode.
6. **`run_pipeline.py`** — add `--skip` guards + concurrent step execution for voiceover/media/scene when independent.
7. **`Simulation_Engine/src/Root.tsx` (+ EpisodeAuto review)** — pass `durationInFrames` directly; memoize static scene components if per-frame cost is high.
8. **Update `STUDIO_SETUP.md`** with new env vars (`PIPELINE_SKIP_IF_EXISTS`, `PIPELINE_MAX_WORKERS`, `DATABASE_URL`).
9. **Run full test suite** (`pytest`, `tsc`) and end-to-end timing validation before user sign-off.

Each step is independently runnable and reversible (all new behavior is behind flags/defaults that preserve the original sequential path).

