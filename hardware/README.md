# Venue stations

Harbor Roast can put a passive NFC tag beside the tasting tray. After trying a new coffee, a visitor taps the tag to collect a souvenir. At Clay Room, they press a button by the pottery wheel to open a Bluetooth check-in. Both sketches publish public text in the same format, such as `explore:v1:harbor-roast`.

| Experience | Set `venue` to | Suggested station |
| --- | --- | --- |
| Coffee tasting | `harbor-roast` | NFC tag |
| First pottery class | `clay-room` | Push button |
| Evening garden walk | `night-garden` | Shine a flashlight onto a light sensor |

These are reusable discovery cues. Anyone can copy an ID or read a nearby station. The business should verify participation separately before issuing an NFT. Keep signing keys off the board and tag. Neither sketch stores visitor identifiers.

## Build and upload

From this directory with [Arduino CLI](https://arduino.github.io/arduino-cli/) 1.6.0, run `./build.sh`. It installs pinned cores and libraries and compiles both examples for the Nano 33 BLE, UNO R4 WiFi and MKR WiFi 1010. For the latter two, check [ArduinoBLE firmware requirements](https://github.com/arduino-libraries/ArduinoBLE#firmware-compatibility).

Edit the venue in the chosen sketch. Use 1–32 lowercase ASCII letters or digits with single interior hyphens. Select the matching board ID from [build.sh](build.sh) and the port reported by `arduino-cli board list`. For example, with a Nano 33 BLE and the port set in `PORT`:

```sh
arduino-cli compile --library . --fqbn arduino:mbed_nano:nano33ble --upload --port "$PORT" examples/VenueStation
```

### Bluetooth Low Energy

In [VenueStation](examples/VenueStation/VenueStation.ino), select one trigger. Use sensors compatible with the board's logic voltage. Nano 33 BLE and MKR WiFi 1010 use 3.3 V, UNO R4 WiFi uses 5 V.

* `Button` connects a normally open switch from D2 to ground. The internal pull-up is enabled.
* `Light` reads a photoresistor from the logic supply to A0 with a 10 kΩ resistor from A0 to ground. Adjust the high and low thresholds to suit the room.
* `Motion` reads a digital active-high PIR output on D2 with a shared ground. Allow the sensor to warm up.

A stable 50 ms trigger starts 30 seconds of advertising. The LED lights while the station is open. Release and trigger again to reopen. Read characteristic `95EA0002-7E2E-4D7A-B88F-1B6E835833C0` on service `95EA0001-7E2E-4D7A-B88F-1B6E835833C0` for the UTF-8 payload.

### NFC

Use [WriteVenueTag](examples/WriteVenueTag/WriteVenueTag.ino) with an [Adafruit PN532](https://github.com/adafruit/Adafruit-PN532) set to hardware SPI. Connect SCK, MISO and MOSI to the board's SPI pins, CS to D10, and power and ground per the breakout instructions. Use level shifting where required. Keep one blank, writable [NTAG213, 215 or 216](https://www.nxp.com/docs/en/data-sheet/NTAG213_215_216.pdf) on the reader. Send `W` at 115200 baud in Serial Monitor. Wait for verification before removing the tag.

The writer checks the Type 2 capability container and accepts only zeroed destination pages or an empty NDEF TLV (`03 00 FE 00`) followed by zeros. It skips tags with other layouts, verifies each written page and publishes the first page last. Inspect any failed write before reuse. Confirm with an NFC reader that the tag contains a single English UTF-8 Text record.

## Test without a board

```sh
c++ -std=c++11 -Wall -Wextra -Werror -pedantic -Isrc tests/station.cpp -o /tmp/station
/tmp/station
```

The tests exercise ID boundaries, bounce, clock rollover, NDEF bytes, overwrite prevention and failed readback. Compilation and simulated tests leave radio range, wiring and physical tag compatibility for bench testing.
