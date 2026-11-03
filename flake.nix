{
  nixConfig.bash-prompt = "\[selfprivacy\]$ ";

  # inputs.nixpkgs.url = "github:NixOS/nixpkgs/c1ce56e9c606b4cd31f0950768911b1171b8db51";
  inputs.flake-utils.url = "github:numtide/flake-utils";
  # A recent nixpkgs ONLY for the Flutter toolchain — the pinned nixpkgs above tops out at flutter335,
  # too old for this app (Flutter 3.44 / material_color_utilities ^0.13.0). Everything else stays pinned.
  inputs.nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs, nixpkgs-unstable, flake-utils, ... }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        lib = nixpkgs.lib;

        fromYAML = path: lib.importJSON (pkgs.runCommand "yml2json" { nativeBuildInputs = [pkgs.yq]; src = path; } ''cat $src | yq . > $out'');

        pubSpec = fromYAML ./pubspec.yaml;

        pkgs = import nixpkgs {
          inherit system;
          config.allowUnfree = true;
          config.android_sdk.accept_license = true;
        };

        # Flutter toolchain from the recent nixpkgs (android SDK + gtk/build deps below stay on `pkgs`).
        pkgsU = import nixpkgs-unstable {
          inherit system;
          config.allowUnfree = true;
        };

        spFlutter = pkgsU.flutter344;   # 3.44.4 / Dart 3.12 — matches the committed pubspec.lock (0.13.0)

        androidComposition = pkgs.androidenv.composeAndroidPackages {
          platformToolsVersion = "34.0.5";
          buildToolsVersions = [ "34.0.0" ];
          platformVersions = [ "34" "33" "32" "31" "30" ];
        };

        buildDeps = with pkgs; [
          gtk3
          glib
          pcre
          util-linux
          libselinux
          libsepol
          libthai
          libdatrie
          xorg.libXdmcp
          xorg.libXtst
          libxkbcommon
          dbus
          at-spi2-core
          libsecret
          jsoncpp
          xorg.libX11
          libepoxy
          libgcrypt
          libgpg-error
        ];

        nativeBuildDeps = with pkgs; [
          spFlutter
          spFlutter.dart
          bash
          curl
          git
          unzip
          which
          xz
          cmake
          ninja
          pkg-config
          wrapGAppsHook
          autoPatchelfHook
          androidComposition.androidsdk
          openjdk11_headless
          clang
          xdg-user-dirs
        ];

        releaseDerivation = spFlutter.buildFlutterApplication rec {
            pname = pubSpec.name;
            version = pubSpec.version;

            autoPubspecLock = ./pubspec.lock;

            src = ./.;

            gitHashes = {
              "sp_lints" = "sha256-henUl8JcN6YRSnymnVAiNjm8bmRJGPPjVhLP0EJcZk0=";
            };

            desktopItem = pkgs.makeDesktopItem {
              name = "${pname}";
              exec = "@out@/bin/${pname}";
              desktopName = "SelfPrivacy";
            };

            postInstall = ''
              patchShebangs $out/bin/$pname
              chmod +x $out/bin/$pname
              wrapProgram $out/bin/$pname --set PATH ${pkgs.lib.makeBinPath [ pkgs.xdg-user-dirs ]}

              mkdir -p $out/share/applications
              cp $desktopItem/share/applications/*.desktop $out/share/applications
              substituteInPlace $out/share/applications/*.desktop --subst-var out
            '';
        };
      in
      {
        packages = {
          release = releaseDerivation;
        };
        defaultPackage = releaseDerivation;

        # Linux desktop build + dash's L3 integration tests: ONE nixpkgs (pkgsU, where spFlutter comes from) for the
        # Flutter engine, GTK, the C/C++ toolchain and every tool on PATH. The default devShell below mixes pkgs and
        # pkgsU: its GTK fails to link against the pkgsU engine (pango_font_description_get_color undefined), and a
        # build that fell back to the host compiler crashed on the host's newer glibc. `nix develop .#linux`.
        devShells.linux = let
          linuxDeps = with pkgsU; [
            gtk3 glib pango pcre pcre2 util-linux libselinux libsepol libthai libdatrie libxdmcp libxtst
            libxkbcommon dbus at-spi2-core libsecret jsoncpp libx11 libepoxy libgcrypt libgpg-error
            libGL mesa   # EGL for the engine (libepoxy) — the host's libEGL can't load under Nix's glibc
          ];
        in pkgsU.mkShell {
          buildInputs = linuxDeps;
          nativeBuildInputs = with pkgsU; [
            spFlutter spFlutter.dart bash curl git unzip which xz cmake ninja pkg-config clang xdg-user-dirs
          ];
          NIX_LDFLAGS = "-rpath ${pkgsU.lib.makeLibraryPath linuxDeps}";
          NIX_CFLAGS_COMPILE = "-I${pkgsU.libx11.dev}/include";
          LD_LIBRARY_PATH = pkgsU.lib.makeLibraryPath linuxDeps;
          # libglvnd finds Mesa's EGL vendor + DRI drivers here (non-NixOS hosts have no /run/opengl-driver)
          __EGL_VENDOR_LIBRARY_DIRS = "${pkgsU.mesa}/share/glvnd/egl_vendor.d";
          LIBGL_DRIVERS_PATH = "${pkgsU.mesa}/lib/dri";
          shellHook = ''
            export TMP=$(mktemp -d)
            export HOME="$TMP"
            export PUB_CACHE=''${PUB_CACHE:-"$HOME/.pub-cache"}
          '';
        };

        devShell = pkgs.mkShell {
          buildInputs = buildDeps;
          nativeBuildInputs = nativeBuildDeps;

          JAVA_HOME = "${pkgs.openjdk11_headless.home}";
          ANDROID_HOME = "${androidComposition.androidsdk}/libexec/android-sdk";
          ANDROID_SDK_ROOT = "${androidComposition.androidsdk}/libexec/android-sdk";

          NIX_LDFLAGS = "-rpath ${pkgs.lib.makeLibraryPath buildDeps}";
          NIX_CFLAGS_COMPILE = "-I${pkgs.xorg.libX11}/include";
          LD_LIBRARY_PATH = pkgs.lib.makeLibraryPath buildDeps;

          shellHook = ''
            export TMP=$(mktemp -d)
            export HOME="$TMP"
            export PUB_CACHE=''${PUB_CACHE:-"$HOME/.pub-cache"}
            export ANDROID_EMULATOR_USE_SYSTEM_LIBS=1
          '';
        };
      });
}
