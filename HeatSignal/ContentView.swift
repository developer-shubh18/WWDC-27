import SwiftUI

struct ContentView: View {
    let openSettings: () -> Void

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 28) {
                    VStack(alignment: .leading, spacing: 14) {
                        Text("Choose your workday").font(.title2.bold())
                        Text("A short practice session. Decisions that matter.")
                            .foregroundStyle(.secondary)
                        ForEach(WorkScenario.allCases) { scenario in
                            NavigationLink {
                                ScenarioSetupView(scenario: scenario)
                            } label: {
                                ScenarioRow(scenario: scenario)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    EducationalNote()
                }
                .frame(maxWidth: 680)
                .padding(20)
                .frame(maxWidth: .infinity)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Heat Signal")
            .navigationBarTitleDisplayMode(.inline)
            .settingsToolbar(open: openSettings)
        }
        .tint(HeatStyle.accent)
    }
}

#Preview {
    ContentView(openSettings: {})
}
