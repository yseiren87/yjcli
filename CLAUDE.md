# CLAUDE.md

## Language

- Talk to the user in **Korean** (answers, explanations, questions, progress updates, summaries).
- Write everything that goes into the repository in **English**: documentation, Markdown files, code comments, templates, commit-ready text.
- Exception: the CLI's own user-facing output (wizard prompts, summaries, error messages in `src/yjcli/`) is Korean, as it already is. Keep new messages consistent with that.

## Commits, pushes and versions

- Work and commit directly on `main`. Commit, release, tag and push only when the user asks; never force-push or rewrite pushed history without explicit approval.
- Commit message style: Conventional Commits in English, `type: summary` or `type(scope): summary` (`feat`, `fix`, `refactor`, `perf`, `docs`, `test`, `build`, `chore`); optional bullet body.
- Outside a release, do not change the package version (`pyproject.toml`) or `MIN_SUPPORTED`; if a change needs a new minimum version, say so in the report.
- Releases follow "Releasing" below. Scripts never change the version, commit, tag or push.
- After finishing a change, do **not** suggest committing, ask whether to commit, or end with "commit when ready"-style notes. Just report what changed and how it was verified.

## Releasing

Only when the user asks. `pyproject.toml`'s version always equals the last release published to PyPI.

1. Version: pick the next one from the changes since the last `Release-*` tag (`git log <last tag>..HEAD`): `major` for changes that break existing repositories or need a new `MIN_SUPPORTED`, `minor` for new commands, platforms, plugins or skills, `fix` for everything else. Say which and why in the report. Write it with `uv version <x.y.z> --no-sync`, raise `MIN_SUPPORTED` in `repo.py` too when needed, and reinstall the global command (`uv tool install --force --editable .`).
2. Commit the work together with the version change: one commit, no separate release commit.
3. Publish: `./release.sh` (checks, unit tests + e2e, build, PyPI dry-run, publish; it asks nothing). It refuses a dirty tree, a branch other than `main`, a `main` behind `origin`, and a version that is not newer than PyPI's or already published. If it fails, fix the cause in a new commit and run it again; tag only after the publish succeeded.
4. Tag the published commit (`HEAD`): `git tag -a Release-<YYYYMMDD>-<NNN> -m "yjcli <x.y.z>"` (release date; `NNN` counts that day's releases from `001`: `git tag -l "Release-$(date +%Y%m%d)-*"` shows the ones already made).
5. Push the branch and the tag together: `git push origin main refs/tags/Release-<YYYYMMDD>-<NNN>`.

The token goes in `.env.release` (git-ignored): `UV_PUBLISH_TOKEN=pypi-...`. Tags before 0.6.4 were renamed from `release/<x.y.z>` to `Release-<date>-<NNN>` (the message keeps the version: `git tag -n1 'Release-*'`).

## Project

yjcli is a Python CLI (Typer + questionary + rich) that scaffolds YJ-architecture repositories: platform/service code folders, `tools/` plugins (runner, builder, deployer), env value files (`tools/secrets/`), and agent wiring (AGENTS.md, skills for Cursor / Claude Code / Codex).

- `src/yjcli/catalog.py` — LLMs, platforms, proto languages, plugins, skills.
- `src/yjcli/selection.py` → `plan.py` → `apply.py` — request → target config → plan → all-or-nothing apply.
- `src/yjcli/repo.py` (manifest, repository state, version guard), `template.py` (template language, blocks), `references.py` (stale references).
- `src/yjcli/ui/` — prompts, the wizard, the update wizard, plan/result reports. `src/yjcli/cli.py` — commands.
- `src/yjcli/data/` — templates rendered into target repos (plugins, skills, root files).
- `.claude/skills/yjcli-dev/` — expected behavior of every command, files to touch per kind of change, verification and pitfalls. Read it before changing yjcli behavior, and update it in the same change when it no longer matches.
- `scripts/e2e.py` — end-to-end scenarios written into `sandbox/<case>/` (git-ignored), grouped by area (1x create, 2x add, 3x update, 4x remove, 5x arguments).

## Environment

- Use `uv` only (installed via Homebrew). Never install or use a global Python; run Python through `uv run`.
- The global `yjcli` command is installed from this folder in editable mode (`uv tool install --force --editable .`); reinstall after changing the version.

## Checks

Run both after changes and report the results:

```bash
uv run python -m unittest discover -s tests   # unit tests
scripts/e2e.sh                                 # all e2e cases (scripts/e2e.sh -k <name> for one)
```

When a case is added, renamed or removed, keep the numbering in `scripts/e2e.py` consistent; a full e2e run removes sandbox folders that no longer match a case.

## Conventions

- Markdown: no hard wraps — a sentence never spans lines; each paragraph or list item is one line. Tables, code blocks, YAML frontmatter and standalone template-tag lines are exempt.
- Generated `.sh` scripts must run on macOS's bash 3.2 (no `wait -n`, no associative arrays, guard empty arrays).
- Generated `.ps1` templates must be ASCII-only (Windows PowerShell 5.1 reads BOM-less files as ANSI); a unit test enforces this.
- yjcli builds structure, not project logic: tooling templates ship a working skeleton plus a `GUIDE.md`, and the target project implements one function per script.
- No backward compatibility with repos made before `MIN_SUPPORTED` in `repo.py` (currently 0.5.0; capped at the installed version until a release bumps it).
