{
  description = "ESP32 firmware build environment (ESP-IDF v4.4, esp-rs Rust 1.84.0.0)";

  # All sources are pinned by flake.lock. The locked ESP-IDF in turn pins GCC,
  # CMake and Ninja by version and hash through its own tools/tools.json.
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-25.11";

    # Same as `espup install --toolchain-version 1.84.0.0`
    esp-rust = {
      url = "https://github.com/esp-rs/rust-build/releases/download/v1.84.0.0/rust-1.84.0.0-x86_64-unknown-linux-gnu.tar.xz";
      flake = false;
    };
    esp-rust-src = {
      url = "https://github.com/esp-rs/rust-build/releases/download/v1.84.0.0/rust-src-1.84.0.0.tar.xz";
      flake = false;
    };

    # libclang with Xtensa support, used by bindgen (default of espup 0.16)
    esp-clang = {
      url = "https://github.com/espressif/llvm-project/releases/download/esp-20.1.1_20250829/libs-clang-esp-20.1.1_20250829-x86_64-linux-gnu.tar.xz";
      flake = false;
    };

    # Provides the ESP-IDF patch; keep in sync with esp-idf-sys in Cargo.lock
    esp-idf-sys = {
      url = "tarball+https://static.crates.io/crates/esp-idf-sys/esp-idf-sys-0.33.7.crate";
      flake = false;
    };

    # Same branch as ESP_IDF_VERSION in .cargo/config.toml
    esp-idf = {
      url = "github:espressif/esp-idf/release/v4.4";
      flake = false;
    };

    # ESP-IDF submodules at the commits recorded by the esp-idf revision above.
    # (`submodules=1` does not work: a nested nghttp2 submodule is gone upstream.)
    idf-esptool = { url = "github:espressif/esptool/7b17ea072fbac0f92fc417ddbe34e28afbd8ced0"; flake = false; };
    idf-bt-lib-esp32 = { url = "github:espressif/esp32-bt-lib/a4d7731a95db8a6cfb98e5068b6757c32ecfaa2a"; flake = false; };
    idf-micro-ecc = { url = "github:kmackay/micro-ecc/24c60e243580c7868f4334a1ba3123481fe1aa48"; flake = false; };
    idf-libcoap = { url = "github:obgm/libcoap/3aa11612c143c9734d72022720f33e12506f7a2c"; flake = false; };
    idf-nghttp2 = { url = "github:nghttp2/nghttp2/e2bc59bec9004bca47df961cbbad20664d7e53b2"; flake = false; };
    idf-libsodium = { url = "github:jedisct1/libsodium/4f5e89fa84ce1d178a6765b8b46f2b6f91216677"; flake = false; };
    idf-spiffs = { url = "github:pellepl/spiffs/0dbb3f71c5f6fae3747a9d935372773762baf852"; flake = false; };
    idf-cjson = { url = "github:DaveGamble/cJSON/87d8f0961a01bf09bef98ff89bae9fdec42181ee"; flake = false; };
    idf-mbedtls = { url = "github:espressif/mbedtls/4cfd2256ee068ba931a6e332ad7b55639812d225"; flake = false; };
    idf-asio = { url = "github:espressif/asio/f31694c9f1746ba189a4bcae2e34db15135ddb22"; flake = false; };
    idf-expat = { url = "github:libexpat/libexpat/454c6105bc2d0ea2521b8f8f7a5161c2abd8c386"; flake = false; };
    idf-lwip = { url = "github:espressif/esp-lwip/a45be9e438f6cf9c54ec150581819c3b95d5af6b"; flake = false; };
    idf-esp-mqtt = { url = "github:espressif/esp-mqtt/bb9c8af9d552b608dd3aabf9617bde757a538ebe"; flake = false; };
    idf-protobuf-c = { url = "github:protobuf-c/protobuf-c/abc67a11c6db271bedbb9f58be85d6f4e2ea8389"; flake = false; };
    idf-unity = { url = "github:ThrowTheSwitch/Unity/7d2bf62b7e6afaf38153041a9d53c21aeeca9a25"; flake = false; };
    idf-nimble = { url = "github:espressif/esp-nimble/b00a5d642658aebc96a7565d8a9c4a09f8125752"; flake = false; };
    idf-tinycbor = { url = "github:intel/tinycbor/7c349dbb6b8d76db39383b226d3ebdf59b8ab37d"; flake = false; };
    idf-wifi-lib = { url = "github:espressif/esp32-wifi-lib/cfa077793e6d7ad04eef237770458ec2c5e1712c"; flake = false; };
    idf-tinyusb = { url = "github:espressif/tinyusb/c4badd394eda18199c0196ed0be1e2d635f0a5f6"; flake = false; };
    idf-cmock = { url = "github:ThrowTheSwitch/CMock/eeecc49ce8af123cf8ad40efdb9673e37b56230f"; flake = false; };
    idf-openthread = { url = "github:espressif/openthread/c36c0e77a2465355bcf13bd7dc718d8c9aa6ff64"; flake = false; };
    idf-bt-lib-esp32c3 = { url = "github:espressif/esp32c3-bt-lib/4b1338827fa19fbacc02dd9e46e76be2b0dd17a9"; flake = false; };
    idf-phy-lib = { url = "github:espressif/esp-phy-lib/d05e614d608a5828658d653ab8b11d77c6f9f2b1"; flake = false; };
    idf-openthread-lib = { url = "github:espressif/esp-thread-lib/9a8d34d8f698cad2c9468468b473e26a3dda51b9"; flake = false; };
    idf-ieee802154-lib = { url = "github:espressif/esp-ieee802154-lib/f7b5e8059a3bb6f321e79ac3bf2aa4d2a9b93326"; flake = false; };
  };

  outputs = { nixpkgs, ... }@inputs:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs {
        inherit system;
        # Required by ESP-IDF's esptool, only runs on the build host. Flagged for
        # a timing side channel that upstream does not intend to fix.
        config.allowInsecurePredicate = pkg: lib.hasSuffix "ecdsa" (lib.getName pkg);
      };
      inherit (nixpkgs) lib;

      submodules = {
        "components/esptool_py/esptool" = inputs.idf-esptool;
        "components/bt/controller/lib_esp32" = inputs.idf-bt-lib-esp32;
        "components/bootloader/subproject/components/micro-ecc/micro-ecc" = inputs.idf-micro-ecc;
        "components/coap/libcoap" = inputs.idf-libcoap;
        "components/nghttp/nghttp2" = inputs.idf-nghttp2;
        "components/libsodium/libsodium" = inputs.idf-libsodium;
        "components/spiffs/spiffs" = inputs.idf-spiffs;
        "components/json/cJSON" = inputs.idf-cjson;
        "components/mbedtls/mbedtls" = inputs.idf-mbedtls;
        "components/asio/asio" = inputs.idf-asio;
        "components/expat/expat" = inputs.idf-expat;
        "components/lwip/lwip" = inputs.idf-lwip;
        "components/mqtt/esp-mqtt" = inputs.idf-esp-mqtt;
        "components/protobuf-c/protobuf-c" = inputs.idf-protobuf-c;
        "components/unity/unity" = inputs.idf-unity;
        "components/bt/host/nimble/nimble" = inputs.idf-nimble;
        "components/cbor/tinycbor" = inputs.idf-tinycbor;
        "components/esp_wifi/lib" = inputs.idf-wifi-lib;
        "components/tinyusb/tinyusb" = inputs.idf-tinyusb;
        "components/cmock/CMock" = inputs.idf-cmock;
        "components/openthread/openthread" = inputs.idf-openthread;
        "components/bt/controller/lib_esp32c3_family" = inputs.idf-bt-lib-esp32c3;
        "components/esp_phy/lib" = inputs.idf-phy-lib;
        "components/openthread/lib" = inputs.idf-openthread-lib;
        "components/ieee802154/lib" = inputs.idf-ieee802154-lib;
      };

      # embuild requires ESP-IDF to be a git repository and esp-idf-sys wants to
      # patch it, so do both up front as the store is read-only.
      esp-idf = pkgs.runCommand "esp-idf-v4.4" { nativeBuildInputs = [ pkgs.git ]; } ''
        cp -r --no-preserve=ownership ${inputs.esp-idf} $out
        chmod -R u+w $out
        cd $out
        ${lib.concatStrings (lib.mapAttrsToList (path: src: ''
          mkdir -p ${path}
          cp -r --no-preserve=ownership ${src}/. ${path}/
          chmod -R u+w ${path}
        '') submodules)}
        patch -p1 < ${inputs.esp-idf-sys}/patches/esp_app_format_weak_v4.4.diff

        major=$(sed -n 's/^set(IDF_VERSION_MAJOR \(.*\))/\1/p' tools/cmake/version.cmake)
        minor=$(sed -n 's/^set(IDF_VERSION_MINOR \(.*\))/\1/p' tools/cmake/version.cmake)
        patch=$(sed -n 's/^set(IDF_VERSION_PATCH \(.*\))/\1/p' tools/cmake/version.cmake)
        echo "v$major.$minor.$patch-g${inputs.esp-idf.shortRev}" > version.txt

        export HOME=$TMPDIR
        export GIT_AUTHOR_NAME=nix GIT_AUTHOR_EMAIL=nix@localhost GIT_AUTHOR_DATE='@1 +0000'
        export GIT_COMMITTER_NAME=nix GIT_COMMITTER_EMAIL=nix@localhost GIT_COMMITTER_DATE='@1 +0000'
        git init -q -b release/v4.4 --template=
        git commit -q --allow-empty -m "esp-idf ${inputs.esp-idf.rev}"
      '';

      # Prebuilt tools, exactly as `idf_tools.py install` would download them.
      idfToolsJson = lib.importJSON "${inputs.esp-idf}/tools/tools.json";
      idfTool = name:
        let
          tool = lib.findFirst (t: t.name == name) (throw "no tool ${name}") idfToolsJson.tools;
          version = lib.findFirst (v: v.status == "recommended") (throw "no version of ${name}") tool.versions;
        in
        pkgs.stdenv.mkDerivation {
          pname = "esp-${name}";
          version = version.name;
          src = pkgs.fetchurl { inherit (version.linux-amd64) url sha256; };
          sourceRoot = ".";
          nativeBuildInputs = [ pkgs.autoPatchelfHook ];
          buildInputs = [ pkgs.stdenv.cc.cc.lib pkgs.zlib ];
          # Only wanted by the bundled gdb, which is not used for building
          autoPatchelfIgnoreMissingDeps = [ "libpython2.7.so.1.0" ];
          dontConfigure = true;
          dontBuild = true;
          dontStrip = true; # would break the target libraries
          dontPatchShebangs = true;
          installPhase = ''
            mkdir -p $out
            if [ -f ${name} ]; then
              install -Dm755 ${name} $out/bin/${name}
            else
              cp -r */. $out/
            fi
            rm -f $out/bin/cmake-gui # would need X11 libraries
          '';
        };

      rust = pkgs.stdenv.mkDerivation {
        pname = "esp-rust";
        version = "1.84.0.0";
        dontUnpack = true;
        nativeBuildInputs = [ pkgs.autoPatchelfHook ];
        buildInputs = [ pkgs.stdenv.cc.cc.lib pkgs.zlib ];
        dontStrip = true;
        installPhase = ''
          for src in ${inputs.esp-rust} ${inputs.esp-rust-src}; do
            bash $src/install.sh --prefix=$out --disable-ldconfig
            chmod -R u+w $out
          done
          rm -rf $out/share/doc
        '';
      };

      libclang = pkgs.stdenv.mkDerivation {
        pname = "esp-libclang";
        version = "20.1.1_20250829";
        src = inputs.esp-clang;
        nativeBuildInputs = [ pkgs.autoPatchelfHook ];
        buildInputs = [ pkgs.stdenv.cc.cc.lib pkgs.zlib pkgs.libxml2_13 ];
        dontStrip = true;
        installPhase = "cp -r . $out";
      };

      # ESP-IDF's requirements.txt. Only packages with an upper bound that
      # nixpkgs no longer satisfies are pinned here.
      python = pkgs.python312.withPackages (ps:
        let
          wheel = pname: version: hash: pythonTag: ps.buildPythonPackage {
            inherit pname version;
            format = "wheel";
            src = ps.fetchPypi {
              inherit pname version hash;
              format = "wheel";
              python = pythonTag;
              dist = pythonTag;
            };
            dontCheckRuntimeDeps = true;
          };
        in
        (with ps; [
          setuptools packaging click pyserial future cryptography pyelftools ecdsa six
          pyyaml colorama tqdm certifi idna charset-normalizer msgpack filelock
        ]) ++ [
          (wheel "pyparsing" "2.3.1" "sha256-9sXvDXSArQSMBUw3Yyxn/KVSmZkP/xJ4UBgWWe6jP8M=" "py2.py3")
          (wheel "pygdbmi" "0.9.0.2" "sha256-keaoS1KZSmSUWuyY6lAYn/T0zBCClHzEhQ60GQRAIcM=" "py3")
          (wheel "kconfiglib" "13.7.1" "sha256-IgWuJiioJ/fXaIS8Ci6GRdhnBhVAK7U/ZC4eBB9KFj8=" "py2.py3")
          (wheel "bitstring" "3.1.9" "sha256-DeFn2qagDJOGJVp8rJMbRebiTgrX6mTx+SpkrCOtRXg=" "py3")
          (wheel "construct" "2.10.69" "sha256-a40O4jnhzJM4KbNXPffJ2dlVQ0TYL2KBwRqRPivpXLM=" "py3")
          (wheel "idf_component_manager" "1.5.3" "sha256-AqQURTJkp1p15w9yEBr1pT3GXgl2iSzNKVJJ4lKB5OY=" "py2.py3")
          (wheel "urllib3" "1.26.20" "sha256-DtFMz78cMKkHLHyhV+Qxm3DWX2I+keezL62yhTQxAW4=" "py2.py3")
          (wheel "requests" "2.32.5" "sha256-JGL5RjejT9UyJkKV4YaXbbD11FPRzdMUc8haahYa/7Y=" "py3")
          (wheel "requests_file" "1.5.1" "sha256-3+Xa51wSSB9oujUxg8U6ZeYETJI+ZMJLIgn2x1cMqVM=" "py2.py3")
          (wheel "requests_toolbelt" "1.0.0" "sha256-zM/dZl8KJPz0cm5pD2VjnScrsGN7m5Lf2RpVaMz2vQY=" "py2.py3")
          (wheel "schema" "0.7.5" "sha256-8//e6toJ7DS/QNfXmZbZ9xdduTt6UGXeD6p/QQg8Hmw=" "py2.py3")
          (wheel "contextlib2" "21.6.0" "sha256-P722RGav0jq69sl3Ynt1thOaWj6M44QFxbQTrtegRx8=" "py2.py3")
          (wheel "cachecontrol" "0.14.3" "sha256-s15EoxE/F9KjHB5rJ7nebUQF+ErlG6qMHTzFtjMBDK4=" "py3")
          (ps.buildPythonPackage rec {
            pname = "reedsolo";
            version = "1.5.4";
            pyproject = true;
            src = ps.fetchPypi { inherit pname version; hash = "sha256-uLJc3INHjMsGNhoOj63CezdqPfq7sdxrtYOpmKIsASc="; };
            build-system = [ ps.setuptools ];
            doCheck = false;
          })
        ]);
    in
    {
      packages.${system} = { inherit esp-idf rust libclang python; };

      devShells.${system}.default = pkgs.mkShell {
        packages = [
          rust
          python
          (idfTool "xtensa-esp32-elf")
          (idfTool "esp32ulp-elf")
          (idfTool "cmake")
          (idfTool "ninja")
          pkgs.git
          pkgs.ldproxy
          pkgs.espflash
        ];

        # Use the ESP-IDF and tools from this flake, never download them.
        ESP_IDF_TOOLS_INSTALL_DIR = "fromenv";
        IDF_PATH = "${esp-idf}";
        LIBCLANG_PATH = "${libclang}/lib";
        # Do not let an existing espup installation override LIBCLANG_PATH
        ESP_IDF_ESPUP_CLANG_SYMLINK = "ignore";

        shellHook = ''
          export PATH="$IDF_PATH/tools:$PATH"
          # The nix store is not owned by the user, which git refuses by default
          export GIT_CONFIG_COUNT=1 GIT_CONFIG_KEY_0=safe.directory GIT_CONFIG_VALUE_0="$IDF_PATH"
        '';
      };
    };
}
