import Foundation
import Combine

struct StatsResponse: Decodable {
    let ts: Double
    let iface: String
    let rx: Int64
    let tx: Int64
    let rx_pkts: Int64
    let tx_pkts: Int64
    let cpu: Double
    let mem_total: Int64
    let mem_used: Int64
    let mem_pct: Double
    let load: [String]
    let uptime: Double
    let conn: Int
}

struct DataPoint: Identifiable {
    let id = UUID()
    let time: Date
    let rx: Double   // bytes/s
    let tx: Double   // bytes/s
}

@MainActor
class StatsMonitor: ObservableObject {
    @Published var stats: StatsResponse?
    @Published var rxRate: Double = 0
    @Published var txRate: Double = 0
    @Published var rxPktRate: Double = 0
    @Published var txPktRate: Double = 0
    @Published var history: [DataPoint] = []
    @Published var error: String?
    @Published var connected = false

    @Published var serverURL: String {
        didSet { UserDefaults.standard.set(serverURL, forKey: "serverURL") }
    }
    @Published var username: String {
        didSet { UserDefaults.standard.set(username, forKey: "username") }
    }
    @Published var password: String {
        didSet { UserDefaults.standard.set(password, forKey: "password") }
    }

    private var timer: Timer?
    private var prev: StatsResponse?
    private let maxPoints = 60

    init() {
        serverURL = UserDefaults.standard.string(forKey: "serverURL") ?? ""
        username  = UserDefaults.standard.string(forKey: "username")  ?? "admin"
        password  = UserDefaults.standard.string(forKey: "password")  ?? ""
    }

    func connect() {
        disconnect()
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            Task { await self?.poll() }
        }
        Task { await poll() }
    }

    func disconnect() {
        timer?.invalidate()
        timer = nil
        prev = nil
        connected = false
        history = []
        stats = nil
        rxRate = 0; txRate = 0
        rxPktRate = 0; txPktRate = 0
    }

    private func poll() async {
        let base = serverURL.trimmingCharacters(in: .whitespaces)
        guard !base.isEmpty, let url = URL(string: "\(base)/stats") else {
            error = "Invalid URL — check Settings"
            return
        }
        var req = URLRequest(url: url,
                             cachePolicy: .reloadIgnoringLocalAndRemoteCacheData,
                             timeoutInterval: 5)
        let token = Data("\(username):\(password)".utf8).base64EncodedString()
        req.setValue("Basic \(token)", forHTTPHeaderField: "Authorization")

        do {
            let (data, resp) = try await URLSession.shared.data(for: req)
            guard let http = resp as? HTTPURLResponse else { throw URLError(.badServerResponse) }
            guard http.statusCode == 200 else {
                error = "HTTP \(http.statusCode)"
                connected = false
                return
            }
            let s = try JSONDecoder().decode(StatsResponse.self, from: data)
            process(s)
        } catch {
            self.error = error.localizedDescription
            connected = false
        }
    }

    private func process(_ s: StatsResponse) {
        connected = true
        error = nil
        if let p = prev, s.ts > p.ts {
            let dt = s.ts - p.ts
            rxRate    = Double(s.rx - p.rx) / dt
            txRate    = Double(s.tx - p.tx) / dt
            rxPktRate = Double(s.rx_pkts - p.rx_pkts) / dt
            txPktRate = Double(s.tx_pkts - p.tx_pkts) / dt
            history.append(DataPoint(time: Date(), rx: rxRate, tx: txRate))
            if history.count > maxPoints { history.removeFirst() }
        }
        prev = s
        stats = s
    }
}
