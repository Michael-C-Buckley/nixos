# Bash

Run `nix run .#bash` from the checkout for an interactive shell. The wrapper
uses Bash's `--rcfile` option. Login shells read the host's profile files.
The Hjem and Home Manager base presets manage `~/.bashrc` and
`~/.bash_profile` and leave the login shell selection alone.

## Editing

In an interactive terminal, Bash tries [Flyline](https://github.com/HalFrgrd/flyline),
then [ble.sh](https://github.com/akinomyoga/ble.sh), then Readline. Set
`BASH_LINE_EDITOR=blesh` to start with ble.sh or `BASH_LINE_EDITOR=readline`
to use Bash's default editor. Set the variable before sourcing the config.

The [shared definitions](../shell/config/README.md) supply aliases and
abbreviations. In Flyline, Space expands `gs` to `git status` in the edit
buffer, and Enter expands and runs it. Bash aliases let Tab complete the
expanded command. With ble.sh, Space or Enter expands the shortcut in
the edit buffer and valid abbreviations use the alias color. Readline expands
shortcuts on Enter.

| Key | Action |
| --- | --- |
| Tab | Complete the current command or argument with the active editor |
| Ctrl-T | Pick files with fzf. With ble.sh, use it to complete the current command on a nonempty line |
| Ctrl-R | Search history with fzf |
| Alt-C | Pick a directory with fzf. With Flyline, use it on an empty line |
| Ctrl-Left / Ctrl-Right | Move by word |

The fzf bindings require `fzf` on `PATH`. The config loads bash-completion
when its startup script is available. This provides the native completion
loader used by the custom Git completer. [Carapace](https://carapace-sh.github.io/carapace-bin/setup.html)
fills in for commands without a native completion when `carapace` is on
`PATH`. The `nix run .#bash` wrapper includes it. Set `BASH_USE_CARAPACE=0`
to disable the fallback.

On macOS, when `ip` is [iproute2mac](https://github.com/brona/iproute2mac),
Tab offers its flags, subcommands and interface names. Try `ip -` or
`ip link show dev ` followed by Tab.

History lives at `$XDG_STATE_HOME/bash/history`, normally
`~/.local/state/bash/history`. The first run copies an existing
`~/.bash_history` if the new file is missing.

## Git file completion

With Git's Bash completions installed, Tab offers complete paths relative to
the current directory. With ble.sh, Ctrl-T also opens an fzf menu for them.
For example, type `git add` followed by Space and Tab to find a filename to
stage without stepping through each directory.
Paths already on the command line are skipped.

| Command | Candidates |
| --- | --- |
| `git add` | Modified, deleted and untracked files. `-u` limits this to tracked files and `-f` includes ignored files. |
| `git diff`, `git restore` | Unstaged changes, or staged changes with `--staged` |
| `git reset` | Staged changes |
| `git clean` | Untracked files. `-x` includes ignored files and `-X` selects only ignored files. |
| `git rm`, `git mv` source, `git checkout --` | Tracked paths |

Git's standard completer handles subcommands, options, branch names and
other forms such as `git restore --source` and `git -C`.

## Prompt

The [Bash prompt](config/prompt.bash) uses the [Zsh layout and Git markers](../../README.md#zsh-prompt).
The first line shows the directory, Git status, commands lasting at least
two seconds, Nix shell and clock. The second shows low battery, jobs,
container and virtual environment when relevant. The arrow turns red after
a failed command.

With ble.sh, Git refreshes in the background every five seconds while
editing in a repository. Set `prompt_refresh_interval=0` to refresh only
on new prompts. Accepted commands keep a gray arrow in scrollback.

## Without Nix

For Bash 5.1 or newer, source the config from `~/.bashrc`. Rootbeer links
the files under `~/.config/bash` and `~/.config/shell`. To try the checkout
directly, adjust these paths.

```bash
SHELL_COMMON_DIR=$HOME/.config/nixos/modules/shells/shell/config
source "$HOME/.config/nixos/modules/shells/bash/config/bashrc"
```

The same startup rules apply. Flyline can come from Homebrew, an upstream
install under `~/.local/lib`, or an absolute library path set in
`BASH_FLYLINE_LIBRARY`. Install ble.sh under `~/.local/share/blesh` or set
`_bash_ble` to the path of `ble.sh` before sourcing the config. Install
bash-completion and fzf for command completion and pickers. Install
Carapace to make its fallback available.
