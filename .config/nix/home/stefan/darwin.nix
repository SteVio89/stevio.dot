{ pkgs, ... }:

# macOS-specific home facts + GUI packages + the macOS-only zsh wiring.
{
  imports = [
    ./apps/zsh-darwin.nix
  ];

  home.homeDirectory = "/Users/stefan";
  home.stateVersion = "26.05";

  home.sessionVariables.SSH_SK_PROVIDER = "/usr/lib/ssh-keychain.dylib";

  # User-level GC (launchd agent). The nix-darwin nix.gc job runs as root and
  # never prunes generations under ~/.local/state/nix/profiles.
  # No rollbacks wanted, so drop every old generation (-d).
  nix.gc = {
    automatic = true;
    dates = "daily";
    options = "-d";
  };

  home.packages = with pkgs; [
    pngpaste
    neovide
    gitui
    dua
    procs
  ];
}
