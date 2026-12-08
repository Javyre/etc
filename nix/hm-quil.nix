# Quil, built from the local checkout the `quil` flake input names. Import
# this only on a host that has that checkout: no other module reads the
# input, so the other hosts evaluate without it.
{ inputs, ... }:
{
  imports = [ inputs.quil.homeModules.default ];

  # `quil` is a link to the build `zig build self` last made current.
  programs.quil.enable = true;
  # fish's C-r picks history with `quil pick`, replacing fzf's.
  programs.quil.enableFishIntegration = true;
  # M-j shows `quil log` in the prompt's place.
  programs.quil.fishBindings."alt-j" = "quil_look_widget log";
}
