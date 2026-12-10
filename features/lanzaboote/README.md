# Lanzaboote

I use lanzaboote as my general choice for secureboot.
It is not the best option, as the major downsides are it not being in nixpkgs
and also being quite ugly (systemd-boot base).

However, it has one key feature that limine does not have: type 2 UKI discovery.
I use this whenever I have non-nixos hosts on a multi-boot system (such as a work approved image on my laptop).
