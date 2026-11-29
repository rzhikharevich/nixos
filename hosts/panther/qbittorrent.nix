{
  config,
  lib,
  pkgs,
  ...
}:

let
  downloadDir = "/ark/downloads";
  mediaDir = "${downloadDir}/media";
  downloadDirs = [
    downloadDir
    mediaDir
  ];
  inherit (config.services.qbittorrent) group torrentingPort user;
  webuiPort = toString config.services.qbittorrent.webuiPort;
in

{
  services.qbittorrent = {
    enable = true;
    configFile = config.sops.templates."qBittorrent.conf".path;
    torrentingPort = 15057;
    webuiPort = 30002;
  };

  sops.secrets.qbittorrent-webui-password-pbkdf2 = { };

  sops.templates."qBittorrent.conf" = {
    owner = user;
    inherit group;
    restartUnits = [ "qbittorrent.service" ];
    content = ''
      [BitTorrent]
      Session\DefaultSavePath=${downloadDir}
      Session\Encryption=1

      [LegalNotice]
      Accepted=true

      [Preferences]
      WebUI\Address=127.0.0.1
      WebUI\HostHeaderValidation=false
      WebUI\Password_PBKDF2=${config.sops.placeholder.qbittorrent-webui-password-pbkdf2}
    '';
  };

  systemd.services.qbittorrent = {
    unitConfig = {
      RequiresMountsFor = downloadDirs;
      AssertPathIsMountPoint = downloadDirs;
    };
    serviceConfig.ExecStartPre = lib.mkBefore [
      "+${pkgs.coreutils}/bin/chown ${user}:${group} ${downloadDir} ${mediaDir}"
      "+${pkgs.coreutils}/bin/chmod 0750 ${downloadDir} ${mediaDir}"
    ];
  };

  networking.firewall = {
    allowedTCPPorts = [ torrentingPort ];
    allowedUDPPorts = [ torrentingPort ];
  };

  networking.nftables.tables.qbittorrent-local = {
    family = "inet";
    content = ''
      chain output {
        type filter hook output priority filter; policy accept;
        ip daddr 127.0.0.1 tcp dport ${webuiPort} meta skuid != ${toString config.users.users.nginx.uid} drop;
        ip6 daddr ::1 tcp dport ${webuiPort} meta skuid != ${toString config.users.users.nginx.uid} drop;
      }
    '';
  };
}
