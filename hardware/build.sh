#!/usr/bin/env bash
set -eu
cd "$(dirname "$0")"
arduino-cli core update-index
arduino-cli core install arduino:mbed_nano@4.6.0 arduino:renesas_uno@1.6.0 arduino:samd@1.8.14
arduino-cli lib install "Arduino_SpiNINA@0.0.2" "ArduinoBLE@2.1.1" "Adafruit BusIO@1.17.4" "Adafruit PN532@1.3.4"
for board in arduino:mbed_nano:nano33ble arduino:renesas_uno:unor4wifi arduino:samd:mkrwifi1010; do
  for sketch in VenueStation WriteVenueTag; do
    arduino-cli compile --fqbn "$board" --library . "examples/$sketch"
  done
done
