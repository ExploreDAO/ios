import SwiftUI

// Keep the web palette in sRGB, including system sheets and accessibility text.
private enum Print {
    static let paper = Color(red: 251/255, green: 248/255, blue: 240/255)
    static let ink = Color(red: 33/255, green: 30/255, blue: 41/255)
    static let grape = Color(red: 100/255, green: 52/255, blue: 202/255)
    static let lavender = Color(red: 229/255, green: 218/255, blue: 1)
    static let line = Color(red: 216/255, green: 209/255, blue: 197/255)
    static let body = Color(red: 75/255, green: 70/255, blue: 80/255)
}

private struct Caption: View {
    let text: String

    init(_ text: String) { self.text = text }

    var body: some View {
        Text(text.uppercased())
            .font(.system(.caption, design: .monospaced, weight: .semibold))
            .tracking(1.1)
            .foregroundStyle(Print.grape)
    }
}

private extension Image {
    static func printAsset(_ name: String) -> Image {
        guard let path = Bundle.main.path(forResource: name, ofType: "png"),
              let artwork = UIImage(contentsOfFile: path) else {
            assertionFailure("Missing artwork " + name)
            return Image(systemName: "photo")
        }
        return Image(uiImage: artwork).renderingMode(.original)
    }
}

private struct Artwork: View {
    let venue: Venue
    var saved = false
    var compact = false

    var body: some View {
        Image.printAsset(venue.id)
            .resizable()
            .scaledToFit()
            .overlay(alignment: .topTrailing) {
                if saved {
                    Image(systemName: "checkmark")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundStyle(Print.grape)
                        .frame(width: 31, height: 31)
                        .background(Print.paper, in: Circle())
                        .padding(11)
                }
            }
            .padding(compact ? 3 : 6)
            .background(.white)
            .border(Print.ink.opacity(0.12), width: 0.7)
            .shadow(color: Print.ink.opacity(0.10), radius: 5, y: 3)
            .accessibilityHidden(true)
    }
}

private struct Pill: ButtonStyle {
    var wide = true

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .multilineTextAlignment(.center)
            .foregroundStyle(.white)
            .padding(.horizontal, wide ? 18 : 12)
            .padding(.vertical, 10)
            .frame(maxWidth: wide ? .infinity : nil, minHeight: wide ? 48 : 40)
            .background(configuration.isPressed ? Print.grape : Print.ink, in: Capsule())
            .frame(minHeight: 44)
    }
}

struct ContentView: View {
    @StateObject private var reader = StationReader()
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.horizontalSizeClass) private var sizeClass
    @Environment(\.dynamicTypeSize) private var size
    @ScaledMetric(relativeTo: .largeTitle) private var titleSize = 45.0

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                ViewThatFits(in: .horizontal) {
                    HStack { logo.fixedSize(); Spacer(); passportButton.fixedSize() }
                    VStack(alignment: .leading, spacing: 10) { logo; passportButton }
                }
                .padding(.vertical, 12)
                Print.line.frame(height: 1)
                hero.padding(.vertical, 28)
                if sizeClass == .regular && !size.isAccessibilitySize {
                    HStack(alignment: .top, spacing: 20) { stops }
                } else {
                    VStack(alignment: .leading, spacing: 32) { stops }
                }
                Print.line.frame(height: 1).padding(.vertical, 28)
                Text("These three stops are fictional. NFT previews stay on this device. No wallet or real transaction is involved.")
                    .font(.footnote)
                    .foregroundStyle(Print.body)
                    .padding(.bottom, 30)
            }
            .padding(.horizontal, 22)
            .frame(maxWidth: 1130)
            .frame(maxWidth: .infinity)
        }
        .foregroundStyle(Print.ink)
        .background(Print.paper)
        .preferredColorScheme(.light)
        .sheet(isPresented: Binding(
            get: { reader.visit.screen != nil },
            set: { if !$0 { reader.close() } }
        )) {
            VisitSheet(reader: reader)
                .presentationBackground(Print.paper)
                .presentationDragIndicator(.visible)
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .background { reader.cancel() }
        }
    }

    private var logo: some View {
        HStack(spacing: 3) {
            Image.printAsset("mark").resizable().scaledToFit().frame(width: 31, height: 31).accessibilityHidden(true)
            Text("ExploreDAO").font(.custom("HelveticaNeue-Bold", size: 20, relativeTo: .headline)).tracking(-0.8)
        }
    }

    private var passportButton: some View {
        Button(action: reader.showPassport) {
            HStack(spacing: 8) {
                Text("My passport").font(.subheadline.weight(.medium))
                Text("\(reader.visit.passport.collected.count)")
                    .font(.footnote.weight(.medium))
                    .foregroundStyle(Print.ink)
                    .frame(minWidth: 23, minHeight: 23)
                    .background(Print.lavender, in: Circle())
            }
        }
        .buttonStyle(Pill(wide: false))
        .accessibilityLabel("My passport")
        .accessibilityValue("\(reader.visit.passport.collected.count) of \(Venue.allCases.count) collected")
    }

    private var hero: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Circle().fill(Print.grape).frame(width: 8, height: 8)
                Caption("ExploreDAO / Interactive demo")
            }
            (Text("Make a day ").font(.custom("Georgia", fixedSize: titleSize))
                + Text("of it.").font(.custom("Georgia-Italic", fixedSize: titleSize)).foregroundColor(Print.grape))
                .tracking(-titleSize * 0.055)
                .accessibilityAddTraits(.isHeader)
            Text("Try something new at a local business. Your host can issue a collectible NFT to remember the visit.")
                .font(.custom("HelveticaNeue", size: 16))
                .lineSpacing(4)
                .foregroundStyle(Print.body)
                .frame(maxWidth: 580, alignment: .leading)
        }
    }

    private var stops: some View {
        ForEach(Array(Venue.allCases.enumerated()), id: \.element) { index, venue in
            let saved = reader.visit.collected(venue)
            Button { reader.open(venue) } label: {
                VStack(alignment: .leading, spacing: 0) {
                    Artwork(venue: venue, saved: saved).padding(.bottom, 16)
                    Caption("0\(index + 1) / \(venue.name)")
                    Text(venue.activity)
                        .font(.custom("HelveticaNeue-Bold", size: 24, relativeTo: .title2))
                        .tracking(-0.9)
                        .padding(.top, 5)
                        .padding(.bottom, 10)
                    Text(saved ? "Collected ✓" : "Try this stop ↗").underline()
                }
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityHint(saved ? "View \(venue.collectible)" : "Check in or simulate a visit")
        }
    }
}

private struct VisitSheet: View {
    @ObservedObject var reader: StationReader
    @State private var clearing = false

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Spacer()
                Button(action: reader.close) {
                    Image(systemName: "xmark").frame(width: 44, height: 44)
                }.accessibilityLabel("Close")
            }
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    switch reader.visit.screen {
                    case .stop(let venue):
                        stop(venue)
                    case .permission(let venue, let transport):
                        header(transport.rawValue + " / Station found", "Allow \(venue.name) to issue \(venue.collectible)?")
                        Artwork(venue: venue)
                        Text("In a live collection your wallet and visit would be public. This preview stays on this device.")
                        Button("Continue", action: reader.consent).buttonStyle(Pill())
                        secondary("Decline", action: reader.close)
                    case .host(let venue):
                        header(venue.name + " / Host", "Confirm this visit")
                        Text("You’re the host now. Your guest opted in. Did they take part in the activity?")
                        Text("The station identifies your venue. Only staff can confirm the visit.")
                            .foregroundStyle(Print.body)
                        Button("Confirm & issue preview", action: reader.confirm).buttonStyle(Pill())
                        secondary("Decline", action: reader.close)
                    case .preview(let venue):
                        header(venue.name + " / NFT preview", venue.collectible)
                        Artwork(venue: venue)
                        Text("Added to your demo passport. No transaction was sent.")
                        Button("View my passport", action: reader.showPassport).buttonStyle(Pill())
                    case .passport:
                        passport
                    case nil: EmptyView()
                    }
                }
                .frame(maxWidth: 500, alignment: .leading)
                .frame(maxWidth: .infinity)
                .padding(.bottom, 20)
            }
            .id(reader.visit.screen)
        }
        .foregroundStyle(Print.ink)
        .buttonStyle(.plain)
        .padding(.horizontal, 24)
        .padding(.top, 14)
        .alert("Check-in", isPresented: Binding(
            get: { reader.message != nil }, set: { if !$0 { reader.message = nil } }
        )) {
            Button("Done") { reader.message = nil }
        } message: {
            Text(reader.message ?? "")
        }
        .confirmationDialog("Clear all previews?", isPresented: $clearing, titleVisibility: .visible) {
            Button("Clear previews", role: .destructive, action: reader.reset)
            Button("Keep them", role: .cancel) {}
        }
    }

    private func header(_ label: String, _ title: String) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Caption(label)
            Text(title).font(.custom("Georgia", size: 36, relativeTo: .largeTitle))
                .tracking(-1.4).accessibilityAddTraits(.isHeader)
        }
    }

    private func secondary(_ label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(label).underline().frame(maxWidth: .infinity, minHeight: 44)
        }
    }

    @ViewBuilder
    private func stop(_ venue: Venue) -> some View {
        header(venue.name + " / Visitor", venue.activity)
        Artwork(venue: venue)
        Text(venue.story)
        Text(venue.instructions).foregroundStyle(Print.body)
        if reader.busy {
            HStack {
                ProgressView()
                Text("Looking for a station…")
            }
            secondary("Cancel scan", action: reader.cancel)
        } else {
            Button(venue.sample.transport == .nfc ? "Simulate NFC tap" : "Simulate BLE scan") {
                reader.accept(venue.sample)
            }.buttonStyle(Pill())
            Print.line.frame(height: 1)
            Caption("At a physical station")
            Button(action: reader.readNFC) {
                Label("Scan NFC tag", systemImage: "wave.3.right.circle").frame(minHeight: 44)
            }
            Button(action: reader.readBluetooth) {
                Label("Find Bluetooth station", systemImage: "antenna.radiowaves.left.and.right").frame(minHeight: 44)
            }
        }
    }

    @ViewBuilder
    private var passport: some View {
        let count = reader.visit.passport.collected.count
        header("My passport", "\(count) of \(Venue.allCases.count) collected")
        ProgressView(value: Double(count), total: Double(Venue.allCases.count)).tint(Print.grape)
        ForEach(Venue.allCases.filter(reader.visit.collected)) { venue in
            Button { reader.open(venue) } label: {
                HStack(spacing: 15) {
                    Artwork(venue: venue, compact: true).frame(width: 82)
                    VStack(alignment: .leading, spacing: 4) {
                        Caption(venue.name)
                        Text(venue.collectible).font(.headline)
                    }
                    Spacer()
                    Image(systemName: "chevron.right")
                }
                .contentShape(Rectangle())
                .multilineTextAlignment(.leading)
            }
        }
        if let next = reader.visit.remaining.first {
            Text("Each stop has a different collectible.")
            Button("Try \(next.name)") { reader.open(next) }.buttonStyle(Pill())
        } else {
            Text("You completed the whole route!")
            Button("Back to the route", action: reader.close).buttonStyle(Pill())
        }
        if count > 0 { secondary("Reset demo") { clearing = true } }
    }
}

#Preview { ContentView() }
