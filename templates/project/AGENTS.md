# <Project name>

<One or two lines: what this project is and who it is for.>

## Commands
- Install: `uv sync`
- Run: `uv run <...>`
- Full unit and integration suites: `uv run pytest -q` (configure discovery to include both)
- Lint and format checks: `uv run ruff check` and `uv run ruff format --check`
- Type check: `uv run pyright`

## Layout
- `src/<pkg>/` – <what lives here>
- `tests/` – <unit vs integration split>

## Project rules
<Only rules specific to this repo that differ from or add to the global AGENTS.md. Add one when an agent repeats a mistake.>
