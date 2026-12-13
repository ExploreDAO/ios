# ExploreDAO · Local passport

Imagine a coffee shop inviting neighbors to a tasting. After comparing two roasts, a visitor taps the tag on the counter and discovers **First Pour**, the shop’s collectible. The next empty space in their passport gives them a reason to visit a pottery studio across town.

ExploreDAO was designed to help local businesses reward first visits with NFTs. This SwiftUI prototype lets you try that experience offline. Each check-in adds a preview to a local collection. The app never requests a wallet, submits a transaction or generates signing keys.

| Host | Try something new | Collectible | Venue ID |
| --- | --- | --- | --- |
| Harbor Roast | Compare coffees at a tasting | First Pour | `harbor-roast` |
| Clay Room | Make a bowl in your first pottery class | Off the Wheel | `clay-room` |
| Night Garden | Find a night-blooming flower on a guided walk | After Bloom | `night-garden` |

<img src="preview.png" width="290" alt="ExploreDAO showing all three stops in the iOS simulator">

## Try the passport

Open [ExploreDAO.xcodeproj](ExploreDAO/ExploreDAO.xcodeproj) in Xcode 16 or newer. Choose an iOS 17+ simulator and run **ExploreDAO**. Choose **Simulate visit** for a host. Its preview moves into **My collection** and persists across launches. Delete the app to start over.

For physical check-ins, choose a unique bundle ID and a local signing team with the NFC Tag Reading capability on a supported iPhone. Set up a [venue station](hardware/README.md), then choose **Scan NFC tag** or **Find Bluetooth station**. The Bluetooth scan ends after 15 seconds. The app asks for permissions only when you use a reader. It saves the set of collected venue IDs in app preferences.

## What a station sends

Both readers feed the same [passport](ExploreDAO/ExploreDAO/Passport/Passport.swift). Only the three exact catalog values are recognized. Repeating a visit over a different radio still gives one preview.

- **NFC** uses one NDEF well-known Text record, UTF-8, language `en`, containing e.g. `explore:v1:harbor-roast`.
- **Bluetooth LE** advertises service `95EA0001-7E2E-4D7A-B88F-1B6E835833C0`. Its readable characteristic `95EA0002-7E2E-4D7A-B88F-1B6E835833C0` returns those same text bytes without a trailing NUL.

These public IDs can be copied. A visit preview grants no minting rights. In the [companion contract](https://github.com/ExploreDAO/contract), an authorized business would verify the visit independently and call `issue(venueId, visitor, metadataURI)`. The phone and station do not hold issuer credentials. The demo hosts are fictional.

## Validation

Run `swift test` for the parser and collection tests. On a Mac with Xcode and the simulator SDK, run `./test_ios_app.sh` to run those tests, build the app and check its generated permission descriptions. CI runs the same script. The tests cover both formats, malformed records, unknown venues, duplicate check-ins and restoration. Physical radio operation requires a device test.

The [original interface sketches](Legacy/) remain available for reference. The active target has no third-party dependencies or backend. The old mock Python server and Firebase setup are available in [the original revision](https://github.com/ExploreDAO/ios/tree/753012d10f8f00c83ffee8fee6b4543910ba5107).
