# bit

`bit` is a small Bash and Python CLI for moving between project directories and running commands in project context. It also manages multi-tab WSL workspaces in Windows Terminal.

## Key features

- Jump to a registered project with `bit <name>`.
- Run commands in a project directory with `bit <name> <command...>`.
- Complete commands, project aliases, and scenario operations with Bash Tab completion.
- Open project folders in Windows Explorer or VS Code from WSL.
- Add an **Open in bit** entry to Windows Explorer folder context menus.
- Define Windows Terminal scenarios with multiple tabs and ordered commands per tab. Commands are echoed before execution, stop on the first failure, and can leave an interactive shell open.
- Create `.lnk` desktop shortcuts for scenarios.

## Requirements

- Bash and Python 3.
- WSL for Windows Explorer, VS Code integration from WSL, and Windows Terminal scenarios.
- Windows Terminal (`wt.exe`) for `scenario run` and scenario shortcuts.
- PowerShell and `wslpath` for Windows shortcuts and context menu integration.

## Installation

### Option 1: One-line install

Default install (Bash integration only):

```bash
curl -fsSL https://raw.githubusercontent.com/Kblv37/bit/main/remote-install.sh | bash
```

On WSL, include the Windows Explorer context-menu entry:

```bash
curl -fsSL https://raw.githubusercontent.com/Kblv37/bit/main/remote-install.sh | bash -s -- --with-win-menu
```

### Option 2: Clone and install

```bash
git clone https://github.com/Kblv37/bit.git
cd bit
./install.sh                 # Bash integration
./install.sh --with-win-menu # Also add the WSL Explorer menu
./install.sh --no-win-menu   # Explicitly skip the WSL Explorer menu
source ~/.bashrc
bit help
```

The installer adds an idempotent managed block to `~/.bashrc` and creates a private `.cache/` directory for local aliases, scenarios, history, and update state.

## Command reference

### Project navigation and execution

```bash
bit reg app                         # Register the current directory as app
bit reg api ~/projects/my-api       # Register a specific directory
bit list                            # List aliases, paths, and availability
bit list --json                     # Print project data as JSON
bit app                             # Change to the app directory
bit app d                           # Explicit directory change
bit app npm run dev                 # Run a command from the app directory
bit mv api backend                  # Rename an alias; keep its directory
bit rm backend                      # Remove an alias
bit history                         # Show the latest 20 commands
bit rerun                           # Re-run the most recent history command
bit last                            # Alias for rerun
bit open app                        # Open in Windows Explorer (WSL)
bit open app --code                 # Open in VS Code
bit update                          # Upgrade a Git clone
```

### Windows Terminal scenarios

Create a scenario interactively or start from a JSON template. Scenario commands use registered project aliases or explicit directory paths.

```bash
bit scenario create workday
bit scenario create workday --template
bit scenario list
bit scenario show workday
bit scenario edit workday           # Interactive tab menu; choose Raw JSON if needed
bit scenario run workday --dry-run   # Preview the Windows Terminal arguments
bit -s list                          # -s / s aliases all scenario subcommands
bit -s show workday
bit -s workday --dry-run             # Quick-run a scenario by name
bit s workday                        # Quick-run alternate spelling
bit scenario run workday
bit scenario link workday           # Dynamic shortcut; reads current scenario tabs
bit scenario link workday --out ~/Desktop
bit scenario link workday --static  # Snapshot shortcut
bit -e workday                      # Open the interactive editor
bit edit workday add --title API --project api --cmd 'npm run dev'
bit scenario clone workday workday-copy
bit scenario rm workday-copy
```

`scenario edit` offers Add tab, Edit tab, Delete tab, Move tab, Raw JSON, and Save & exit. Interactive creation reads commands one per line and finishes on an empty line.

`bit -s` and `bit s` alias `bit scenario` for every subcommand. For quick runs, use `bit -s <name> [--dry-run]`. `bit -e <name>` and `bit edit <name>` open the editor. Add, set, remove, or move tabs inline with `bit -e <name> add|set|rm|mv ...`; these use the same options and 1-based indices as `scenario tab`. Dynamic links invoke `bit scenario run <name>` each time they open, so scenario changes are picked up automatically. Use `--static` to create the snapshot style instead.

Choose a tab landing directory with `--exit-dir <tab|caller|path>` when adding or updating a tab. `tab` (the default) keeps the shell in the project directory; `caller` returns to the directory where `scenario run` started; a project alias or explicit path selects another directory. With `keep_open` enabled, Ctrl+C stops the foreground command and leaves the interactive shell open in the selected directory.

Choose a tab landing directory with `--exit-dir <tab|caller|path>` when adding or updating a tab. `tab` (the default) keeps the shell in the project directory; `caller` returns to the directory where `scenario run` started; a project alias or explicit path selects another directory. With `keep_open` enabled, Ctrl+C stops the foreground command and leaves the interactive shell open in the selected directory.

### Scenario tab management

Tab indices are 1-based. Repeat `--cmd` to add multiple commands. If `tab add` has no `--cmd` options, it prompts for commands until an empty line.

```bash
bit scenario tab add workday \
  --title API --project api \
  --cmd 'npm run dev' --cmd 'npm test' \
  --keep-open true --exit-dir caller --index 2

bit scenario tab set workday 2 \
  --title 'API checks' --cmd 'npm test' --cmd 'npm run lint' \
  --keep-open false --exit-dir tab

bit scenario tab mv workday 2 1
bit scenario tab rm workday 3
```

### Help and version

```bash
bit help
bit --help
bit -h
bit scenario help
bit scenario --help
bit scenario tab --help
bit version
bit --version
bit -v
```

## Scenario JSON schema

Scenarios are stored in `.cache/scenarios.json`. `distro` defaults to `$WSL_DISTRO_NAME`, or `Debian` when unset. Each tab runs its `cmds` in order from its resolved project directory. The command is printed first; execution stops at the first non-zero exit code. With `keep_open: true`, an interactive login shell opens afterward for inspection.

```json
{
  "workday": {
    "name": "workday",
    "distro": "Debian",
    "tabs": [
      {
        "title": "Frontend",
        "project": "~/projects/app/frontend",
        "cmds": ["npm run dev", "npm test"],
        "keep_open": true
      },
      {
        "title": "API",
        "project": "api",
        "cmds": ["npm run dev"],
        "keep_open": true
      }
    ]
  }
}
```

Legacy tabs with a single `"cmd": "..."` are accepted and normalized to a one-item `cmds` list when loaded or saved.

## Repository layout

- `bin/bit-core` — Python CLI, project registry, history, scenario handling, and completion candidates.
- `shell/bit.bash` — Bash function, directory navigation, and Tab completion registration.
- `win/` — Windows context-menu PowerShell integration and icon.
- `.cache/` — Local project aliases, command history, and scenarios. This directory is ignored by Git.
- `install.sh`, `remote-install.sh`, `uninstall.sh` — Local install, clone-and-install, and integration removal.

The ignore rules also exclude Python bytecode and Windows `:Zone.Identifier` metadata files.

## Upgrading

Run `bit update` (or `bit upgrade`) from a Git clone. It performs a fast-forward-only pull and reruns the installer. Normal CLI use checks GitHub Releases at most once every 24 hours in the background and reports a cached newer version without delaying startup.

## Uninstalling

### Option 1: Using the CLI

```bash
bit uninstall                 # Remove integration; keep files
bit uninstall --purge         # Also remove the default ~/.local/share/bit install
bit uninstall --purge --yes   # Non-interactive purge
```

### Option 2: One-line remote uninstall

```bash
curl -fsSL https://raw.githubusercontent.com/Kblv37/bit/main/remote-uninstall.sh | bash
```

### Option 3: From a cloned directory

```bash
./uninstall.sh                # Keep the repository and its local data
./uninstall.sh --purge        # Confirm before removing a default install
./uninstall.sh --purge --yes  # Purge without prompting
```

Uninstall removes the Bash integration and, under WSL, the Windows Explorer context-menu entries and their `%LOCALAPPDATA%\bit-cli` icon data. `--purge` can also remove an installation inside `~/.local/share/bit`; cached state is removed with that directory. Scenario desktop `.lnk` shortcuts are not removed automatically and can be deleted manually. Run `exec bash` or restart the terminal to unload the `bit` function from the current session.
