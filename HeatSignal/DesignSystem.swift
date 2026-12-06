import SwiftUI

enum HeatStyle {
    static let accent = Color.teal
    static func color(for category: ExposureCategory) -> Color {
        switch category {
        case .lower: .teal
        case .elevated: .orange
        case .high: .red
        }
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
