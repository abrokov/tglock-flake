{
  lib,
  rustPlatform,
  cargo-tauri,
  tglock,
  fetchNpmDeps,
  nodejs,
  npmHooks,
  pkg-config,
  wrapGAppsHook3,
  dbus,
  gsettings-desktop-schemas,
  gtk3,
  libayatana-appindicator,
  openssl,
  webkitgtk_4_1,
}:
let
  version = (builtins.fromTOML (builtins.readFile "${tglock}/Cargo.toml")).package.version;
in
rustPlatform.buildRustPackage {
  pname = "tglock-gui";

  inherit version;

  src = tglock;

  cargoLock.lockFile = "${tglock}/Cargo.lock";

  # libappindicator-sys loads the library with dlopen, so autoPatchelfHook cannot
  # discover it. Patch the crate to use the absolute Nix store path instead.
  postPatch = ''
    substituteInPlace $cargoDepsCopy/libappindicator-sys-*/src/lib.rs \
      --replace-fail "libayatana-appindicator3.so.1" \
        "${libayatana-appindicator}/lib/libayatana-appindicator3.so.1"
  '';

  # Tauri embeds the frontend bundle at compile time. npmConfigHook installs
  # the npm dependencies, then cargo-tauri.hook runs Tauri's beforeBuildCommand
  # to build the UI before the Rust build.
  npmDeps = fetchNpmDeps {
    src = tglock;
    hash = "sha256-iKBqcI3svh/6WyaiRbBP2mXbEA0GRj62QQqcwzPD/Ek=";
  };

  # cargo-tauri.hook runs `cargo tauri build`, which executes
  # `beforeBuildCommand` from tauri.conf.json and enables Tauri's production
  # `custom-protocol` feature automatically.
  nativeBuildInputs = [
    cargo-tauri.hook
    npmHooks.npmConfigHook
    nodejs
    pkg-config
    rustPlatform.bindgenHook
    wrapGAppsHook3
  ];

  buildInputs = [
    dbus
    gsettings-desktop-schemas
    gtk3
    libayatana-appindicator
    openssl
    webkitgtk_4_1
  ];

  # Keep npm's cache writable inside the sandbox.
  makeCacheWritable = true;

  doCheck = false;

  meta = {
    description = "TGLock desktop application with a Tauri GUI";
    homepage = "https://github.com/by-sonic/tglock";
    license = lib.licenses.mit;
    mainProgram = "tglock";
    platforms = [ "x86_64-linux" ];
  };
}
