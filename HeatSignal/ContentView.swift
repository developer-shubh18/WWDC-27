import SwiftUI

struct ContentView: View {
    let openSettings: () -> Void
    let openLearn: () -> Void

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 28) {
                    VStack(alignment: .leading, spacing: 14) {
                        Text(ScreenCopy.chooseTitle).font(.title2.bold()).accessibilityAddTraits(.isHeader)
                        ForEach(WorkScenario.allCases) { scenario in
                            NavigationLink {
                                if let story = StoryLibrary.story(for: scenario) {
                                    JobIntroView(story: story, openLearn: openLearn)
                                } else {
                                    ScenarioSetupView(scenario: scenario)
                                }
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
    ContentView(openSettings: {}, openLearn: {})
}
