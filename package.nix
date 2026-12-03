{
  lib,
  rustPlatform,
  tglock,
}:
rustPlatform.buildRustPackage {
  pname = "tglock-cli";

  # Read the version from the upstream Cargo.toml so a flake update changes it
  # without editing this file.
  version = (builtins.fromTOML (builtins.readFile "${tglock}/Cargo.toml")).package.version;

  src = tglock;

  # Use the upstream lock file instead of a separate cargoHash. This keeps
  # dependency versions identical to the source tree selected by the flake.
  cargoLock.lockFile = "${tglock}/Cargo.lock";

  # Build only the headless CLI. Disabling default features removes Tauri,
  # the system WebView, the frontend bundle, and their build dependencies.
  buildNoDefaultFeatures = true;
  buildFeatures = [ "cli" ];

  cargoBuildFlags = [
    "--bin"
    "tglock-cli"
  ];

  # The upstream test suite exercises runtime behavior that is outside the
  # scope of this package. A successful release build is the package check.
  doCheck = false;

  meta = {
    description = "TGLock headless Telegram WebSocket tunnel";
    homepage = "https://github.com/by-sonic/tglock";
    license = lib.licenses.mit;
    mainProgram = "tglock-cli";
    platforms = [ "x86_64-linux" ];
  };
}
