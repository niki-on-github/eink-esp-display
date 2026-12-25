# ESP Firmware

This directory contains esp-idf/esp-rs based firmware to download an image over wifi and display it on a waveshare e-ink display.

## Config

You must create a `src/config.rs` file containing your Wifi connection credentials and the location of the file to download and display.

Sample file:

```
use super::WifiConfig;

// APN must support WPA3
pub const WIFI_CONFIG_DATA: WifiConfig = WifiConfig {
    ssid: "your_ssid",
    psk: "your_psk",
};

pub const IMAGE_DATA_URL: &str = "http://esp-dashboard.server.lan/data.img";

pub const REFRESH_INTERVAL_IN_MINUTES: u64 = 1;
```


## Build Setup

### Nix (x86_64-linux)

`flake.nix` provides the complete toolchain, all versions are pinned in `flake.lock`. Create `src/config.rs` as described above, then:

```sh
cd esp
nix develop
cargo build
```

Flash the result and open the serial monitor:

```sh
./flash.sh                      # result of `cargo build`
./flash.sh --release            # result of `cargo build --release`
./flash.sh --port /dev/ttyUSB0  # further options are passed to espflash
```

To flash the device your user needs access to the serial port (e.g. group `dialout`).

### VM (without Nix)

Create VM:

```sh
quickget ubuntu 24.04
echo "disk_size=\"60G\"" >> ubuntu-24.04.conf
lsusb # get usb id XXXX:XXXX of esp32
echo "usb_devices=(\"XXXX:XXXX\")" >> ubuntu-24.04.conf
quickemu --vm ubuntu-24.04.conf
```

Install Ubuntu, then setup toolchain:

```sh
sudo apt update
sudo apt install -y libudev-dev python3-virtualenv python3-pip gcc build-essential curl pkg-config git
curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh
rustup toolchain install stable
cargo install espup
espup install --toolchain-version 1.84.0.0
. $HOME/export-esp.sh
cargo install ldproxy
cargo install espflash
sudo usermod -a -G dialout $USER
reboot
```

## Build

```sh
cargo build
```

## Run

If you have an esp device plugged in over usb, you should be able to use `cargo run` to upload your code to the device.

## Troubleshoot

If the previewed image has bad quality check the A/B swtitch on the ESP board!
