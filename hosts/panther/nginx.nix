{ config, lib, ... }:

let
  tailscaleAddress = "100.83.29.93";
  wgMinasAddress = "10.99.0.2";
  grafana = config.services.grafana.settings.server;
  miniflux = config.services.miniflux.config;
  minifluxHost = lib.removePrefix "https://" miniflux.BASE_URL;
  jellyfinHost = "jf.unholy.systems";
  jellyfinRelayHost = "pjf.unholy.systems";
  qbittorrentHost = "t.unholy.systems";

  mkJellyfinVhost = listenAddress: {
    listenAddresses = [ listenAddress ];
    enableACME = true;
    forceSSL = true;
    # Jellyfin can include API keys in request URLs.
    extraConfig = "access_log off;";
    locations."/" = {
      proxyPass = "http://127.0.0.1:8096";
      proxyWebsockets = true;
      extraConfig = "proxy_buffering off;";
    };
  };
in

{
  sops.secrets = {
    gandi-token = { };
    porkbun-env = { };
    foundryvtt-basicauth = {
      owner = "nginx";
      reloadUnits = [ "nginx.service" ];
    };
    qbittorrent-basicauth = {
      owner = "nginx";
      reloadUnits = [ "nginx.service" ];
    };
  };

  sops.templates."gandi.env" = {
    owner = "acme";
    content = ''
      GANDIV5_PERSONAL_ACCESS_TOKEN=${config.sops.placeholder.gandi-token}
    '';
  };

  security.acme = {
    acceptTerms = true;
    defaults = {
      email = "rzhikharevich@gmail.com";
      keyType = "ec384";
    };
    certs = {
      "fvtt.rzhikharevi.ch" = {
        domain = "fvtt.rzhikharevi.ch";
        dnsProvider = "gandiv5";
        environmentFile = config.sops.templates."gandi.env".path;
        webroot = null;
      };
      ${qbittorrentHost} = {
        domain = qbittorrentHost;
        dnsProvider = "porkbun";
        environmentFile = config.sops.secrets.porkbun-env.path;
        webroot = null;
      };
      "im.unholy.systems" = {
        domain = "im.unholy.systems";
        dnsProvider = "porkbun";
        environmentFile = config.sops.secrets.porkbun-env.path;
        webroot = null;
      };
      ${jellyfinHost} = {
        domain = jellyfinHost;
        dnsProvider = "porkbun";
        environmentFile = config.sops.secrets.porkbun-env.path;
        webroot = null;
      };
      ${jellyfinRelayHost} = {
        domain = jellyfinRelayHost;
        dnsProvider = "porkbun";
        environmentFile = config.sops.secrets.porkbun-env.path;
        webroot = null;
      };
      ${grafana.domain} = {
        domain = grafana.domain;
        dnsProvider = "porkbun";
        environmentFile = config.sops.secrets.porkbun-env.path;
        webroot = null;
      };
      ${minifluxHost} = {
        domain = minifluxHost;
        dnsProvider = "porkbun";
        environmentFile = config.sops.secrets.porkbun-env.path;
        webroot = null;
      };
    };
  };

  services.nginx = {
    enable = true;
    clientMaxBodySize = "16g";
    recommendedOptimisation = true;
    recommendedProxySettings = true;
    recommendedTlsSettings = true;
    virtualHosts = {
      "fvtt.rzhikharevi.ch" = {
        enableACME = true;
        forceSSL = true;
        locations."/" = {
          proxyPass = "http://unix:${config.rzhikharevich.microvmSandboxes.fvtt.socketPath}";
          proxyWebsockets = true;
        };
        basicAuthFile = config.sops.secrets.foundryvtt-basicauth.path;
      };
      ${qbittorrentHost} = {
        listenAddresses = [ tailscaleAddress ];
        enableACME = true;
        forceSSL = true;
        locations."/" = {
          proxyPass = "http://127.0.0.1:${toString config.services.qbittorrent.webuiPort}";
          extraConfig = ''
            proxy_set_header Authorization "";
          '';
        };
        basicAuthFile = config.sops.secrets.qbittorrent-basicauth.path;
      };
      "im.unholy.systems" = {
        listenAddresses = [ tailscaleAddress ];
        enableACME = true;
        forceSSL = true;
        locations."/" = {
          proxyPass = "http://localhost:${toString config.services.immich.port}";
          proxyWebsockets = true;
        };
      };
      ${jellyfinHost} = mkJellyfinVhost tailscaleAddress;
      ${jellyfinRelayHost} = mkJellyfinVhost wgMinasAddress;
      ${grafana.domain} = {
        listenAddresses = [ tailscaleAddress ];
        enableACME = true;
        forceSSL = true;
        locations."/" = {
          proxyPass = "http://${grafana.http_addr}:${toString grafana.http_port}";
          proxyWebsockets = true;
        };
      };
      ${minifluxHost} = {
        listenAddresses = [ tailscaleAddress ];
        enableACME = true;
        forceSSL = true;
        locations = {
          "/" = {
            proxyPass = "http://${miniflux.LISTEN_ADDR}";
          };
          "= /metrics".return = "404";
        };
      };
    };
  };

  networking.firewall.allowedTCPPorts = [
    80
    443
  ];
}
