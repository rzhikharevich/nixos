{
  config,
  pkgs,
  lib,
  isLinux,
  isDarwin,
  ...
}:

let
  nanoConfig = ''
    set autoindent
    set linenumbers
    set tabstospaces
    set tabsize 4
    set softwrap
    set minibar
    set stateflags
    set nohelp
    set guidestripe 100
    set magic
    set constantshow
    set indicator
    set historylog
    set mouse
    set smarthome
  '';
in

{
  imports = [
    ./modules/globals.nix
  ];

  config = lib.mkMerge [
    {
      rzhikharevich.sshPubKeys = [
        "ecdsa-sha2-nistp384 AAAAE2VjZHNhLXNoYTItbmlzdHAzODQAAAAIbmlzdHAzODQAAABhBEXVMgURaqqrHgeN/8oWRl5Z+Ldtw9j4N0H0xgO20u9pnP8nDOtSnYToweLutwTEQu+vouTAhCYxAPg1H0OqCUYGR61++ikq3D5WNJPukMIL6l0cKcd10dbD5OdMT02c6Q== roman@lagrange"
        "ecdsa-sha2-nistp384 AAAAE2VjZHNhLXNoYTItbmlzdHAzODQAAAAIbmlzdHAzODQAAABhBC/4soZUATUECLiBfE+2NvuRc7UsZCeKgxoPj6KtleM0aIGbFkQrkMTEJDsXjzeL/KDGmkMWRUvYa9EnP+Py+k8r8bF0mx7xM7UPaf8oRpZyS2akaBJ+qsFEb0pEQ9MwdQ== roman@nixform"
        "ecdsa-sha2-nistp384 AAAAE2VjZHNhLXNoYTItbmlzdHAzODQAAAAIbmlzdHAzODQAAABhBM70N9tkPP9ky1GEebTYK0SlIJ9AX6H+7Ha3YDrdXUHivWeNNn8mJBDAnASWfKdLi89hJ8SbiBzZc3oSDe7UXPVrK6gPwB86mbHtQR7vuU0HqPKywbcqenw3p4pn8IqCmA== ShellFish@iPhone-13122026"
        "ecdsa-sha2-nistp384 AAAAE2VjZHNhLXNoYTItbmlzdHAzODQAAAAIbmlzdHAzODQAAABhBBLt+yuIkWBavMqLmdFicHVZdxJgzq43Zc0NaGa75qMhtrij6l4f737dm94UZ4JFK91a8RlccB3J2PhhAEm0orJIPRoT6DzPm/mpvIFNe6yIRnq0QAgNJA7DjoGT9VwmaQ== roman@tenserise"
      ];

      nix.settings = {
        experimental-features = [
          "nix-command"
          "flakes"
          "pipe-operators"
        ];
        download-buffer-size = 1024 * 1048576;
        allowed-users = [
          "roman"
          "greeter"
        ];
        trusted-users = [ "roman" ];
      };

      nix.gc.options = "--delete-older-than 30d";

      nixpkgs.config.allowUnfree = true;

      time.timeZone = "Europe/London";

      home-manager = {
        useUserPackages = true;
        useGlobalPkgs = true;
      };

      programs.fish = {
        enable = true;
        interactiveShellInit = ''
          set fish_greeting
          alias ssh-local "ssh -o StrictHostKeyChecking=false -o UserKnownHostsFile=/dev/null"
          alias scp-local "scp -o StrictHostKeyChecking=false -o UserKnownHostsFile=/dev/null"
        ''
        + (
          if isLinux then
            ''
              if test "$RZ_CLIENT_PLATFORM" = "darwin"
                function fish_in_macos_terminal
                  true
                end
              end
            ''
          else
            ''
              set -x RZ_CLIENT_PLATFORM darwin
            ''
        );
      };

      services.openssh = {
        enable = true;
      }
      // lib.optionalAttrs isLinux {
        settings = {
          PasswordAuthentication = false;
          KbdInteractiveAuthentication = false;
          AcceptEnv = [ "RZ_CLIENT_PLATFORM" ];
          KexAlgorithms = [
            "mlkem768x25519-sha256"
            "mlkem768nistp256-sha256"
            "sntrup761x25519-sha512"
            "sntrup761x25519-sha512@openssh.com"
          ];
        };
      }
      // lib.optionalAttrs isDarwin {
        extraConfig = ''
          PasswordAuthentication no
          KbdInteractiveAuthentication no
        '';
      };
    }

    (lib.optionalAttrs isLinux {
      programs.nano.nanorc = nanoConfig;
    })

    (lib.mkIf isDarwin {
      environment.etc."nanorc".text = nanoConfig;
    })
  ];
}
