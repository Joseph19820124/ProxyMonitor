import SwiftUI
import Charts

struct ContentView: View {
    @EnvironmentObject var monitor: StatsMonitor
    @State private var showSettings = false

    private let cols4 = Array(repeating: GridItem(.flexible(), spacing: 12), count: 4)

    var body: some View {
        ZStack {
            Color(hex: "0d1117").ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    headerRow
                    statsGrid
                    chartSection
                    footerRow
                }
                .padding(24)
            }
        }
        .frame(minWidth: 860, minHeight: 560)
        .onAppear {
            if !monitor.serverURL.isEmpty { monitor.connect() }
            else { showSettings = true }
        }
        .onDisappear { monitor.disconnect() }
        .sheet(isPresented: $showSettings) {
            SettingsView().environmentObject(monitor)
        }
        .toolbar {
            ToolbarItem(placement: .automatic) {
                Button { showSettings = true } label: {
                    Image(systemName: "gearshape")
                        .foregroundColor(Color(hex: "8b949e"))
                }
                .help("Connection Settings")
            }
        }
    }

    // MARK: - Header

    private var headerRow: some View {
        HStack(spacing: 10) {
            Circle()
                .fill(monitor.connected ? Color(hex: "3fb950") : Color(hex: "f85149"))
                .frame(width: 10, height: 10)
                .shadow(color: monitor.connected ? Color(hex: "3fb950") : .clear, radius: 5)
            Text("\(monitor.serverURL.strippingScheme) — live network")
                .font(.system(size: 18, weight: .medium))
                .foregroundColor(Color(hex: "c9d1d9"))
            Spacer()
        }
    }

    // MARK: - Stats grid

    private var statsGrid: some View {
        LazyVGrid(columns: cols4, spacing: 12) {
            StatCard(label: "↓ RX rate",
                     value: fmtBytesRate(monitor.rxRate),
                     sub: "\(fmtInt(monitor.rxPktRate)) pkt/s",
                     accent: Color(hex: "58a6ff"))

            StatCard(label: "↑ TX rate",
                     value: fmtBytesRate(monitor.txRate),
                     sub: "\(fmtInt(monitor.txPktRate)) pkt/s",
                     accent: Color(hex: "3fb950"))

            StatCard(label: "↓ RX total",
                     value: fmtBytes(Double(monitor.stats?.rx ?? 0)),
                     sub: "\(fmtInt2(monitor.stats?.rx_pkts ?? 0)) pkts")

            StatCard(label: "↑ TX total",
                     value: fmtBytes(Double(monitor.stats?.tx ?? 0)),
                     sub: "\(fmtInt2(monitor.stats?.tx_pkts ?? 0)) pkts")

            StatCard(label: "CPU",
                     value: String(format: "%.1f%%", monitor.stats?.cpu ?? 0),
                     sub: "load \((monitor.stats?.load ?? ["—","—","—"]).joined(separator: " "))")

            StatCard(label: "Mem",
                     value: String(format: "%.0f%%", monitor.stats?.mem_pct ?? 0),
                     sub: "\(fmtBytes(Double(monitor.stats?.mem_used ?? 0))) / \(fmtBytes(Double(monitor.stats?.mem_total ?? 0)))")

            StatCard(label: "Hysteria2 conn",
                     value: "\(monitor.stats?.conn ?? 0)",
                     sub: "UDP 443")

            StatCard(label: "Uptime",
                     value: fmtUptime(monitor.stats?.uptime ?? 0),
                     sub: monitor.stats?.iface ?? "—")
        }
    }

    // MARK: - Chart

    private var chartSection: some View {
        Group {
            if monitor.history.count > 1 {
                liveChart
            } else {
                placeholderChart
            }
        }
    }

    private var liveChart: some View {
        Chart {
            ForEach(monitor.history) { pt in
                // RX area + line
                AreaMark(x: .value("t", pt.time),
                         y: .value("RX", pt.rx))
                    .foregroundStyle(Color(hex: "58a6ff").opacity(0.15))
                    .interpolationMethod(.catmullRom)
                    .accessibilityHidden(true)

                LineMark(x: .value("t", pt.time),
                         y: .value("Bytes/s", pt.rx),
                         series: .value("Dir", "↓ RX"))
                    .foregroundStyle(Color(hex: "58a6ff"))
                    .lineStyle(StrokeStyle(lineWidth: 2))
                    .interpolationMethod(.catmullRom)

                // TX area + line
                AreaMark(x: .value("t", pt.time),
                         y: .value("TX", pt.tx))
                    .foregroundStyle(Color(hex: "3fb950").opacity(0.15))
                    .interpolationMethod(.catmullRom)
                    .accessibilityHidden(true)

                LineMark(x: .value("t", pt.time),
                         y: .value("Bytes/s", pt.tx),
                         series: .value("Dir", "↑ TX"))
                    .foregroundStyle(Color(hex: "3fb950"))
                    .lineStyle(StrokeStyle(lineWidth: 2))
                    .interpolationMethod(.catmullRom)
            }
        }
        .chartLegend(position: .top, alignment: .leading, spacing: 12)
        .chartXAxis {
            AxisMarks(values: .stride(by: 10)) {
                AxisGridLine().foregroundStyle(Color(hex: "30363d"))
                AxisValueLabel()
                    .foregroundStyle(Color(hex: "8b949e"))
                    .font(.caption2)
            }
        }
        .chartYAxis {
            AxisMarks { v in
                AxisGridLine().foregroundStyle(Color(hex: "30363d"))
                AxisValueLabel {
                    if let d = v.as(Double.self) {
                        Text(fmtBytesRate(d))
                            .foregroundStyle(Color(hex: "8b949e"))
                            .font(.caption2)
                    }
                }
            }
        }
        .frame(height: 220)
        .padding(16)
        .background(Color(hex: "161b22"))
        .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color(hex: "30363d"), lineWidth: 1))
        .cornerRadius(8)
    }

    private var placeholderChart: some View {
        RoundedRectangle(cornerRadius: 8)
            .fill(Color(hex: "161b22"))
            .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color(hex: "30363d"), lineWidth: 1))
            .frame(height: 220)
            .overlay(
                Text(monitor.serverURL.isEmpty ? "Configure server in Settings ⚙️" : "Collecting data…")
                    .foregroundColor(Color(hex: "6e7681"))
            )
    }

    // MARK: - Footer

    private var footerRow: some View {
        HStack {
            Spacer()
            if let err = monitor.error {
                HStack(spacing: 4) {
                    Image(systemName: "exclamationmark.circle")
                    Text(err)
                }
                .foregroundColor(Color(hex: "f85149"))
                .font(.caption)
            } else {
                Text("refreshes every 1 s")
                    .foregroundColor(Color(hex: "6e7681"))
                    .font(.caption)
            }
            Spacer()
        }
    }
}
