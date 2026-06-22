# Plan v3: Run p10k configure during WezTerm launch

## Requirement

When WezTerm launches for the first time after installation, the user should be able to run `p10k configure` inside that fresh zsh session so they can set up the Powerlevel10k prompt interactively.

## Problem

The current `launch_wezterm()` simply opens a new WezTerm window running `zsh -l`. If `~/.p10k.zsh` does not yet exist or the user has never run `p10k configure`, Powerlevel10k falls back to a plain prompt. The user then has to know to run `p10k configure` manually.

## Proposed solution

Detect whether `~/.p10k.zsh` already exists. If it does not, launch the first WezTerm session with a shell command that runs `p10k configure` automatically.

## Detection

```zsh
if [[ ! -f "$HOME/.p10k.zsh" ]]; then
  # first launch path
else
  # normal launch path
fi
```

## Launch commands

- **Normal** (p10k already configured):
  ```zsh
  wezterm start --always-new-process -- zsh -l
  ```

- **First launch** (p10k not configured):
  ```zsh
  wezterm start --always-new-process -- zsh -l -c 'p10k configure; exec zsh -l'
  ```
  This starts a zsh login shell, runs the interactive wizard, and then replaces the current shell with a fresh zsh session once the wizard exits.

## Avoid repeated prompts

Only trigger this when `~/.p10k.zsh` is missing. After `p10k configure` completes, it writes `~/.p10k.zsh`, so subsequent installer runs won’t re-run the wizard.

For the uninstall/undo path, the current script removes `~/.p10k.zsh` only if it is the managed symlink. If a user ran `p10k configure`, the file is real user data and should remain. That means on a reinstall after an undo, the wizard won’t re-trigger because `~/.p10k.zsh` still exists. That behavior is correct: the user already configured p10k.

## Files to change

1. `install` — update `launch_wezterm()` to detect missing `~/.p10k.zsh` and run `p10k configure` first.

## UX note

Print a message before launching so the user understands what is happening:

```text
==> Launching WezTerm with the new zsh configuration
==> Powerlevel10k not yet configured; starting p10k configure wizard
```

## Validation

- On a fresh install without `~/.p10k.zsh`, WezTerm opens and the p10k wizard starts automatically.
- After completing the wizard, the user is left in a normal zsh session.
- On subsequent runs or reinstalls where `~/.p10k.zsh` exists, WezTerm opens normally without re-running the wizard.
