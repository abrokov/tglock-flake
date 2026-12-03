# TGLock flake

Nix packages and NixOS module for [TGLock](https://github.com/by-sonic/tglock).

The flake provides both the headless CLI and the Tauri GUI. The NixOS module runs the CLI only.

## Options

| Option         | Default                  | Description                                                               |
| -------------- | ------------------------ | ------------------------------------------------------------------------- |
| `enable`       | `false`                  | Enable the TGLock service and generated config.                           |
| `package`      | built package            | Package that provides `bin/tglock-cli`                                    |
| `port`         | `1080`                   | TCP port used by the proxy.                                               |
| `bind`         | `"127.0.0.1"`            | IP address to listen on. `"0.0.0.0"` allows anyone on the LAN to connect. |
| `workers`      | `[]`                     | Cloudflare Worker hostnames used as fallback routes.                      |
| `secretFile`   | `/var/lib/tglock/secret` | Persistent secret file. The file must exist.                              |
| `openFirewall` | `false`                  | Open `port` in the firewall when `bind` is not loopback.                  |

## Packages

| Output | Description |
|---|---|
| `tglock-cli` | Headless CLI. Also exposed as `default`. |
| `tglock-gui` | Tauri desktop application. |

### Install with overlay

```nix
nixpkgs.overlays = [ inputs.tglock-flake.overlays.default ];

environment.systemPackages = with pkgs; [
  tglock-cli
  tglock-gui
];
```

### Install without overlay

```nix
environment.systemPackages = [
  inputs.tglock-flake.packages.${pkgs.stdenv.hostPlatform.system}.tglock-cli
  inputs.tglock-flake.packages.${pkgs.stdenv.hostPlatform.system}.tglock-gui
];
```

The GUI must be started from a graphical session. Complete NixOS examples are available in `examples` directory.

## NixOS

Add the flake input:

```nix
inputs.tglock-flake = {
  url = "github:abrokov/tglock-flake";
  inputs.nixpkgs.follows = "nixpkgs";
};
```

Import the module and enable the service:

```nix
nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
  modules = [
    inputs.tglock-flake.nixosModules.default
    {
      services.tglock.enable = true;
    }
  ];
};
```

The service starts at boot and listens on `127.0.0.1:1080` by default. The secret file must exist before the service starts. The Telegram proxy link is printed to the journal; view it with:

```shell
$ journalctl -u tglock -b
```

## Examples

### Local machine only

```nix
services.tglock = {
  enable = true;
};
```

The proxy listens on `127.0.0.1:1080`, so no firewall port is opened.

### LAN access

```nix
services.tglock = {
  enable = true;
  bind = "0.0.0.0"; # IP address; Value "0.0.0.0" allows anyone on the LAN to connect
  openFirewall = true;
};
```

### Reuse an existing secret

To reuse an existing secret, copy it into the default location and give
ownership to the service user:

```shell
# install -o tglock -g tglock -m 600 \
  /path/to/existing/secret \
  /var/lib/tglock/secret
```

Then restart the service so it reads the new secret:

```shell
# systemctl restart tglock
```

See the [examples](./examples) directory for complete flake examples.
