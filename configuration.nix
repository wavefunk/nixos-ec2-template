{ config, pkgs, ... }: {

  system.stateVersion = "25.05";

  networking.hostName = "ec2-host";

  environment.systemPackages = with pkgs; [
    git
    htop
    emacs
    zip
    unzip
  ];

  sops.defaultSopsFile = ./secrets.yaml;
  sops.sshKeyPaths = [ "/etc/ssh/ssh_host_ed25519_key" ];

  sops.secrets."db-secret" = {
    key = "db_secret";
    path = "/var/lib/app/db_secret";

    owner = "root";
    group = "root";
    mode = "0400";
  };

  virtualisation = {
    containers.enable = true;
    podman = {
      enable = true;
      dockerCompat = true;
      defaultNetwork.settings.dns_enabled = true;
    };
  };


  virtualisation.oci-containers.backend = "podman";
  virtualisation.oci-containers.containers = {
    mariadb = {
      image = "mariadb:10.11";
      autoStart = true;
      ports = ["3306:3306"];
      environmentFiles = [
        "/var/lib/app/db_secret"
      ];
      environment = {
        MARIADB_DATABASE = "db";
      };
      volumes = [
        "/var/lib/app/database:/var/lib/mysql"
      ];
    };
  };

  services.caddy = {
    enable = true;
    virtualHosts."somewebsite.com".extraConfig = ''
    reverse_proxy 127.0.0.1:3306
'';
  };

  networking.firewall.allowedTCPPorts = [ 80 443 ];
}
