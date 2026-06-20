# Plan v2: Add install/resume/uninstall toggle

## User requirements

1. Add an undo function that removes all changes performed by the installer.
2. The same `install` script decides which path to take:
   - If no `INSTALL_REPORT.md` exists → run the install path.
   - If `INSTALL_REPORT.md` exists but expected items are missing/not installed → attempt to install the missing items (resume/repair).
   - If `INSTALL_REPORT.md` exists and all expected items are present → ask the user whether to remove the system.
3. If the user confirms removal → run the uninstall path.
4. Plans must be written to new files so progression is visible over time.

## Sentinel file

`INSTALL_REPORT.md` (generated at the end of a successful install) serves as the toggle.

## Decision flow

```
start
│
├─ INSTALL_REPORT.md missing? ──► run install path
│
└─ INSTALL_REPORT.md present
    │
    ├─ expected items missing? ──► run resume path, regenerate report
    │
    └─ all expected items present? ──► ask user "Remove dotfiles system? [y/n]"
         ├─ y ──► run undo path, delete report
         └─ n ──► exit without changes
```

## Expected items to verify

### macOS
- Homebrew packages: `zsh`, `neovim`, `mise`, `fzf`, `gh`, `powerlevel10k`, `zsh-syntax-highlighting`, `zsh-autosuggestions`, `zsh-history-substring-search`, `zsh-vi-mode`, `wezterm`
- Files/directories:
  - `~/.config/Lazy` (LazyVim)
  - `~/.oh-my-zsh` (Oh My Zsh)
  - `~/.oh-my-zsh/custom/plugins/zsh-fzf-history-search`
  - `~/.zshrc` symlink
  - `~/.p10k.zsh` symlink
  - `~/.zshrc.local` (if copied from example)
  - Any custom Neovim profiles listed in `~/.zshrc.d/nvim-custom.zsh`

### Linux (Linuxbrew path)
- Homebrew packages: `zsh`, `neovim`, `mise`, `fzf`, `gh`, `zsh-syntax-highlighting`, `zsh-autosuggestions`, `zsh-history-substring-search`, `zsh-vi-mode`
- WezTerm via `wezterm/wezterm-linuxbrew/wezterm`
- `powerlevel10k` may be from Linuxbrew or pacman
- Same files/directories as macOS

### Linux (pacman fallback)
- Pacman packages: `zsh`, `neovim`, `fzf`, `zsh-theme-powerlevel10k`, `zsh-syntax-highlighting`, `zsh-autosuggestions`, `zsh-history-substring-search`, `pkgfile`, `wezterm`
- Same files/directories as macOS

## Resume / repair path

When `INSTALL_REPORT.md` exists but something is missing:

1. Print a header: `==> INSTALL_REPORT.md found. Some expected items are missing. Resuming installation...`
2. Run the same dependency setup functions, but with the existing skip logic handling already-present items.
3. Re-check LazyVim, Oh My Zsh, zsh-fzf-history-search, dotfile links, `.zshrc.local`, and shell change.
4. Prompt again for custom Neovim profiles (or skip if profiles already registered).
5. Regenerate `INSTALL_REPORT.md`.
6. Launch WezTerm (unless disabled).

Because the install functions already skip already-installed packages and directories, running the full install sequence again is safe. The main risk is overwriting `~/.zshrc.local` if it exists; the existing code already skips it, so this is safe.

## Undo / uninstall path

When the user confirms removal:

1. Print a header: `==> Removing dotfiles system...`
2. Remove dotfile symlinks:
   - `~/.zshrc` (only if symlink)
   - `~/.p10k.zsh` (only if symlink)
3. Remove LazyVim directory `~/.config/Lazy`.
4. Remove Oh My Zsh directory `~/.oh-my-zsh`.
5. Remove zsh-fzf-history-search directory.
6. Remove custom Neovim profile symlinks from `~/.config/` and delete `~/.zshrc.d/nvim-custom.zsh`.
7. Remove `~/.zshrc.local` only if it was originally copied from the repo example (we can detect this by comparing against `macos/.zshrc.local.example` or `linux/.zshrc.local.example`, or just warn and ask).
8. Delete `INSTALL_REPORT.md`.
9. Print warnings that package-manager packages are left installed and the default shell is not reverted.

## User confirmation prompt

When everything is present, prompt:

```text
==> INSTALL_REPORT.md found. The dotfiles system appears to be fully installed.
==> Would you like to remove it? [y/n]:
```

Only proceed to undo on `y` or `Y`. Any other input cancels.

## Files to change

1. `install`
   - Add `check_install_status()` to compare expected items against current system state.
   - Add `run_undo()` to perform the uninstall.
   - Modify top-level flow to branch based on report presence and verification.
   - The existing install path becomes `run_install()`.

2. `.gitignore`
   - Already ignores `INSTALL_REPORT.md`; no change needed.

3. `README.md`
   - Document that running `./install` again resumes or uninstalls.

## Open questions

- Should the undo remove Homebrew/pacman packages? No — too risky. List them in the final message and let the user uninstall manually.
- Should the undo revert the default shell? No — previous shell is unknown. Print a manual command for the user.
- Should `.zshrc.local` be deleted automatically? Only if it matches the repo example. Otherwise, ask or warn.

## Validation

- First run: `./install` → installs, creates `INSTALL_REPORT.md`, launches WezTerm.
- Second run (nothing missing): `./install` → asks to remove, then undoes everything.
- Third run (report gone): `./install` → installs again.
- After deleting one package: `./install` → resumes and reinstalls the missing package.
