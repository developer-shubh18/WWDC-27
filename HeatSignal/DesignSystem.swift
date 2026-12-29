import SwiftUI
import UIKit

enum HeatStyle {
    static let accent = adaptive(light: 0x00645F, dark: 0x5ED5C6)
    static let buttonFill = Color(red: 0, green: 0.44, blue: 0.42)
    static let warning = adaptive(light: 0x875000, dark: 0xFFCB70)
    static let danger = adaptive(light: 0xB02222, dark: 0xFFAAAA)

    static func color(for category: ExposureCategory) -> Color {
        switch category {
        case .lower: accent
        case .elevated: warning
        case .high: danger
        }
    }

    private static func adaptive(light: UInt32, dark: UInt32) -> Color {
        Color(uiColor: UIColor { traits in
            let value = traits.userInterfaceStyle == .dark ? dark : light
            return UIColor(red: CGFloat((value >> 16) & 255) / 255,
                           green: CGFloat((value >> 8) & 255) / 255,
                           blue: CGFloat(value & 255) / 255, alpha: 1)
        })
    }
}

struct Surface<Content: View>: View {
    @ViewBuilder var content: Content
    var body: some View {
        VStack(alignment: .leading, spacing: 16) { content }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(20)
            .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 24))
    }
}

struct EducationalNote: View {
    var body: some View {
        Label("Practice, not prediction. These scenarios do not measure your body or assess whether real work is safe.", systemImage: "info.circle")
            .font(.footnote)
            .foregroundStyle(.secondary)
            .fixedSize(horizontal: false, vertical: true)
    }
}

struct ScenarioRow: View {
    let scenario: WorkScenario
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: scenario.symbol)
                .font(.title2)
                .foregroundStyle(HeatStyle.accent)
                .frame(width: 52, height: 52)
                .background(HeatStyle.accent.opacity(0.12), in: RoundedRectangle(cornerRadius: 16))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 5) {
                Text(LocalizedStringKey(scenario.title)).font(.headline)
                Text(LocalizedStringKey(scenario.detail)).font(.subheadline).foregroundStyle(.secondary)
            }
            Spacer(minLength: 0)
            Image(systemName: "chevron.right").font(.caption.weight(.bold)).foregroundStyle(.secondary)
                .accessibilityHidden(true)
        }
        .padding(16)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 22))
        .contentShape(Rectangle())
    }
}
