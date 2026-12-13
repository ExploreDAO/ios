# ExploreDAO for iPhone

Taste two coffees, throw your first bowl or see the flowers that open after dark. ExploreDAO gives local businesses a way to invite people to try something new and offer a collectible NFT for the visit.

[Try the silent web demo](https://exploredao.github.io/website/) · [Venue firmware](https://github.com/ExploreDAO/firmware) · [ERC-721 contract](https://github.com/ExploreDAO/contract)

<img src="preview.png" width="300" alt="The ExploreDAO iPhone passport with the illustrated First Pour print at Harbor Roast">

## Take the route

Open [ExploreDAO.xcodeproj](ExploreDAO/ExploreDAO.xcodeproj) in Xcode 16 or newer. Choose an iOS 17+ simulator with a matching runtime for your SDK, then run **ExploreDAO**. The app works offline with no third-party dependencies.

1. Select **Try this stop**. Simulate a tap or scan, or use a supported iPhone to read a physical station.
2. As the visitor, decide whether to collect the preview. Declining leaves your passport unchanged.
3. Switch roles. The business checks that its guest took part before choosing **Confirm & issue preview**.
4. Open **My passport** to see your prints, find the next stop or **Reset demo**. Only confirmed venue IDs persist across launches.

| Fictional host | Try something new | Artwork | Station |
| --- | --- | --- | --- |
| Harbor Roast | Compare two coffees | First Pour | NFC tag at the counter |
| Clay Room | Throw a bowl | Off the Wheel | Button by the pottery wheel |
| Night Garden | Take a guided evening walk | After Bloom | Light sensor on the trail |

The app uses the same [original prints](https://github.com/ExploreDAO/website/tree/main/public/art), paper background, type and color palette as the website. It keeps previews on this device. Wallet approval and token issuance run separately in the contract demo. A public token can reveal the relationship between a wallet and a venue.

## Connect a station

Use a unique bundle ID and a local signing team with the NFC Tag Reading capability on a supported iPhone. Set up a [venue station](https://github.com/ExploreDAO/firmware), select the matching stop and choose **Scan NFC tag** or **Find Bluetooth station**. The app asks for permissions only when you use a reader. The Bluetooth scan times out after 15 seconds.

- NFC uses a single NDEF well-known Text record, UTF-8, language `en`. For Harbor Roast, the text is `explore:v1:harbor-roast`.
- Bluetooth Low Energy advertises service `95EA0001-7E2E-4D7A-B88F-1B6E835833C0`. Read characteristic `95EA0002-7E2E-4D7A-B88F-1B6E835833C0` for the text bytes without a trailing NUL.

Both readers use the same [check-in parser](ExploreDAO/ExploreDAO/Passport/Passport.swift). Only the exact selected venue is accepted. Public station IDs can be copied. Staff must verify participation separately before issuance. The phone and station have no signing credentials.

## Verify

Run `swift test` for malformed input, cross-transport duplicates, venue selection, consent, cancellation and restoration. On a Mac with Xcode and the simulator runtime, `./test_ios_app.sh` also builds the app and verifies the bundled artwork and permission descriptions. CI runs the same script. Physical NFC and Bluetooth operation requires a device test.
