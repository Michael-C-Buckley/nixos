# Lanzaboote

I use lanzaboote as my general choice for secureboot.
It is not the best option, as the major downsides are it not being in nixpkgs
and also being quite ugly (systemd-boot base).

However, it has one key feature that limine does not have: type 2 UKI discovery.
I use this whenever I have non-nixos hosts on a multi-boot system (such as a work approved image on my laptop).

## Finix

I am also using it with Finix, as a test on my T14 laptop.
The friction with Limine is that each try to own and overwrite the boatloader.
Limine has a hash check that fails if the other OS touched the bootloader,
even if the vendor key succeeds.
This can be disabled but I'm also not using it currently because of the above UKI discovery issue.
