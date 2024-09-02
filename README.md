# Personal Nix configuration
My personal Nix configuration, currently migrating everyting from dotfiles to a single
configuration.nix.

## Should *I* try Nix?
The entire operating system and dozens of applications can be ultimately
configured from one file. Including for example Firefox about:config / addons
or a theme of your text editor.  This probably doesn't sound very useful if you
didn't have to reinstall and reconfigure an OS a dozen of times, but having all
configs centralized looks neat in the end, at least for me.

## Should *I* not try Nix?
I wouldn't recommend it for beginners, I tried installing Plasma through normal
calamares install and was greeted with a CLI on reboot (then fixed it somehow).
Also rebuilds do take 10+ seconds so you can't have everything absolutely
instantly like on Arch, but I personally don't mind it.

## How?
I just symlink /etc/nixos/* files into here.

## Links
[Home Manager](https://nix-community.github.io/home-manager/options.xhtml)

