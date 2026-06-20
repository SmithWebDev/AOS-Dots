# Plan: Add undo / uninstall toggle to install script

## Goal

Make `install` behave as a toggle:

- If no `INSTALL_REPORT.md` exists in the repo directory, run the normal install path.
- If `INSTALL_REPORT.md` exists, run an undo path that reverses the installation.

## What the undo path should reverse

The installer creates or modifies the following items. The undo will remove only what the script itself created, leaving pre-existing user data alone.

1. **Dotfile symlinks**
   - Remove `~/.zshrc` symlink if it points to the repo's `macos/.zshrc` or `linux/.zshrc`.
   - Remove `~/.p10k.zsh` symlink if it points to the repo's `macos/.p10k.zsh` or `linux/.p10k.zsh`.

2. **LazyVim install**
   - Remove `~/.config/Lazy` only if it was created by this installer (we back it up during install, so on undo we can simply remove the directory; no need to restore an old backup).

3. **Oh My Zsh**
   - Remove `~/.oh-my-zsh` only if it was installed by this script.
   - Remove `~/.zshrc.d/nvim-custom.zsh`.

4. **zsh-fzf-history-search**
   - Remove `$ZSH_CUSTOM/plugins/zsh-fzf-history-search` directory.

5. **Custom Neovim profiles**
   - Remove `~/.config/<profile>` symlinks created during install.
   - Remove `~/.zshrc.d/nvim-custom.zsh`.

6. **`.zshrc.local`**
   - Remove `~/.zshrc.local` only if it was copied from the repo's example during this install.

7. **Report file**
   - Delete `INSTALL_REPORT.md` at the end of a successful undo.

## What the undo path will NOT touch

- **Homebrew / pacman packages** — too risky; could remove tools the user already had. Instead, list them in a brief undo report so the user can run `brew uninstall ...` or `sudo pacman -Rsn ...` manually if desired.
- **Default shell** — reverting to an unknown previous shell is dangerous. The undo will print a warning telling the user to run `chsh -s /bin/bash` (or their preferred shell) manually.
- **Pre-existing backups** created by the installer (`*.backup.<timestamp>`) — leave them in place.

## Sentinel file

Use `INSTALL_REPORT.md` as the toggle. At the top of `install`:

```zsh
if [[ -f "$REPO_DIR/INSTALL_REPORT.md" ]]; then
  run_undo
  exit 0
fi
```

This keeps the interface simple: run `./install` again to uninstall.

## New functions to add

- `undo_dotfiles()` — remove managed symlinks and `.zshrc.local`.
- `undo_lazyvim()` — remove `~/.config/Lazy`.
- `undo_oh_my_zsh()` — remove `~/.oh-my-zsh`.
- `undo_zsh_fzf_history_search()` — remove custom plugin directory.
- `undo_custom_neovim_profiles()` — remove profile symlinks and `~/.zshrc.d/nvim-custom.zsh`.
- `run_undo()` — orchestrate the undo steps, print summary, delete `INSTALL_REPORT.md`.

## User experience

When undo runs:

```text
==> INSTALL_REPORT.md found. Running uninstall/undo...
==> Removing dotfile symlinks
    [removed] ~/.zshrc
    [removed] ~/.p10k.zsh
==> Removing LazyVim
    [removed] ~/.config/Lazy
==> Removing Oh My Zsh
    [removed] ~/.oh-my-zsh
==> Removing zsh-fzf-history-search
    [removed] ~/.oh-my-zsh/custom/plugins/zsh-fzf-history-search
==> Removing custom Neovim profiles
    [removed] ~/.config/Sankofa
    [removed] ~/.zshrc.d/nvim-custom.zsh
==> Removing ~/.zshrc.local template
    [removed] ~/.zshrc.local
==> Done. INSTALL_REPORT.md removed.
==> NOTE: Homebrew/pacman packages were not removed. Review INSTALL_REPORT.md before it was deleted, or uninstall them manually.
==> NOTE: Default shell was not reverted. Run 'chsh -s /bin/bash' (or your preferred shell) manually if desired.
```

## Validation

After running `./install` a second time on a machine where it previously ran:

- `INSTALL_REPORT.md` is deleted.
- `~/.zshrc` and `~/.p10k.zsh` symlinks are gone.
- `~/.config/Lazy`, `~/.oh-my-zsh`, and custom plugin/profile symlinks are gone.
- Homebrew packages remain installed.
- Default shell remains `zsh`.

After the undo, running `./install` a third time should follow the install path again because `INSTALL_REPORT.md` no longer exists.
