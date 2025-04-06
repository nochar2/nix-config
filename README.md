# Personal NixOS configuration

## Why NixOS?
- The entire operating system and dozens of applications can be ultimately configured from one file
  - auditable
  - no breakage from some misconfig you forgot
  - appealing after your 10th system reinstall
  - that includes for example Firefox about:config / addons or a theme of your text editor (home-manager)
- Standard configuration/tooling reduces the probability that you break your system, compared to ad-hoc install scripts
- Not Nix-specific but you can look around the [Home Manager options](https://nix-community.github.io/home-manager/options.xhtml) and find some neat tools/options that you wouldn't know about otherwise (like [difftastic](https://github.com/Wilfred/difftastic))

## Why not to use Nix?
My current experience:
- massive pita learning curve with a lot of useless jargon
- error messages are garbage
- ~~Plasma install through calamares ended up with a cli prompt~~
  - it doesn't now, but sometimes it freezes after login and you have to reboot haha
- `nixos-rebuild switch` takes like 15 seconds even with no changes
- **home-manager** is kind of stupid, just use **stow** and manage / symlink the
  configurations yourself
  - but be prepared that you can't use the same PATH / hacks as on Arch, or your
  plasma desktop won't load at all ofc
    - this is ultimately for the better
- there is no **/bin**
  - **/bin/bash** in scripts doesn't work, use **/usr/bin/env bash**`
  - some programs point to hardcoded paths in /bin (mplab ide). For those, I had to set up a docker container with x11 forwarding and it is still half broken

## How to use this?
Just symlink the files from /etc/nixos into here. ~~For some reason,
you need to copy over and symlink the `hardware_configuration.nix` too~~ you don't have to do that anymore, idk what was wrong

```
ln -s $PWD/configuration.nix /etc/nixos/configuration.nix
ln -s $PWD/hardware_configuration.nix /etc/nixos/hardware_configuration.nix
```
