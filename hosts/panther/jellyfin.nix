{
  config,
  lib,
  pkgs,
  ...
}:

let
  inherit (config.services.jellyfin)
    configDir
    dataDir
    group
    user
    ;
in

{
  services.jellyfin = {
    enable = true;
    dataDir = "/ark/jellyfin";
    forceEncodingConfig = true;
    hardwareAcceleration = {
      enable = true;
      type = "qsv";
      device = "/dev/dri/renderD128";
    };
    transcoding = {
      enableHardwareEncoding = true;
      hardwareDecodingCodecs = {
        h264 = true;
        hevc = true;
        hevc10bit = true;
        vp9 = true;
      };
    };
  };

  users.users.jellyfin.extraGroups = [ "render" ];

  systemd.services.jellyfin = {
    unitConfig = {
      RequiresMountsFor = dataDir;
      AssertPathIsMountPoint = dataDir;
    };
    # The ark dataset uses nofail and can mount after the normal tmpfiles run.
    serviceConfig.ExecStartPre = lib.mkBefore [
      "+${config.systemd.package}/bin/systemd-tmpfiles --create --prefix=${dataDir}"
    ];
  };
}
