# Personal NixOS configuration

## Why NixOS?
- The entire operating system and dozens of applications can be ultimately configured from one file
  - auditable
  - low probability of breakage
  - appealing after your 10th system reinstall
  - that includes for example Firefox about:config / addons or a theme of your text editor (home-manager)
- Standard configuration/tooling reduces the probability that you break your system, compared to ad-hoc install scripts
- Not Nix-specific but you can look around the [Home Manager options](https://nix-community.github.io/home-manager/options.xhtml) and find some neat tools/options that you wouldn't know about otherwise (like [difftastic](https://github.com/Wilfred/difftastic))

## Why not to use Nix?
My current experience:
- steep learning curve, basically assumes you're already proficient around Linux
- `nixos-rebuild switch` takes like 10-15 seconds even with no changes
- **E:** you missed this semicolon
- **E:** infinite recursion (won't tell you where the issue is though)
- **E:** this program is marked as unsafe, refusing to evaluate
- **E:** this program has an unfree license, refusing to evaluate
- ~~Plasma install through calamares ended up with a cli prompt~~
  - it doesn't now, but sometimes it hard freezes on login idk why
- **home-manager** is ok but kind of redundant, better to use **stow** and manage / symlink the dotfiles yourself
- much less forgiving to configuration / envvar abuse as Arch, e.g. your Plasma might not boot anymore if you have a semi-broken config with dubious PATH changes
  - this is good actually
- there is no **/bin**
  - **#!/bin/bash** in scripts doesn't work, use **#!/usr/bin/env bash**`
  - some programs point to hardcoded paths in /bin (mplab ide) and just won't work
  - a lot of things like **ccache** or even compiling with c libs require
    weird configs / nix shells / overlays you didn't have to care about until now
- ~~Bluetooth powerOnBoot doesn't do anything~~
  - seems fixed now


## How to use this?
Just symlink the files from /etc/nixos into here.

```
ln -s $PWD/configuration.nix /etc/nixos/configuration.nix
ln -s $PWD/hardware_configuration.nix /etc/nixos/hardware_configuration.nix
```

Alternatively, since this is based on Flakes, do:
```
sudo nixos-rebuild switch --flake .
```

If you use `nh`, this becomes:
```
nh os switch .
```
