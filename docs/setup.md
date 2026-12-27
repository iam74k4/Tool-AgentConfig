# Setup and commands

## Requirements

| Feature | Requirement | Behavior when unavailable |
|---|---|---|
| Core setup | Git | Setup stops because Git is required |
| Workspace and draw.io MCP | Node.js 20+ | draw.io is omitted from local MCP config |
| MarkItDown MCP | Python 3.10+ | MarkItDown is skipped with a warning |
| GitHub MCP | `GITHUB_MCP_PAT` | GitHub MCP is omitted until a token is provided |
| Higher Context7 limits | `CONTEXT7_API_KEY` | Context7 uses anonymous access |

`GITHUB_PAT` and `GITHUB_TOKEN` are accepted as compatibility aliases. Tokens are read from the environment and written only to the gitignored `.cursor/mcp.json`, which is created with owner-only permissions. Setup warns when it falls back to `GITHUB_TOKEN`, because CI systems and other tooling set that variable automatically.

## Commands

| Command | Purpose |
|---|---|
| `./scripts/setup.sh` | macOS/Linux bootstrap |
| `.\scripts\setup.ps1` | Windows PowerShell bootstrap |
| `./scripts/doctor.sh` | Non-destructive macOS/Linux diagnostic |
| `.\scripts\doctor.ps1` | Non-destructive Windows diagnostic |
| `node scripts/sync-rules.mjs` | Regenerate tool-specific rule adapters |
| `node scripts/sync-rules.mjs --check` | Fail if generated adapters have drifted |
| `./scripts/version.sh check` | Show what the next release would tag, without tagging it |
| `./scripts/test-version.sh templates/version.sh` | Test the shared version script in throwaway repositories |

Useful setup options are `--no-venv`, `--no-mcp`, and `--no-workspace` for Bash; PowerShell equivalents use `-NoVenv`, `-NoMcp`, and `-NoWorkspace`. `--dry-run` and `-DryRun` report what would change without writing files. Use `--force` or `-Force` only to replace an existing local MCP config.

## Rule model

```mermaid
flowchart TD
  canonical[Canonical_rules] --> adapters[Generated_adapters]
  canonical --> shared[Shared_sections]
  adapters --> cursor[Cursor_MDC]
  adapters --> claude[Claude_rules]
  adapters --> copilot[Copilot_path_instructions]
  shared --> agents[AGENTS_md]
  shared --> copilotdoc[Copilot_repository_instructions]
```

- `rules/` is the single source of shared, path-aware rules.
- `.cursor/rules/generated/`, `.claude/rules/`, and `.github/instructions/` are generated in full; do not edit them.
- `AGENTS.md` and `.github/copilot-instructions.md` keep their hand-written sections and have the always-applied rules spliced between their `generated:rules` markers.
- Edit `rules/`, then run the sync command. `--check` fails when a generated file or section has drifted.
- Tool-specific MCP instructions stay in `.cursor/rules/mcp/`.

## Workspace

The generated workspace includes this repository and every Git repository beside it. It also generates matching `Git: fetch all workspaces` and `Git: status all workspaces` tasks, preventing folder/task drift.
