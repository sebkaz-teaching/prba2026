# Verification record — 2026-12-06

- `quarto render`: passed; 18 course pages rendered, including all 6 new laboratory pages.
- `docker compose -f docker/docker-compose.yml config --quiet`: passed.
- SQL and Docker ZIP integrity: passed; no instructor solutions or volumes included.
- QMD local links, fenced blocks and SVG XML: passed.
- Reference data cross-check: table counts, confirmed/free-place counts, empty editions,
  distinct participants, course price statistics and catalog totals matched the handouts.
  This cross-check used an in-memory SQLite copy with schema syntax adapted; it is not
  evidence that PostgreSQL-specific SQL was executed.
- SVG illustrations were rendered and visually inspected. The UI illustration is an
  authored schematic, not a local screenshot. The walkthrough also references and
  embeds official pgAdmin 9.18 screenshots requiring Internet access.
- PostgreSQL runtime verification: NOT RUN. The environment denied access to
  `/Users/seba/.docker/run/docker.sock`. No claim of a successful database run is made.

## Run the PostgreSQL acceptance sequence

From the repository root, after starting Docker Desktop:

```bash
docker compose -f docker/docker-compose.yml up -d
docker compose -f docker/docker-compose.yml exec -T postgres psql -X -U prba -d prba_lab -v ON_ERROR_STOP=1 < _prowadzacy/verify.sql
docker compose -f docker/docker-compose.yml exec -T postgres psql -X -U prba -d prba_lab -v ON_ERROR_STOP=1 < _prowadzacy/answers.sql
```

For a fresh `projekt` schema only, continue with:

```bash
docker compose -f docker/docker-compose.yml exec -T postgres psql -X -U prba -d prba_lab -v ON_ERROR_STOP=1 < _prowadzacy/20_project_solution.sql
docker compose -f docker/docker-compose.yml exec -T postgres psql -X -U prba -d prba_lab -v ON_ERROR_STOP=1 < _prowadzacy/20_changes_solution.sql
docker compose -f docker/docker-compose.yml exec -T postgres psql -X -U prba -d prba_lab -v ON_ERROR_STOP=1 < _prowadzacy/40_views_solution.sql
docker compose -f docker/docker-compose.yml exec -T postgres psql -X -U prba -d prba_lab -v ON_ERROR_STOP=1 < _prowadzacy/verify_project.sql
```

Do not drop an existing student project to run these checks. Use another database
or consistently renamed schema instead. Intentional negative SQL files are for
separate interactive execution, not this `ON_ERROR_STOP` success sequence.

## Windows distribution update

Student-facing instructions now use installed PostgreSQL and pgAdmin on Windows.
The sole startup download is `assets/sql/prba-lab-baza.sql`; both laboratory ZIP
archives were removed from source assets and rendered output. The schema and seed
statements are unchanged; the single SQL file adds a final row-count query.
Students create/select a database in pgAdmin and use Query Tool, not Restore.
Earlier Docker/ZIP checks above describe the previous build only. PostgreSQL runtime
verification remains unexecuted. Instructor checks can be run in Query Tool or with
`psql -X -h localhost -U YOUR_USER -d prba_lab -v ON_ERROR_STOP=1 -f FILE.sql`.
