{ ... }:

{
  networking.hostName = "tenserise";

  nixpkgs.hostPlatform = "aarch64-darwin";

  # services.virby = {
  #   cores = 12;
  #   memory = 32768;
  # };

  homebrew = {
    taps = [
      {
        name = "unikraft/tap";
        trusted = true;
      }
    ];
    brews = [
      "unikraft"
    ];
    casks = [
      "orbstack"
      "postgres-app"
    ];
  };

  users.users.roman.openssh.authorizedKeys.keys = [
    "ecdsa-sha2-nistp384 AAAAE2VjZHNhLXNoYTItbmlzdHAzODQAAAAIbmlzdHAzODQAAABhBM70N9tkPP9ky1GEebTYK0SlIJ9AX6H+7Ha3YDrdXUHivWeNNn8mJBDAnASWfKdLi89hJ8SbiBzZc3oSDe7UXPVrK6gPwB86mbHtQR7vuU0HqPKywbcqenw3p4pn8IqCmA== ShellFish@iPhone-13122026"
  ];

  system.stateVersion = 6;
}
