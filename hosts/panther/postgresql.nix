{
  config,
  lib,
  pkgs,
  ...
}:

{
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
