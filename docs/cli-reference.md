# Modern command-line tools — quick reference

KIWI Development Baseline · 2026.12.1

Examples assume interactive Bash on Debian 13. `fd` and `bat` are aliases for Debian's `fdfind` and `batcat`; use the actual executable names in scripts. Classic commands remain available. Links point to upstream documentation for further reading; they were not live-verified for this release. Check installed versions with `--version` and local options with `--help` or `man`.

| Tool | Purpose | Upstream project / guide |
|---|---|---|
| Starship | Context-aware shell prompt | [Configuration](https://starship.rs/config/) |
| ripgrep (`rg`) | Fast recursive text search | [Guide](https://github.com/BurntSushi/ripgrep/blob/master/GUIDE.md) |
| fd | Find files by name | [Project](https://github.com/sharkdp/fd) |
| bat | Syntax-highlighted file viewer | [Project](https://github.com/sharkdp/bat) |
| fzf | Interactive fuzzy selection | [Project and examples](https://github.com/junegunn/fzf) |
| tree | Directory structure | [Project](https://gitlab.com/OldManProgrammer/unix-tree) |
| btop | Interactive resource monitor | [Project](https://github.com/aristocratos/btop) |
| jq | JSON querying and transformation | [Manual](https://jqlang.org/manual/) |
| ShellCheck | Static shell script analysis | [Project](https://github.com/koalaman/shellcheck) |
| tmux | Persistent terminal sessions | [Getting started](https://github.com/tmux/tmux/wiki/Getting-Started) |
| uv | Python projects, environments and tools | [Guide](https://docs.astral.sh/uv/) |
| Gitleaks | Detect potential secrets | [Project](https://github.com/gitleaks/gitleaks) |
| pre-commit | Git hook management | [Guide](https://pre-commit.com/) |
| gh | GitHub command line | [Manual](https://cli.github.com/manual/) |

## Starship

`starship explain` explains current prompt modules; `starship timings` identifies slow modules. Edit `~/.config/starship.toml` (the baseline manages this file). Branch and dirty status appear in Git directories.

## ripgrep

- `rg 'error' logs/` — recursive search, line numbers on terminal.
- `rg -i -n 'timeout'` — ignore case, show line numbers.
- `rg -l 'TODO'` — filenames only.
- `rg -F 'a.b'` — literal text, not regex.
- `rg -g '*.py' 'import'` — filter filenames.
- `rg --hidden --no-ignore 'pattern'` — include hidden and ignored files; beware secrets and large directories.

## fd

- `fd config` — find matching names recursively.
- `fd -e md` — Markdown files.
- `fd -t d cache` — directories only.
- `fd -H -I config` — include hidden and ignored files.
- `fd -d 2` — limit search depth.

## bat

- `bat README.md` — highlighted paged view.
- `bat -n script.py` — line numbers.
- `bat -r 10:30 script.py` — selected line range.
- `bat -p --paging=never file.txt` — plain output without decorations or pager.

## fzf

- `fd -t f | fzf` — select a file interactively; prints selection.
- `git branch --format='%(refname:short)' | fzf` — select a branch name without switching.
- `fzf --multi` — multiple selections with Tab; Enter accepts, Esc cancels.
- `fzf --preview 'batcat --color=always {}'` — preview selected file when input is filenames.

## tree

- `tree -L 2` — two levels.
- `tree -a -I '.git|.venv'` — hidden files except excluded names.
- `tree -d` — directories only.

## btop

Run `btop` for CPU, memory, disk, network and process views. Use the on-screen menu for sorting, filtering and help; `q` quits. Review a process before sending signals.

## jq

- `jq . data.json` — pretty print.
- `jq -r '.name' data.json` — raw string.
- `jq '.items[] | select(.active == true)' data.json` — filter objects.
- `jq -c '.items[]' data.json` — compact JSON per item.
- `jq -e '.active == true' data.json` — exit status for tests.

## ShellCheck

- `shellcheck script.sh` — analyze a script.
- `shellcheck -x script.sh` — follow sourced files where resolvable.
- `shellcheck -S warning script.sh` — warning severity or higher.

## tmux

- `tmux new -s dev` — named session.
- `tmux ls` — list sessions.
- `tmux attach -t dev` — reconnect.
- Prefix Ctrl-b then `d` detaches; `c` creates a window; `%` splits horizontally into side-by-side panes; `"` splits vertically into stacked panes; arrow keys select panes.
- `tmux kill-session -t dev` terminates the session and its processes.

## uv

- `uv python install 3.13` — install managed Python.
- `uv init` — initialize project.
- `uv python pin 3.13` — select project Python.
- `uv add requests` — add dependency and update lockfile.
- `uv sync --locked` — synchronize without changing lockfile.
- `uv run pytest` — run in project environment (pytest must be installed).
- `uvx ruff check .` — run a tool in an isolated environment.

## Gitleaks and pre-commit

Use `gitleaks --help` to choose the version-specific scan command (`gitleaks git .` in newer versions, `gitleaks detect --source .` in older versions). Review findings without exposing secret values. Rotate any real exposed secret.

After adding a reviewed `.pre-commit-config.yaml` to a project, use `pre-commit install`, `pre-commit run --all-files`, and `pre-commit autoupdate` (review changes). Installation of the tool alone does not activate hooks.

## GitHub CLI

- `gh auth login` — optional interactive authentication.
- `gh repo view` — current repository information.
- `gh pr list` — list pull requests.
- `gh pr create` — create a pull request interactively.

## Shell aliases

`ll` detailed listing, `la` hidden files, `l` compact listing, `..` parent, `...` grandparent, `gs` Git status, `gd` Git diff, `gl` compact Git graph. Up/down arrows search history by typed prefix. Never enter secrets as command arguments.
