{ config, ... }:

let
  downloadDir = "/ark/downloads";
  inherit (config.services.qbittorrent) group torrentingPort user;
  webuiPort = toString config.services.qbittorrent.webuiPort;
in

{
  services.qbittorrent = {
    enable = true;
    configFile = config.sops.templates."qBittorrent.conf".path;
    torrentingPort = 15057;
    webuiPort = 30001;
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
    requires = [
      "ark-permissions.service"
    ];
    after = [
      "ark-permissions.service"
    ];
    unitConfig = {
      RequiresMountsFor = downloadDir;
      AssertPathIsMountPoint = downloadDir;
    };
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
