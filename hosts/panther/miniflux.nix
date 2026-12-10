{ config, ... }:

{
  sops.secrets = {
    miniflux-admin-password = { };
    miniflux-media-proxy-private-key = { };
  };

  sops.templates."miniflux.env" = {
    restartUnits = [ "miniflux.service" ];
    content = ''
      ADMIN_USERNAME=roman
      ADMIN_PASSWORD=${config.sops.placeholder.miniflux-admin-password}
      MEDIA_PROXY_PRIVATE_KEY=${config.sops.placeholder.miniflux-media-proxy-private-key}
    '';
  };

  services.miniflux = {
    enable = true;
    adminCredentialsFile = config.sops.templates."miniflux.env".path;
    config = {
      BASE_URL = "https://rss.unholy.systems";
      LISTEN_ADDR = "127.0.0.1:30003";
      MEDIA_PROXY_MODE = "all";
      METRICS_ALLOWED_NETWORKS = "127.0.0.1/32";
      METRICS_COLLECTOR = 1;
      TRUSTED_REVERSE_PROXY_NETWORKS = "127.0.0.1/32";
    };
  };
}
