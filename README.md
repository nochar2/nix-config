# Personal Nix configuration
My personal Nix configuration. Part of my [dotfiles](https://gitlab.com/nochar/dotfiles) is copied in the 
`configuration.nix` file. I'm currently back to using Arch because some programs (lean4) don't work and the build times started to get annoying.

## Why use Nix?
- The entire operating system and dozens of applications can be ultimately configured from one file
  - That includes for example Firefox about:config / addons or a theme of your text editor
  - Starts to look appealing after your 10th reinstall
- Standard configuration/tooling reduces the probability that you break your system, compared to ad-hoc install scripts
- Not Nix-specific but you can look around the [Home Manager options](https://nix-community.github.io/home-manager/options.xhtml) and find some neat tools/options that you wouldn't know about otherwise (like [difftastic](https://github.com/Wilfred/difftastic))


## Why not to use Nix?
My current experience:
- Plasma install through calamares ended up with a cli prompt (TODO: show how I fixed it?).
- `nixos-rebuild switch` takes 20+ seconds even when there are no changes
- **/bin/\*** in scripts won't work, use **/usr/bin/env \***`
- some programs (lean4) won't work no matter what you do

## How to use this?
Just symlink the files from /etc/nixos into here. For some reason,
you need to copy over and symlink the `hardware_configuration.nix` too.

```
ln -s $PWD/configuration.nix /etc/nixos/configuration.nix
ln -s $PWD/hardware_configuration.nix /etc/nixos/hardware_configuration.nix
```
