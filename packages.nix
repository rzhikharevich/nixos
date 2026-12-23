{
  pkgs,
  config,
  isLinux,
}:
let
  linuxOnly = pkg: if isLinux then pkg else null;
  darwinOnly = pkg: if !isLinux then pkg else null;

  # nixpkgs' Apple SDK omits libiconv, libresolv, etc. and relies on stdenv to
  # put nixpkgs builds of them on the link path. Bake those paths into the
  # system-wide compilers so they link the same way outside of a nix shell.
  withAppleSdkLibraries =
    cc:
    if isLinux then
      cc
    else
      cc.override (prev: {
        extraBuildCommands = (prev.extraBuildCommands or "") + ''
          echo "${
            pkgs.lib.concatMapStringsSep " " (
              sdkLibrary: "-L${sdkLibrary.out}/lib"
            ) prev.apple-sdk.propagatedBuildInputs
          }" >> $out/nix-support/cc-ldflags
        '';
      });
in
builtins.filter (pkg: pkg != null) (
  with pkgs;
  [
    age
    antigravity-cli
    bat
    (darwinOnly blueutil)
    (darwinOnly lgtv-remote)
    (withAppleSdkLibraries clang)
    clang-tools
    claude-code
    cmake
    codex
    fastfetch
    file
    (linuxOnly flow-control)
    (withAppleSdkLibraries gcc)
    gh
    git
    gnumake
    hcloud
    (linuxOnly hdparm)
    htop
    (linuxOnly hwloc)
    (linuxOnly iw)
    (darwinOnly iina)
    jq
    mitmproxy
    nano
    ncdu
    (linuxOnly net-tools)
    ninja
    nixfmt
    nvd
    (linuxOnly pciutils)
    #    (darwinOnly pipx)
    (linuxOnly powerstat)
    (linuxOnly powertop)
    pstree
    pv
    ripgrep
    (darwinOnly rvctl)
    (darwinOnly skhd)
    sops
    (linuxOnly strace)
    tmux
    (linuxOnly usbutils)
    (darwinOnly utm)
    (darwinOnly vlc-bin)
    (linuxOnly wirelesstools)
    xxd
    (darwinOnly yabai)

    config.rzhikharevich.rustToolchain

    (python3.withPackages (
      python-pkgs: with python-pkgs; [
        ptpython
      ]
    ))
  ]
)
