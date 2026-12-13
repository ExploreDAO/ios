#include <ArduinoBLE.h>
#include <ExploreStation.h>

constexpr char venue[] = "clay-room";
enum Trigger { Button, Light, Motion };
constexpr Trigger trigger = Button;
constexpr int sensorPin = 2;

BLEService station("95EA0001-7E2E-4D7A-B88F-1B6E835833C0");
BLECharacteristic checkIn("95EA0002-7E2E-4D7A-B88F-1B6E835833C0",
                          BLERead, explore::maxPayload);
explore::VisitWindow window;
char payload[explore::maxPayload + 1];
bool serving = false;

bool triggered() {
  if (trigger == Motion) return digitalRead(sensorPin) == HIGH;
  if (trigger == Light) {
    // Hysteresis prevents repeated triggers near the threshold.
    static bool bright = false;
    const int level = analogRead(A0);
    if (level > 700) bright = true;
    if (level < 550) bright = false;
    return bright;
  }
  return digitalRead(sensorPin) == LOW;
}

void setup() {
  Serial.begin(115200);
  pinMode(LED_BUILTIN, OUTPUT);
  pinMode(sensorPin, trigger == Button ? INPUT_PULLUP : INPUT);
  if (!explore::makePayload(venue, payload) || !BLE.begin()) {
    Serial.println("Check venue ID and BLE firmware.");
    while (true) delay(1000);
  }
  BLE.setLocalName("Explore");
  BLE.setAdvertisedService(station);
  station.addCharacteristic(checkIn);
  BLE.addService(station);
}

void loop() {
  BLE.poll();
  const bool active = window.update(triggered(), millis());
  if (active == serving) return;
  if (active) {
    checkIn.writeValue((const uint8_t*)payload, strlen(payload));
    if (!BLE.advertise()) return;
  } else {
    BLE.stopAdvertise();
    checkIn.writeValue("");
    BLE.disconnect();
  }
  serving = active;
  digitalWrite(LED_BUILTIN, serving ? HIGH : LOW);
}
