{ ... }:

# nix-darwin manages the Brewfile only — it does NOT install brew. A fresh Mac
# needs the upstream installer run by hand before the first darwin-rebuild.
{
  homebrew = {
    enable = true;

    onActivation = {
      autoUpdate = false;
      upgrade = false;
      # Flip to "uninstall" once `brew bundle check` passes. Never "zap" — it
      # also deletes the aerospace and hyperkey config files.
      cleanup = "none";
    };

    global.brewfile = true;

    # trusted defaults to false for taps (Homebrew 6 HOMEBREW_REQUIRE_TAP_TRUST),
    # and plain cask/brew names resolve through the tap, so trust must live here.
    taps = [
      {
        name = "docker/tap";
        trusted = true;
      }
      {
        name = "dail8859/notepadnext";
        trusted = true;
      }
      {
        name = "jetbrains/utils";
        trusted = true;
      }
      {
        name = "nikitabobko/tap";
        trusted = true;
      }
    ];

    brews = [
      "autoconf-archive"
      "automake"
      "cdrtools"
      "dfu-util"
      "fancy-cat"
      "gnupg"
      "leaf-markdown-viewer"
      "ios-deploy"
      "libgit2@1.7"
      "libimobiledevice"
      "libuv"
      "llvm"
      "luarocks"
      "mas"
      "mdserve"
      "mole"
      "nanorc"
      "pass"
      "pinentry-mac"
      "pkgconf"
      "protobuf"
      "scrcpy"
      "xcodegen"
      "ykman"
      "ykpers"
      "jetbrains/utils/kotlin-lsp"
    ];

    casks = [
      "aerospace"
      "android-platform-tools"
      # Not from nixpkgs: on darwin its deps (jolt-physics, opentimelineio) break
      # often and Hydra then has no cached build, forcing hour-long local compiles.
      "blender"
      "discord"
      "gimp"
      "gstreamer-runtime"
      "hyperkey"
      "miaoyan"
      "notepadnext"
      "octarine"
      "sf-symbols"
      "signal"
      "zed"
      "docker/tap/sbx"
    ];
  };

  # `sbx run|create` default to --clone unless it was passed explicitly.
  # `sbx run claude` also passes my kit right after `claude` (unless --kit was given).
  # `sbx run vibe` (Mistral Vibe, no built-in sbx agent) swaps `vibe` for my vibe
  # workload kit and pins --name vibe-<workdir>, so the re-attach check finds it.
  # Both are creation-only flags (sbx rejects --kit on re-attach), so `sbx run` on a
  # sandbox that already exists passes through untouched. Its name is --name, else
  # `<agent>-<workdir>` (a PATH right after the agent, else $PWD).
  programs.zsh.interactiveShellInit = ''
    sbx() {
      if [[ $1 == run ]]; then
        local a=''${argv[(i)claude]} v=''${argv[(i)vibe]} agent=claude
        (( v < a )) && { agent=vibe; a=$v }
        local name n=''${argv[(i)--name]} e=''${argv[(I)--name=*]}
        if (( n < $# )); then
          name=''${argv[n+1]}
        elif (( e )); then
          name=''${argv[e]#--name=}
        else
          local dir=$PWD
          [[ $a -lt $# && ''${argv[a+1]} != -* ]] && dir=''${argv[a+1]}
          name=$agent-''${dir:A:t}
        fi
        local -a existing=(''${(f)"$(command sbx ls -q 2>/dev/null)"})
        if (( ''${existing[(Ie)$name]} )); then
          # A bare `vibe` would be read as a sandbox name; the agent comes from the spec.
          if [[ $agent == vibe && $a -le $# ]]; then
            command sbx run --name "$name"
          else
            command sbx "$@"
          fi
          return
        fi
        if [[ $agent == vibe && $a -le $# ]]; then
          argv[a]=~/.config/sbx-kits/vibe/
          (( n < $# || e )) || set -- run --name "$name" "''${(@)argv[2,-1]}"
        fi
      fi
      case "$1" in
        run|create) case " $* " in *" --clone"*) ;; *) local c=$1; shift; set -- "$c" --clone "$@" ;; esac ;;
      esac
      local i=''${argv[(i)claude]}
      if [[ $1 == run && $i -le $# && " $* " != *" --kit "* && " $* " != *" --kit="* ]]; then
        set -- "''${(@)argv[1,i]}" --kit ~/.config/sbx-kits/global-claude-v3/ "''${(@)argv[i+1,-1]}"
      fi
      command sbx "$@"
    }
  '';
}
