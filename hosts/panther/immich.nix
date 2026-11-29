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
  services.postgresql.dataDir = "/ark/postgres";

  systemd.services.postgresql = {
    unitConfig = {
      RequiresMountsFor = config.services.postgresql.dataDir;
      AssertPathIsMountPoint = config.services.postgresql.dataDir;
    };
    serviceConfig.ExecStartPre = lib.mkBefore [
      "+${pkgs.coreutils}/bin/chown postgres:postgres ${config.services.postgresql.dataDir}"
      "+${pkgs.coreutils}/bin/chmod 0700 ${config.services.postgresql.dataDir}"
    ];
  };
}
