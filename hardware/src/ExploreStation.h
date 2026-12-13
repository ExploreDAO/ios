#pragma once

#include <stdint.h>
#include <string.h>

namespace explore {
constexpr char prefix[] = "explore:v1:";
constexpr size_t maxPayload = sizeof(prefix) - 1 + 32;

// Keep ID validation identical for every transport. Never truncate IDs.
inline bool makePayload(const char* venue, char (&out)[maxPayload + 1]) {
  out[0] = 0;
  const size_t n = strlen(venue);
  if (!n || n > 32 || venue[0] == '-' || venue[n - 1] == '-') return false;
  for (size_t i = 0; i < n; i++) {
    const char c = venue[i];
    if ((c >= 'a' && c <= 'z') || (c >= '0' && c <= '9')) continue;
    if (c != '-' || venue[i - 1] == '-') return false;
  }
  memcpy(out, prefix, sizeof(prefix) - 1);
  memcpy(out + sizeof(prefix) - 1, venue, n + 1);
  return true;
}

// A sustained press opens one window. Require a stable release to rearm.
// Unsigned subtraction also handles millis() rolling over.
class VisitWindow {
 public:
  bool update(bool pressed, uint32_t now) {
    if (pressed != raw) {
      raw = pressed;
      changed = now;
    }
    if (raw != stable && now - changed >= 50) {
      stable = raw;
      if (stable) {
        started = now;
        active = true;
      }
    }
    if (active && now - started >= 30000) active = false;
    return active;
  }
 private:
  bool raw = false, stable = false, active = false;
  uint32_t changed = 0, started = 0;
};

// Type 2 TLV, one short well-known 'T' record, UTF-8 with language 'en'.
template <class Reader>
bool writeBlankTag(Reader& reader, const char* venue) {
  char payload[maxPayload + 1];
  if (!makePayload(venue, payload)) return false;
  const uint8_t n = strlen(payload);
  uint8_t data[10 + maxPayload + 3] = {
      0x03, uint8_t(n + 7), 0xD1, 1, uint8_t(n + 3), 'T', 2, 'e', 'n'};
  memcpy(data + 9, payload, n);
  data[9 + n] = 0xFE;
  const uint8_t pages = (10 + n + 3) / 4;

  uint8_t page[4];
  if (!reader.ntag2xx_ReadPage(3, page) || page[0] != 0xE1 ||
      page[1] != 0x10 || page[2] * 8 < pages * 4 || page[3] != 0) return false;

  // Accept zero-filled pages or an empty NDEF TLV only.
  const uint8_t empty[] = {3, 0, 0xFE, 0};
  const uint8_t zero[] = {0, 0, 0, 0};
  for (uint8_t i = 0; i < pages; i++) {
    if (!reader.ntag2xx_ReadPage(4 + i, page)) return false;
    if (memcmp(page, zero, 4) && (i || memcmp(page, empty, 4))) return false;
  }

  // Publish the length last so an interrupted write has no live record.
  for (int i = pages - 1; i >= 0; --i) {
    uint8_t* expected = data + i * 4;
    if (!reader.ntag2xx_WritePage(4 + i, expected) ||
        !reader.ntag2xx_ReadPage(4 + i, page) ||
        memcmp(expected, page, 4)) return false;
  }
  return true;
}
} // namespace explore
