# AGENTS.md

## 1. Project

- Name: `<name>`
- One-line purpose: `<purpose>`
- Domain / primary users: `<domain>`

---

## 2. Agent operating rules

<!-- yjcli:rules -->
{{rules_block}}
<!-- /yjcli:rules -->

### Project rules

- Backward compatibility: `ask` (`ask` = agents ask once per task · `rewrite` = drop old behavior without asking · `keep` = keep old behavior working; see skill `yj-arch-core`)
- `<rule>`

### Skills

<!-- yjcli:skills -->
{{skills_block}}
<!-- /yjcli:skills -->

---

## 3. Repository layout

<!-- yjcli:layout -->
{{layout_block}}
<!-- /yjcli:layout -->

### Project-specific paths

| Path | Role |
|------|------|
| `<path>/` | `<role>` |

---

## 4. Stack

| Area | Stack / versions |
|------|------------------|
| `<area>` | `<stack>` |
| `<area>` | `<stack>` |
| `<area>` | `<stack>` |

---

## 5. Commands

```bash
# install
<command>

# run / dev
<command>

# lint / typecheck
<command>

# build
<command>
```

Root `make` targets (when installed) are listed in the Repository layout table above.

---

## 6. Testing

- Framework: `<framework>`
- Location: `<paths>`
- Run all: `<command>`
- Run one: `<command>`
- Coverage / mocking notes: `<notes>`

---

## 7. Architecture boundaries

- Feature ownership: `<notes>`
- Import / layer rules: `<notes>`
- Generated / vendor code (do not hand-edit): `<paths>`

---

## 8. Coding conventions

- Language / style: `<notes>`
- Naming: `<notes>`
- Error handling: `<notes>`
- Logging: `<notes>`

---

## 9. Do / Don't

### Do

- `<item>`

### Don't

- `<item>`

---

## 10. Secrets & safety

- Never commit: `<patterns>`
- Local-only files: `<paths>`
- Destructive commands (require explicit user approval): `<commands>`

---

## 11. Git / PR

- Branch naming: none. Work and commit directly on `main`.
- Commit message style: Conventional Commits in English, `type: summary` or `type(scope): summary` (`feat`, `fix`, `refactor`, `perf`, `docs`, `test`, `build`, `chore`); optional bullet body.
- Push only when the user asks. Never force-push or rewrite pushed history without explicit approval.
- Scripts never change versions, commit, tag or push.
- Versions: before a release, raise the version of every changed service by hand. Files: `<version files>`.
- Release: build → commit the work together with its version change (one commit, no separate release commit) → deploy → add the annotated tag `Release-<YYYYMMDD>-<NNN>` on that commit (release date; `NNN` counts that day's releases from `001`; message: the released versions). Push the branch and the tag together: `git push origin main refs/tags/Release-<YYYYMMDD>-<NNN>`.
- PR checklist: `<items>`

---

## 12. Pointers

| Kind | Location |
|------|----------|
| `<kind>` | `<path>` |
