# This fork's own part of the flake (selfprivacy-over-alternative-nets). Kept in one file, so that a merge with upstream
# rarely touches upstream's files. It replaces two of upstream's shells (flake-parts/shells.nix) with the ones dev-dashboard
# runs: `nix develop .#linux` (the L3 tests run the app on this computer) and `nix develop .#android` (`./dash apk`).
# Both take everything from ONE nixpkgs, `nixpkgs-unstable`, where Flutter 3.44 comes from: upstream's shells mix it with
# nixos-26.05's libraries, and its Linux shell builds the app but cannot run it on a computer that is not NixOS (no EGL).
{ inputs, lib, ... }:
{
  perSystem =
    { system, ... }:
    let
      pkgsU = import inputs.nixpkgs-unstable {
        inherit system;
        config.allowUnfree = true;
        config.android_sdk.accept_license = true;
      };

      spFlutter = pkgsU.flutter344; # 3.44.4 / Dart 3.12, the pubspec.lock is resolved with it
    in
    {
      # Linux desktop build + dash's L3 integration tests: ONE nixpkgs for the Flutter engine, GTK, the C/C++ toolchain
      # and every tool on PATH. A mix fails to link (pango_font_description_get_color undefined), and a build that fell
      # back to the host compiler crashed on the host's newer glibc.
      devShells.linux = lib.mkForce (
        let
          linuxDeps = with pkgsU; [
            gtk3
            glib
            pango
            pcre
            pcre2
            util-linux
            libselinux
            libsepol
            libthai
            libdatrie
            libxdmcp
            libxtst
            libxkbcommon
            dbus
            at-spi2-core
            libsecret
            jsoncpp
            libx11
            libepoxy
            libgcrypt
            libgpg-error
            libGL
            mesa # EGL for the engine (libepoxy): the host's libEGL can't load under Nix's glibc
          ];
        in
        pkgsU.mkShell {
          buildInputs = linuxDeps;
          nativeBuildInputs = with pkgsU; [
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
            clang
            xdg-user-dirs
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
        }
      );

      # Android build: `nix develop .#android`, then `flutter build apk --flavor <flavor>`. ONE nixpkgs for Flutter, the JDK
      # and the SDK. Gradle 9.1 (the wrapper; JDK 25 needs Gradle >= 9.1) runs on JDK 21; Flutter 3.44 compiles against SDK
      # 36 and wants NDK 28.2.13676358; AGP 8.11 uses build-tools 35. The SDK in the nix store is read-only, so Gradle cannot
      # fetch a missing piece: add it here.
      devShells.android = lib.mkForce (
        let
          androidSdk =
            (pkgsU.androidenv.composeAndroidPackages {
              platformVersions = [
                "36"
                "35"
                "34"
                "31"
              ]; # each plugin compiles against its own: 36 the app, 35 flutter_timezone, 34 most plugins, 31 dynamic_color
              buildToolsVersions = [
                "36.0.0"
                "35.0.0"
              ];
              includeNDK = true;
              ndkVersions = [ "28.2.13676358" ];
              cmakeVersions = [ "3.22.1" ]; # the Flutter Gradle plugin's native step (configureCMake) asks for it
            }).androidsdk;
          sdkRoot = "${androidSdk}/libexec/android-sdk";
        in
        pkgsU.mkShell {
          nativeBuildInputs = [
            spFlutter
            spFlutter.dart
            pkgsU.jdk21
            androidSdk
            pkgsU.git
            pkgsU.unzip
            pkgsU.which
          ];
          JAVA_HOME = pkgsU.jdk21.home;
          ANDROID_HOME = sdkRoot;
          ANDROID_SDK_ROOT = sdkRoot;
        }
      );
    };
}
