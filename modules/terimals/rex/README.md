# Rex

Tack pins the [official Rex Nix flake](https://www.superlogical.com/rex/docs/linux/installation#nix-and-nixos).
On NixOS, set `custom.rex.users` to the list of Hjem users who should run their
own Rex server. The feature installs `rex-attach` system-wide when the list
contains a user.

The `rex` flake package is [Little Arms](https://github.com/ryanrhughes/little-arms),
the graphical Linux client. The `rex-attach` flake package is the terminal client.
