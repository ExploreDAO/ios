#include <ExploreStation.h>
#include <cassert>
#include <initializer_list>

struct FakeTag {
  uint8_t data[80] = {};
  int writes = 0;
  bool corrupt = false;

  FakeTag() {
    const uint8_t header[] = {0xE1, 0x10, 0x12, 0};
    memcpy(data + 12, header, sizeof(header));
  }

  bool ntag2xx_ReadPage(uint8_t p, uint8_t* out) {
    assert(p >= 3 && p < 18);
    memcpy(out, data + 4 * p, 4);
    return true;
  }

  bool ntag2xx_WritePage(uint8_t p, uint8_t* in) {
    assert(p >= 4 && p < 18);
    memcpy(data + 4 * p, in, 4);
    writes++;
    if (corrupt) data[4 * p] ^= 1;
    return true;
  }
};

int main() {
  char out[explore::maxPayload + 1];
  for (auto bad : {"", "Abc", "-a", "a-", "a--b", "café", "a/b", "a:b",
                   "a b", "123456789012345678901234567890123"}) {
    assert(!explore::makePayload(bad, out) && out[0] == 0);
  }
  assert(explore::makePayload("harbor-roast", out));
  assert(!strcmp(out, "explore:v1:harbor-roast"));
  const auto longest = "12345678901234567890123456789012";
  assert(explore::makePayload(longest, out) && strlen(out) == 43);

  explore::VisitWindow window;
  assert(!window.update(true, 10));
  assert(!window.update(false, 40));  // Contact bounce
  assert(!window.update(true, 42));
  assert(!window.update(true, 91));
  assert(window.update(true, 92));
  assert(window.update(true, 30091));
  assert(!window.update(true, 30092));
  assert(!window.update(true, 30150));  // Held down
  assert(!window.update(false, 30160));
  assert(!window.update(false, 30210));
  assert(!window.update(true, UINT32_MAX - 20));
  assert(window.update(true, 29));  // Clock wrapped
  assert(!window.update(false, 30029));

  FakeTag tag;
  assert(explore::writeBlankTag(tag, "harbor-roast"));
  const uint8_t expected[] = {3, 30, 0xD1, 1, 26, 'T', 2, 'e', 'n'};
  assert(!memcmp(tag.data + 16, expected, sizeof(expected)));
  assert(!memcmp(tag.data + 25, "explore:v1:harbor-roast", 23));
  assert(tag.data[48] == 0xFE);
  assert(!explore::writeBlankTag(tag, "night-garden") && tag.writes == 9);

  FakeTag empty;
  empty.data[16] = 3;
  empty.data[18] = 0xFE;
  assert(explore::writeBlankTag(empty, longest) && empty.writes == 14);
  FakeTag invalid;
  invalid.data[14] = 1;  // Eight bytes of space
  assert(!explore::writeBlankTag(invalid, "a") && !invalid.writes);
  invalid.data[14] = 18;
  invalid.data[15] = 0x0F;  // Read-only
  assert(!explore::writeBlankTag(invalid, "a") && !invalid.writes);
  FakeTag damaged;
  damaged.corrupt = true;
  assert(!explore::writeBlankTag(damaged, "clay-room"));
  assert(damaged.writes == 1 && damaged.data[16] == 0);
}
