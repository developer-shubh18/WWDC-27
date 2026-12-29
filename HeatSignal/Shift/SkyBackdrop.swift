import SwiftUI

/// A plain stand-in until the living sky is drawn.
struct SkyBackdrop: View {
    let minute: Int
    let exposure: Double
    let scenario: WorkScenario

    var body: some View {
        LinearGradient(colors: [HeatStyle.accent.opacity(0.35), .orange.opacity(0.35)], startPoint: .top, endPoint: .bottom)
            .accessibilityHidden(true)
    }
}
