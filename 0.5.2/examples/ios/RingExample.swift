import Foundation
import V19Ring

final class RingExample {
    let sdk: RingSdk
    init(configURL: URL) throws {
        sdk = try RingSdk(config: RingConfig.load(Data(contentsOf: configURL)))
    }
    func scan() {
        sdk.onDevice = { id, name, rssi in print(id, name, rssi) }
        sdk.onPacket = { packet in print(packet.kind, packet.values) }
        sdk.onError = { print($0) }
        sdk.open { [weak self] error in
            if error.isEmpty { self?.sdk.scan { print($0) } } else { print(error) }
        }
    }
    func connect(_ id: String) {
        sdk.connect(id) { [weak self] error in
            guard let self = self, error.isEmpty else { return }
            self.sdk.request(self.sdk.commands.getBattery()) { result in
                switch result { case .success(let packets): print(packets.first?.values["percent"] as Any)
                case .failure(let error): print(error) }
            }
        }
    }
    func close() { sdk.dispose() }
}
