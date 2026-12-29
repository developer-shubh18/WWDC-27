import SwiftUI

struct ContentView: View {
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 28) {
                    HomeIntroduction()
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
                    Surface {
                        Label("Built for the world outside", systemImage: "globe")
                            .font(.headline)
                        Text("For riders, vendors and people working outdoors. Explore a shift without an account, location access or internet connection.")
                            .foregroundStyle(.secondary)
                        EducationalNote()
                    }
                }
                .frame(maxWidth: 680)
                .padding(20)
                .frame(maxWidth: .infinity)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Heat Signal")
            .navigationBarTitleDisplayMode(.inline)
        }
        .tint(HeatStyle.accent)
    }
}

struct HomeIntroduction: View {
    var body: some View {
        Surface {
            HStack {
                Label("YOUR WORKDAY, REIMAGINED", systemImage: "sun.max")
                    .font(.caption.weight(.bold))
                Spacer()
                Image(systemName: "bicycle")
                    .font(.largeTitle)
                    .accessibilityHidden(true)
            }
            .foregroundStyle(HeatStyle.accent)
            Text("Know the heat.\nPractice your next move.")
                .font(.largeTitle.bold())
                .fixedSize(horizontal: false, vertical: true)
            Text("Step into a simulated shift and explore how heat, effort and recovery change the day.")
                .font(.body)
                .foregroundStyle(.secondary)
            Label("Offline • About 3 minutes", systemImage: "clock")
                .font(.subheadline.weight(.medium))
        }
    }
}

#Preview {
    ContentView()
}
