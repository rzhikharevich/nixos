{
  config,
  lib,
  pkgs,
  ...
}:

{
  services.immich = {
    enable = true;
    port = 30001;
    mediaLocation = "/ark/immich";
    accelerationDevices = [ "/dev/dri/renderD128" ];
  };

  users.users.immich.extraGroups = [ "render" ];

  systemd.services.immich-server = {
    unitConfig = {
      RequiresMountsFor = config.services.immich.mediaLocation;
      AssertPathIsMountPoint = config.services.immich.mediaLocation;
    };
    serviceConfig.ExecStartPre = lib.mkBefore [
      "+${pkgs.coreutils}/bin/chown ${config.services.immich.user}:${config.services.immich.group} ${config.services.immich.mediaLocation}"
      "+${pkgs.coreutils}/bin/chmod 0700 ${config.services.immich.mediaLocation}"
    ];
  };

  services.redis.servers.immich.logLevel = "warning";
}
