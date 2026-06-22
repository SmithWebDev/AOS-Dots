# Plan v6: Uninstall should remove all installed packages except protected ones

## Requirement

The uninstall path should remove everything the installer installed, except:
- Homebrew itself
- `zsh`
- Oh My Zsh
- Their dependencies

## Current behavior

`run_undo()` only removes dotfiles, symlinks, LazyVim, the zsh-fzf-history-search custom plugin, custom Neovim profiles, WezTerm config symlink, `.zshrc.local` template, and `INSTALL_REPORT.md`.

It explicitly does **not** remove Homebrew or pacman packages, and prints a note telling the user to uninstall them manually.

## Proposed behavior

During uninstall, parse `INSTALL_REPORT.md` to discover which packages were actually installed, then uninstall all of them except the protected ones.

### Protected items (never removed)

- `zsh` (brew formula or pacman package)
- Oh My Zsh (not a package anyway; managed separately)
- Homebrew itself (the package manager)

### Items to remove

#### Homebrew / Linuxbrew packages

All packages listed under `### Homebrew / Linuxbrew` in the `## Installed packages and tools` section of `INSTALL_REPORT.md`, except `zsh`.

For each package:
- Try `brew uninstall <pkg>` first.
- If that fails, try `brew uninstall --cask <pkg>`.

Do **not** run `brew autoremove`, so shared dependencies remain untouched.

#### Pacman packages

All packages listed under `### Pacman` in the same section, except `zsh`.

Use `sudo pacman -R --noconfirm <pkg>` (not `-Rsn`) so dependencies are preserved.

#### Fonts

- `font-fira-code-nerd-font`: uninstall via `brew uninstall --cask font-fira-code-nerd-font`.
- `Fira Code iScript`: remove matching `.ttf`/`.otf` files from the fonts directory.

#### Existing removals

Keep the existing removals for:
- `~/.zshrc`, `~/.p10k.zsh` symlinks
- `~/.config/Lazy`
- `~/.oh-my-zsh` — wait, the requirement says keep Oh My Zsh. So this must **not** be removed anymore.
- zsh-fzf-history-search custom plugin — this is not part of OMZ core; keep removing it.
- custom Neovim profile symlinks and `~/.zshrc.d/nvim-custom.zsh`
- WezTerm config symlink
- `.zshrc.local` template if unchanged
- `INSTALL_REPORT.md`

### Updated final message

Change the note from "Homebrew / pacman packages were NOT removed" to:
- "Homebrew / pacman packages installed by this script have been removed."
- "zsh, Oh My Zsh, and Homebrew itself were preserved."
- Keep the note about default shell not being reverted.

## Implementation plan

### New functions

1. `parse_installed_brew_from_report(report_file)` — returns a list of installed brew packages, one per line.
2. `parse_installed_pacman_from_report(report_file)` — returns a list of installed pacman packages, one per line.
3. `parse_installed_other_from_report(report_file)` — returns a list of installed "other" items, one per line.
4. `uninstall_brew_packages(packages...)` — loops through and uninstalls each, skipping `zsh`.
5. `uninstall_pacman_packages(packages...)` — loops through and uninstalls each with `pacman -R`, skipping `zsh`.
6. `uninstall_fonts_from_report(other_items...)` — handles Nerd Font cask and iScript file cleanup.

### Update `run_undo()`

1. Parse the report into three arrays.
2. Print a header for package removal.
3. Uninstall brew packages.
4. Uninstall pacman packages.
5. Uninstall fonts.
6. Then proceed with the existing symlink/config removals, but **skip** removing `~/.oh-my-zsh` to preserve Oh My Zsh.
7. Update final messages.

### Edge cases

- If `INSTALL_REPORT.md` is missing or cannot be parsed, print a warning and skip package removal, but still remove dotfiles.
- If a package is already uninstalled, `brew uninstall` and `pacman -R` will error; capture the output and continue.
- If the report says a package was skipped (under `## Skipped`), do not uninstall it — it was already present before this script ran.

## Files to change

1. `install` — add parsing/uninstall helpers and update `run_undo()`.

## Validation

- After a `full` install, running `./install` again and choosing uninstall removes all installed packages except `zsh`.
- `~/.oh-my-zsh` remains after uninstall.
- `INSTALL_REPORT.md` is removed at the end.
- On Linux, `zsh` pacman package is preserved.
