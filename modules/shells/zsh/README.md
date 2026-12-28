# Zsh

I keep my zsh configs here.
They are completely portable and only use nix on systems to install the shell.

### Zsh plugins

The wrapped Zsh, Hjem, Home Manager and Rootbeer use the same
[zshrc](modules/shells/zsh/config/zshrc). On a fresh machine, open Zsh
and run `zsh-plugins-install` with Git and network access. Open a new shell
to load the plugins. Run the same command if a new plugin is added or an
install is interrupted. Ordinary shell startup skips missing plugins.

Run `zcomet update` to update plugins and `zcomet self-update` to update
zcomet itself. Changes take effect in new shells. Updates are local to
each machine and independent of Nix generations. For faster coloring of
large completion lists, optionally run `build-fzf-tab-module` with the
build tools for your Zsh version installed.

Zsh uses the XDG data directory for `zsh/zcomet`, state for `zsh/history`
and cache for completion data. On first use it copies the old
`~/.config/zsh/.zcomet` and `~/.config/zsh/.zsh_history` if present,
leaving the originals in place. Close old shells before switching to
keep the history copy up to date.
