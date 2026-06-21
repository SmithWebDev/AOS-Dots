# Dotfiles

Zsh configuration for macOS and Linux, both using Powerlevel10k.

## Structure

```text
.
├── install           # Bootstrap script
├── wezterm/
│   └── wezterm.lua   # Shared WezTerm config (macOS + Linux)
├── macos/
│   ├── .zshrc
│   ├── .p10k.zsh
│   └── .zshrc.local.example
└── linux/
    ├── .zshrc
    ├── .p10k.zsh
    └── .zshrc.local.example
```

`.zshrc.local` is generated from `.zshrc.local.example` during install and is excluded from version control.

## Install on a fresh machine

```zsh
git clone https://github.com/yourusername/dotfiles.git ~/dotfiles
cd ~/dotfiles
./install
```

The script detects the OS, installs dependencies, and symlinks the correct files into `$HOME`.

After installation it will:

- Write an `INSTALL_REPORT.md` in the repo directory summarizing what was installed, skipped, and what still needs manual configuration.
- Attempt to open a new WezTerm window running the freshly configured `zsh` shell.

Running `./install` again later will:

- Resume installation if `INSTALL_REPORT.md` exists but expected files are missing.
- Ask to uninstall the entire dotfiles system if everything is still present.

To suppress the WezTerm launch, set `DOTFILES_NO_WEZTERM=1` before running the installer.

## Dependency behavior

- **macOS**: uses Homebrew
- **Linux**: prefers Linuxbrew if installed, otherwise falls back to `pacman`
- Already-installed items are skipped
- Installs:
  - `zsh`, `neovim`, `fzf`, `mise`, `gh`
  - `powerlevel10k` (macOS) or `zsh-theme-powerlevel10k` (Linux fallback)
  - `zsh-syntax-highlighting`, `zsh-autosuggestions`, `zsh-history-substring-search`, `zsh-vi-mode`
  - `zsh-fzf-history-search` (cloned into `$ZSH_CUSTOM/plugins/zsh-fzf-history-search`)
  - `wezterm`
  - `FiraCode Nerd Font` and `Fira Code iScript` fonts

The unified WezTerm config lives in `wezterm/wezterm.lua` and is symlinked to `~/.config/wezterm/wezterm.lua`.

## Neovim / LazyVim

- The install script clones the [LazyVim starter](https://github.com/LazyVim/starter) into `~/.config/Lazy`.
- `~/.config/nvim` is left untouched as the blank/minimal default config.
- `nv()` offers `Lazy` and `default`, defaulting to `Lazy`.
- Existing `~/.config/Lazy` is backed up before cloning.

## Custom Neovim configurations

After linking dotfiles, the install script interactively asks if you want to add custom Neovim configurations. For each one, provide:

- **Profile name**: a short identifier (e.g., `MyConfig`)
- **Path to existing nvim config**: the directory containing your existing config

The script then:

- Symlinks the provided directory to `~/.config/<name>`
- Adds aliases: `nv<name>c`, `nv<name>C`, `nv<name>`
- Adds the profile to the `nv()` switcher
- Stores everything in `~/.zshrc.d/nvim-custom.zsh` (not committed)

## Secrets

`.zshrc.local` is only linked if it does not already exist. Place API keys and machine-specific settings there and keep it out of version control.

## After install

If WezTerm did not launch automatically, start a new shell manually:

```zsh
exec zsh
```

If the prompt looks broken, install a Nerd Font and set it in your terminal emulator.

Review `INSTALL_REPORT.md` in the repo directory for a list of installed tools and any remaining manual setup steps.
