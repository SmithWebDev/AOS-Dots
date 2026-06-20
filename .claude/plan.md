# Plan: Post-install WezTerm launch and installation report

## Goal

1. After the installer finishes, automatically open a new WezTerm window running the freshly configured zsh shell.
2. Generate a document summarizing what was installed and which tools still need manual configuration.

## Proposed changes

### 1. Add post-install launch helper (`install`)

At the very end of `install`, after the existing `echo "==> Done..."` line, add a helper that:

- Verifies `wezterm` exists in PATH.
- Verifies a graphical environment is available (skip if `$SSH_TTY` is set or `$DISPLAY` is unset on Linux).
- Launches a new WezTerm instance with zsh explicitly requested:
  - macOS: `wezterm start --always-new-process -- zsh -l`
  - Linux: `wezterm start --always-new-process -- zsh -l`
- Prints a fallback message if WezTerm cannot be launched, e.g.:
  `[ok] Installation complete. Start a new zsh shell or run 'exec zsh' manually.`

Make this behavior opt-out via an environment variable, e.g. `DOTFILES_NO_WEZTERM=1`.

### 2. Generate installation report document (`install`)

Create a helper that writes a Markdown report into the repo directory:

```text
<repo>/INSTALL_REPORT.md
```

Contents:

- Timestamp and OS.
- List of every tool installed or skipped by the installer, grouped by package manager:
  - Homebrew / Linuxbrew packages
  - Pacman packages (if Linux fallback used)
  - Oh My Zsh
  - LazyVim
  - zsh-fzf-history-search custom plugin
- Section titled **"Additional configuration required"** with:
  - `~/.zshrc.local` — fill in secrets / machine-specific settings.
  - `mise` — run `mise use -g <tool>` (e.g., `ruby`, `node`) to install language runtimes.
  - `gh` — run `gh auth login` to authenticate with GitHub.
  - `wezterm` — install a Nerd Font if the prompt looks broken; config file not yet managed.
  - `nv()` custom profiles — optional; re-run `./install` or edit `~/.zshrc.d/nvim-custom.zsh`.
- Section titled **"Optional next steps"** with:
  - `p10k configure` to customize the prompt.
  - Open `~/.zshrc.local` and add API keys/tokens.
  - `mise doctor` to verify tool versions.

The report should be generated fresh on every run, overwriting any previous report.

### 3. Update `README.md`

Add a short note that the installer will:

- Attempt to open WezTerm at the end.
- Write an `INSTALL_REPORT.md` in the repo directory.

Mention `DOTFILES_NO_WEZTERM=1` to suppress the WezTerm launch.

## Trade-offs and questions

- **SSH / headless installs**: Launching WezTerm over SSH will fail. The check for `$SSH_TTY`/`$DISPLAY` handles most cases, but could still surprise WSL users. We can add a `--no-launch` flag as an alternative to the env variable.
- **Overwriting report**: Fresh report each run means history is lost. That is acceptable because the report is per-machine state; git should ignore it.
- **Where to ignore the report**: Add `INSTALL_REPORT.md` to `.gitignore` so it is never committed.

## Files to change

1. `install` — add launch helper, report generator, and call both at the end.
2. `.gitignore` — ignore `INSTALL_REPORT.md`.
3. `README.md` — document the new end-of-install behavior.

## Validation

After running `./install`:

- A new WezTerm window opens running `zsh -l`.
- `INSTALL_REPORT.md` exists in the repo directory with accurate install status.
- No `git status` untracked noise from `INSTALL_REPORT.md`.
