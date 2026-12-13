import CoreBluetooth
import CoreNFC
import SwiftUI

// Both delegate queues are the main queue. Sessions only start on a button press.
final class StationReader: NSObject, ObservableObject, NFCNDEFReaderSessionDelegate,
                           CBCentralManagerDelegate, CBPeripheralDelegate {
    private let service = CBUUID(string: "95EA0001-7E2E-4D7A-B88F-1B6E835833C0")
    private let characteristic = CBUUID(string: "95EA0002-7E2E-4D7A-B88F-1B6E835833C0")
    private var session: NFCNDEFReaderSession?
    private var manager: CBCentralManager?
    private var station: CBPeripheral?
    private var timeout: DispatchWorkItem?

    @Published private(set) var busy = false
    @Published private(set) var visit = Visit(
        savedIDs: UserDefaults.standard.stringArray(forKey: "passport.v1") ?? []
    )
    @Published var message: String?

    func readNFC() {
        guard !busy else { return }
        guard NFCNDEFReaderSession.readingAvailable else {
            message = "NFC is unavailable. Try a sample visit below."
            return
        }
        busy = true
        session = NFCNDEFReaderSession(delegate: self, queue: .main, invalidateAfterFirstRead: true)
        session?.alertMessage = "Hold the top of your iPhone near the venue tag."
        session?.begin()
    }

    func readerSession(_ session: NFCNDEFReaderSession, didDetectNDEFs messages: [NFCNDEFMessage]) {
        guard session === self.session else { return }
        self.session = nil
        busy = false
        guard messages.count == 1, messages[0].records.count == 1,
              let record = messages[0].records.first, record.typeNameFormat == .nfcWellKnown,
              record.type == Data([0x54]) else {
            message = "Expected a single NFC Text record."
            return
        }
        accept(.ndefText(record.payload))
    }

    func readerSession(_ session: NFCNDEFReaderSession, didInvalidateWithError error: Error) {
        guard session === self.session else { return }
        self.session = nil
        busy = false
        if (error as? NFCReaderError)?.code != .readerSessionInvalidationErrorUserCanceled {
            message = "NFC scan ended. Try holding your phone closer to the tag."
        }
    }

    func readBluetooth() {
        guard !busy else { return }
        busy = true
        manager = CBCentralManager(delegate: self, queue: .main)
        let work = DispatchWorkItem { [weak self] in
            self?.endBluetooth("No station responded. Move closer and try again.")
        }
        timeout = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 15, execute: work)
    }

    func centralManagerDidUpdateState(_ central: CBCentralManager) {
        guard central === manager else { return }
        switch central.state {
        case .poweredOn: central.scanForPeripherals(withServices: [service])
        case .unknown, .resetting: break
        default: endBluetooth("Bluetooth is unavailable. Check Bluetooth and app permissions.")
        }
    }

    func centralManager(_ central: CBCentralManager, didDiscover peripheral: CBPeripheral,
                        advertisementData: [String: Any], rssi RSSI: NSNumber) {
        guard central === manager, station == nil else { return }
        station = peripheral
        central.stopScan()
        peripheral.delegate = self
        central.connect(peripheral)
    }

    func centralManager(_ central: CBCentralManager, didConnect peripheral: CBPeripheral) {
        guard central === manager, peripheral === station else { return }
        peripheral.discoverServices([service])
    }

    func centralManager(_ central: CBCentralManager, didFailToConnect peripheral: CBPeripheral, error: Error?) {
        guard central === manager else { return }
        endBluetooth("Could not connect to the station.")
    }

    func centralManager(_ central: CBCentralManager, didDisconnectPeripheral peripheral: CBPeripheral, error: Error?) {
        guard central === manager else { return }
        endBluetooth("The station disconnected. Try again.")
    }

    func peripheral(_ peripheral: CBPeripheral, didDiscoverServices error: Error?) {
        guard peripheral === station else { return }
        guard error == nil, let found = peripheral.services?.first(where: { $0.uuid == service }) else {
            return endBluetooth("The station has no ExploreDAO service.")
        }
        peripheral.discoverCharacteristics([characteristic], for: found)
    }

    func peripheral(_ peripheral: CBPeripheral, didDiscoverCharacteristicsFor service: CBService, error: Error?) {
        guard peripheral === station else { return }
        guard error == nil, let found = service.characteristics?.first(where: { $0.uuid == characteristic }),
              found.properties.contains(.read) else {
            return endBluetooth("The station has no readable venue ID.")
        }
        peripheral.readValue(for: found)
    }

    func peripheral(_ peripheral: CBPeripheral, didUpdateValueFor characteristic: CBCharacteristic, error: Error?) {
        guard peripheral === station, characteristic.uuid == self.characteristic else { return }
        guard error == nil, let data = characteristic.value else {
            return endBluetooth("Could not read the venue ID.")
        }
        endBluetooth()
        accept(.bluetooth(data))
    }

    private func endBluetooth(_ failure: String? = nil) {
        timeout?.cancel()
        timeout = nil
        if manager?.isScanning == true { manager?.stopScan() }
        if let station { manager?.cancelPeripheralConnection(station) }
        station = nil
        manager = nil
        busy = false
        message = failure
    }

    func cancel() {
        if let session {
            self.session = nil
            session.invalidate()
            busy = false
        }
        if manager != nil { endBluetooth() }
    }

    func open(_ venue: Venue) { visit.open(venue) }

    func showPassport() { visit.showPassport() }

    func accept(_ checkIn: CheckIn) {
        if !visit.checkIn(checkIn) {
            message = "Station does not match this stop. Check the name and try again."
        }
    }

    func consent() { visit.consent() }

    func confirm() {
        guard visit.confirm() else { return }
        UserDefaults.standard.set(visit.passport.savedIDs, forKey: "passport.v1")
    }

    func reset() {
        visit = Visit()
        UserDefaults.standard.removeObject(forKey: "passport.v1")
    }

    func close() {
        cancel()
        message = nil
        visit.close()
    }
}
