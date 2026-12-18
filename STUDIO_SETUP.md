# AI Sim Studio dashboard

See [ARCHITECTURE.md](ARCHITECTURE.md) for module ownership, folder structure, tests and debugging paths.

The dashboard runs locally on port 8000 and works before YouTube or Instagram accounts are connected. Rendering uses the existing Python pipeline, FFmpeg, and Remotion.

1. Install Python 3.11+, Node 22+, FFmpeg, and the Remotion browser. Run `python -m pip install -r Studio_Backend/requirements.txt faster-whisper numpy pydantic` and `npm ci` in both `Studio_UI` and `Simulation_Engine`.
2. Build the UI with `cd Studio_UI && npm run build`.
3. Add these variables to `.env`: `ADMIN_USERNAME`, a bcrypt or argon2 `ADMIN_PASSWORD_HASH`, a random `JWT_SECRET`, a Fernet `STUDIO_MASTER_KEY`, and `DATABASE_URL=postgresql://studio:your-password@localhost:5432/studio`. Create the PostgreSQL user and database first. Generate the other values using the commands in [DEPLOY_ORACLE.md](DEPLOY_ORACLE.md). Keep the existing Gemini key or add keys in the dashboard. To choose or change your own admin password, run `python Studio_Backend/set_admin_password.py` in a terminal. It prompts privately, stores only a bcrypt hash in `.env`, and requires a backend restart.
4. Start with `python -m uvicorn Studio_Backend.app.main:app --host 127.0.0.1 --port 8000 --env-file .env`. For local HTTP only, also set `STUDIO_INSECURE_HTTP=1` so the login cookie works without TLS.
5. Open `http://127.0.0.1:8000`.

The scheduler uses Asia/Kolkata time. YouTube OAuth needs the HTTPS redirect URI `<PUBLIC_BASE_URL>/api/oauth/youtube/callback` configured in Google Cloud. Instagram publishing needs a Business or Creator account, an IG user ID, a valid Graph API publishing token, and a public HTTPS base URL that Meta can fetch. Store credentials in Settings; the UI only shows connection state and masked Gemini keys.

The generated render props and MP4 files live under `Episodes/<episode>/render_props.json` and `Exports/<episode>_final.mp4`. Approved videos are copied to `Approved_Videos/`. Logs live under `Studio_Backend/data/`; application records live in PostgreSQL. If upgrading from the old SQLite database, start the backend once to create PostgreSQL tables, stop it, then run `python Studio_Backend/scripts/migrate_db.py` with the same `DATABASE_URL`. Back up both databases before migrating.

## Gemini quota efficiency

Local response caching is enabled by default. Models, prompts, director behavior and semantic story-repeat checks retain their existing defaults. Matching structured-text requests, directed narration, speech audio, caption alignment and validated scene plans reuse successful results. Cache keys include relevant prompts/history, models, settings and audio content; changed inputs trigger a new request. Matching voiceover outputs are also verified by file hash before reuse. Ready weekly-plan drafts are skipped when Generate is pressed again.

The first request still uses Gemini. Existing episode files without a cache record are not assumed to match their current inputs. Failures and offline alignment/scene fallbacks are not cached as successful Gemini responses. Existing model fallbacks remain available; a fallback voiceover is not treated as a completed preferred-model output. Completed responses are shared across processes. With caching enabled, OS file locks coordinate matching requests on the same machine; waiting callers recheck the cache before generating. Locks are released if a process exits. Explicit refresh requests intentionally bypass reuse. If the cache directory is unavailable, generation continues without deduplication.

Cache data and usage records live in `Studio_Backend/data/gemini_usage.sqlite3` (or under `STUDIO_DATA_DIR`). This is a local optimization database, separate from the application's PostgreSQL records. It stores generated content and request hashes, never API keys. Responses expire after 30 days; live cached payloads are capped at 256 MiB, with SQLite reusing free pages. Usage records are retained for 90 days. Do not remove this database during routine cache cleanup if you want to retain API savings.

From the project root:

```powershell
# Resume an existing script; reuse matching Gemini work.
.venv\Scripts\python.exe Simulation_Engine/scripts/run_pipeline.py --episode Day_08 --from-step voiceover

# Intentionally request a fresh voice performance.
.venv\Scripts\python.exe Simulation_Engine/scripts/generate_voiceover.py --episode Day_08 --refresh-ai

# Inspect local calls, failures, available token counts and cache hits.
.venv\Scripts\python.exe Simulation_Engine/scripts/gemini_usage.py --days 7
```

`run_pipeline.py --refresh-ai` bypasses cache reads for that run. API job and dynamic voiceover requests accept `refresh_ai: true`. For direct stage commands, set `GEMINI_REFRESH=1` temporarily; set `GEMINI_CACHE_ENABLED=0` to disable reuse and cache writes. These switches do not disable story-repeat checks. Refreshing the script stage also changes downstream requests, so use `--from-step` when only later stages need work.

The usage report counts calls through instrumented SDK paths, not actual billing or remaining cloud quota. Token fields can be null when the SDK supplies no metadata, and output-token totals may exclude reasoning tokens. A cache hit may avoid multiple requests; it is not a dollar-savings estimate. SDK automatic retries are bounded, while existing explicit model/key fallback loops remain. Actual account limits are visible in [Google AI Studio](https://aistudio.google.com/rate-limit?timeRange=last-28-days); Google applies limits [per project rather than per API key](https://aistudio.google.com/docs/rate-limits).

System health in the dashboard also shows seven-day Gemini call, failure and cache-hit counts, with a refresh button.

The weekly Render workflow snapshots the approved narration into the queued job. It prepares metadata and runs the anti-repeat check without rewriting that narration, then starts at voiceover. Successful renders update the planner's video link and rendered status. Duplicate active jobs for one episode are prevented with a PostgreSQL transaction lock. No new paid service or provider-side caching has been enabled.

## Publishing and schedule recovery

Startup applies the additive schema in `Studio_Backend/app/db/schema.sql`, including `publication_attempts`. Restart the backend after updating code. Publishing records an attempt before calling the platform, reuses an existing published result, and blocks an overlapping or uncertain attempt with HTTP 409. An uncertain attempt requires checking the platform before resolving its database record; automatically retrying it could create a duplicate upload. An existing platform video ID also prevents another automatic upload for that episode. Editing an already uploaded video is a separate workflow.

If the PC was off during an Instagram schedule, startup marks that episode `missed` instead of silently leaving it scheduled or publishing unexpectedly. Review the episode in Publish and select a new time. Future scheduled jobs allow a five-minute scheduler delay. Current previews select the latest export when its content differs from the approved copy; that export remains unapproved until approved again.
