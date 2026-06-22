# Plan v4: Installer mode selection prompt

## Requirement

At the very beginning of the installer, ask the user to choose an installation mode:

1. **Full installation**
2. **Partial installation**
3. **aos setup installation**

The script will then follow the path appropriate for that choice.

For this first step we only implement the prompt and the dispatch mechanism. The actual package/content lists for each mode will be defined in the next step.

## Proposed implementation

### Prompt function

Add a `prompt_install_mode()` function near the top of `install`:

```zsh
prompt_install_mode() {
  local answer=""
  while true; do
    cat <<EOF
==> Select installation mode:
    1) Full installation
    2) Partial installation
    3) aos setup installation
EOF
    printf "==> Enter choice [1/2/3]: "
    read -r answer
    case "$answer" in
      1) echo "full"; return 0 ;;
      2) echo "partial"; return 0 ;;
      3) echo "aos"; return 0 ;;
      *) echo "Please answer 1, 2, or 3." ;;
    esac
  done
}
```

### Dispatch variable

Capture the result:

```zsh
INSTALL_MODE="$(prompt_install_mode)"
echo "==> Running $INSTALL_MODE installation"
```

### Branching the install path

Refactor `run_install()` to accept the mode and dispatch to mode-specific functions:

```zsh
run_install() {
  local mode="$1"

  case "$mode" in
    full)    run_install_full ;;
    partial) run_install_partial ;;
    aos)     run_install_aos ;;
    *)       echo "Unknown installation mode: $mode"; exit 1 ;;
  esac
}
```

### Placeholder mode functions

Create three placeholder functions that currently do the same full install. We will customize the actual package lists in the next step.

```zsh
run_install_full() {
  echo "==> Full installation selected"
  _run_common_install
}

run_install_partial() {
  echo "==> Partial installation selected"
  _run_common_install
}

run_install_aos() {
  echo "==> aos setup installation selected"
  _run_common_install
}

_run_common_install() {
  # existing install flow: deps, LazyVim, OMZ, dotfiles, WezTerm config, shell, custom nvim, report, launch
}
```

### Mode stored in report

Include the chosen mode in `INSTALL_REPORT.md`:

```markdown
- **Installation mode:** full | partial | aos
```

### Entrypoint update

Update the main entrypoint to call:

```zsh
INSTALL_MODE="$(prompt_install_mode)"
run_install "$INSTALL_MODE"
```

## Files to change

1. `install` — add prompt, dispatch, placeholder mode functions, and report field.

## Validation

- Running `./install` shows the three-choice prompt.
- Choosing 1, 2, or 3 prints the selected mode and continues.
- Invalid input loops until a valid choice is entered.
- `INSTALL_REPORT.md` includes the selected mode.
