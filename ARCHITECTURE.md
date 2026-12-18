# AI Sim Studio module guide

The project is a modular application with one backend process. PostgreSQL, the React dashboard, and the rendering pipeline have separate responsibilities. Feature modules can evolve independently without adding network services.

```text
Studio_Backend/
  app/
    main.py                 FastAPI app factory and router composition
    lifecycle.py            Startup and shutdown of runtime resources
    api/routes/             HTTP paths, methods and authentication dependencies
    services/               Feature behavior: episodes, jobs, planning, publishing, etc.
    schemas/requests.py     Validated request models
    db/database.py          PostgreSQL pool and query helpers
    db/schema.sql           Table definitions
    core/                   Configuration, paths, security, clock, runtime state
    integrations/           YouTube and Instagram adapters
  scripts/                  Database migration commands
  tests/                    API and lifecycle regression tests
Studio_UI/
  src/
    main.tsx                React mounting only
    app/                    App shell and dashboard state hook
    features/               Generate, episodes, publishing, planning, settings, etc.
    shared/api/client.ts    Shared authenticated HTTP client
    shared/types.ts         Shared episode type and voice options
Simulation_Engine/
  pipeline/
    runner.py               CLI parsing and stage orchestration
    stages/                 Script, voiceover, media and scene generation
    shared/                 API key rotation and topic history checks
  scripts/                  Compatibility entry points for existing commands
  src/                      Remotion scenes, components and theme
  tests/                    Pipeline orchestration and CLI tests
pytest.ini                  Backend and pipeline test discovery
```

## Working on a feature

Register HTTP routes in `app/api/routes/<feature>.py`, implement behavior in `app/services/<feature>.py`, and put request validation in `app/schemas/requests.py`. Services use `db/database.py` for database access and `integrations/` for external publishing. Services must not import the FastAPI app or route modules. Cross-feature imports inside functions avoid circular initialization; imports of common libraries and schemas stay at module scope.

Frontend feature views belong in `src/features/<feature>/`. All dashboard requests use `shared/api/client.ts`. Shared dashboard state currently lives in `app/useStudio.ts`; features with their own independent state, such as the week planner, own it locally.

Pipeline implementations belong in `pipeline/stages/`. Existing `scripts/*.py` commands forward to these implementations. Use package imports for new Python callers. `pipeline/runner.py` exposes `parse_args()` and `run_pipeline()` separately so orchestration can be tested without running generation APIs.

## Run and debug

From the project root:

```powershell
.venv\Scripts\python.exe -m uvicorn Studio_Backend.app.main:app --host 127.0.0.1 --port 8000 --env-file .env
.venv\Scripts\python.exe Simulation_Engine/scripts/run_pipeline.py --help
.venv\Scripts\python.exe -m pytest -q
```

Build the dashboard with `npm run build` inside `Studio_UI`. Type-check the renderer with `npm run tsc` inside `Simulation_Engine`. The existing Docker entry point remains valid.

For API failures, follow route → feature service → database or integration adapter. Pipeline progress and errors remain in `Studio_Backend/data/logs/<job-id>.log`. Configuration and filesystem roots are centralized in backend `core/config.py`; pipeline roots are resolved relative to the package location.

The backend pool, scheduler and worker belong to one application event loop and are closed by the lifespan handler. Use a single backend worker process for now: startup recovery and the in-process scheduler need a distributed ownership mechanism before multiple backend processes can safely schedule work.

Tests use isolated credentials and mocked database calls. They do not prove connectivity to a live PostgreSQL server or perform generation/publishing. The previously observed local PostgreSQL credential failure must be resolved before live migration/startup validation.

`Episodes/`, `Exports/`, `Approved_Videos/` and the asset libraries remain at their existing paths because generators, render props and publishing workflows refer to them.
