import Foundation
import Network

final class LocalFragmentProxy {
    private var listener: NWListener?
    private let queue = DispatchQueue(label: "bober.proxy", qos: .userInteractive)
    let port: UInt16 = 10808

    func start() {
        let params = NWParameters.tcp
        params.allowLocalEndpointReuse = true
        listener = try? NWListener(using: params, on: NWEndpoint.Port(rawValue: port)!)
        listener?.newConnectionHandler = { [weak self] c in self?.handle(c) }
        listener?.start(queue: queue)
    }

    private func handle(_ client: NWConnection) {
        client.start(queue: queue)
        client.receive(minimumIncompleteLength: 1, maximumLength: 8192) { [weak self] data, _, _, _ in
            guard let self = self, let data = data, let req = String(data: data, encoding: .utf8),
                  let first = req.components(separatedBy: "\r\n").first, first.hasPrefix("CONNECT ") else { client.cancel(); return }
            let hp = first.components(separatedBy: " ")[1].components(separatedBy: ":")
            let remote = NWConnection(host: NWEndpoint.Host(hp[0]), port: NWEndpoint.Port(rawValue: UInt16(hp.count > 1 ? hp[1] : "443") ?? 443)!, using: .tcp)
            remote.stateUpdateHandler = { st in
                if case .ready = st {
                    client.send(content: "HTTP/1.1 200 Connection Established\r\n\r\n".data(using: .utf8)!, completion: .contentProcessed { _ in
                        self.pipe(client, remote, split: true); self.pipe(remote, client, split: false)
                    })
                } else if case .failed = st { client.cancel() }
            }
            remote.start(queue: self.queue)
        }
    }

    private func pipe(_ src: NWConnection, _ dst: NWConnection, split: Bool) {
        src.receive(minimumIncompleteLength: 1, maximumLength: 16384) { [weak self] data, _, done, err in
            guard let data = data, !data.isEmpty else { dst.cancel(); return }
            if split && data.first == 0x16 && data.count > 10 {
                var off = 0
                while off < data.count {
                    let end = min(off + 2, data.count)
                    dst.send(content: data.subdata(in: off..<end), completion: .idempotent)
                    off = end
                }
            } else { dst.send(content: data, completion: .idempotent) }
            if !done && err == nil { self?.pipe(src, dst, split: false) }
        }
    }
}