{ config, pkgs, ... }: {
  nix.enable = true;
  nix.settings.experimental-features = [ "nix-command" "flakes" ];
  nix.settings.trusted-users = [ "stefan" ];
  # Daily, no rollbacks kept: -d drops every non-current generation.
  nix.gc = {
    automatic = true;
    interval = { Hour = 14; Minute = 0; };
    options = "-d";
  };
  nix.optimise = {
    automatic = true;
    interval = { Hour = 14; Minute = 30; };
  };
  system.activationScripts.preActivation.text = ''
    if [ -e /run/current-system ] && [ "$(readlink -f /run/current-system)" != "$(readlink -f "$systemConfig")" ]; then
      echo
      echo ">>> Closure-Diff (aktuell -> neu):"
      ${config.nix.package}/bin/nix store diff-closures /run/current-system "$systemConfig" || true
      echo
    fi
  '';

  nixpkgs.config.allowUnfree = true;
  system.stateVersion = 6;
  system.primaryUser = "stefan";

  # Disable compinit in /etc/zshrc — home-manager handles it with caching
  programs.zsh.enableGlobalCompInit = false;

  environment.systemPackages = with pkgs; [
    bashInteractive
    just
    jq
    git
    nodejs
    pnpm
  ];

  environment.shells = with pkgs; [ zsh ];

  fonts.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
    nerd-fonts.fira-code
    nerd-fonts.symbols-only
  ];

  users.users.stefan.home = "/Users/stefan";
}
