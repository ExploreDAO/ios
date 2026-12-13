#include <Adafruit_PN532.h>
#include <ExploreStation.h>

constexpr char venue[] = "harbor-roast";
Adafruit_PN532 nfc(10);  // Hardware SPI, chip select on D10.
bool ready = false;

void setup() {
  Serial.begin(115200);
  while (!Serial) delay(10);
  ready = nfc.begin() && nfc.getFirmwareVersion() && nfc.SAMConfig();
  Serial.println(ready ? "Hold one blank NTAG near reader and send W."
                       : "Check PN532 SPI wiring and reset.");
}

void loop() {
  if (!ready || Serial.read() != 'W') return;
  uint8_t uid[10], length = 0;
  if (!nfc.readPassiveTargetID(PN532_MIFARE_ISO14443A, uid, &length, 5000) ||
      length != 7) {
    Serial.println("No compatible tag.");
    return;
  }
  if (explore::writeBlankTag(nfc, venue)) {
    Serial.print("Verified venue: ");
    Serial.println(venue);
  } else {
    Serial.println("Check venue, tag format and blank pages. Inspect before retrying.");
  }
}
