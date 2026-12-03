{
  tglock,
}:
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.services.tglock;
  isLoopbackBind = cfg.bind == "::1" || lib.hasPrefix "127." cfg.bind;

  # Dedicated system account for the service.
  serviceUser = "tglock";
  serviceGroup = "tglock";

  # Build with the consumer's nixpkgs. This keeps the module usable with
  # different NixOS revisions and avoids a second nixpkgs instance.
  defaultPackage = pkgs.callPackage ./package.nix { inherit tglock; };
in
{
  options.services.tglock = {
    enable = lib.mkEnableOption "TGLock Telegram WebSocket tunnel";

    package = lib.mkOption {
      type = lib.types.package;
      default = defaultPackage;
      description = "Package that provides bin/tglock-cli.";
    };

    port = lib.mkOption {
      type = lib.types.port;
      default = 1080;
      description = "TCP port used by the TGLock proxy.";
    };

    bind = lib.mkOption {
      type = lib.types.str;
      default = "127.0.0.1";
      example = "0.0.0.0";
      description = "IP address the TGLock proxy listens on. The value \"0.0.0.0\" allows anyone on the LAN to connect.";
    };

    workers = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ ];
      example = [ "tglock.example.workers.dev" ];
      description = "Cloudflare Worker hostnames used as fallback routes.";
    };

    secretFile = lib.mkOption {
      type = lib.types.str;
      default = "/var/lib/tglock/secret";
      description = "Path to the persistent TGLock proxy secret. The file must exist.";
    };

    openFirewall = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Open the proxy port when bind is not a loopback address.";
    };
  };

  config = lib.mkIf cfg.enable {
    users.groups.${serviceGroup} = { };

    users.users.${serviceUser} = {
      isSystemUser = true;
      group = serviceGroup;
      home = "/var/lib/tglock";
    };

    environment.systemPackages = [ cfg.package ];

    networking.firewall.allowedTCPPorts = lib.optionals (cfg.openFirewall && !isLoopbackBind) [
      cfg.port
    ];

    # The generated file contains only public settings. The secret itself stays
    # in secretFile because the Nix store is readable by every local user.
    environment.etc."tglock.toml".text =
      lib.concatStringsSep "\n" (
        [
          "port = ${toString cfg.port}"
          "bind = \"${cfg.bind}\""
          "secret_file = \"${cfg.secretFile}\""
        ]
        ++ lib.optional (cfg.workers != [ ]) (
          "worker = [ ${lib.concatMapStringsSep " " (worker: "\"${worker}\"") cfg.workers} ]"
        )
      )
      + "\n";

    systemd.services.tglock = {
      description = "TGLock Telegram WebSocket tunnel";

      after = [ "network-online.target" ];
      wants = [ "network-online.target" ];
      wantedBy = [ "multi-user.target" ];

      serviceConfig = {
        Type = "exec";
        ExecStart = "${cfg.package}/bin/tglock-cli --config /etc/tglock.toml";

        Restart = "on-failure";
        RestartSec = 5;

        User = serviceUser;
        Group = serviceGroup;

        StateDirectory = "tglock";
        StateDirectoryMode = "0700";

        NoNewPrivileges = true;
        PrivateTmp = true;
        ProtectSystem = "strict";
        ProtectHome = true;
        RestrictAddressFamilies = [
          "AF_INET"
          "AF_INET6"
          "AF_UNIX"
        ];
      };
    };
  };
}
