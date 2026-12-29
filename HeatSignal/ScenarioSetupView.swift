import SwiftUI
import SwiftData

struct ScenarioSetupView: View {
    let scenario: WorkScenario
    @Environment(\.modelContext) private var context
    @State private var configuration = ScenarioConfiguration()
    @AppStorage("usesFahrenheit") private var usesFahrenheit = false
    @State private var showSimulation = false

    var body: some View {
        Form {
            Section {
                Label(LocalizedStringKey(scenario.detail), systemImage: scenario.symbol)
                    .font(.headline)
                Text("Set up an imagined shift. These values are not live weather.")
                    .foregroundStyle(.secondary)
            }
            Section("Environment") {
                Toggle("Use Fahrenheit", isOn: $usesFahrenheit)
                LabeledContent("Temperature") {
                    Text(temperatureText).monospacedDigit()
                }
                Slider(value: $configuration.temperatureCelsius, in: 20...45, step: 1)
                    .accessibilityLabel("Temperature")
                    .accessibilityValue(temperatureText)
                LabeledContent("Humidity", value: "\(Int(configuration.humidityPercentage))%")
                Slider(value: $configuration.humidityPercentage, in: 10...100, step: 5)
                    .accessibilityLabel("Humidity")
                    .accessibilityValue("\(Int(configuration.humidityPercentage)) percent")
                Toggle("Direct sunlight", isOn: $configuration.directSun)
            }
            Section("Your simulated work") {
                Picker("Activity", selection: $configuration.activity) {
                    ForEach(ActivityLevel.allCases) { activity in
                        Text(LocalizedStringKey(activity.title)).tag(activity)
                    }
                }
                Toggle("Heavy or protective clothing", isOn: $configuration.protectiveClothing)
                Picker("Shift length", selection: $configuration.durationMinutes) {
                    Text("1 hour").tag(60)
                    Text("2 hours").tag(120)
                    Text("3 hours").tag(180)
                }
            }
            Section {
                EducationalNote()
                Button {
                    configuration.scenario = scenario
                    showSimulation = true
                } label: {
                    Label("Start practice shift", systemImage: "play.fill")
                        .frame(maxWidth: .infinity, minHeight: 44)
                }
                .buttonStyle(.borderedProminent)
                    .tint(HeatStyle.buttonFill)
                    .foregroundStyle(.white)
                .disabled(!configuration.isValid)
            }
        }
        .navigationTitle(LocalizedStringKey(scenario.title))
        .fullScreenCover(isPresented: $showSimulation) {
            NavigationStack {
                SimulationView(configuration: configuration, repository: SwiftDataSessionRepository(container: context.container))
            }
            .tint(HeatStyle.accent)
        }
    }

    private var temperatureText: String {
        let value = usesFahrenheit ? configuration.temperatureCelsius * 9 / 5 + 32 : configuration.temperatureCelsius
        return value.formatted(.number.precision(.fractionLength(0))) + (usesFahrenheit ? " °F" : " °C")
    }
}
