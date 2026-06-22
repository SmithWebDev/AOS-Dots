# Plan v5: Implement mode-specific package lists

## Requirement

Customize the install path so each mode installs a different set of packages:

| Mode | Packages |
|------|----------|
| **partial** | gh, git, curl, zsh, node, python, pnpm, uv, rectangle, rectangle-pro |
| **full** | partial + docker, wezterm, neovim |
| **aos** | partial + full + codex, claude-code, ollama, tailscale, openclaw, hermes-agent |

## Clarification

`partial` still installs Oh My Zsh, zsh plugins, dotfile symlinks, and any other non-Homebrew items. The only difference is the Homebrew package list.

## Package mapping

### Confirmed Homebrew names

| User name | Homebrew name | Type |
|-----------|---------------|------|
| gh | `gh` | formula |
| git | `git` | formula |
| curl | `curl` | formula |
| zsh | `zsh` | formula |
| node | `node` | formula |
| python | `python3` | formula |
| pnpm | `pnpm` | formula |
| uv | `uv` | formula |
| rectangle | `rectangle` | cask |
| rectangle-pro | `rectangle-pro` | cask |
| docker | `docker` | cask |
| wezterm | `wezterm` | cask (macOS) / Linuxbrew tap |
| neovim | `neovim` | formula |
| codex | `codex` | cask |
| claude-code | `claude-code` | cask |
| ollama | `ollama` | formula |
| tailscale | `tailscale` | formula |
| openclaw | `openclaw-cli` | formula |
| hermes-agent | `hermes-agent` | formula |

## Implementation plan

### 1. Make `install_with_brew` cask-aware

Update the function so casks install correctly:

```zsh
install_with_brew() {
  local pkgs=("$@")
  for pkg in "${pkgs[@]}"; do
    if brew list "$pkg" &>/dev/null || brew list --cask "$pkg" &>/dev/null; then
      echo "    [skip] $pkg is already installed"
      SKIPPED_BREW+=("$pkg")
      continue
    fi

    echo "    [brew] installing $pkg"
    if brew install "$pkg"; then
      INSTALLED_BREW+=("$pkg")
    elif brew install --cask "$pkg"; then
      INSTALLED_BREW+=("$pkg")
    else
      echo "    [warn] failed to install $pkg via brew (formula or cask)"
    fi
  done
}
```

### 2. Replace fixed package lists with mode-specific lists

Add a helper:

```zsh
get_mode_packages() {
  local mode="$1"
  case "$mode" in
    partial) echo "gh git curl zsh node python pnpm uv rectangle rectangle-pro" ;;
    full)    echo "gh git curl zsh node python pnpm uv rectangle rectangle-pro docker wezterm neovim" ;;
    aos)     echo "gh git curl zsh node python pnpm uv rectangle rectangle-pro docker wezterm neovim codex claude-code ollama tailscale openclaw-cli hermes-agent" ;;
    *)       return 1 ;;
  esac
}
```

### 3. Refactor dependency setup

Replace `setup_macos_deps()` and `setup_linux_deps()` with `setup_deps_for_mode(mode)`:

- macOS:
  - Use `get_mode_packages` list. Cask-aware installer handles formula vs cask.
  - Install WezTerm fonts only in `full` and `aos` modes (partial has no WezTerm).
  - Install dotfile zsh plugins in all modes.

- Linux:
  - Use `get_mode_packages` list, but skip macOS-only casks with a warning:
    - `rectangle`, `rectangle-pro`, `docker`, `codex`, `claude-code`
  - `wezterm` via Linuxbrew tap.
  - Fonts only in `full` and `aos`.
  - zsh plugins in all modes.

### 4. Common non-Homebrew steps for all modes

All modes will:
- Link `.zshrc`, `.p10k.zsh`, `.zshrc.local`
- Install Oh My Zsh
- Install zsh-fzf-history-search custom plugin
- Install dotfile zsh plugins (via `source` in `.zshrc`)
- Change default shell to zsh

`full` and `aos` additionally:
- Install LazyVim
- Install Neovim (already in their package lists)
- Install WezTerm fonts
- Link WezTerm config
- Prompt for custom Neovim profiles
- Launch WezTerm

`partial`:
- Does not install LazyVim, WezTerm, fonts, or WezTerm config
- Does not prompt for custom Neovim profiles
- Does not launch WezTerm
- Still writes `INSTALL_REPORT.md`

### 5. Update mode-specific install functions

```zsh
run_install_partial() {
  echo "==> Partial installation selected"
  setup_deps_for_mode partial
  install_oh_my_zsh
  install_zsh_fzf_history_search
  link_dotfiles
  change_default_shell
  write_report "$REPO_DIR/INSTALL_REPORT.md"
  echo "==> Done. Start a new zsh shell to load the new configuration."
}

run_install_full() {
  echo "==> Full installation selected"
  setup_deps_for_mode full
  _run_common_install
}

run_install_aos() {
  echo "==> aos setup installation selected"
  setup_deps_for_mode aos
  _run_common_install
}
```

### 6. Update README

Document the three modes and what each includes.

## Files to change

1. `install` — cask-aware brew install, mode package lists, mode-specific setup.
2. `README.md` — document modes.

## Validation

- `partial` installs only the 10 listed Homebrew packages, plus OMZ, zsh plugins, dotfiles, and shell change.
- `full` installs partial + docker + wezterm + neovim + fonts + LazyVim + WezTerm config + profile prompt + launch.
- `aos` installs full + AI/networking tools.
- Linux skips macOS-only casks with warnings rather than errors.
- `INSTALL_REPORT.md` lists only the packages attempted for that mode.
