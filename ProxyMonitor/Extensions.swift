import SwiftUI

// MARK: - Color from hex

extension Color {
    init(hex: String) {
        let h = hex.trimmingCharacters(in: CharacterSet(charactersIn: "#"))
        var rgb: UInt64 = 0
        Scanner(string: h).scanHexInt64(&rgb)
        let r = Double((rgb >> 16) & 0xFF) / 255
        let g = Double((rgb >>  8) & 0xFF) / 255
        let b = Double( rgb        & 0xFF) / 255
        self.init(red: r, green: g, blue: b)
    }
}

// MARK: - String helpers

extension String {
    var strippingScheme: String {
        replacingOccurrences(of: "https://", with: "")
            .replacingOccurrences(of: "http://", with: "")
    }
}

// MARK: - Formatters

func fmtBytes(_ b: Double) -> String {
    let units = ["B", "KB", "MB", "GB", "TB"]
    var n = abs(b); var i = 0
    while n >= 1024, i < units.count - 1 { n /= 1024; i += 1 }
    if i == 0 { return "\(Int(n)) B" }
    return n >= 100 ? String(format: "%.0f %@", n, units[i])
         : n >= 10  ? String(format: "%.1f %@", n, units[i])
                    : String(format: "%.2f %@", n, units[i])
}

func fmtBytesRate(_ b: Double) -> String { "\(fmtBytes(b))/s" }

func fmtInt(_ d: Double) -> String {
    NumberFormatter.localizedString(from: NSNumber(value: Int(d)), number: .decimal)
}

func fmtInt2(_ i: Int64) -> String {
    NumberFormatter.localizedString(from: NSNumber(value: i), number: .decimal)
}

func fmtUptime(_ s: Double) -> String {
    let d = Int(s) / 86400
    let h = Int(s) % 86400 / 3600
    let m = Int(s) % 3600  / 60
    if d > 0 { return "\(d)d \(h)h" }
    if h > 0 { return "\(h)h \(m)m" }
    return "\(m)m"
}
