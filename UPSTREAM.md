# Upstream sources

| Source | What | Version | License |
|---|---|---|---|
| [cursor/plugins pstack](https://github.com/cursor/plugins/tree/main/pstack) | The whole `pstack/` folder, unmodified, in [`vendor/pstack/`](vendor/pstack): 60 skills (incl. `poteto-mode` and its playbooks), agents `poteto-agent` and `comment-sicko`, docs, automations | <!-- pstack-pin -->eae858f, pstack 0.15.51<!-- /pstack-pin --> (exact commit and tree in [`vendor/pstack.lock`](vendor/pstack.lock); executable paths in [`vendor/pstack.modes`](vendor/pstack.modes)) | MIT, `vendor/pstack/LICENSE` |
| [obra/superpowers](https://github.com/obra/superpowers) | `receiving-code-review` (trigger narrowed to arriving review comments; from plugin 6.1.1); `hooks/run-hook.cmd` unmodified from v7.0.0 (tag commit 7f043e5). The other superpowers skills are in `archive/`. | 6.1.1 / v7.0.0 | MIT, `licenses/superpowers-LICENSE` |
| [cursor/plugins cursor-team-kit](https://github.com/cursor/plugins/tree/main/cursor-team-kit) | CI, PR, review, control-* skills; agents `ci-watcher`, `thermo-nuclear-code-quality-review`; rules folded into `rules/personal-engineering.md` | 1.2.0 | MIT, `licenses/cursor-team-kit-LICENSE` |
| [cursor/plugins deslop](https://github.com/cursor/plugins/tree/bb68f2365eceafa0cb2d253112f675acf5f144cc/cursor-team-kit/skills/deslop) | `deslop`, copied unmodified to `skills/deslop/` | bb68f2365eceafa0cb2d253112f675acf5f144cc | MIT, `licenses/cursor-team-kit-LICENSE` |
| [rhino-ty/apca-contrast-skill](https://github.com/rhino-ty/apca-contrast-skill) | `apca-contrast` | 32e2a95 | MIT |
| [wheresryan22/anatomy](https://github.com/wheresryan22/anatomy) | `anatomy` | 2026-10-12 | MIT |
| [GoogleChrome/modern-web-guidance](https://github.com/GoogleChrome/modern-web-guidance) | Workflow for `modern-web`. This is a local wrapper around the published CLI, not an unmodified copy of their skill. Guides stay on the CLI and are not vendored. | 4dd968349e54ca45a05dd5c818fb035c9054b022 | Apache-2.0, `licenses/modern-web-guidance-LICENSE`. Guide content under `guides/` is CC-BY-4.0. |

## pstack

pstack is vendored as-is. Do not edit `vendor/pstack/`: `scripts/sync-pstack.sh --check` (and `tests/test_vendor_pstack.py`) fail when it differs from the recorded upstream tree. The mode manifest records upstream executable paths so the offline check can reconstruct Git modes on Windows.

- Update: `scripts/sync-pstack.sh` (latest `main`) or `scripts/sync-pstack.sh <sha>`, then run the tests and regenerate the inventory with `scripts/build-inventory`. Commit `scripts/sync-pstack.sh`, `scripts/build-inventory`, `scripts/check-skills`, `vendor/pstack/`, `vendor/pstack.modes`, `vendor/pstack.lock`, `UPSTREAM.md`, `README.md`, and the generated inventory together.
- Personal behavior lives outside the vendor folder: `rules/pstack-default.*` (the always-on rule), `rules/pstack-models.mdc` (all roles `inherit-parent`), and [`harness/codex.md`](harness/codex.md) (Codex adapter, modelled on `vendor/pstack/docs/harness/claude-code.md`).
