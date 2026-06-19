# Plan: Fix "zsh plugin not found" warnings

## Problem

Oh My Zsh loads plugins listed in the `plugins=(...)` array from two places:
- `$ZSH/plugins/` — built-in Oh My Zsh plugins
- `$ZSH_CUSTOM/plugins/` — external/custom plugins

In both `macos/.zshrc` and `linux/.zshrc`, the `plugins` array contains external plugins that are **not** Oh My Zsh built-ins and are **not** installed into `$ZSH_CUSTOM/plugins/`:

```zsh
plugins=(
  ...
  zsh-autosuggestions
  zsh-fzf-history-search
  zsh-history-substring-search
  zsh-vi-mode
)
```

The `install` script installs the first three of these via Homebrew / pacman, which places them in system share directories:
- macOS: `/opt/homebrew/share/...`
- Linuxbrew: `$(brew --prefix)/share/...`
- pacman: `/usr/share/zsh/plugins/...`

Because Oh My Zsh cannot find them in its plugin directories, it prints `plugin not found` warnings on every shell start. Additionally:
- `zsh-fzf-history-search` is listed but **never installed** by the script.
- `zsh-vi-mode` is listed but **never installed** by the script.
- The manual `source` lines for the Homebrew-installed plugins work, but they happen *after* Oh My Zsh has already tried and failed to load the same plugins from the array.

## Proposed resolution

1. Keep `plugins=(...)` limited to Oh My Zsh built-in plugins only.
2. Load all external plugins via explicit, guarded `source` commands from their package-manager installation paths so missing plugins fail silently.
3. Update the install script to actually install the missing plugins:
   - `zsh-vi-mode` is available in Homebrew / Linuxbrew.
   - `zsh-fzf-history-search` has no Homebrew formula; install it by cloning the repo into `$ZSH_CUSTOM/plugins/zsh-fzf-history-search` so it can be sourced from a known location.
4. For Linux, source from the correct path depending on whether Linuxbrew or pacman was used.
5. Update `README.md` to reflect the new dependency list.

## Files to change

### 1. `macos/.zshrc`
- Reduce `plugins=(...)` to built-ins:
  `bundler colored-man-pages colorize dash elixir git fzf extract`
- After `source $ZSH/oh-my-zsh.sh`, add a guarded external-plugin section that sources:
  - `zsh-syntax-highlighting`
  - `zsh-autosuggestions`
  - `zsh-history-substring-search`
  - `zsh-vi-mode` (`/opt/homebrew/opt/zsh-vi-mode/share/zsh-vi-mode/zsh-vi-mode.plugin.zsh`)
  - `zsh-fzf-history-search` from `$ZSH_CUSTOM/plugins/zsh-fzf-history-search/zsh-fzf-history-search.plugin.zsh`
- Use `[ -f <path> ] && source <path>` guards so missing plugins do not error.

### 2. `linux/.zshrc`
- Reduce `plugins=(...)` to the same built-in set.
- After `source $ZSH/oh-my-zsh.sh`, add a guarded external-plugin section that detects the plugin base:
  - If `brew` is available, use `$(brew --prefix)/share/...` and `$(brew --prefix)/opt/zsh-vi-mode/share/...`
  - Otherwise use `/usr/share/zsh/plugins/...`
- Source the same five external plugins with guards.

### 3. `install`
- Add `zsh-vi-mode` to the macOS Homebrew package list.
- Add `zsh-vi-mode` to the Linuxbrew package list.
- After Oh My Zsh is installed, clone `https://github.com/joshskidmore/zsh-fzf-history-search` into `$ZSH_CUSTOM/plugins/zsh-fzf-history-search` if it does not already exist.
- Do **not** add `zsh-fzf-history-search` or `zsh-vi-mode` to the pacman fallback list because they are not in the official Arch repositories (AUR-only), and a missing package would cause `pacman -S` to fail.

### 4. `README.md`
- Update the dependency list to include `gh`, `mise`, `zsh-vi-mode`, and `zsh-fzf-history-search`.

## Validation

After applying the changes and running `source ~/.zshrc` in a fresh shell:
- No Oh My Zsh "plugin not found" warnings appear.
- `which ruby` / `ruby -v` continue to use mise as resolved earlier.
- `zsh-syntax-highlighting`, `zsh-autosuggestions`, and `zsh-history-substring-search` remain active.
- `zsh-vi-mode` and `zsh-fzf-history-search` are active when installed, and silently skipped otherwise.
