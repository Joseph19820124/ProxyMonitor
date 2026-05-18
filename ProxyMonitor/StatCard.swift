import SwiftUI

struct StatCard: View {
    let label: String
    let value: String
    let sub: String
    var accent: Color = Color(hex: "c9d1d9")

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label)
                .font(.system(size: 10, weight: .medium))
                .foregroundColor(Color(hex: "8b949e"))
                .textCase(.uppercase)
                .tracking(0.5)
            Text(value)
                .font(.system(size: 20, weight: .semibold).monospacedDigit())
                .foregroundColor(accent)
            Text(sub)
                .font(.system(size: 10).monospacedDigit())
                .foregroundColor(Color(hex: "6e7681"))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(Color(hex: "161b22"))
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(Color(hex: "30363d"), lineWidth: 1)
        )
        .cornerRadius(8)
    }
}
