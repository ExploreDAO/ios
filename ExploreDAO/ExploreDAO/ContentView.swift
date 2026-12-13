import SwiftUI

private extension Venue {
    var artwork: (symbol: String, color: Color) {
        switch self {
        case .harborRoast: ("cup.and.saucer.fill", .orange)
        case .clayRoom: ("paintpalette.fill", .pink)
        case .nightGarden: ("moon.stars.fill", .indigo)
        }
    }
}

struct ContentView: View {
    @StateObject private var reader = StationReader()
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        NavigationStack {
            List {
                Section {
                    HStack {
                        LogoView(size: 42, showText: false)
                        VStack(alignment: .leading) {
                            Text("ExploreDAO").font(.headline)
                            Text("\(reader.passport.collected.count) of \(Venue.allCases.count) NFT previews collected")
                                .font(.subheadline)
                        }
                    }
                    ProgressView(value: Double(reader.passport.collected.count), total: Double(Venue.allCases.count))
                        .tint(.purple)
                } footer: {
                    Text("Try an activity and check in with the host. These demo collectibles stay on this device.")
                }

                Section("Check in at a station") {
                    if reader.busy {
                        HStack {
                            ProgressView()
                            Text("Looking for a station…")
                            Spacer()
                            Button("Cancel") { reader.cancel() }
                        }
                    } else {
                        Button("Scan NFC tag", systemImage: "wave.3.right.circle") { reader.readNFC() }
                        Button("Find Bluetooth station", systemImage: "antenna.radiowaves.left.and.right") {
                            reader.readBluetooth()
                        }
                    }
                }

                let pending = Venue.allCases.filter { !reader.passport.collected.contains($0) }
                if !pending.isEmpty {
                    Section("Try something new") {
                        ForEach(pending) { venue in
                            venueRow(venue, collected: false)
                        }
                    }
                }
                if !reader.passport.collected.isEmpty {
                    Section("My collection") {
                        ForEach(Venue.allCases.filter { reader.passport.collected.contains($0) }) { venue in
                            venueRow(venue, collected: true)
                        }
                    }
                }
            }
            .navigationTitle("Local passport")
            .alert("Check-in", isPresented: Binding(get: { reader.message != nil }, set: { if !$0 { reader.message = nil } })) {
                Button("Done") { reader.message = nil }
            } message: {
                Text(reader.message ?? "")
            }
            .onChange(of: scenePhase) { _, phase in
                if phase == .background { reader.cancel() }
            }
        }
    }

    private func venueRow(_ venue: Venue, collected: Bool) -> some View {
        HStack(alignment: .top, spacing: 14) {
            Image(systemName: venue.artwork.symbol)
                .font(.title2)
                .foregroundStyle(.white)
                .frame(width: 52, height: 60)
                .background(venue.artwork.color.gradient, in: RoundedRectangle(cornerRadius: 12))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 6) {
                Text(collected ? venue.collectible : venue.name).font(.headline)
                if collected {
                    Label(venue.name, systemImage: "checkmark.seal.fill")
                        .foregroundStyle(.secondary)
                } else {
                    Text(venue.activity).font(.subheadline)
                    Text("Collect “\(venue.collectible)”").font(.caption).foregroundStyle(.secondary)
                    Button("Simulate visit") { reader.accept(.bluetooth(venue.payload)) }
                        .buttonStyle(.bordered)
                        .disabled(reader.busy)
                        .accessibilityLabel("Simulate a visit to \(venue.name)")
                }
            }
        }
        .padding(.vertical, 6)
    }
}

#Preview { ContentView() }
